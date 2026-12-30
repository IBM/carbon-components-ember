/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import Dropdown from './dropdown.gts';

import type { DropdownSignature } from './dropdown.gts';
import type { WithoutTextBlocks } from './-private/field.gts';

export interface FluidDropdownSignature<T> {
  Args: Omit<DropdownSignature<T>['Args'], 'isFluid' | 'hasBlocks'> & {
    /** Renders the menu's items in the condensed height. */
    isCondensed?: boolean;
    /** The field's label, inside the field. */
    titleText: string;
  };
  Element: DropdownSignature<T>['Element'];
  Blocks: WithoutTextBlocks<DropdownSignature<T>['Blocks'], 'titleText'>;
}

/**
 * Carbon React's FluidDropdown: a Dropdown in the fluid style, for fluid
 * forms. The invalid and warning text go below the field, after a divider,
 * and the helper text is left out.
 */
export default class FluidDropdown<T> extends Component<
  FluidDropdownSignature<T>
> {
  // The curried component loses the item type.
  typed = (item: unknown) => item as T;

  <template>
    {{#let
      (component
        Dropdown
        isFluid=true
        autoAlign=@autoAlign
        direction=@direction
        disabled=@disabled
        helperText=@helperText
        hideLabel=@hideLabel
        id=@id
        initialSelectedItem=@initialSelectedItem
        invalid=@invalid
        invalidText=@invalidText
        itemToString=@itemToString
        items=@items
        label=@label
        onChange=@onChange
        readOnly=@readOnly
        selectedItem=@selectedItem
        size=@size
        titleText=@titleText
        translateWithId=@translateWithId
        type=@type
        warn=@warn
        warnText=@warnText
      )
      as |Base|
    ~}}
      <Base
        class="cds--list-box__wrapper--fluid
          {{if @isCondensed 'cds--list-box__wrapper--fluid--condensed'}}"
        @hasBlocks={{hash
          default=(has-block)
          selectedItem=(has-block "selectedItem")
          decorator=(has-block "decorator")
        }}
        ...attributes
      >
        <:default as |item|>{{yield (this.typed item)}}</:default>
        <:selectedItem as |item|>{{yield
            (this.typed item)
            to="selectedItem"
          }}</:selectedItem>
        <:decorator as |AILabel|>{{yield AILabel to="decorator"}}</:decorator>
      </Base>
    {{~/let~}}
  </template>
}
