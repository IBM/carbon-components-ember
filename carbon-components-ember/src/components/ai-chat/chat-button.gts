/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { modifier } from 'ember-modifier';
import Button from '../button.gts';
import './chat-button.scss';
import './chat-history.scss';

import type { ButtonSignature } from '../button.gts';

export type ChatButtonKind = NonNullable<ButtonSignature['Args']['kind']>;
export type ChatButtonSize = 'sm' | 'md' | 'lg';

export interface ChatButtonSignature {
  Element: ButtonSignature['Element'];
  Args: {
    /** Button kind. Defaults to `'primary'` (or `'ghost'` when `@isQuickAction` is set and no kind is given). */
    kind?: ChatButtonKind;
    /** Button size. Defaults to `'lg'` (or `'sm'` when `@isQuickAction` is set). */
    size?: ChatButtonSize;
    /** Renders as a small, pill-shaped quick-action chip rather than a full-size button. */
    isQuickAction?: boolean;
    /**
     * Marks a quick-action chip as the currently-selected option. Blocks both
     * user interaction and programmatic clicks (via `inert` plus a capture-
     * phase click guard), matching upstream's behavior. Without
     * `@isQuickAction`, it marks an icon-only ghost button as selected, with
     * `aria-pressed`, and the button still takes clicks; upstream's swallows
     * them.
     */
    isSelected?: boolean;
    /** `true` to disable the button. */
    disabled?: boolean;
    /** Called when the button is clicked. A selected quick action doesn't call it. */
    onClick?: () => void;
    /**
     * An icon after the text, upstream's `icon` slot. Without a block, the
     * button shows only the icon, named by `@tooltipText`.
     */
    renderIcon?: ButtonSignature['Args']['renderIcon'];
    /**
     * Names an icon-only button, in its tooltip. An icon-only button needs
     * it, or it has no accessible name.
     */
    tooltipText?: string;
    /**
     * How an icon-only button's tooltip lines up with it, along
     * `@tooltipPosition`. Defaults to `'center'`.
     */
    tooltipAlignment?: ButtonSignature['Args']['tooltipAlignment'];
    /** Which side of an icon-only button its tooltip is on. Defaults to `'top'`. */
    tooltipPosition?: ButtonSignature['Args']['tooltipPosition'];
    /**
     * Describes what a danger button does, for assistive technology. For the
     * danger kinds.
     */
    dangerDescription?: string;
    /** Renders a link to this URL, styled as a button. */
    href?: string;
    /** Uses Carbon's expressive button style. */
    isExpressive?: boolean;
  };
  Blocks: {
    default: [];
  };
}

const blockProgrammaticClickWhenSelected = modifier(
  (element: HTMLElement, [blocked]: [boolean]) => {
    const handler = (event: Event) => {
      if (blocked) {
        event.stopImmediatePropagation();
      }
    };

    element.addEventListener('click', handler, { capture: true });

    return () =>
      element.removeEventListener('click', handler, { capture: true });
  },
);

/**
 * A button styled for use inside AI Chat surfaces: a taller pill radius than
 * this addon's plain `Button`, plus an `@isQuickAction` variant (a small,
 * outlined chip used for quick-reply-style options) that can be marked
 * `@isSelected` to show it was chosen and block further interaction.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-button`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/chat-button),
 * which itself extends `@carbon/web-components`' `cds-button` - this port
 * wraps this addon's own `Button` (Carbon React parity) instead, to stay
 * framework-consistent. It's exported from `carbon-components-ember/ai-chat`,
 * so it doesn't collide with Carbon React's own `ChatButton`.
 *
 * As upstream's is icon-only when it has an icon and no text, this one is
 * when it has `@renderIcon` and no block. Upstream also gives a button with
 * text a tooltip from `tooltipText`, which then names it; Carbon's `Button`
 * shows one only when it's icon-only, so this port does too.
 */
export default class ChatButton extends Component<ChatButtonSignature> {
  handleClick = () => {
    this.args.onClick?.();
  };

  get isBlocked() {
    return Boolean(this.args.isQuickAction && this.args.isSelected);
  }

  get effectiveSize(): ChatButtonSize {
    if (this.args.isQuickAction) {
      return 'sm';
    }

    return this.args.size ?? 'lg';
  }

  get effectiveKind(): ChatButtonKind {
    if (this.args.kind) {
      return this.args.kind;
    }

    return this.args.isQuickAction ? 'ghost' : 'primary';
  }

  <template>
    <Button
      @kind={{this.effectiveKind}}
      @size={{this.effectiveSize}}
      @disabled={{@disabled}}
      @renderIcon={{@renderIcon}}
      @hasIconOnly={{if @renderIcon (not (has-block))}}
      @iconDescription={{@tooltipText}}
      @tooltipAlignment={{@tooltipAlignment}}
      @tooltipPosition={{@tooltipPosition}}
      @isSelected={{unless @isQuickAction @isSelected}}
      @dangerDescription={{@dangerDescription}}
      @href={{@href}}
      @isExpressive={{@isExpressive}}
      class="cds-aichat-button
        {{if @isQuickAction 'cds-aichat-button--quick-action'}}
        {{if @renderIcon 'cds-aichat-button--has-icon'}}"
      inert={{if this.isBlocked true}}
      {{! Only ever -1 or 0; the rule can't read the nested if. }}
      {{! eslint-disable-next-line ember/template-no-positive-tabindex }}
      tabindex={{if @isQuickAction (if this.isBlocked "-1" "0")}}
      data-is-selected={{if @isSelected ""}}
      {{blockProgrammaticClickWhenSelected this.isBlocked}}
      ...attributes
      {{on "click" this.handleClick}}
    >
      {{~yield~}}
    </Button>
  </template>
}
