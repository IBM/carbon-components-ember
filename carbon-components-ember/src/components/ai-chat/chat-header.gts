/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { modifier } from 'ember-modifier';
import IconButton from '../icon-button.gts';
import OverflowMenu from '../overflow-menu.gts';
import Toolbar from './toolbar.gts';
import ToolbarTitle from './-toolbar-title.gts';
import './chat-header.scss';
import { afterRender } from '../../utils/after-render.ts';
import { floats } from '../../utils/auto-align.ts';
import { isDirectionRTL } from '../../utils/direction.ts';
import { ScopedFeatureFlags } from '../../utils/feature-flags.ts';
import { tabbables } from '../../utils/tabbable.ts';
import { textDefaults } from '../../utils/translator.ts';

import type { ComponentLike } from '@glint/template';
import type { IconComponent } from '../icon.gts';
import type { RouteArgs } from '../-private/router-link.gts';
import type { ToolbarAction, ToolbarSignature } from './toolbar.gts';

export type ChatHeaderNavigationType = 'back' | 'overflow' | 'none';

/** An item of the navigation overflow menu. */
export type NavigationOverflowItem = RouteArgs &
  Pick<
    ToolbarAction,
    | 'text'
    | 'onClick'
    | 'href'
    | 'target'
    | 'disabled'
    | 'danger'
    | 'dangerDescription'
    | 'divider'
    | 'testId'
  >;

/** What `@onReady` hands over, as React's ref to ChatHeader. */
export interface ChatHeaderHandle {
  /**
   * Focuses the first that takes focus of: the navigation, the fixed actions,
   * the other actions, then anything in the header. Returns whether one did.
   */
  requestFocus: () => boolean;
}

export interface ChatHeaderSignature {
  Element: ToolbarSignature['Element'];
  Args: {
    /** Actions, as Toolbar's. */
    actions?: ToolbarSignature['Args']['actions'];
    /**
     * Collapses actions that don't fit into an overflow menu.
     * @default false
     */
    overflow?: ToolbarSignature['Args']['overflow'];
    /** The title. With it or `@headerName`, the `title` block isn't used. */
    headerTitle?: string;
    /** The name shown after the title. */
    headerName?: string;
    /**
     * The navigation to render from the `@navigation*` arguments. With
     * `'none'`, the default, the `navigation` block is rendered instead.
     * @default 'none'
     */
    navigationType?: ChatHeaderNavigationType;
    /** The back button's icon. There is no button without it. */
    navigationBackIcon?: IconComponent;
    /**
     * The back button's label and tooltip.
     * @default 'Back'
     */
    navigationBackLabel?: string;
    /** Called when the back button is clicked. */
    navigationBackOnClick?: () => void;
    /** The navigation overflow menu's items. There is no menu without them. */
    navigationOverflowItems?: NavigationOverflowItem[];
    /**
     * The overflow menu button's label and tooltip.
     * @default 'Options'
     */
    navigationOverflowLabel?: string;
    /** Names the overflow menu itself for assistive technology. */
    navigationOverflowAriaLabel?: string;
    /** The overflow menu button's icon. Defaults to OverflowMenuVertical. */
    navigationOverflowIcon?: IconComponent;
    /** Called when the overflow menu button is clicked. */
    navigationOverflowOnClick?: () => void;
    /** Called once rendered, with the header's `requestFocus()`. */
    onReady?: (header: ChatHeaderHandle) => void;
    /** The buttons of what the header is in, after its own. SessionShell sets it. */
    windowActions?: ComponentLike;
  };
  Blocks: {
    /** Upstream `navigation` slot, used when `@navigationType` is `'none'`. */
    navigation: [];
    /** Upstream `title` slot. */
    title: [];
    /** Upstream `decorator` slot, such as an AI label. */
    decorator: [];
    /** Upstream `fixed-actions` slot: actions that never overflow. */
    fixedActions: [];
  };
}

/**
 * The header of an AI Chat window: navigation, title, actions and a
 * decorator, on a `Toolbar`.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-chat-header`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/chat-shell).
 *
 * ```gjs
 * import { ChatHeader, ChatShell } from 'carbon-components-ember/ai-chat';
 *
 * <template>
 *   <ChatShell>
 *     <:header><ChatHeader @headerTitle='Assistant' /></:header>
 *   </ChatShell>
 * </template>
 * ```
 */
export default class ChatHeader extends Component<ChatHeaderSignature> {
  element?: HTMLElement;
  featureFlags = new ScopedFeatureFlags(this);

  defaultText = textDefaults(this, 'ai-chat.chat-header', {
    'navigation-back-label': 'Back',
  });

  get hasNavigationArgs() {
    return Boolean(
      this.args.navigationType && this.args.navigationType !== 'none',
    );
  }

  get showBack() {
    return (
      this.args.navigationType === 'back' &&
      Boolean(this.args.navigationBackIcon)
    );
  }

  get showOverflow() {
    return (
      this.args.navigationType === 'overflow' &&
      Boolean(this.args.navigationOverflowItems?.length)
    );
  }

  get hasTitleText() {
    return Boolean(this.args.headerTitle || this.args.headerName);
  }

  get isRtl() {
    return isDirectionRTL();
  }

  // As Toolbar's: Floating UI mirrors `bottom-start` by itself, but not the
  // navigation's `right`.
  get mirrorTitleTooltip() {
    return this.isRtl && !floats(this.featureFlags, undefined);
  }

  get backLabel() {
    return (
      this.args.navigationBackLabel || this.defaultText('navigation-back-label')
    );
  }

  handleBack = () => {
    this.args.navigationBackOnClick?.();
  };

  handleOverflowClick = () => {
    this.args.navigationOverflowOnClick?.();
  };

  runItem = (item: NavigationOverflowItem) => {
    item.onClick?.();
  };

  requestFocus = (): boolean => {
    const root = this.element;

    if (!root) {
      return false;
    }

    const within = (selector: string) => {
      const part = root.querySelector<HTMLElement>(selector);

      return part ? tabbables(part) : [];
    };

    const actions = within('.cds-aichat-toolbar__actions-container').filter(
      (element) => !element.closest('.cds-aichat-toolbar__decorator-container'),
    );
    const candidates = [
      ...within('.cds-aichat-toolbar__navigation'),
      ...within('.cds-aichat-toolbar__fixed-actions'),
      ...actions,
      ...tabbables(root),
    ];
    const scope = root.getRootNode() as Document | ShadowRoot;

    // Focusing is the test: hidden and inert elements don't take it.
    return candidates.some((element) => {
      element.focus();

      return scope.activeElement === element;
    });
  };

  register = modifier((element: HTMLElement) => {
    this.element = element;

    return afterRender(this, () => {
      this.args.onReady?.({ requestFocus: this.requestFocus });
    });
  });

  <template>
    {{~this.featureFlags.marker~}}
    <Toolbar
      class="cds-aichat-chat-header"
      @actions={{@actions}}
      @overflow={{@overflow}}
      @titleText={{@headerTitle}}
      @nameText={{@headerName}}
      ...attributes
      {{this.register}}
    >
      <:navigation>
        {{~#if this.hasNavigationArgs~}}
          {{~#if this.showBack~}}
            <IconButton
              @kind="ghost"
              @size="md"
              @label={{this.backLabel}}
              @align={{if this.isRtl "left" "right"}}
              @enterDelayMs={{0}}
              @leaveDelayMs={{0}}
              {{on "click" this.handleBack}}
            >
              <@navigationBackIcon @size={{16}} />
            </IconButton>
          {{~else if this.showOverflow~}}
            <div class="cds-aichat-chat-header__overflow-wrapper">
              <OverflowMenu
                @align={{if this.isRtl "left" "right"}}
                @ariaLabel={{@navigationOverflowAriaLabel}}
                @enterDelayMs={{0}}
                @leaveDelayMs={{0}}
                @iconClass="cds-aichat-chat-header__overflow-icon"
                @iconDescription={{@navigationOverflowLabel}}
                @renderIcon={{@navigationOverflowIcon}}
                @size="md"
                {{on "click" this.handleOverflowClick}}
                as |Item|
              >
                {{#each @navigationOverflowItems key="@index" as |item|}}
                  <Item
                    @itemText={{item.text}}
                    @href={{item.href}}
                    @route={{item.route}}
                    @externalRoute={{item.externalRoute}}
                    @models={{item.models}}
                    @query={{item.query}}
                    @disabled={{item.disabled}}
                    @isDelete={{item.danger}}
                    @dangerDescription={{item.dangerDescription}}
                    @hasDivider={{item.divider}}
                    target={{if item.href (or item.target "_self")}}
                    data-testid={{item.testId}}
                    {{on "click" (fn this.runItem item)}}
                  />
                {{/each}}
              </OverflowMenu>
            </div>
          {{~/if~}}
        {{~else~}}
          {{~yield to="navigation"~}}
        {{~/if~}}
      </:navigation>
      <:title>
        {{~#if this.hasTitleText~}}
          <ToolbarTitle
            @titleText={{@headerTitle}}
            @nameText={{@headerName}}
            @mirrorTooltip={{this.mirrorTitleTooltip}}
          />
        {{~else~}}
          {{~yield to="title"~}}
        {{~/if~}}
      </:title>
      <:decorator>{{~yield to="decorator"~}}</:decorator>
      <:fixedActions>
        {{~yield to="fixedActions"~}}
        {{~#if @windowActions~}}
          <@windowActions />
        {{~/if~}}
      </:fixedActions>
    </Toolbar>
  </template>
}
