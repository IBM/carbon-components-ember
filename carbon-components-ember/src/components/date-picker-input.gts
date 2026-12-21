/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { guidFor } from '@ember/object/internals';
import { concat } from '@ember/helper';
import Calendar from './icons/calendar.ts';
import WarningFilled from './icons/warning-filled.ts';
import WarningAltFilled from './icons/warning-alt-filled.ts';
import AILabel from './ai-label.gts';
import { fieldState } from './-private/field.gts';
import { ScopedFeatureFlags } from '../utils/feature-flags.ts';

import type { WithBoundArgs } from '@glint/template';
import type {
  FieldValidationArgs,
  FieldHelperArgs,
  FieldLabelArgs,
} from './-private/field.gts';

/** What a `DatePicker` binds to its inputs: its `@invalid` and `@warn`. */
export interface DatePickerState {
  invalid?: boolean;
  warn?: boolean;
}

/** As Carbon React's DatePicker merges it: the picker's `invalid` wins. */
export const mergedInvalid = (
  picker: DatePickerState | undefined,
  own: boolean | undefined,
) => picker?.invalid ?? own;

/** The picker's `warn` wins too, and an invalid field isn't also a warning. */
export const mergedWarn = (
  picker: DatePickerState | undefined,
  invalid: boolean | undefined,
  own: boolean | undefined,
) => (invalid ? false : (picker?.warn ?? own));

export interface DatePickerInputSignature {
  Element: HTMLInputElement;
  Blocks: {
    /**
     * **Experimental:** an AI label, or any other decorator, shown in the field.
     * Yields an `AILabel` already set up for it.
     */
    decorator: [AILabel: WithBoundArgs<typeof AILabel, 'size'>];
  };
  Args: FieldValidationArgs &
    FieldHelperArgs &
    FieldLabelArgs & {
      /**
       * The id of the `<input>`. Also used to associate the label with the
       * field. Auto-generated when omitted.
       */
      id?: string;
      /**
       * Specify the size of the field.
       */
      size?: 'sm' | 'md' | 'lg';
      /**
       * Set by the parent `DatePicker`. A `simple` picker renders no calendar
       * icon unless it's fluid, invalid or warning.
       */
      datePickerType?: 'simple' | 'single' | 'range';
      /**
       * Specify whether or not the input should be disabled.
       */
      disabled?: boolean;
      /**
       * @internal Set by FluidDatePickerInput, as Carbon React's
       * `FormContext`: the fluid style, with a divider above the invalid or
       * warning text when the `enable-v12-release` flag is on.
       */
      isFluid?: boolean;
      /** Bound by the `DatePicker` that yields this input. */
      picker?: DatePickerState;
      // Carbon React requires it, unlike the other fields' label.
      labelText: string;
    };
}

/**
 * The text `<input>` rendered by `DatePicker` - one per field (a `single`
 * or `simple` picker renders one, a `range` picker renders two: start and
 * end). Does not accept a `@value`/`@defaultValue` itself: for `single`/
 * `range` pickers, `DatePicker` drives the input's value directly through
 * flatpickr; pass `@value` to `DatePicker` instead.
 */
export default class DatePickerInput extends Component<DatePickerInputSignature> {
  featureFlags = new ScopedFeatureFlags(this);

  guid = guidFor(this);

  get id() {
    return this.args.id ?? `date-picker-input-${this.guid}`;
  }

  get size() {
    return this.args.size ?? 'md';
  }

  // As Carbon React normalizes them: disabled or read-only clears invalid
  // and warn.
  get field() {
    const invalid = mergedInvalid(this.args.picker, this.args.invalid);

    return fieldState(this.id, {
      disabled: this.args.disabled,
      readOnly: this.args.readOnly,
      invalid,
      warn: mergedWarn(this.args.picker, invalid, this.args.warn),
    });
  }

  get isInvalid() {
    return this.field.invalid;
  }

  get isWarn() {
    return this.field.warn;
  }

  get showCalendarIcon() {
    // A `simple` picker has no calendar, so no calendar icon either, unless
    // it's fluid or there's an invalid/warn icon to show in its place.
    return (
      this.args.datePickerType !== 'simple' ||
      !!this.args.isFluid ||
      this.isInvalid ||
      this.isWarn
    );
  }

  get fluidInvalid() {
    return !!this.args.isFluid && this.isInvalid;
  }

  get fluidWarn() {
    return !!this.args.isFluid && this.isWarn;
  }

  // As Carbon React, a fluid field's invalid or warning text has a divider
  // above it with the v12 flag.
  get showDivider() {
    return (
      !!this.args.isFluid &&
      (this.isInvalid || this.isWarn) &&
      this.featureFlags.enabled('enable-v12-release')
    );
  }

  get isReadOnly() {
    return this.field.readOnly;
  }

  get descriptionId() {
    return `${this.id}-description`;
  }

  get hasDescription() {
    return !!(this.isInvalid || this.isWarn || this.args.helperText);
  }

  <template>
    {{~this.featureFlags.marker~}}
    <div
      class="cds--date-picker-container
        {{unless @labelText 'cds--date-picker--nolabel'}}
        {{if this.fluidInvalid 'cds--date-picker--fluid--invalid'}}
        {{if this.fluidWarn 'cds--date-picker--fluid--warn'}}"
    >
      {{#if @labelText}}
        <label
          for={{this.id}}
          dir="auto"
          class="cds--label
            {{if @hideLabel 'cds--visually-hidden'}}
            {{if @disabled 'cds--label--disabled'}}
            {{if this.isReadOnly 'cds--label--readonly'}}"
        >{{@labelText}}</label>
      {{/if}}
      <div
        class="cds--date-picker-input__wrapper
          {{if this.isInvalid 'cds--date-picker-input__wrapper--invalid'}}
          {{if this.isWarn 'cds--date-picker-input__wrapper--warn'}}
          {{if
            (has-block 'decorator')
            'cds--date-picker-input__wrapper--decorator'
          }}"
      >
        <span>
          <input
            type="text"
            pattern="\d{1,2}\/\d{1,2}\/\d{4}"
            ...attributes
            id={{this.id}}
            class="cds--date-picker__input
              {{concat 'cds--date-picker__input--' this.size}}
              {{if this.isInvalid 'cds--date-picker__input--invalid'}}
              {{if this.isWarn 'cds--date-picker__input--warn'}}"
            disabled={{@disabled}}
            readonly={{this.isReadOnly}}
            aria-invalid={{if this.isInvalid "true"}}
            data-invalid={{if this.isInvalid "true"}}
            aria-describedby={{if this.hasDescription this.descriptionId}}
          />
          {{#if (has-block "decorator")}}
            <div class="cds--date-picker-input-inner-wrapper--decorator">
              {{~yield (component AILabel size="mini") to="decorator"~}}
            </div>
          {{/if}}
          {{#if this.showCalendarIcon}}
            {{#if this.isInvalid}}
              <WarningFilled
                @size="16"
                @svgClass="cds--date-picker__icon cds--date-picker__icon--invalid"
              />
            {{else if this.isWarn}}
              <WarningAltFilled
                @size="16"
                @svgClass="cds--date-picker__icon cds--date-picker__icon--warn"
              />
            {{else}}
              <Calendar @size="16" @svgClass="cds--date-picker__icon" />
            {{/if}}
          {{/if}}
        </span>
      </div>
      {{#if this.showDivider}}
        <hr class="cds--date-picker__divider" />
      {{/if}}
      {{#if this.isInvalid}}
        <div
          id={{this.descriptionId}}
          class="cds--form-requirement"
          dir="auto"
        >{{@invalidText}}</div>
      {{else if this.isWarn}}
        <div
          id={{this.descriptionId}}
          class="cds--form-requirement"
          dir="auto"
        >{{@warnText}}</div>
      {{else if @helperText}}
        <div
          id={{this.descriptionId}}
          class="cds--form__helper-text
            {{if @disabled 'cds--form__helper-text--disabled'}}"
          dir="auto"
        >{{@helperText}}</div>
      {{/if}}
    </div>
  </template>
}
