/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import DatePickerInput from './date-picker-input.gts';

import type { DatePickerInputSignature } from './date-picker-input.gts';

export interface FluidDatePickerInputSignature {
  Element: DatePickerInputSignature['Element'];
  Args: Pick<
    DatePickerInputSignature['Args'],
    | 'datePickerType'
    | 'disabled'
    | 'helperText'
    | 'hideLabel'
    | 'id'
    | 'invalid'
    | 'invalidText'
    | 'onChange'
    | 'pattern'
    | 'placeholder'
    | 'readOnly'
    | 'size'
    | 'type'
    | 'warn'
    | 'warnText'
  > & {
    /** The label's text. Carbon React requires it. */
    labelText: DatePickerInputSignature['Args']['labelText'];
    /** Bound by the `FluidDatePicker` that yields this input. */
    picker?: FluidDatePickerState;
  };
  Blocks: DatePickerInputSignature['Blocks'];
}

/** What a `FluidDatePicker` passes to the inputs it yields. */
export interface FluidDatePickerState {
  invalid?: boolean;
  invalidText?: string;
  warn?: boolean;
  warnText?: string;
  readOnly?: boolean;
}

/**
 * Carbon React's FluidDatePickerInput: a `DatePickerInput` in the fluid
 * style. `FluidDatePicker` yields it, ready for its picker.
 */
export default class FluidDatePickerInput extends Component<FluidDatePickerInputSignature> {
  // As Carbon React's DatePicker merges them into its inputs: the picker's
  // invalid, warn and read-only win. Its texts fill in for the input's.
  get invalid() {
    return this.args.picker?.invalid ?? this.args.invalid;
  }

  get warn() {
    return this.invalid ? false : (this.args.picker?.warn ?? this.args.warn);
  }

  get readOnly() {
    return this.args.picker ? !!this.args.picker.readOnly : this.args.readOnly;
  }

  get invalidText() {
    return this.args.invalidText ?? this.args.picker?.invalidText;
  }

  get warnText() {
    return this.args.warnText ?? this.args.picker?.warnText;
  }

  <template>
    {{#let
      (component
        DatePickerInput
        isFluid=true
        id=@id
        labelText=@labelText
        hideLabel=@hideLabel
        placeholder=@placeholder
        pattern=@pattern
        type=@type
        size=@size
        datePickerType=@datePickerType
        disabled=@disabled
        readOnly=this.readOnly
        invalid=this.invalid
        invalidText=this.invalidText
        warn=this.warn
        warnText=this.warnText
        helperText=@helperText
        onChange=@onChange
      )
      as |Input|
    }}
      {{#if (has-block "decorator")~}}
        <Input ...attributes>
          <:decorator as |AILabel|>{{yield AILabel to="decorator"}}</:decorator>
        </Input>
      {{~else~}}
        <Input ...attributes />
      {{~/if}}
    {{/let}}
  </template>
}
