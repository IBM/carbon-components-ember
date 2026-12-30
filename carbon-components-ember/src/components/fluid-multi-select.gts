/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import FilterableMultiSelect from './filterable-multi-select.gts';
import MultiSelect from './multi-select.gts';

import type { FilterableMultiSelectSignature } from './filterable-multi-select.gts';
import type { MultiSelectSignature } from './multi-select.gts';
import type { WithoutTextBlocks } from './-private/field.gts';

export interface FluidMultiSelectSignature<T> {
  Args: Omit<MultiSelectSignature<T>['Args'], 'isFluid'> &
    Pick<
      FilterableMultiSelectSignature<T>['Args'],
      'filterItems' | 'inputProps' | 'onInputValueChange' | 'placeholder'
    > & {
      /** Renders the menu's items in the condensed height. */
      isCondensed?: boolean;
      /** Renders a FilterableMultiSelect, with a field to type into. */
      isFilterable?: boolean;
    };
  Element: MultiSelectSignature<T>['Element'];
  Blocks: WithoutTextBlocks<MultiSelectSignature<T>['Blocks'], 'titleText'>;
}

/**
 * Carbon React's FluidMultiSelect: a MultiSelect, or with `@isFilterable` a
 * FilterableMultiSelect, in the fluid style, for fluid forms. The invalid and
 * warning text go below the field, after a divider.
 */
export default class FluidMultiSelect<T> extends Component<
  FluidMultiSelectSignature<T>
> {
  // The curried component loses the item type.
  typed = (item: unknown) => item as T;

  <template>
    {{#if @isFilterable~}}
      {{#let
        (component
          FilterableMultiSelect
          isFluid=true
          autoAlign=@autoAlign
          clearSelectionDescription=@clearSelectionDescription
          clearSelectionText=@clearSelectionText
          compareItems=@compareItems
          direction=@direction
          disabled=@disabled
          filterItems=@filterItems
          helperText=@helperText
          hideLabel=@hideLabel
          id=@id
          initialSelectedItems=@initialSelectedItems
          inputProps=@inputProps
          invalid=@invalid
          invalidText=@invalidText
          itemToString=@itemToString
          items=@items
          locale=@locale
          onChange=@onChange
          onInputValueChange=@onInputValueChange
          onMenuChange=@onMenuChange
          open=@open
          placeholder=@placeholder
          readOnly=@readOnly
          selectedItems=@selectedItems
          selectionFeedback=@selectionFeedback
          size=@size
          sortItems=@sortItems
          titleText=@titleText
          translateWithId=@translateWithId
          type=@type
          useTitleInItem=@useTitleInItem
          warn=@warn
          warnText=@warnText
        )
        as |Base|
      ~}}
        {{#if (has-block "decorator")~}}
          {{#if (has-block)~}}
            <Base
              class="cds--list-box__wrapper--fluid
                {{if @isCondensed 'cds--list-box__wrapper--fluid--condensed'}}"
              ...attributes
            >
              <:default as |item|>{{yield (this.typed item)}}</:default>
              <:decorator as |AILabel|>{{yield
                  AILabel
                  to="decorator"
                }}</:decorator>
            </Base>
          {{~else~}}
            <Base
              class="cds--list-box__wrapper--fluid
                {{if @isCondensed 'cds--list-box__wrapper--fluid--condensed'}}"
              ...attributes
            >
              <:decorator as |AILabel|>{{yield
                  AILabel
                  to="decorator"
                }}</:decorator>
            </Base>
          {{~/if~}}
        {{~else if (has-block)~}}
          <Base
            class="cds--list-box__wrapper--fluid
              {{if @isCondensed 'cds--list-box__wrapper--fluid--condensed'}}"
            ...attributes
            as |item|
          >{{yield (this.typed item)}}</Base>
        {{~else~}}
          <Base
            class="cds--list-box__wrapper--fluid
              {{if @isCondensed 'cds--list-box__wrapper--fluid--condensed'}}"
            ...attributes
          />
        {{~/if~}}
      {{~/let~}}
    {{~else~}}
      {{#let
        (component
          MultiSelect
          isFluid=true
          autoAlign=@autoAlign
          clearAnnouncement=@clearAnnouncement
          clearSelectionDescription=@clearSelectionDescription
          clearSelectionText=@clearSelectionText
          compareItems=@compareItems
          direction=@direction
          disabled=@disabled
          helperText=@helperText
          hideLabel=@hideLabel
          id=@id
          initialSelectedItems=@initialSelectedItems
          invalid=@invalid
          invalidText=@invalidText
          itemToString=@itemToString
          items=@items
          label=@label
          locale=@locale
          onChange=@onChange
          onMenuChange=@onMenuChange
          open=@open
          readOnly=@readOnly
          selectedItems=@selectedItems
          selectionFeedback=@selectionFeedback
          size=@size
          sortItems=@sortItems
          titleText=@titleText
          translateWithId=@translateWithId
          type=@type
          useTitleInItem=@useTitleInItem
          warn=@warn
          warnText=@warnText
        )
        as |Base|
      ~}}
        {{#if (has-block "decorator")~}}
          {{#if (has-block)~}}
            <Base
              class="cds--list-box__wrapper--fluid
                {{if @isCondensed 'cds--list-box__wrapper--fluid--condensed'}}"
              ...attributes
            >
              <:default as |item|>{{yield (this.typed item)}}</:default>
              <:decorator as |AILabel|>{{yield
                  AILabel
                  to="decorator"
                }}</:decorator>
            </Base>
          {{~else~}}
            <Base
              class="cds--list-box__wrapper--fluid
                {{if @isCondensed 'cds--list-box__wrapper--fluid--condensed'}}"
              ...attributes
            >
              <:decorator as |AILabel|>{{yield
                  AILabel
                  to="decorator"
                }}</:decorator>
            </Base>
          {{~/if~}}
        {{~else if (has-block)~}}
          <Base
            class="cds--list-box__wrapper--fluid
              {{if @isCondensed 'cds--list-box__wrapper--fluid--condensed'}}"
            ...attributes
            as |item|
          >{{yield (this.typed item)}}</Base>
        {{~else~}}
          <Base
            class="cds--list-box__wrapper--fluid
              {{if @isCondensed 'cds--list-box__wrapper--fluid--condensed'}}"
            ...attributes
          />
        {{~/if~}}
      {{~/let~}}
    {{~/if~}}
  </template>
}
