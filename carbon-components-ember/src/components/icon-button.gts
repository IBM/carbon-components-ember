/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { guidFor } from '@ember/object/internals';
import BadgeIndicator from './-private/badge-indicator.gts';
import ButtonBase from './-private/button-base.gts';
import Tooltip from './tooltip.gts';

import type { ButtonSignature } from './button.gts';
import type { RouteArgs } from './-private/router-link.gts';
import type { TooltipSignature } from './tooltip.gts';

export const IconButtonKinds = [
  'primary',
  'secondary',
  'danger',
  'danger--primary',
  'danger--ghost',
  'danger--tertiary',
  'ghost',
  'tertiary',
] as const;

export type IconButtonKind = (typeof IconButtonKinds)[number];

export interface IconButtonSignature {
  Element: ButtonSignature['Element'];
  Args: RouteArgs & {
    /** How the tooltip lines up with the button. */
    align?: TooltipSignature['Args']['align'];
    /**
     * Button's `@as`, which Carbon React's Button passes on to its icon-only
     * button.
     */
    as?: ButtonSignature['Args']['as'];
    /** **Experimental:** Keeps the tooltip within the viewport. */
    autoAlign?: boolean;
    /**
     * **Experimental:** Shows a badge on the button: a dot for `0`, the
     * count above it. Use it with `@kind="ghost"` and `@size="lg"`, and with
     * `0`, say in `@label` that there's something new.
     */
    badgeCount?: number;
    /**
     * Closes the tooltip when the button is activated (clicked, or Enter or
     * Space).
     * @default true
     */
    closeOnActivation?: boolean;
    /** Describes what a danger button does, for assistive technology. */
    dangerDescription?: ButtonSignature['Args']['dangerDescription'];
    /**
     * Opens the tooltip when it first renders.
     * @default false
     */
    defaultOpen?: boolean;
    /** Disables the button, and hides the badge. */
    disabled?: boolean;
    /**
     * Gives the tooltip a drop shadow.
     * @default false
     */
    dropShadow?: boolean;
    /**
     * How long to wait, in milliseconds, before showing the tooltip.
     * @default 100
     */
    enterDelayMs?: number;
    /**
     * Renders the tooltip in the high-contrast theme.
     * @default true
     */
    highContrast?: boolean;
    /** Renders a link to this URL, styled as the button. */
    href?: string;
    /** Button's `@isExpressive`, which Carbon React's Button passes on. */
    isExpressive?: boolean;
    /** Marks a ghost button as selected, with `aria-pressed`. */
    isSelected?: boolean;
    /**
     * The button's style.
     * @default 'primary'
     */
    kind?: IconButtonKind;
    /**
     * The tooltip's text, which names the button. Text in the block isn't
     * announced.
     */
    label: string;
    /**
     * How long to wait, in milliseconds, before hiding the tooltip.
     * @default 100
     */
    leaveDelayMs?: number;
    /**
     * An icon to render in the button, as Button's `@renderIcon`. Carbon
     * React's IconButton passes it to ButtonBase.
     */
    renderIcon?: ButtonSignature['Args']['renderIcon'];
    /**
     * The button's size.
     * @default 'lg'
     */
    size?: 'xs' | 'sm' | 'md' | 'lg';
    /** Classes for the tooltip that wraps the button. */
    wrapperClasses?: string;
  };
  Blocks: {
    /** The icon. */
    default: [];
  };
}

/**
 * Carbon's icon button: a button showing only its icon, in a tooltip that
 * names it. Clicks are a plain `{{on "click"}}`.
 */
export default class IconButton extends Component<IconButtonSignature> {
  get badgeId() {
    const { badgeCount, disabled } = this.args;

    return !disabled && badgeCount !== undefined
      ? `${guidFor(this)}-badge-indicator`
      : undefined;
  }

  get tooltipClasses() {
    const { wrapperClasses, disabled } = this.args;

    return [
      wrapperClasses,
      'cds--icon-tooltip',
      disabled && 'cds--icon-tooltip--disabled',
    ]
      .filter(Boolean)
      .join(' ');
  }

  get closeOnActivation() {
    return this.args.closeOnActivation ?? true;
  }

  get leaveDelayMs() {
    return this.args.leaveDelayMs ?? 100;
  }

  get badgeCount() {
    const { badgeCount } = this.args;

    return badgeCount && badgeCount > 0 ? badgeCount : undefined;
  }

  // Carbon React points at the badge only when it shows a count.
  get describedBy() {
    return this.badgeCount === undefined ? undefined : this.badgeId;
  }

  <template>
    <Tooltip
      class={{this.tooltipClasses}}
      @align={{@align}}
      @autoAlign={{@autoAlign}}
      @closeOnActivation={{this.closeOnActivation}}
      @defaultOpen={{@defaultOpen}}
      @dropShadow={{@dropShadow}}
      @enterDelayMs={{@enterDelayMs}}
      @highContrast={{@highContrast}}
      @label={{@label}}
      @leaveDelayMs={{this.leaveDelayMs}}
      as |trigger|
    ><ButtonBase
        @as={{@as}}
        @dangerDescription={{@dangerDescription}}
        @describedBy={{this.describedBy}}
        @disabled={{@disabled}}
        @hasIconOnly={{true}}
        @href={{@href}}
        @route={{@route}}
        @externalRoute={{@externalRoute}}
        @models={{@models}}
        @query={{@query}}
        @isExpressive={{@isExpressive}}
        @isSelected={{@isSelected}}
        @kind={{@kind}}
        @renderIcon={{@renderIcon}}
        @size={{@size}}
        ...attributes
        {{trigger}}
      >
        {{~yield~}}
        {{~#if this.badgeId~}}
          <BadgeIndicator id={{this.badgeId}} @count={{this.badgeCount}} />
        {{~/if~}}
      </ButtonBase></Tooltip>
  </template>
}
