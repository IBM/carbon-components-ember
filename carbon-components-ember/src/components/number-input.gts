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
import Add from './icons/add.ts';
import Subtract from './icons/subtract.ts';
import WarningFilled from './icons/warning-filled.ts';
import WarningAltFilled from './icons/warning-alt-filled.ts';
import AILabel from './ai-label.gts';
import { FieldMessage, fieldState } from './-private/field.gts';
import { translator } from '../utils/translator.ts';
import disableWheel from '../modifiers/disable-wheel.ts';

import type Owner from '@ember/owner';
import type { WithBoundArgs } from '@glint/template';
import type {
  FieldValidationArgs,
  FieldHelperArgs,
  FieldLabelArgs,
} from './-private/field.gts';

/** The messages of a NumberInput, as Carbon React's. */
export type NumberInputTranslationId = 'increment.number' | 'decrement.number';

const defaultTranslations: Record<NumberInputTranslationId, string> = {
  'increment.number': 'Increment number',
  'decrement.number': 'Decrement number',
};

/** What `@onChange`, and a stepper's `@onClick`, get after the event. */
export interface NumberInputChange {
  value: number | '';
  direction: 'up' | 'down';
}

export interface NumberInputSignature {
  Args: FieldValidationArgs &
    FieldHelperArgs &
    Pick<FieldLabelArgs, 'hideLabel'> & {
      /**
       * Classes for the wrapper, as Carbon React's `className`. `class` and the
       * other attributes go on the `<input>`.
       */
      className?: string;
      id?: string;
      label?: string;
      value?: number | '';
      defaultValue?: number | '';
      min?: number;
      max?: number;
      step?: number;
      stepStartValue?: number;
      allowEmpty?: boolean;
      disabled?: boolean;
      hideSteppers?: boolean;
      size?: 'xs' | 'sm' | 'md' | 'lg';
      light?: boolean;
      /**
       * The steppers' label, used only when their translation is empty, as in
       * Carbon React.
       */
      iconDescription?: string;
      /**
       * Returns the text for each message: the steppers' labels, or `undefined`
       * for the app's translation (`carbon.i18n`), else Carbon's English.
       */
      translateWithId?: (id: NumberInputTranslationId) => string | undefined;
      /**
       * Called on each change, as Carbon React's `onChange`: with the `input`
       * event when typing, or the stepper's `click` event, and the new value
       * and the direction it moved in.
       */
      onChange?: (event: Event, state: NumberInputChange) => void;
      /**
       * Called when the input or a stepper is clicked. A stepper's click also
       * passes the new value and the direction it moved in, as in Carbon React.
       */
      onClick?: (event: MouseEvent, state?: NumberInputChange) => void;
      onBlur?: (event: FocusEvent) => void;
      /** Called when a stepper button loses focus. */
      onStepperBlur?: (event: FocusEvent) => void;
      /** Stops the mouse wheel changing the value while the input has focus. */
      disableWheel?: boolean;
      /**
       * @internal Set by FluidNumberInput, as Carbon React's `FormContext`:
       * the fluid style, with a divider above the invalid or warning text.
       */
      isFluid?: boolean;
    };
  Element: HTMLInputElement;
  Blocks: {
    /**
     * **Experimental:** an AI label, or any other decorator, shown in the field.
     * Yields an `AILabel` already set up for it.
     */
    decorator: [AILabel: WithBoundArgs<typeof AILabel, 'size'>];
  };
}

function decimalPlaces(num: number): number {
  const parts = num.toString().split('.');

  return parts[1] ? parts[1].length : 0;
}

function clamp(value: number, min: number, max: number): number {
  return Math.min(Math.max(value, min), max);
}

export default class NumberInput extends Component<NumberInputSignature> {
  @tracked internalValue: number | '';
  @tracked isFocused = false;

  guid = guidFor(this);

  constructor(owner: Owner, args: NumberInputSignature['Args']) {
    super(owner, args);
    this.internalValue = args.defaultValue ?? 0;
  }

  get value(): number | '' {
    return this.args.value ?? this.internalValue;
  }

  get id() {
    return this.args.id ?? `number-input-${this.guid}`;
  }

  get step() {
    return this.args.step ?? 1;
  }

  get isOutOfRange() {
    const value = this.value;

    if (value === '') {
      return !this.args.allowEmpty;
    }

    const { min, max } = this.args;

    return (
      (min !== undefined && value < min) || (max !== undefined && value > max)
    );
  }

  get field() {
    return fieldState(this.id, {
      disabled: this.args.disabled,
      readOnly: this.args.readOnly,
      invalid: !!this.args.invalid || this.isOutOfRange,
      warn: this.args.warn,
    });
  }

  get isInvalid() {
    return this.field.invalid;
  }

  // As Carbon React's: the invalid or warning text, else the helper text.
  get describedBy() {
    if (this.isInvalid) {
      return this.field.invalidId;
    }

    if (this.isWarn) {
      return this.field.warnId;
    }

    return this.args.helperText ? this.field.helperId : undefined;
  }

  get steppersDisabled() {
    return !!this.args.disabled || !!this.args.readOnly;
  }

  get isWarn() {
    return this.field.warn;
  }

  t = translator(
    this,
    'number-input',
    () => this.args.translateWithId,
    defaultTranslations,
  );

  get incrementLabel() {
    return this.t('increment.number') || this.args.iconDescription;
  }

  get decrementLabel() {
    return this.t('decrement.number') || this.args.iconDescription;
  }

  setValue(
    newValue: number | '',
    event: Event,
    direction: NumberInputChange['direction'],
  ) {
    if (this.args.value === undefined) {
      this.internalValue = newValue;
    }

    this.args.onChange?.(event, { value: newValue, direction });
  }

  updateValue = (event: Event) => {
    const raw = (event.target as HTMLInputElement).value;
    const previousValue = this.value;
    const newValue = this.args.allowEmpty && raw === '' ? '' : Number(raw);
    const direction =
      typeof previousValue === 'number' &&
      typeof newValue === 'number' &&
      previousValue < newValue
        ? 'up'
        : 'down';

    this.setValue(newValue, event, direction);
  };

  handleStep = (
    direction: NumberInputChange['direction'],
    event: Event,
  ): NumberInputChange | undefined => {
    if (this.args.disabled || this.args.readOnly) {
      return undefined;
    }

    const { min, max } = this.args;
    const step = this.step;
    const stepStartValue = this.args.stepStartValue ?? 0;
    const value = this.value;
    const current = value === '' ? NaN : value;

    let rawValue: number;

    if (Number.isNaN(current)) {
      if (stepStartValue) {
        rawValue = stepStartValue;
      } else if (
        (min !== undefined && min < 0 && max !== undefined && max > 0) ||
        (min === undefined && max === undefined) ||
        max !== undefined
      ) {
        rawValue = direction === 'up' ? 1 : -1;
      } else if (
        (min !== undefined && min > 0 && max !== undefined && max > 0) ||
        min !== undefined
      ) {
        rawValue = min;
      } else {
        rawValue = direction === 'up' ? 1 : -1;
      }
    } else {
      rawValue = direction === 'up' ? current + step : current - step;
    }

    const precision = Math.max(
      decimalPlaces(Number.isNaN(current) ? 0 : current),
      decimalPlaces(step),
    );
    const floatValue = parseFloat(rawValue.toFixed(precision));
    const newValue = clamp(floatValue, min ?? -Infinity, max ?? Infinity);

    this.setValue(newValue, event, direction);

    return { value: newValue, direction };
  };

  handleStepperClick = (
    direction: NumberInputChange['direction'],
    event: MouseEvent,
  ) => {
    const state = this.handleStep(direction, event);

    this.args.onClick?.(event, state);
  };

  handleStepperBlur = (event: FocusEvent) => {
    this.args.onStepperBlur?.(event);
  };

  handleClick = (event: MouseEvent) => {
    this.args.onClick?.(event);
  };

  // As Carbon React's: the steppers don't count as focusing the field.
  handleFocus = (event: FocusEvent) => {
    this.isFocused =
      event.type === 'focusin' &&
      (event.target as HTMLElement).tagName !== 'BUTTON';
  };

  get fluidClasses() {
    if (!this.args.isFluid) {
      return undefined;
    }

    return [
      this.isInvalid && 'cds--number-input--fluid--invalid',
      this.isFocused && 'cds--number-input--fluid--focus',
      this.args.disabled && 'cds--number-input--fluid--disabled',
    ]
      .filter(Boolean)
      .join(' ');
  }

  handleBlur = (event: FocusEvent) => {
    this.args.onBlur?.(event);
  };

  <template>
    <div
      class="cds--form-item {{@className}} {{this.fluidClasses}}"
      {{on "focusin" this.handleFocus}}
      {{on "focusout" this.handleFocus}}
    >
      <div
        class="cds--number cds--number--helpertext
          {{if this.field.readOnly 'cds--number--readonly'}}
          {{if @light 'cds--number--light'}}
          {{if @hideLabel 'cds--number--nolabel'}}
          {{if @hideSteppers 'cds--number--nosteppers'}}
          {{if
            @size
            (concat 'cds--number--' @size ' cds--layout--size-' @size)
          }}"
        data-invalid={{if this.isInvalid "true"}}
      >
        {{#if @label}}
          <label
            for={{this.id}}
            class="cds--label
              {{if this.field.disabled 'cds--label--disabled'}}
              {{if this.field.readOnly 'cds--label--readonly'}}
              {{if @hideLabel 'cds--visually-hidden'}}"
            dir="auto"
          >
            {{~@label~}}
          </label>
        {{/if}}
        <div
          class="cds--number__input-wrapper
            {{if this.isWarn 'cds--number__input-wrapper--warning'}}
            {{if
              (has-block 'decorator')
              'cds--number__input-wrapper--decorator'
            }}"
        >
          <input
            pattern="[0-9]*"
            inputmode="decimal"
            aria-describedby={{this.describedBy}}
            disabled={{this.field.disabled}}
            readonly={{this.field.readOnly}}
            ...attributes
            id={{this.id}}
            type="number"
            data-invalid={{if this.isInvalid "true"}}
            aria-invalid={{if this.isInvalid "true" "false"}}
            aria-readonly={{if this.field.readOnly "true"}}
            min={{@min}}
            max={{@max}}
            step={{this.step}}
            value={{this.value}}
            {{on "input" this.updateValue}}
            {{on "click" this.handleClick}}
            {{on "blur" this.handleBlur}}
            {{disableWheel @disableWheel}}
          />
          {{#if (has-block "decorator")}}
            <div class="cds--number__input-inner-wrapper--decorator">
              {{~yield (component AILabel size="mini") to="decorator"~}}
            </div>
          {{/if}}
          {{#if this.isInvalid}}
            <WarningFilled @size="16" @svgClass="cds--number__invalid" />
          {{else if this.isWarn}}
            <WarningAltFilled
              @size="16"
              @svgClass="cds--number__invalid cds--number__invalid--warning"
            />
          {{/if}}
          {{#unless @hideSteppers}}
            <div class="cds--number__controls">
              <button
                type="button"
                aria-label={{this.decrementLabel}}
                title={{this.decrementLabel}}
                class="cds--number__control-btn down-icon"
                disabled={{this.steppersDisabled}}
                tabindex="-1"
                {{on "click" (fn this.handleStepperClick "down")}}
                {{on "blur" this.handleStepperBlur}}
              >
                <Subtract @size="16" @svgClass="down-icon" />
              </button>
              <div class="cds--number__rule-divider"></div>
              <button
                type="button"
                aria-label={{this.incrementLabel}}
                title={{this.incrementLabel}}
                class="cds--number__control-btn up-icon"
                disabled={{this.steppersDisabled}}
                tabindex="-1"
                {{on "click" (fn this.handleStepperClick "up")}}
                {{on "blur" this.handleStepperBlur}}
              >
                <Add @size="16" @svgClass="up-icon" />
              </button>
              <div class="cds--number__rule-divider"></div>
            </div>
          {{/unless}}
        </div>
        {{#if @isFluid}}
          <hr class="cds--number-input__divider" />
        {{/if}}
        <FieldMessage
          @field={{this.field}}
          @invalidText={{@invalidText}}
          @warnText={{@warnText}}
          @helperText={{@helperText}}
          @disabled={{@disabled}}
        />
      </div>
    </div>
  </template>
}
