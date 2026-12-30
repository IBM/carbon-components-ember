/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { concat } from '@ember/helper';
import ComboBox from './combo-box.gts';

import type { ComboBoxSignature } from './combo-box.gts';
import type { WithoutTextBlocks } from './-private/field.gts';

export interface FluidComboBoxSignature<T> {
  Args: Omit<ComboBoxSignature<T>['Args'], 'isFluid'> & {
    /** Renders the menu's items in the condensed height. */
    isCondensed?: boolean;
  };
  Element: ComboBoxSignature<T>['Element'];
  Blocks: WithoutTextBlocks<ComboBoxSignature<T>['Blocks'], 'titleText'>;
}

/**
 * Carbon React's FluidComboBox: a ComboBox in the fluid style, for fluid
 * forms. The invalid and warning text go below the field, after a divider,
 * and the helper text is left out.
 */
export default class FluidComboBox<T> extends Component<
  FluidComboBoxSignature<T>
> {
  // The curried component loses the item type.
  typed = (item: unknown) => item as T;

  <template>
    {{#let
      (component
        ComboBox
        isFluid=true
        className=(concat
          "cds--list-box__wrapper--fluid "
          @className
          (if @isCondensed " cds--list-box__wrapper--fluid--condensed")
        )
        allowCustomValue=@allowCustomValue
        autoAlign=@autoAlign
        direction=@direction
        disabled=@disabled
        helperText=@helperText
        id=@id
        initialSelectedItem=@initialSelectedItem
        invalid=@invalid
        invalidText=@invalidText
        itemToString=@itemToString
        items=@items
        onChange=@onChange
        onInputChange=@onInputChange
        onToggleClick=@onToggleClick
        readOnly=@readOnly
        selectedItem=@selectedItem
        shouldFilterItem=@shouldFilterItem
        size=@size
        titleText=@titleText
        translateWithId=@translateWithId
        typeahead=@typeahead
        warn=@warn
        warnText=@warnText
      )
      as |Base|
    ~}}
      {{#if (has-block "decorator")~}}
        {{#if (has-block)~}}
          <Base ...attributes>
            <:default as |item|>{{yield (this.typed item)}}</:default>
            <:decorator as |AILabel|>{{yield
                AILabel
                to="decorator"
              }}</:decorator>
          </Base>
        {{~else~}}
          <Base ...attributes>
            <:decorator as |AILabel|>{{yield
                AILabel
                to="decorator"
              }}</:decorator>
          </Base>
        {{~/if~}}
      {{~else if (has-block)~}}
        <Base ...attributes as |item|>{{yield (this.typed item)}}</Base>
      {{~else~}}
        <Base ...attributes />
      {{~/if~}}
    {{~/let~}}
  </template>
}
