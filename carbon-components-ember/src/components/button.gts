import Component from '@glimmer/component';
import ButtonBase from './-private/button-base.gts';
import IconButton from './icon-button.gts';

import type { IconComponent } from './icon.gts';
import type { IconButtonSignature } from './icon-button.gts';
import type { RouteArgs } from './-private/router-link.gts';
import type { NewPopoverAlignment } from './popover.gts';

export interface ButtonSignature {
  Element: HTMLButtonElement | HTMLAnchorElement;
  Args: RouteArgs & {
    /**
     * The element to render in place of the `<button>` (or, with `@href`,
     * the `<a>`). It overrides `@route`.
     */
    as?: keyof HTMLElementTagNameMap;
    /**
     * **Experimental:** Keeps an icon-only button's tooltip within the
     * viewport.
     */
    autoAlign?: boolean;
    /**
     * **Experimental:** Shows a badge on an icon-only button: a dot for `0`,
     * the count above it. Use it with `@kind="ghost"` and `@size="lg"`.
     */
    badgeCount?: number;
    /**
     * Describes what a danger button does, for assistive technology: a
     * visually hidden span the button points to with `aria-describedby`.
     * For the danger kinds.
     */
    dangerDescription?: string;
    /**
     * Disables the button. With `@href` or `@route`, it renders a disabled
     * `<button>` instead of the link.
     */
    disabled?: boolean;
    /** Renders a link to this URL, styled as a button. */
    href?: string;
    /**
     * Shows only the icon, in a tooltip that names the button with
     * `@iconDescription`.
     * @default false
     */
    hasIconOnly?: boolean;
    /** Names an icon-only button, in its tooltip. */
    iconDescription?: string;
    /** Uses Carbon's expressive button style. */
    isExpressive?: boolean;
    /** Marks an icon-only ghost button as selected, with `aria-pressed`. */
    isSelected?: boolean;
    /**
     * The button's style.
     * @default 'primary'
     */
    kind?:
      | 'primary'
      | 'secondary'
      | 'tertiary'
      | 'ghost'
      | 'danger'
      | 'danger--primary'
      | 'danger--tertiary'
      | 'danger--ghost';
    /**
     * An icon component, shown after the label, or alone with
     * `@hasIconOnly`. It gets no `@size`, as in Carbon React, so Carbon's
     * icons draw at their default 16px.
     */
    renderIcon?: IconComponent;
    /**
     * The button's size.
     * @default 'lg'
     */
    size?: 'xs' | 'sm' | 'md' | 'lg' | 'xl' | '2xl';
    /**
     * How an icon-only button's tooltip lines up with it, along
     * `@tooltipPosition`.
     * @default 'center'
     */
    tooltipAlignment?: 'start' | 'center' | 'end';
    /**
     * Gives an icon-only button's tooltip a drop shadow.
     * @default false
     */
    tooltipDropShadow?: boolean;
    /**
     * Renders an icon-only button's tooltip in the high-contrast theme.
     * @default true
     */
    tooltipHighContrast?: boolean;
    /**
     * Which side of an icon-only button its tooltip is on.
     * @default 'top'
     */
    tooltipPosition?: 'top' | 'right' | 'bottom' | 'left';
  };
  Blocks: {
    /**
     * The button's label, or an icon-only button's icon when there's no
     * `@renderIcon`.
     */
    default: [];
  };
}

/**
 * Carbon's button. Clicks are a plain `{{on "click"}}` and `type` a plain
 * attribute (`type="submit"`), as on a native `<button>`.
 */
export default class Button extends Component<ButtonSignature> {
  get tooltipAlign(): NewPopoverAlignment {
    const position = this.args.tooltipPosition ?? 'top';
    const alignment = this.args.tooltipAlignment ?? 'center';

    if (position === 'left' || position === 'right') {
      return position;
    }

    return alignment === 'center' ? position : `${position}-${alignment}`;
  }

  // Carbon React passes these on as they are, though IconButton takes fewer
  // sizes and needs a label.
  get iconButtonSize() {
    return this.args.size as IconButtonSignature['Args']['size'];
  }

  get iconButtonLabel() {
    return this.args.iconDescription as string;
  }

  <template>
    {{#if @hasIconOnly~}}
      <IconButton
        @align={{this.tooltipAlign}}
        @as={{@as}}
        @autoAlign={{@autoAlign}}
        @badgeCount={{@badgeCount}}
        @dangerDescription={{@dangerDescription}}
        @disabled={{@disabled}}
        @dropShadow={{@tooltipDropShadow}}
        @highContrast={{@tooltipHighContrast}}
        @href={{@href}}
        @route={{@route}}
        @externalRoute={{@externalRoute}}
        @models={{@models}}
        @query={{@query}}
        @isExpressive={{@isExpressive}}
        @isSelected={{@isSelected}}
        @kind={{@kind}}
        @label={{this.iconButtonLabel}}
        @size={{this.iconButtonSize}}
        ...attributes
      >
        {{~#if @renderIcon~}}
          <@renderIcon />
        {{~else~}}
          {{~yield~}}
        {{~/if~}}
      </IconButton>
    {{~else~}}
      <ButtonBase
        @as={{@as}}
        @dangerDescription={{@dangerDescription}}
        @disabled={{@disabled}}
        @href={{@href}}
        @route={{@route}}
        @externalRoute={{@externalRoute}}
        @models={{@models}}
        @query={{@query}}
        @iconDescription={{@iconDescription}}
        @isExpressive={{@isExpressive}}
        @kind={{@kind}}
        @renderIcon={{@renderIcon}}
        @size={{@size}}
        ...attributes
      >
        {{~yield~}}
      </ButtonBase>
    {{~/if}}
  </template>
}
