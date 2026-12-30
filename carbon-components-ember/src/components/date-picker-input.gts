/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { guidFor } from '@ember/object/internals';
import { concat } from '@ember/helper';
import { followTextDirection } from './-private/text-direction.ts';
import Calendar from './icons/calendar.ts';
import WarningFilled from './icons/warning-filled.ts';
import WarningAltFilled from './icons/warning-alt-filled.ts';
import AILabel from './ai-label.gts';
import { fieldState } from './-private/field.gts';
import { mergedInvalid, mergedWarn } from './-private/date-picker-state.ts';
import { ScopedFeatureFlags } from '../utils/feature-flags.ts';
import describedBy from '../modifiers/described-by.ts';
import formReset from '../modifiers/form-reset.ts';

import type { WithBoundArgs } from '@glint/template';
import type {
  FieldHelperArgs,
  FieldHelperBlocks,
  FieldLabelArgs,
  FieldLabelBlocks,
  FieldValidationArgs,
  FieldValidationBlocks,
} from './-private/field.gts';

/** What a `DatePicker` binds to its inputs: its `@invalid` and `@warn`. */
export interface DatePickerState {
  invalid?: boolean;
  warn?: boolean;
}

export interface DatePickerInputSignature {
  Element: HTMLInputElement;
  Blocks: {
    /**
     * **Experimental:** an AI label, or any other decorator, shown in the field.
     * Yields an `AILabel` already set up for it.
     */
    decorator: [AILabel: WithBoundArgs<typeof AILabel, 'size'>];
  } & FieldLabelBlocks &
    FieldValidationBlocks &
    FieldHelperBlocks;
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
       * @default 'md'
       */
      size?: 'sm' | 'md' | 'lg';
      /**
       * Set by the parent `DatePicker`. A `simple` picker renders no calendar
       * icon unless it's fluid, invalid or warning.
       */
      datePickerType?: 'simple' | 'single' | 'range';
      /**
       * Specify whether or not the input should be disabled.
       * @default false
       */
      disabled?: boolean;
      /**
       * Set by FluidDatePickerInput, as Carbon React's `FormContext`: the fluid
       * style, with a divider above the invalid or warning text when the
       * `enable-v12-release` flag is on.
       * @internal
       */
      isFluid?: boolean;
      /** Bound by the `DatePicker` that yields this input. */
      picker?: DatePickerState;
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

  description = (hasHelperBlock: boolean) =>
    this.isInvalid || this.isWarn || hasHelperBlock || this.args.helperText
      ? `${this.id}-description`
      : undefined;

  <template>
    {{~this.featureFlags.marker~}}
    <div
      class="cds--date-picker-container
        {{if
          (or (has-block 'labelText') @labelText)
          ''
          'cds--date-picker--nolabel'
        }}
        {{if this.fluidInvalid 'cds--date-picker--fluid--invalid'}}
        {{if this.fluidWarn 'cds--date-picker--fluid--warn'}}"
    >
      {{#if (or (has-block "labelText") @labelText)}}
        <label
          for={{this.id}}
          dir="auto"
          {{followTextDirection}}
          class="cds--label
            {{if @hideLabel 'cds--visually-hidden'}}
            {{if @disabled 'cds--label--disabled'}}
            {{if this.isReadOnly 'cds--label--readonly'}}"
        >
          {{~unless (has-block "labelText") @labelText~}}
          {{~yield to="labelText"~}}
        </label>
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
            aria-describedby={{this.description (has-block "helperText")}}
            ...attributes
            {{describedBy (this.description (has-block "helperText"))}}
            id={{this.id}}
            class="cds--date-picker__input
              {{concat 'cds--date-picker__input--' this.size}}
              {{if this.isInvalid 'cds--date-picker__input--invalid'}}
              {{if this.isWarn 'cds--date-picker__input--warn'}}"
            disabled={{@disabled}}
            readonly={{this.isReadOnly}}
            aria-invalid={{if this.isInvalid "true"}}
            data-invalid={{if this.isInvalid "true"}}
            {{formReset}}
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
          id={{this.description (has-block "helperText")}}
          class="cds--form-requirement"
          dir="auto"
          {{followTextDirection}}
        >{{unless (has-block "invalidText") @invalidText}}{{yield
            to="invalidText"
          }}</div>
      {{else if this.isWarn}}
        <div
          id={{this.description (has-block "helperText")}}
          class="cds--form-requirement"
          dir="auto"
          {{followTextDirection}}
        >{{unless (has-block "warnText") @warnText}}{{yield
            to="warnText"
          }}</div>
      {{else if (or (has-block "helperText") @helperText)}}
        <div
          id={{this.description (has-block "helperText")}}
          class="cds--form__helper-text
            {{if @disabled 'cds--form__helper-text--disabled'}}"
          dir="auto"
          {{followTextDirection}}
        >{{unless (has-block "helperText") @helperText}}{{yield
            to="helperText"
          }}</div>
      {{/if}}
    </div>
  </template>
}
