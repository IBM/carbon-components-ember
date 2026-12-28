/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import OverflowMenu from '../overflow-menu.gts';
import ToolbarActionButton from './-toolbar-action.gts';
import ToolbarTitle from './-toolbar-title.gts';
import './rounded.scss';
import './toolbar.scss';
import './workspace-shell.scss';
import { observeResize } from '../../utils/resize-observer.ts';
import { isDirectionRTL } from '../../utils/direction.ts';
import { ScopedFeatureFlags } from '../../utils/feature-flags.ts';
import { floats } from '../../utils/auto-align.ts';

import type { IconComponent } from '../icon.gts';
import type { RouteArgs } from '../-private/router-link.gts';

export type ToolbarAction = RouteArgs & {
  /** Display text - also used as the tooltip label / overflow menu item text. */
  text: string;
  /** Icon component rendered for the action. Optional with `feedback`, which defaults it to the copy icon. */
  icon?: IconComponent;
  onClick?: () => void;
  /**
   * Renders the action as a link instead of a button; `route` links it to
   * one of the app's routes.
   */
  href?: string;
  target?: string;
  disabled?: boolean;
  /** Renders the action as a destructive option in the overflow menu (no effect on a visible icon button). */
  danger?: boolean;
  dangerDescription?: string;
  /** Renders a divider above this item in the overflow menu. */
  divider?: boolean;
  size?: 'sm' | 'md' | 'lg';
  /** Forces this action to stay out of the overflow menu. */
  fixed?: boolean;
  testId?: string;
  /**
   * Renders the action as a two-state toggle with `aria-pressed` (a
   * `menuitemcheckbox` in the overflow menu). Leave it out for a plain button:
   * `undefined` is distinct from `false`.
   */
  isSelected?: boolean;
  /** Shows this text in the tooltip after the action is clicked, as a copy button does ("Copied!"). Wins over `href` and `route`: the action renders as a copy button. */
  feedback?: string;
  /**
   * How long the `feedback` stays, in milliseconds.
   * @default 2000
   */
  feedbackTimeout?: number;
};

export interface ToolbarSignature {
  Element: HTMLDivElement;
  Args: {
    /** The toolbar's actions. An action marked fixed stays visible when `@overflow` collapses the others. */
    actions?: ToolbarAction[];
    /**
     * Enables responsive overflow: actions that don't fit the available
     * width collapse into an overflow menu. When `false` (the default), all
     * actions render inline in their given order, with no measurement and no
     * overflow menu.
     * @default false
     */
    overflow?: boolean;
    /** The title's text, shown before `@nameText`. */
    titleText?: string;
    /** The name shown after `@titleText`. */
    nameText?: string;
  };
  Blocks: {
    /** The toolbar's leading navigation area. */
    navigation: [];
    /** Overrides the default title (built from `@titleText`/`@nameText`). */
    title: [];
    /** Actions that always stay visible, rendered after the overflow menu. */
    fixedActions: [];
    /** An AI label, before the actions. */
    decorator: [];
  };
}

const OVERFLOW_MENU_ICON_WIDTH = 40;

function isToggle(action: ToolbarAction) {
  return action.isSelected !== undefined;
}

function sortByFixed(actions: ToolbarAction[]) {
  return [...actions].sort((a, b) => {
    if (a.fixed && !b.fixed) {
      return -1;
    }

    if (!a.fixed && b.fixed) {
      return 1;
    }

    return 0;
  });
}

/**
 * A horizontal action bar: a navigation area, a title, and a row of
 * icon-button actions that optionally collapse into an overflow menu when
 * they don't fit the available width.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-toolbar`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/toolbar).
 * Reuses this addon's own `Button`/`Tooltip`/`OverflowMenu`
 * instead of `@carbon/web-components`, following the same "reuse this
 * addon's own components" precedent `AiChatTable` set for `Search`/
 * `Pagination` in batch 1.
 *
 * **Overflow measurement is a deliberate simplification, not a 1:1 port.**
 * Upstream's `getActions()` measures whatever is *currently rendered* (the
 * previous render's visible subset) to decide the next one - which means an
 * action that's already collapsed into the overflow menu has no width
 * recorded anywhere, so it can never come back out even once space reopens,
 * until the container transiently hits zero width and a "show everything
 * raw" fallback resets it. That's very likely an unintentional upstream
 * quirk, not documented/deliberate behavior worth reproducing faithfully
 * (see this doc's own "match behavior over intent" principle, which is
 * about *stated* behavior). This port instead keeps a permanently offscreen
 * (`position: absolute; visibility: hidden`, zero layout impact) row
 * rendering every action at full size purely to measure natural widths, so
 * the visible/overflow split is recomputed from complete information on
 * every resize and correctly grows back.
 */
export default class Toolbar extends Component<ToolbarSignature> {
  // How many of the sorted actions fit before the overflow menu. Only the
  // index is stored, so the rendered actions always come from the current
  // `@actions`, even when they change without the split changing.
  @tracked splitIndex = 0;
  @tracked measured = false;

  featureFlags = new ScopedFeatureFlags(this);

  get sortedActions() {
    return sortByFixed(this.args.actions ?? []);
  }

  get visibleActions() {
    return this.sortedActions.slice(0, this.splitIndex);
  }

  get hiddenActions() {
    return this.sortedActions.slice(this.splitIndex);
  }

  // Tooltips open toward the middle, as upstream's. Carbon's -start and -end
  // are left and right in either direction, so they're mirrored right to
  // left, unless Floating UI places them: it follows the direction. A flipped
  // menu opens toward its trigger's start in both.
  get mirrorTooltips() {
    return isDirectionRTL() && !floats(this.featureFlags, undefined);
  }

  get showOverflowMenu() {
    return Boolean(
      this.args.overflow && this.measured && this.hiddenActions.length > 1,
    );
  }

  get displayedVisibleActions() {
    if (!this.args.overflow) {
      return this.args.actions ?? [];
    }

    if (!this.measured) {
      return this.sortedActions;
    }

    return this.showOverflowMenu
      ? this.visibleActions
      : [...this.visibleActions, ...this.hiddenActions];
  }

  get displayedHiddenActions() {
    return this.showOverflowMenu ? this.hiddenActions : [];
  }

  // Not @tracked: purely a guard to skip reassigning `splitIndex` (and so
  // triggering a re-render) when a resize produces the same split as
  // before. Without this, a real DOM change from *any* reassignment can nudge
  // `.cds-aichat-toolbar__end`'s own layout enough to refire the
  // ResizeObserver observing it, which recomputes the same idx and
  // reassigns again - an infinite loop the browser eventually reports as
  // "ResizeObserver loop completed with undelivered notifications".
  private lastIdx: number | undefined;

  runAction = (action: ToolbarAction) => {
    action.onClick?.();
  };

  recomputeOverflow = (endContainer: HTMLElement) => {
    const actionsContainer = endContainer.querySelector<HTMLElement>(
      '.cds-aichat-toolbar__actions-container',
    );
    const measureRow = endContainer.querySelector<HTMLElement>(
      '.cds-aichat-toolbar__measure',
    );
    const fixedActions = endContainer.querySelector<HTMLElement>(
      '.cds-aichat-toolbar__fixed-actions',
    );
    const decorator = endContainer.querySelector<HTMLElement>(
      '.cds-aichat-toolbar__decorator-container',
    );

    if (!actionsContainer || !measureRow) {
      return;
    }

    const actionsContainerWidth =
      actionsContainer.getBoundingClientRect().width;

    if (actionsContainerWidth === 0) {
      return;
    }

    const fixedActionsWidth = fixedActions?.getBoundingClientRect().width || 0;
    const decoratorWidth = decorator?.getBoundingClientRect().width || 0;
    const availableWidth =
      actionsContainerWidth -
      (OVERFLOW_MENU_ICON_WIDTH + fixedActionsWidth + decoratorWidth);

    const sorted = this.sortedActions;
    // A feedback action's live region sits beside its button: count actions.
    const measureChildren = Array.from(measureRow.children).filter(
      (el) => !el.hasAttribute('aria-live'),
    ) as HTMLElement[];

    let currentWidth = 0;
    let idx = 0;

    for (const el of measureChildren) {
      const newWidth = currentWidth + el.getBoundingClientRect().width;

      if (newWidth >= availableWidth) {
        break;
      }

      currentWidth = newWidth;
      idx += 1;
    }

    // Fixed actions are sorted first (see `sortByFixed`) and documented to
    // never land in the overflow menu - clamp the cutoff so the width-fit
    // loop above can never push one of them past it, even when there isn't
    // enough room for them either.
    const fixedCount = sorted.filter((a) => a.fixed).length;

    if (idx < fixedCount) {
      idx = fixedCount;
    }

    this.measured = true;

    if (idx === this.lastIdx) {
      return;
    }

    this.lastIdx = idx;
    this.splitIndex = idx;
  };

  // Measures when the actions change, and when the container's own width does:
  // actions can change without it resizing. A consumer changing the size
  // of the `fixedActions`/`decorator` blocks' *content* without the
  // container itself resizing (rare - both are typically fixed-size icon
  // slots) won't trigger a recompute; not observing them also sidesteps a
  // feedback loop `recomputeOverflow` would otherwise create by rewriting
  // `splitIndex`, whose actions render inside this same subtree.
  observeOverflow = modifier(
    (element: HTMLElement, [actions]: [ToolbarAction[]]) => {
      // Only here to run this again, which measures again.
      void actions;

      if (!this.args.overflow) {
        return undefined;
      }

      return observeResize(element, () => this.recomputeOverflow(element));
    },
  );

  <template>
    {{~this.featureFlags.marker~}}
    <div data-rounded="top" class="cds-aichat-toolbar" ...attributes>
      <div data-fixed class="cds-aichat-toolbar__start">
        <div data-fixed class="cds-aichat-toolbar__navigation">
          {{~yield to="navigation"~}}
        </div>

        <div data-fixed class="cds-aichat-toolbar__title">
          {{#if (has-block "title")}}
            {{yield to="title"}}
          {{else if (or @titleText @nameText)}}
            <ToolbarTitle
              @titleText={{@titleText}}
              @nameText={{@nameText}}
              @mirrorTooltip={{this.mirrorTooltips}}
            />
          {{/if}}
        </div>
      </div>

      <div
        class="cds-aichat-toolbar__end"
        data-rounded="top-right"
        {{this.observeOverflow this.sortedActions}}
      >
        <div class="cds-aichat-toolbar__actions-container">
          <div class="cds-aichat-toolbar__decorator-container">
            {{~yield to="decorator"~}}
          </div>

          {{#each this.displayedVisibleActions key="text" as |toolbarAction|}}
            <ToolbarActionButton
              @action={{toolbarAction}}
              @mirrorTooltip={{this.mirrorTooltips}}
            />
          {{/each}}

          {{#if this.showOverflowMenu}}
            <OverflowMenu
              @align={{if this.mirrorTooltips "bottom-start" "bottom-end"}}
              @flipped={{true}}
              as |Item|
            >
              {{#each
                this.displayedHiddenActions key="text"
                as |toolbarAction|
              }}
                <Item
                  @itemText={{toolbarAction.text}}
                  @href={{toolbarAction.href}}
                  @route={{toolbarAction.route}}
                  @externalRoute={{toolbarAction.externalRoute}}
                  @models={{toolbarAction.models}}
                  @query={{toolbarAction.query}}
                  @disabled={{toolbarAction.disabled}}
                  @isDelete={{toolbarAction.danger}}
                  @dangerDescription={{toolbarAction.dangerDescription}}
                  @hasDivider={{toolbarAction.divider}}
                  target={{if
                    (or
                      toolbarAction.href
                      toolbarAction.route
                      toolbarAction.externalRoute
                    )
                    (or toolbarAction.target "_self")
                  }}
                  data-testid={{toolbarAction.testId}}
                  role={{if
                    (isToggle toolbarAction)
                    "menuitemcheckbox"
                    "menuitem"
                  }}
                  aria-checked={{if
                    (isToggle toolbarAction)
                    (if toolbarAction.isSelected "true" "false")
                  }}
                  data-selected={{if toolbarAction.isSelected ""}}
                  {{on "click" (fn this.runAction toolbarAction)}}
                />
              {{/each}}
            </OverflowMenu>
          {{/if}}

          <div data-fixed class="cds-aichat-toolbar__fixed-actions">
            {{~yield to="fixedActions"~}}
          </div>
        </div>

        {{#if @overflow}}
          <div class="cds-aichat-toolbar__measure" aria-hidden="true">
            {{#each this.sortedActions key="text" as |toolbarAction|}}
              <ToolbarActionButton
                @action={{toolbarAction}}
                @mirrorTooltip={{this.mirrorTooltips}}
              />
            {{/each}}
          </div>
        {{/if}}
      </div>
    </div>
  </template>
}
