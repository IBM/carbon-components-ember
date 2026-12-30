/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { concat } from '@ember/helper';
import WarningFilled from './icons/warning-filled.ts';
import WarningAltFilled from './icons/warning-alt-filled.ts';
import TimePickerSelect from './time-picker/time-picker-select.gts';
import { FieldMessage, fieldState } from './-private/field.gts';
import describedBy from '../modifiers/described-by.ts';
import controlledValue from '../modifiers/controlled-value.ts';
import formReset from '../modifiers/form-reset.ts';
import { textDefaults } from '../utils/translator.ts';

import type { WithBoundArgs } from '@glint/template';
import type {
  FieldHelperArgs,
  FieldLabelArgs,
  FieldLabelBlocks,
  FieldValidationArgs,
  FieldValidationBlocks,
} from './-private/field.gts';

export interface TimePickerSignature {
  Args: Pick<FieldValidationArgs, 'invalid' | 'invalidText'> &
    Pick<FieldHelperArgs, 'readOnly'> &
    FieldLabelArgs & {
      /**
       * Classes for the wrapper, as Carbon React's `className`. `class` and the
       * other attributes go on the `<input>`.
       */
      className?: string;
      /**
       * Specify a custom `id` for the `<input>`
       */
      id?: string;
      /** The value. The field goes back to it unless your `input` listener updates it. */
      value?: string;
      /**
       * Optionally provide the initial value of the `<input>` when uncontrolled
       */
      defaultValue?: string;
      /**
       * Specify the size of the Time Picker
       * @default 'md'
       */
      size?: 'sm' | 'md' | 'lg';
      /**
       * Specify whether the `<input>` should be disabled
       * @default false
       */
      disabled?: boolean;
      /**
       * Specify a warning message
       * @default false
       */
      warning?: boolean;
      /**
       * Provide the text that is displayed when the control is in a warning
       * state
       */
      warningText?: string;
      /**
       * The `light` prop for `TimePicker` has been deprecated. It will be
       * removed in v12. Use the `Layer` component instead.
       *
       * @deprecated
       * @default false
       */
      light?: boolean;
      /**
       * Specify an optional className to be applied to the `<input>` node
       */
      inputClassName?: string;
      /**
       * Specify an optional className to be applied to the container that
       * wraps the `<input>` and select option(s)
       */
      pickerClassName?: string;
    };
  Element: HTMLInputElement;
  Blocks: {
    /**
     * The text of the warning state, in place of `@warningText`, when it's more
     * than plain text, such as one with a link.
     */
    warningText: [];
    /**
     * Render `TimePickerSelect`s next to the `<input>` with the one it yields.
     * As in Carbon React, it takes the picker's `@disabled` unless given its
     * own, and is read-only while the picker is, unless it's disabled.
     */
    default: [
      TimePickerSelect: WithBoundArgs<typeof TimePickerSelect, 'picker'>,
    ];
  } & FieldLabelBlocks &
    Pick<FieldValidationBlocks, 'invalidText'>;
}

export default class TimePicker extends Component<TimePickerSignature> {
  #defaultValue = this.args.defaultValue ?? '';

  @tracked internalValue = this.#defaultValue;

  guid = guidFor(this);

  defaultText = textDefaults(this, 'time-picker', { placeholder: 'hh:mm' });

  get id() {
    return this.args.id ?? `time-picker-${this.guid}`;
  }

  get value() {
    return this.args.value ?? this.internalValue;
  }

  get size() {
    return this.args.size ?? 'md';
  }

  get field() {
    const { disabled, readOnly, invalid, warning } = this.args;

    return fieldState(this.id, { disabled, readOnly, invalid, warn: warning });
  }

  get describedBy() {
    const { invalid, warn, invalidId, warnId } = this.field;

    return invalid ? invalidId : warn ? warnId : undefined;
  }

  handleChange = (event: Event) => {
    this.internalValue = (event.target as HTMLInputElement).value;
  };

  reset = () => {
    this.internalValue = this.#defaultValue;

    return this.value;
  };

  <template>
    <div class="cds--form-item {{@className}}">
      {{#if (or (has-block "labelText") @labelText)}}
        <label
          for={{this.id}}
          class="cds--label
            {{if @hideLabel 'cds--visually-hidden'}}
            {{if @disabled 'cds--label--disabled'}}
            {{if this.field.readOnly 'cds--label--readonly'}}"
        >
          {{~unless (has-block "labelText") @labelText~}}
          {{~yield to="labelText"~}}
        </label>
      {{/if}}
      <div
        class="cds--time-picker
          {{if @light 'cds--time-picker--light'}}
          {{if this.field.invalid 'cds--time-picker--invalid'}}
          {{if this.field.warn 'cds--time-picker--warning'}}
          {{if this.field.readOnly 'cds--time-picker--readonly'}}
          {{concat 'cds--time-picker--' this.size}}
          {{@pickerClassName}}"
      >
        <div class="cds--time-picker__input">
          <input
            type="text"
            placeholder={{this.defaultText "placeholder"}}
            maxlength="5"
            pattern="(1[012]|[1-9]):[0-5][0-9](\s)?"
            disabled={{@disabled}}
            readonly={{this.field.readOnly}}
            aria-describedby={{this.describedBy}}
            ...attributes
            {{describedBy this.describedBy}}
            id={{this.id}}
            class="cds--time-picker__input-field cds--text-input
              {{@inputClassName}}
              {{if @light 'cds--text-input--light'}}
              {{if this.field.invalid 'cds--time-picker__input-field-error'}}
              {{if this.field.warn 'cds--time-picker__input-field-error'}}"
            value={{this.value}}
            {{controlledValue @value}}
            {{formReset this.reset}}
            aria-invalid={{if this.field.invalid "true"}}
            data-invalid={{if this.field.invalid "true"}}
            {{on "input" this.handleChange}}
          />
          {{#if this.field.invalid}}
            <div class="cds--time-picker__error__icon">
              <WarningFilled
                @size="16"
                @svgClass="cds--checkbox__invalid-icon"
              />
            </div>
          {{else if this.field.warn}}
            <div class="cds--time-picker__error__icon">
              <WarningAltFilled
                @size="16"
                @svgClass="cds--text-input__invalid-icon--warning"
              />
            </div>
          {{/if}}
        </div>
        {{~yield (component TimePickerSelect picker=this)~}}
      </div>
      <FieldMessage @field={{this.field}}>
        <:invalidText>
          {{~unless (has-block "invalidText") @invalidText~}}
          {{~yield to="invalidText"~}}
        </:invalidText>
        <:warnText>
          {{~unless (has-block "warningText") @warningText~}}
          {{~yield to="warningText"~}}
        </:warnText>
      </FieldMessage>
    </div>
  </template>
}
