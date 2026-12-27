/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { modifier } from 'ember-modifier';
import { flip, hide, offset } from '@floating-ui/dom';
import closeOnOutsideClick from '../modifiers/close-on-outside-click.ts';
import { afterBlur } from '../utils/after-blur.ts';
import { afterRender } from '../utils/after-render.ts';
import { clippingBoundary, float } from '../utils/floating.ts';
import { RovingFocus } from '../utils/roving-focus.ts';
import { textDefaults } from '../utils/translator.ts';
import OverflowMenuItem from './overflow-menu/overflow-menu-item.gts';
import IconButton from './icon-button.gts';
import OverflowMenuVertical from './icons/overflow-menu-vertical.ts';
import './overflow-menu.scss';

import type Owner from '@ember/owner';
import type { Placement } from '@floating-ui/dom';
import type { WithBoundArgs } from '@glint/template';
import type { IconComponent } from './icon.gts';
import type { IconButtonSignature } from './icon-button.gts';

export type OverflowMenuDirection = 'top' | 'bottom';

/** How far to move the menu from where it would sit centered on the trigger. */
export interface OverflowMenuOffset {
  top: number;
  left: number;
}

/** Works the offset out once the menu is in the page, as Carbon React's. */
export type OverflowMenuOffsetFunction = (
  menuBody: HTMLElement,
  direction: OverflowMenuDirection,
  trigger: HTMLElement | undefined,
  flipped: boolean,
) => OverflowMenuOffset;

export interface OverflowMenuSignature {
  Element: IconButtonSignature['Element'];
  Args: {
    /** How the trigger's tooltip is aligned. Defaults to `top`. */
    align?: IconButtonSignature['Args']['align'];
    /**
     * Names the menu for assistive technology, as Carbon React's
     * `aria-label`, which labels the menu rather than the trigger.
     */
    ariaLabel?: string;
    /** Aligns the trigger's tooltip to stay in view. */
    autoAlign?: boolean;
    /** IconButton's `@badgeCount`, for the trigger. */
    badgeCount?: IconButtonSignature['Args']['badgeCount'];
    /** Hides the trigger's tooltip when the trigger is pressed. Defaults to `true`. */
    closeOnActivation?: boolean;
    /** IconButton's `@dangerDescription`, for the trigger. */
    dangerDescription?: IconButtonSignature['Args']['dangerDescription'];
    /** Shows the trigger's tooltip on the first render. */
    defaultOpen?: boolean;
    /**
     * The side of the trigger the menu opens on, when there's room for it
     * there; otherwise it opens on the other side. Defaults to `bottom`.
     */
    direction?: OverflowMenuDirection;
    /** Disables the trigger. */
    disabled?: boolean;
    /** Gives the trigger's tooltip a drop shadow. */
    dropShadow?: boolean;
    /** Milliseconds before the trigger's tooltip shows. Defaults to 100. */
    enterDelayMs?: number;
    /** Lines the menu's end edge up with the trigger's, instead of its start edge. */
    flipped?: boolean;
    /** Gives the trigger's tooltip high contrast. Defaults to `true`. */
    highContrast?: boolean;
    /** Classes for the trigger's icon. */
    iconClass?: string;
    /** Names the trigger, and is its tooltip. Defaults to "Options". */
    iconDescription?: string;
    /** Marks the trigger as selected, with `aria-pressed`. */
    isSelected?: IconButtonSignature['Args']['isSelected'];
    /** Milliseconds before the trigger's tooltip hides. Defaults to 100. */
    leaveDelayMs?: number;
    /**
     * Moves the menu from where it would sit centered on the trigger: `top`
     * away from it, `left` to the right, as Carbon React's. Without it, the
     * menu lines up with the trigger's start edge.
     */
    menuOffset?: OverflowMenuOffset | OverflowMenuOffsetFunction;
    /** `@menuOffset` for a `@flipped` menu, lined up with the end edge without it. */
    menuOffsetFlip?: OverflowMenuOffset | OverflowMenuOffsetFunction;
    /** Classes for the menu. */
    menuOptionsClass?: string;
    /** Called when the menu closes. */
    onClose?: () => void;
    /** Called when the menu opens. */
    onOpen?: () => void;
    /** Opens or closes the menu when it changes. */
    open?: boolean;
    /**
     * The trigger's icon. Defaults to OverflowMenuVertical. It gets no
     * `@size`, as in Carbon React, so Carbon's icons draw at their default
     * 16px.
     */
    renderIcon?: IconComponent;
    /**
     * The element to focus when the menu opens, in it. Defaults to
     * `[data-floating-menu-primary-focus]`, then its first item.
     */
    selectorPrimaryFocus?: string;
    /** The trigger's size. */
    size?: IconButtonSignature['Args']['size'];
    /** Classes for the trigger's tooltip. */
    wrapperClasses?: string;
  };
  Blocks: {
    default: [OverflowMenuItem: WithBoundArgs<typeof OverflowMenuItem, 'menu'>];
  };
}

/**
 * A button that opens a menu of actions, as Carbon React's OverflowMenu.
 * The menu renders in place, in the top layer, so no container clips it.
 */
export default class OverflowMenu extends Component<OverflowMenuSignature> {
  @tracked isOpen: boolean;
  // Where the menu ended up, which can differ from @direction and @flipped
  // when it doesn't fit; Carbon draws the menu's join to the trigger from it.
  @tracked placement?: Placement;
  rovingFocus = new RovingFocus({ loop: true, followFocus: false });
  menuId = `${guidFor(this)}__menu-body`;
  defaultText = textDefaults(this, 'overflow-menu', {
    'icon-description': 'Options',
  });
  trigger?: OverflowMenuSignature['Element'];
  #menu?: HTMLElement;
  #lastOpenArg?: boolean;

  constructor(owner: Owner, args: OverflowMenuSignature['Args']) {
    super(owner, args);
    this.isOpen = Boolean(args.open);
    this.#lastOpenArg = args.open;
  }

  get direction() {
    return this.args.direction ?? 'bottom';
  }

  get iconDescription() {
    return this.args.iconDescription ?? this.defaultText('icon-description');
  }

  get renderIcon() {
    return this.args.renderIcon ?? OverflowMenuVertical;
  }

  // IconButton adds the button's own classes.
  get triggerClasses() {
    const { size } = this.args;
    const classes = ['cds--overflow-menu'];

    if (size) {
      classes.push(`cds--overflow-menu--${size}`);
    }

    if (this.isOpen) {
      classes.push('cds--overflow-menu--open');
    }

    return classes.join(' ');
  }

  get placedDirection() {
    return this.placement?.split('-')[0] ?? this.direction;
  }

  get isFlipped() {
    const alignment = this.placement?.split('-')[1];

    return alignment ? alignment === 'end' : Boolean(this.args.flipped);
  }

  get menuClasses() {
    const { size, menuOptionsClass } = this.args;
    const classes = [
      'cds--overflow-menu-options cds--overflow-menu-options--open',
    ];

    if (this.isFlipped) {
      classes.push('cds--overflow-menu--flip');
    }

    if (size) {
      classes.push(
        `cds--overflow-menu-options--${size} cds--layout--size-${size}`,
      );
    }

    if (menuOptionsClass) {
      classes.push(menuOptionsClass);
    }

    return classes.join(' ');
  }

  #setOpen(open: boolean) {
    if (open === this.isOpen) {
      return;
    }

    this.isOpen = open;

    if (!open) {
      this.placement = undefined;
    }

    if (open) {
      this.args.onOpen?.();
    } else {
      this.args.onClose?.();
    }
  }

  /** Closes the menu, returning focus to the trigger when the menu had it. */
  close = ({ focusTrigger = true } = {}) => {
    if (!this.isOpen) {
      return;
    }

    this.#setOpen(false);

    if (focusTrigger) {
      this.#focusTrigger();
    }
  };

  // The render that closes the menu comes after the focus, and NVDA reads the
  // trigger as expanded unless both say it's closed by then.
  #focusTrigger() {
    const menu = this.#menu;

    if (menu) {
      menu.inert = true;
      // If the menu was opened again before the render, it stays.
      afterRender(this, () => (menu.inert = false));
    }

    this.trigger?.setAttribute('aria-expanded', 'false');
    this.trigger?.focus();
  }

  toggle = () => {
    this.#setOpen(!this.isOpen);
  };

  closeOnOutside = () => {
    this.close({ focusTrigger: false });
  };

  handleFocusOut = (event: FocusEvent) => {
    const wrapper = event.currentTarget as HTMLElement;
    const next = event.relatedTarget;

    if (next instanceof Node && !wrapper.contains(next)) {
      afterBlur(this, event, () => this.close({ focusTrigger: false }));
    }
  };

  handleMenuKeyDown = (event: KeyboardEvent) => {
    if (event.key !== 'Escape' && event.key !== 'Tab') {
      return;
    }

    // Stopped, so a Modal the menu is in stays open.
    event.stopPropagation();
    event.preventDefault();
    this.close();
  };

  registerTrigger = modifier((element: OverflowMenuSignature['Element']) => {
    this.trigger = element;

    return () => {
      if (this.trigger === element) {
        this.trigger = undefined;
      }
    };
  });

  // Opens or closes the menu when @open changes, as Carbon React does.
  syncOpen = modifier(
    (_element: HTMLElement, [open]: [open: boolean | undefined]) => {
      if (open === this.#lastOpenArg) {
        return;
      }

      this.#lastOpenArg = open;
      afterRender(this, () => this.#setOpen(Boolean(open)));
    },
  );

  position = modifier((menu: HTMLElement) => {
    const trigger = this.trigger;

    if (!trigger) {
      return;
    }

    this.#menu = menu;

    const direction = this.direction;
    const side = direction === 'top' ? 'bottom' : 'top';
    const flipped = Boolean(this.args.flipped);
    const menuOffset = flipped
      ? this.args.menuOffsetFlip
      : this.args.menuOffset;

    let placement: Placement = direction;
    let fallbackPlacements: Placement[] = [side];
    let mainAxis = 0;
    let crossAxis = 0;

    if (menuOffset) {
      const { top = 0, left = 0 } =
        typeof menuOffset === 'function'
          ? menuOffset(menu, direction, trigger, flipped)
          : menuOffset;

      mainAxis = top;
      // Floating UI mirrors the cross axis in RTL; Carbon React's `left` isn't.
      crossAxis = getComputedStyle(menu).direction === 'rtl' ? -left : left;
    } else {
      const [start, end] = flipped ? ['end', 'start'] : ['start', 'end'];

      placement = `${direction}-${start}` as Placement;
      fallbackPlacements = [
        `${direction}-${end}`,
        `${side}-${start}`,
        `${side}-${end}`,
      ] as Placement[];
    }

    const teardown = float(trigger, menu, {
      placement,
      topLayer: true,
      middleware: [
        offset({ mainAxis, crossAxis }),
        flip({ fallbackPlacements }),
        // Derived on each update: a Modal opening in the same render isn't
        // in the top layer yet when this runs.
        hide(() => ({ boundary: clippingBoundary(trigger) })),
      ],
      onUpdate: ({ placement: placed }) => {
        if (this.placement !== placed) {
          this.placement = placed;
        }
      },
    });

    afterRender(this, () => this.focusInitial(menu));

    return () => {
      this.#menu = undefined;
      teardown();
    };
  });

  focusInitial(menu: HTMLElement) {
    if (!this.isOpen || menu.contains(document.activeElement)) {
      return;
    }

    const selector =
      this.args.selectorPrimaryFocus ?? '[data-floating-menu-primary-focus]';
    const primary = menu.querySelector<HTMLElement>(selector);
    const first = this.rovingFocus.items[0];

    // Without scrolling: Floating UI may not have placed the menu yet.
    (primary ?? first ?? menu).focus({ preventScroll: true });
  }

  <template>
    <span
      class="cds--overflow-menu__wrapper"
      {{(if this.isOpen closeOnOutsideClick) this.closeOnOutside}}
      {{on "focusout" this.handleFocusOut}}
      {{this.syncOpen @open}}
    >
      <IconButton
        class={{this.triggerClasses}}
        aria-haspopup="true"
        aria-expanded={{if this.isOpen "true" "false"}}
        aria-controls={{if this.isOpen this.menuId}}
        @align={{@align}}
        @autoAlign={{@autoAlign}}
        @badgeCount={{@badgeCount}}
        @closeOnActivation={{@closeOnActivation}}
        @dangerDescription={{@dangerDescription}}
        @defaultOpen={{@defaultOpen}}
        @disabled={{@disabled}}
        @dropShadow={{@dropShadow}}
        @enterDelayMs={{@enterDelayMs}}
        @highContrast={{@highContrast}}
        @isSelected={{@isSelected}}
        @kind="ghost"
        @label={{this.iconDescription}}
        @leaveDelayMs={{@leaveDelayMs}}
        @size={{@size}}
        @wrapperClasses={{@wrapperClasses}}
        {{on "click" this.toggle}}
        {{this.registerTrigger}}
        ...attributes
      >
        <this.renderIcon
          @svgClass="cds--overflow-menu__icon cds--btn__icon {{@iconClass}}"
          @ariaLabel={{this.iconDescription}}
        />
      </IconButton>
      {{~#if this.isOpen~}}
        <ul
          id={{this.menuId}}
          class={{this.menuClasses}}
          role="menu"
          tabindex="-1"
          aria-label={{@ariaLabel}}
          data-floating-menu-direction={{this.placedDirection}}
          {{on "keydown" this.handleMenuKeyDown}}
          {{this.rovingFocus.container}}
          {{this.position}}
        >
          {{~yield (component OverflowMenuItem menu=this)~}}
        </ul>
      {{~/if~}}
    </span>
  </template>
}
