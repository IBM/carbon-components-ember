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
import type Menu from '../menu.gts';

export interface MenuItemRadioGroupSignature<Item = string> {
  Element: HTMLUListElement;
  Args: {
    /**
     * Classes for the `<li>`, as Carbon React's `className`. `class` and the
     * other attributes go on the group's `<ul>`.
     */
    className?: string;
    /**
     * A required label titling this radio group.
     */
    label: string;
    /** The menu the group is in: Menu yields the group bound to it. */
    menu: Menu;
    /**
     * Provide the options for this radio group. Can be of any type, as
     * long as you provide an appropriate `@itemToString` function.
     */
    items: Item[];
    // The handlers are methods, which TypeScript checks loosely: the group
    // Menu yields is typed for any items, and takes the caller's handlers.
    /**
     * Converts an item into a string for display. Defaults to `String(item)`.
     */
    itemToString?(item: Item): string;
    /**
     * Specify the default selected item.
     */
    defaultSelectedItem?: Item;
    /**
     * Provide `@selectedItem` to control the state of this radio group.
     */
    selectedItem?: Item;
    /**
     * Provide an optional function to be called when the selection changes.
     */
    onChange?(selectedItem: Item): void;
  };
}

export default class MenuItemRadioGroup<Item = string> extends Component<
  MenuItemRadioGroupSignature<Item>
> {
  // Seeds the uncontrolled default once; `select()` and `@selectedItem`
  // drive subsequent state, matching MenuItemSelectable/TreeNode's pattern.
  @tracked uncontrolledSelection: Item | undefined;

  constructor(owner: Owner, args: MenuItemRadioGroupSignature<Item>['Args']) {
    super(owner, args);
    this.uncontrolledSelection = args.defaultSelectedItem;
  }

  get selection() {
    return this.args.selectedItem ?? this.uncontrolledSelection;
  }

  get entries() {
    const toString = this.args.itemToString ?? ((item: Item) => String(item));

    return (this.args.items ?? []).map((item) => ({
      item,
      label: toString(item),
      checked: item === this.selection,
    }));
  }

  select = (item: Item) => {
    this.uncontrolledSelection = item;
    this.args.onChange?.(item);
  };

  <template>
    <li class="cds--menu-item-radio-group {{@className}}" role="none">
      <ul ...attributes role="group" aria-label={{@label}}>
        {{#each this.entries key="@index" as |entry|}}
          <MenuItem
            @menu={{@menu}}
            @label={{entry.label}}
            @role="menuitemradio"
            @ariaChecked={{entry.checked}}
            @onClick={{fn this.select entry.item}}
          />
        {{/each}}
      </ul>
    </li>
  </template>
}
