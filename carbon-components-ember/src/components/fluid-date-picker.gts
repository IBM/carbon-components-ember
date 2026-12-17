/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import DatePicker from './date-picker.gts';
import FluidDatePickerInput from './fluid-date-picker-input.gts';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';
import type { DatePickerSignature } from './date-picker.gts';

export interface FluidDatePickerSignature {
  Element: DatePickerSignature['Element'];
  Args: Pick<
    DatePickerSignature['Args'],
    | 'allowInput'
    | 'appendTo'
    | 'closeOnSelect'
    | 'dateFormat'
    | 'datePickerType'
    | 'locale'
    | 'maxDate'
    | 'minDate'
    | 'nextMonthAriaLabel'
    | 'onChange'
    | 'onClose'
    | 'onOpen'
    | 'prevMonthAriaLabel'
    | 'readOnly'
    | 'short'
    | 'value'
  > & {
    /** Specify whether or not the control is invalid. */
    invalid?: boolean;
    /** The text shown when the control is invalid, on the fields it yields. */
    invalidText?: string;
    /** Specify whether the control is currently in warning state. */
    warn?: boolean;
    /** The text shown when the control is in warning state, on the fields it yields. */
    warnText?: string;
  };
  Blocks: {
    /**
     * Yields `FluidDatePickerInput`, pre-bound to this picker's
     * `@datePickerType`. As in Carbon React, the picker's `@invalid`, `@warn`
     * and `@readOnly` win over the input's; its texts fill in for the
     * input's. Render one for `simple`/`single`, two (start, then end) for
     * `range`.
     */
    default: [
      FluidDatePickerInput: WithBoundArgs<
        typeof FluidDatePickerInput,
        'datePickerType' | 'picker'
      >,
    ];
  };
}

/**
 * Carbon React's FluidDatePicker: a DatePicker in the fluid style, for fluid
 * forms.
 */
const FluidDatePicker: TOC<FluidDatePickerSignature> = <template>
  <DatePicker
    class="cds--date-picker--fluid
      {{if @invalid 'cds--date-picker--fluid--invalid'}}
      {{if @readOnly 'cds--date-picker--fluid--readonly'}}
      {{if @warn 'cds--date-picker--fluid--warn'}}"
    @isFluid={{true}}
    @allowInput={{@allowInput}}
    @appendTo={{@appendTo}}
    @closeOnSelect={{@closeOnSelect}}
    @dateFormat={{@dateFormat}}
    @datePickerType={{@datePickerType}}
    @locale={{@locale}}
    @maxDate={{@maxDate}}
    @minDate={{@minDate}}
    @nextMonthAriaLabel={{@nextMonthAriaLabel}}
    @onChange={{@onChange}}
    @onClose={{@onClose}}
    @onOpen={{@onOpen}}
    @prevMonthAriaLabel={{@prevMonthAriaLabel}}
    @readOnly={{@readOnly}}
    @short={{@short}}
    @value={{@value}}
    ...attributes
  >
    {{~yield
      (component
        FluidDatePickerInput
        datePickerType=(if @datePickerType @datePickerType "simple")
        picker=(hash
          invalid=@invalid
          invalidText=@invalidText
          warn=@warn
          warnText=@warnText
          readOnly=@readOnly
        )
      )
    ~}}
  </DatePicker>
</template>;

export default FluidDatePicker;
