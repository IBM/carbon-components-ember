/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import DatePickerInput from './date-picker-input.gts';
import { mergedInvalid, mergedWarn } from './-private/date-picker-state.ts';

import type {
  DatePickerInputSignature,
  DatePickerState,
} from './date-picker-input.gts';
import type { WithoutTextBlocks } from './-private/field.gts';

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
    | 'readOnly'
    | 'size'
    | 'warn'
    | 'warnText'
  > & {
    /** The label's text. Carbon React requires it. */
    labelText: DatePickerInputSignature['Args']['labelText'];
    /** Bound by the `FluidDatePicker` that yields this input. */
    picker?: FluidDatePickerState;
  };
  Blocks: WithoutTextBlocks<DatePickerInputSignature['Blocks']>;
}

/** What a `FluidDatePicker` passes to the inputs it yields. */
export interface FluidDatePickerState extends DatePickerState {
  invalidText?: string;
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
    return mergedInvalid(this.args.picker, this.args.invalid);
  }

  get warn() {
    return mergedWarn(this.args.picker, this.invalid, this.args.warn);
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
        size=@size
        datePickerType=@datePickerType
        disabled=@disabled
        readOnly=this.readOnly
        invalid=this.invalid
        invalidText=this.invalidText
        warn=this.warn
        warnText=this.warnText
        helperText=@helperText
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
