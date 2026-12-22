/**
 * Copyright IBM Corp. 2020, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { registerDestructor } from '@ember/destroyable';
import { modifier } from 'ember-modifier';
import Menu from './menu.gts';

import type { MenuSignature } from './menu.gts';
import type Owner from '@ember/owner';
import type { ComponentLike, ModifierLike } from '@glint/template';

export interface ContextMenuSignature {
  Args: {
    /**
     * Open the menu wherever the user right-clicks the page, as
     * `useContextMenu()` does without a trigger. Otherwise it opens only
     * where the user right-clicks an element with `trigger` on it.
     */
    page?: boolean;
    /**
     * Called when the menu closes: on Escape, when it loses focus, or when
     * an item is chosen. The `Menu` takes no `@onClose` of its own.
     */
    onClose?: () => void;
  };
  Blocks: {
    /**
     * The `Menu`, then the modifier for the elements that open it. The
     * `Menu`'s `@open`, `@x`, `@y` and `@onClose` are `ContextMenu`'s.
     */
    default: [
      Menu: ComponentLike<{
        Element: MenuSignature['Element'];
        Args: Omit<
          MenuSignature['Args'],
          'open' | 'x' | 'y' | 'viewportCoordinates' | 'onClose'
        >;
        Blocks: MenuSignature['Blocks'];
      }>,
      trigger: ModifierLike<{ Element: Element }>,
    ];
  };
}

/**
 * Opens a `Menu` where the user right-clicks, instead of the browser's, as
 * Carbon React's `useContextMenu` hook does.
 *
 * ```gts
 * <ContextMenu as |Menu trigger|>
 *   <ul {{trigger}}>…</ul>
 *   <Menu @label="File" as |MenuItem|>
 *     <MenuItem @label="Rename" />
 *   </Menu>
 * </ContextMenu>
 * ```
 */
export default class ContextMenu extends Component<ContextMenuSignature> {
  @tracked open = false;
  @tracked x = 0;
  @tracked y = 0;

  constructor(owner: Owner, args: ContextMenuSignature['Args']) {
    super(owner, args);

    if (typeof document === 'undefined') {
      return;
    }

    // Listening whatever `@page` is, so it can change.
    const openOnPage = (event: MouseEvent) => {
      if (this.args.page) {
        this.openAt(event);
      }
    };

    document.addEventListener('contextmenu', openOnPage);
    registerDestructor(this, () =>
      document.removeEventListener('contextmenu', openOnPage),
    );
  }

  // Unless a trigger inside another one opened its own menu already.
  openAt = (event: Event) => {
    if (event.defaultPrevented) {
      return;
    }

    const { clientX, clientY } = event as MouseEvent;

    event.preventDefault();
    this.x = clientX;
    this.y = clientY;
    this.open = true;
  };

  close = () => {
    this.open = false;
    this.args.onClose?.();
  };

  trigger = modifier((element: Element) => {
    element.addEventListener('contextmenu', this.openAt);

    return () => element.removeEventListener('contextmenu', this.openAt);
  });

  // eslint-disable-next-line ember/template-require-splattributes -- like Carbon React's hook, it renders no element
  <template>
    {{~yield
      (component
        Menu
        open=this.open
        x=this.x
        y=this.y
        viewportCoordinates=true
        onClose=this.close
      )
      this.trigger
    ~}}
  </template>
}
