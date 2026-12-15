/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { guidFor } from '@ember/object/internals';
import { concat } from '@ember/helper';
import { service } from '@ember/service';
import Calendar from './icons/calendar.ts';
import WarningFilled from './icons/warning-filled.ts';
import WarningAltFilled from './icons/warning-alt-filled.ts';
import AILabel from './ai-label.gts';
import { fieldState } from './-private/field.gts';

import type { WithBoundArgs } from '@glint/template';
import type FeatureFlagsService from '../services/feature-flags.ts';
import type {
  FieldValidationArgs,
  FieldHelperArgs,
  FieldLabelArgs,
} from './-private/field.gts';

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
       * Placeholder text shown in the field when it is empty.
       */
      placeholder?: string;
      /**
       * A regular expression pattern the input's value must match.
       */
      pattern?: string;
      /**
       * The `<input>` element's `type` attribute.
       */
      type?: string;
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
       * Called whenever the raw `<input>` fires a `change` event. `DatePicker`
       * drives the actual value through flatpickr directly on the DOM node;
       * this is for consumers that want the raw text as the user types it.
       */
      onChange?: (event: Event) => void;
      /**
       * @internal Set by FluidDatePickerInput, as Carbon React's
       * `FormContext`: the fluid style, with a divider above the invalid or
       * warning text when the `enable-v12-release` flag is on.
       */
      isFluid?: boolean;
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
  @service('carbon.feature-flags') declare featureFlags: FeatureFlagsService;

  guid = guidFor(this);

  get id() {
    return this.args.id ?? `date-picker-input-${this.guid}`;
  }

  get type() {
    return this.args.type ?? 'text';
  }

  get pattern() {
    return this.args.pattern ?? '\\d{1,2}\\/\\d{1,2}\\/\\d{4}';
  }

  get size() {
    return this.args.size ?? 'md';
  }

  // As Carbon React normalizes them: disabled or read-only clears invalid
  // and warn.
  get field() {
    return fieldState(this.id, {
      disabled: this.args.disabled,
      readOnly: this.args.readOnly,
      invalid: this.args.invalid,
      warn: this.args.warn,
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

  handleChange = (event: Event) => {
    this.args.onChange?.(event);
  };

  <template>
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
            ...attributes
            id={{this.id}}
            type={{this.type}}
            class="cds--date-picker__input
              {{concat 'cds--date-picker__input--' this.size}}
              {{if this.isInvalid 'cds--date-picker__input--invalid'}}
              {{if this.isWarn 'cds--date-picker__input--warn'}}"
            placeholder={{@placeholder}}
            pattern={{this.pattern}}
            disabled={{@disabled}}
            readonly={{this.isReadOnly}}
            aria-invalid={{if this.isInvalid "true"}}
            data-invalid={{if this.isInvalid "true"}}
            aria-describedby={{if this.hasDescription this.descriptionId}}
            {{on "change" this.handleChange}}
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
