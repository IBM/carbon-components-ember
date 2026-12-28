/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { waitForPromise } from '@ember/test-waiters';
import { getSize, updateOverflowHandler } from '@carbon/utilities';
import { modifier } from 'ember-modifier';
import CardAction from './card-action.gts';
import OverflowMenu from '../overflow-menu.gts';
import { afterRender } from '../../utils/after-render.ts';
import { observeResize } from '../../utils/resize-observer.ts';
import { textDefaults } from '../../utils/translator.ts';

import type { WithBoundArgs } from '@glint/template';

export interface CardActionsSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * Names the overflow menu and its button.
     * @default 'More actions'
     */
    overflowMenuLabel?: string;
  };
  Blocks: {
    /**
     * Yields `Action`, which holds one button. The ones that don't fit in
     * half the header move into an overflow menu.
     */
    default: [Action: WithBoundArgs<typeof CardAction, 'actions'>];
  };
}

interface HiddenAction {
  element: HTMLElement;
  label: string;
  disabled: boolean;
  control: HTMLElement | null;
}

// An action's name, from its control as Carbon React reads it from its props.
function nameOf(element: HTMLElement) {
  const root = element.getRootNode() as Document | ShadowRoot;
  const labelledBy = element
    .getAttribute('aria-labelledby')
    ?.split(' ')
    .map((id) => root.getElementById(id)?.textContent ?? '')
    .join(' ');

  return (
    element.getAttribute('aria-label') ||
    labelledBy ||
    element.title ||
    element.textContent ||
    ''
  ).trim();
}

/**
 * The buttons in a `Card`'s header, each in the `Action` it yields. Put
 * them in the header's `<:actions>` block, which places them at its end.
 * The ones that don't fit in half the header move into an overflow menu,
 * as Carbon React's do.
 */
export default class CardActions extends Component<CardActionsSignature> {
  @tracked actions: HTMLElement[] = [];
  @tracked hidden: HTMLElement[] = [];
  // Bumped as the menu opens, to read the hidden actions again.
  @tracked opened = 0;

  defaultText = textDefaults(this, 'card-actions', {
    'overflow-menu-label': 'More actions',
  });

  // Names a hidden action that has no name of its own.
  actionText = textDefaults<'action', { number: number }>(
    this,
    'card-actions',
    (_, { number }) => `Action ${number}`,
  );
  // What the handler last reported, read without tracking.
  #reported: HTMLElement[] = [];

  get overflowMenuLabel() {
    return (
      this.args.overflowMenuLabel ?? this.defaultText('overflow-menu-label')
    );
  }

  get hiddenActions(): HiddenAction[] {
    void this.opened;

    return this.hidden.map((element) => {
      const control = element.querySelector<HTMLElement>(
        'button, a[href], [role="button"]',
      );
      const index = [...(element.parentElement?.children ?? [])].indexOf(
        element,
      );

      return {
        element,
        label:
          nameOf(control ?? element) ||
          this.actionText('action', { number: index + 1 }),
        disabled:
          (control instanceof HTMLButtonElement && control.disabled) ||
          control?.getAttribute('aria-disabled') === 'true',
        control,
      };
    });
  }

  registerAction = modifier((element: HTMLElement) => {
    const cancel = afterRender(
      this,
      () => (this.actions = [...this.actions, element]),
    );

    return () => {
      cancel();
      afterRender(
        this,
        () =>
          (this.actions = this.actions.filter((other) => other !== element)),
      );
    };
  });

  // As Carbon React's: the actions are as wide as they need, so the header
  // caps them, and @carbon/utilities' overflow handler hides what doesn't
  // fit, on our shared resize observer.
  manageOverflow = modifier(
    (container: HTMLElement, [actions]: [HTMLElement[]]) => {
      void actions;
      const children = [...container.children] as HTMLElement[];
      const offset = children.find((child) =>
        child.hasAttribute('data-offset'),
      );
      const items = children.filter((child) => child !== offset);

      if (!items.length) {
        // No actions, so no menu.
        offset?.setAttribute('data-hidden', 'true');

        if (!this.#reported.length) {
          return;
        }

        this.#reported = [];

        return afterRender(this, () => (this.hidden = []));
      }

      const gap = parseFloat(getComputedStyle(container).columnGap) || 0;
      const size = '--cds--card--actions-inline-size';

      const publishNaturalSize = () => {
        const natural = items.reduce(
          (sum, item) => sum + getSize(item, 'width', gap),
          -gap,
        );

        container.style.setProperty(size, `${Math.ceil(natural)}px`);
      };

      let previousHiddenItems = this.#reported;

      const update = () => {
        // In the order they're in now, which a keyed {{#each}} can change.
        const ordered = ([...container.children] as HTMLElement[]).filter(
          (child) => child !== offset,
        );

        previousHiddenItems = updateOverflowHandler({
          container,
          items: ordered,
          offset,
          sizes: ordered.map((item) => getSize(item, 'width', gap)),
          fixedSizes: [],
          offsetSize: getSize(offset, 'width', gap),
          dimension: 'width',
          onChange: (_visible, hidden) => {
            this.#reported = hidden;
            this.hidden = hidden;
          },
          previousHiddenItems,
          offsetValue: -1,
          gap,
        });
      };

      let stopped = false;

      publishNaturalSize();
      // React measures again on each render: a shown action can change its
      // width.
      const stops = [
        observeResize(container, update),
        ...items.map((item) =>
          observeResize(item, () => {
            publishNaturalSize();
            update();
          }),
        ),
      ];

      void waitForPromise(
        document.fonts.ready.then(() => {
          if (stopped) {
            return;
          }

          publishNaturalSize();
          update();
        }),
      );

      return () => {
        stopped = true;
        stops.forEach((stop) => stop());
        container.style.removeProperty(size);
      };
    },
  );

  // An action can change while it's hidden.
  refresh = () => this.opened++;

  // A click on the hidden action's control runs the caller's `{{on}}`, and
  // the action decides whether it reaches the card, as React's onClick does.
  activate = (control: HTMLElement | null, event: Event) => {
    event.stopPropagation();
    control?.click();
  };

  <template>
    <div
      class="cds--card__actions"
      ...attributes
      {{this.manageOverflow this.actions}}
    >
      {{~yield (component CardAction actions=this)~}}
      <div
        class="cds--card__actions-overflow"
        data-offset="true"
        data-hidden="true"
        data-floating-menu-container="true"
      >
        <OverflowMenu
          @size="sm"
          @iconDescription={{this.overflowMenuLabel}}
          @ariaLabel={{this.overflowMenuLabel}}
          @onOpen={{this.refresh}}
          as |OverflowMenuItem|
        >
          {{#each this.hiddenActions key="element" as |action|}}
            <OverflowMenuItem
              @itemText={{action.label}}
              @disabled={{action.disabled}}
              {{on "click" (fn this.activate action.control)}}
            />
          {{/each}}
        </OverflowMenu>
      </div>
    </div>
  </template>
}
