/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { service } from '@ember/service';
import { modifier } from 'ember-modifier';
import { RovingFocus } from '../utils/roving-focus.ts';
import MenuItem from './menu/menu-item.gts';
import MenuItemRadioGroup from './menu/menu-item-radio-group.gts';
import MenuItemSelectable from './menu/menu-item-selectable.gts';
import { afterBlur } from '../utils/after-blur.ts';
import { ContextBridge } from '../utils/context.ts';
import { ScopedFeatureFlags } from '../utils/feature-flags.ts';
import { stopKey } from '../utils/keyboard.ts';

import type LayersService from '../services/layers.ts';
import type { RenderedValue } from '../utils/rendered-value.ts';
import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';

const SPACING = 8;

function range(value: number | [number, number]): [number, number] {
  return Array.isArray(value) ? value : [value, value];
}

/**
 * The part of a menu item its `Menu` needs to know about to derive the
 * `--with-icons`/`--with-selectable-items` modifier classes.
 */
export interface MenuItemFeatures {
  hasIcon: RenderedValue<boolean>;
  isSelectable: RenderedValue<boolean>;
}

export interface MenuSignature {
  Element: MenuListSignature['Element'];
  Args: {
    /**
     * A required label describing the Menu (used as `aria-label`).
     */
    label: string;
    /**
     * Whether the Menu is open or not.
     */
    open?: boolean;
    /**
     * Specify the background token to use.
     * @default 'layer'
     */
    backgroundToken?: 'layer' | 'background';
    /**
     * Specify whether a border should be rendered on the menu. With the
     * `enable-v12-release` feature flag, it always is.
     * @default false
     */
    border?: boolean;
    /**
     * Specify how the menu should align with the button element. Only
     * `top`/`top-start`/`top-end` affect rendering (adds a top box-shadow).
     */
    menuAlignment?: string;
    /**
     * Specify the size of the Menu. Only respected on the top-level Menu;
     * submenus always inherit the size of their root Menu.
     * @default 'sm'
     */
    size?: 'xs' | 'sm' | 'md' | 'lg';
    /**
     * Specify a DOM node where the Menu should be rendered in. Defaults to
     * the topmost open `Modal`, so the Menu can be used over it, else the
     * `carbon.layers` service's `root`, else `document.body`. Pass a node
     * inside your own root when the Menu is rendered in a shadow root,
     * otherwise it escapes into the light DOM where your styles don't reach
     * it. Submenus aren't portaled - they inherit this as their positioning
     * origin instead.
     */
    target?: Element;
    /**
     * Whether the Menu positions itself from `@x` and `@y`. Defaults to
     * `true`; pass `false` when the caller positions it, as MenuButton does.
     * @default true
     */
    legacyAutoalign?: boolean;
    /**
     * Specify the x position of the Menu. Either pass a single number or an
     * array with two numbers describing your activator's boundaries
     * ([x1, x2]).
     * @default 0
     */
    x?: number | [number, number];
    /**
     * Specify the y position of the Menu. Either pass a single number or an
     * array with two numbers describing your activator's boundaries
     * ([y1, y2]).
     * @default 0
     */
    y?: number | [number, number];
    /**
     * Provide an optional function to be called when the Menu is opened.
     */
    onOpen?: () => void;
    /**
     * Provide an optional function to be called when the Menu should be
     * closed, including if the Menu is blurred, the user presses escape, or
     * the Menu is a submenu and the user presses ArrowLeft.
     */
    onClose?: () => void;
    /**
     * Whether the menu is the root, rather than a submenu. Set by `MenuItem`
     * when it renders a submenu.
     * @internal
     * @default true
     */
    isRoot?: boolean;
    /**
     * The element a submenu is anchored to. Set by `MenuItem`.
     * @internal
     */
    anchor?: HTMLElement;
    /**
     * Closes the root menu, for a submenu's items. Set by `MenuItem`.
     * @internal
     */
    closeRoot?: () => void;
    /**
     * Whether `@x` and `@y` are in the viewport, as a pointer's are, rather
     * than in the menu's containing block. Set by `ContextMenu`.
     * @internal
     */
    viewportCoordinates?: boolean;
  };
  Blocks: {
    /**
     * The items: the yielded `MenuItem`, `MenuItemSelectable` and
     * `MenuItemRadioGroup`, bound to the menu, with `MenuItemGroup` and
     * `MenuItemDivider` around and between them.
     */
    default: [
      MenuItem: WithBoundArgs<typeof MenuItem, 'menu'>,
      MenuItemSelectable: WithBoundArgs<typeof MenuItemSelectable, 'menu'>,
      MenuItemRadioGroup: WithBoundArgs<typeof MenuItemRadioGroup, 'menu'>,
    ];
  };
}

export interface MenuListSignature {
  Element: HTMLUListElement;
  Args: {
    menu: Menu;
  };
  Blocks: {
    default: [];
  };
}

const MenuList: TOC<MenuListSignature> = <template>
  <ul
    class={{@menu.classes}}
    role="menu"
    aria-label={{@menu.args.label}}
    tabindex="-1"
    {{on "keydown" @menu.handleKeyDown}}
    {{on "focusout" @menu.handleBlur}}
    {{@menu.rovingFocus.container}}
    {{@menu.positionMenu}}
    ...attributes
  >
    {{~yield~}}
  </ul>
</template>;

export default class Menu extends Component<MenuSignature> {
  @service('carbon.layers') declare layers: LayersService;
  featureFlags = new ScopedFeatureFlags(this);
  bridge = new ContextBridge();

  @tracked items: readonly MenuItemFeatures[] = [];
  @tracked shown = false;

  // The arrow keys, Home and End move between enabled items, wrapping as
  // Carbon React's do; the items keep their own tabindex.
  rovingFocus = new RovingFocus({ loop: true, followFocus: false });

  // What had focus when the menu opened, focused again when it closes.
  focusReturn?: HTMLElement;

  // Carbon derives these two modifier classes from a React Context its items
  // push into as they mount. The Ember equivalent is having the items
  // register with the menu they belong to, which keeps the classes reactive
  // to items being added, removed, or having their icon swapped out.
  get hasIcons() {
    return this.items.some((item) => item.hasIcon.value);
  }

  get hasSelectableItems() {
    return this.items.some((item) => item.isSelectable.value);
  }

  /**
   * @internal The Menu class, for MenuItem's submenu: MenuItem can't import
   * Menu, which imports it.
   */
  Submenu: typeof Menu = Menu;

  registerItem(item: MenuItemFeatures) {
    if (this.isDestroying || this.isDestroyed) {
      return;
    }

    this.items = [...this.items, item];
  }

  unregisterItem(item: MenuItemFeatures) {
    if (this.isDestroying || this.isDestroyed) {
      return;
    }

    this.items = this.items.filter((registered) => registered !== item);
  }

  get isRoot() {
    return this.args.isRoot ?? true;
  }

  get size() {
    return this.args.size ?? 'sm';
  }

  get target() {
    return this.args.target ?? this.layers.targetOutside(this.bridge.holds);
  }

  get classes() {
    const classes = ['cds--menu', `cds--menu--${this.size}`];

    if (this.args.open) {
      classes.push('cds--menu--open');
    }

    if (this.shown) {
      classes.push('cds--menu--shown');
    }

    if (this.hasIcons) {
      classes.push('cds--menu--with-icons');
    }

    if (this.hasSelectableItems) {
      classes.push('cds--menu--with-selectable-items');
    }

    if (this.args.border || this.featureFlags.enabled('enable-v12-release')) {
      classes.push('cds--menu--border');
    }

    if (this.args.backgroundToken === 'background') {
      classes.push('cds--menu--background-token__background');
    }

    if (this.args.menuAlignment?.slice(0, 3) === 'top') {
      classes.push('cds--menu--box-shadow-top');
    }

    if (this.args.legacyAutoalign === false) {
      classes.push('cds--autoalign');
    }

    return classes.join(' ');
  }

  positionMenu = modifier((element: HTMLUListElement) => {
    if (!this.args.open) {
      this.shown = false;

      return;
    }

    const { activeElement } = document;

    this.focusReturn =
      activeElement instanceof HTMLElement ? activeElement : undefined;
    const raf = requestAnimationFrame(() => {
      if (this.args.legacyAutoalign !== false) {
        this.applyPosition(element);
      }

      this.shown = true;
      this.focusFirstItem();
      this.args.onOpen?.();
    });

    return () => cancelAnimationFrame(raf);
  });

  fitAxis(
    anchor: number,
    reversedAnchor: number,
    size: number,
    max: number,
    offset: number,
  ) {
    const options = [
      max - SPACING - size - anchor >= 0 ? anchor - offset : null,
      reversedAnchor - size >= 0 ? reversedAnchor - size + offset : null,
      max - SPACING - size,
    ];
    const best = options.find((option) => option !== null) ?? SPACING;

    return best >= SPACING ? best : SPACING;
  }

  applyPosition(element: HTMLUListElement) {
    // The inline inset that sets the menu's left edge: the end one in a
    // right-to-left menu, where Carbon React writes it.
    const [leftInset, rightInset] =
      getComputedStyle(element).direction === 'rtl'
        ? (['insetInlineEnd', 'insetInlineStart'] as const)
        : (['insetInlineStart', 'insetInlineEnd'] as const);

    // A `position: fixed` element inset to `0, 0` sits exactly at its true
    // containing block's origin, in viewport coordinates - the viewport
    // itself unless an ancestor (e.g. the root's `@target`) establishes one
    // via `transform`/`filter`/etc. Measuring this instead of assuming
    // "`@target` other than `document.body` means an offset" keeps this
    // correct whether or not `@target` actually has a transform, and for
    // submenus, which inherit whatever containing block their root's
    // `@target` happens to establish since they render inline rather than
    // being portaled themselves.
    element.style[leftInset] = '0px';
    element.style[rightInset] = 'initial';
    element.style.insetBlockStart = '0px';
    const rect = element.getBoundingClientRect();
    const originLeft = rect.left;
    const originTop = rect.top;
    const vw = window.innerWidth;
    const vh = window.innerHeight;

    // Fit decisions always happen in viewport space, since that's what
    // actually constrains where the menu is visible - the containing block
    // origin is only relevant for translating the result back into the
    // inset values it's written as.
    let x1: number, x2: number, y1: number, y2: number;

    if (this.isRoot) {
      const [ax1, ax2] = range(this.args.x ?? 0);
      const [ay1, ay2] = range(this.args.y ?? 0);
      const [dx, dy] = this.args.viewportCoordinates
        ? [0, 0]
        : [originLeft, originTop];

      x1 = ax1 + dx;
      x2 = ax2 + dx;
      y1 = ay1 + dy;
      y2 = ay2 + dy;
    } else if (this.args.anchor) {
      const anchorRect = this.args.anchor.getBoundingClientRect();

      x1 = anchorRect.left;
      x2 = anchorRect.right;
      y1 = anchorRect.top;
      y2 = anchorRect.bottom;
    } else {
      return;
    }

    const left = this.fitAxis(
      this.isRoot ? x1 : x2,
      this.isRoot ? x2 : x1,
      rect.width,
      vw,
      0,
    );
    const top = this.fitAxis(
      this.isRoot ? y2 : y1,
      this.isRoot ? y1 : y2,
      rect.height,
      vh,
      this.isRoot ? 0 : 4,
    );

    element.style[leftInset] = `${left - originLeft}px`;
    element.style[rightInset] = 'initial';
    element.style.insetBlockStart = `${top - originTop}px`;
  }

  // Unless an item has focus already.
  focusFirstItem() {
    const { items } = this.rovingFocus;

    if (items.some((item) => item === document.activeElement)) {
      return;
    }

    if (items[0]) {
      this.rovingFocus.focus(items[0]);
    }
  }

  // As Carbon React's Menu does, focus goes back where it was, unless it
  // just moved to another element.
  // Closing first, so the blur that focusing causes finds the menu closed.
  close(focusMovedAway = false) {
    this.args.onClose?.();

    if (!focusMovedAway) {
      this.focusReturn?.focus();
    }
  }

  handleKeyDown = (event: KeyboardEvent) => {
    stopKey(event);
    const closesMenu =
      (event.key === 'Escape' ||
        event.key === 'Tab' ||
        (!this.isRoot && event.key === 'ArrowLeft')) &&
      this.args.onClose;

    if (closesMenu) {
      event.preventDefault();
      this.close();
    }
  };

  handleBlur = (event: FocusEvent) => {
    if (!this.isRoot || !this.args.open) {
      return;
    }

    const related = event.relatedTarget as Node | null;
    const menu = event.currentTarget as HTMLUListElement;

    if (related && menu.contains(related)) {
      return;
    }

    afterBlur(this, event, () => this.close(Boolean(related)));
  };

  /**
   * @internal What an item calls when it's chosen, as Carbon React's
   * `requestCloseRoot`: a submenu passes it on to its root.
   */
  closeRoot = () => {
    if (this.isRoot) {
      this.close();
    } else {
      this.args.closeRoot?.();
    }
  };

  <template>
    {{~this.featureFlags.marker~}}
    {{#if this.isRoot}}
      {{#if @open}}
        {{~this.bridge.outer~}}
        {{#in-element this.target insertBefore=null~}}
          {{~(this.bridge.start)~}}
          <MenuList @menu={{this}} ...attributes>
            {{~yield
              (component MenuItem menu=this)
              (component MenuItemSelectable menu=this)
              (component MenuItemRadioGroup menu=this)
            ~}}
          </MenuList>
          {{~(this.bridge.end)~}}
        {{~/in-element}}
      {{/if}}
    {{else~}}
      <MenuList @menu={{this}} ...attributes>
        {{~yield
          (component MenuItem menu=this)
          (component MenuItemSelectable menu=this)
          (component MenuItemRadioGroup menu=this)
        ~}}
      </MenuList>
    {{~/if}}
  </template>
}
