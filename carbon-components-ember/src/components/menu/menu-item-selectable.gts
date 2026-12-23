/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import MenuItem from './menu-item.gts';

import type Owner from '@ember/owner';
import type { IconComponent } from '../icon.gts';
import type Menu from '../menu.gts';
import type { MenuItemSignature } from './menu-item.gts';

export interface MenuItemSelectableSignature {
  Element: HTMLLIElement;
  Args: {
    /**
     * A required label titling this option.
     */
    label: string;
    /** The menu the item is in: Menu yields the item bound to it. */
    menu: Menu;
    /**
     * Specify whether the option should be selected by default.
     */
    defaultSelected?: boolean;
    /**
     * Pass a bool to control the state of this option.
     */
    selected?: boolean;
    /**
     * Provide an optional function to be called when the selection state
     * changes.
     */
    onChange?: (checked: boolean) => void;
    disabled?: boolean;
    /** `danger` for an option that does something destructive. */
    kind?: MenuItemSignature['Args']['kind'];
    /** What screen readers read for a `danger` item, besides its label. */
    dangerDescription?: MenuItemSignature['Args']['dangerDescription'];
    shortcut?: string;
    renderIcon?: IconComponent;
  };
}

export default class MenuItemSelectable extends Component<MenuItemSelectableSignature> {
  @tracked uncontrolledChecked: boolean;

  constructor(owner: Owner, args: MenuItemSelectableSignature['Args']) {
    super(owner, args);
    this.uncontrolledChecked = args.defaultSelected ?? false;
  }

  get checked() {
    return this.args.selected ?? this.uncontrolledChecked;
  }

  handleClick = () => {
    const next = !this.checked;

    this.uncontrolledChecked = next;
    this.args.onChange?.(next);
  };

  <template>
    <MenuItem
      @menu={{@menu}}
      @label={{@label}}
      @shortcut={{@shortcut}}
      @renderIcon={{@renderIcon}}
      @disabled={{@disabled}}
      @kind={{@kind}}
      @dangerDescription={{@dangerDescription}}
      @role="menuitemcheckbox"
      @ariaChecked={{this.checked}}
      @onClick={{this.handleClick}}
      class="cds--menu-item-selectable--selected"
      ...attributes
    />
  </template>
}
