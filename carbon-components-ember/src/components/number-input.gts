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
import { followTextDirection } from './-private/text-direction.ts';
import Add from './icons/add.ts';
import Subtract from './icons/subtract.ts';
import WarningFilled from './icons/warning-filled.ts';
import WarningAltFilled from './icons/warning-alt-filled.ts';
import AILabel from './ai-label.gts';
import { FieldMessage, fieldState } from './-private/field.gts';
import { NumberFormatter, NumberParser } from '@carbon/utilities';
import { afterBlur } from '../utils/after-blur.ts';
import { ScopedFeatureFlags } from '../utils/feature-flags.ts';
import { appLocale, translator } from '../utils/translator.ts';
import {
  parseNumberWithLocale,
  validateNumberSeparators,
} from '../utils/number-separators.ts';
import describedBy from '../modifiers/described-by.ts';
import captureElement from '../modifiers/capture-element.ts';
import controlledValue from '../modifiers/controlled-value.ts';
import disableWheel from '../modifiers/disable-wheel.ts';
import formReset from '../modifiers/form-reset.ts';
import { textFor } from '../utils/text-for.ts';

import type Owner from '@ember/owner';
import type { NumberFormatOptions } from '@carbon/utilities';
import type { WithBoundArgs } from '@glint/template';
import type {
  FieldValidationArgs,
  FieldHelperArgs,
  FieldLabelArgs,
  FieldValidationBlocks,
  FieldHelperBlocks,
} from './-private/field.gts';

/** The messages of a NumberInput, as Carbon React's. */
export type NumberInputTranslationId = 'increment.number' | 'decrement.number';

const defaultTranslations: Record<NumberInputTranslationId, string> = {
  'increment.number': 'Increment number',
  'decrement.number': 'Decrement number',
};

export { parseNumberWithLocale, validateNumberSeparators };

/** What `@onChange`, and a stepper's `@onClick`, get after the event. */
export interface NumberInputChange {
  /**
   * The number, or `''` when `@allowEmpty` lets the field be empty. With
   * `type="text"`, an empty field is `NaN`.
   */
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
      /** The `id` of the `<input>`. Defaults to a generated one. */
      id?: string;
      /** The label's text. Use `@hideLabel` to hide it visually. */
      label?: string;
      /**
       * The value (controlled): the field goes back to it unless `@onChange`
       * updates it. With `type="text"`, a string is parsed with `@locale` and
       * `@formatOptions`, and an empty one is `NaN`.
       */
      value?: number | string;
      /**
       * The starting value of an uncontrolled input: 0, or `NaN` when
       * `type="text"`.
       */
      defaultValue?: number | string;
      /**
       * **Experimental:** `'text'` parses and formats the value with `@locale`
       * and `@formatOptions`, and `@onChange` is called on blur and on steps,
       * not on each keystroke. Guide input with `inputmode` and your own
       * `pattern`: it has none by default, as formatted text wouldn't match.
       * @default 'number'
       */
      type?: 'number' | 'text';
      /**
       * **Experimental:** a BCP 47 language tag for parsing and formatting
       * with `type="text"`. Defaults to the app's locale (`carbon.i18n`), else
       * `en-US`. Has no effect with `type="number"`.
       */
      locale?: string;
      /**
       * **Experimental:** `Intl.NumberFormat` options for parsing and
       * formatting with `type="text"`. Has no effect with `type="number"`.
       */
      formatOptions?: NumberFormatOptions;
      /**
       * Checks the text with `type="text"`, before the other checks: `false`
       * is invalid, and `true` or `undefined` leaves it to `@min`, `@max` and
       * `@allowEmpty`. On blur, as in Carbon React, only `true` formats the
       * text and calls `@onChange`. Pass `validateNumberSeparators` for the
       * locale's separators.
       */
      validate?: (value: string, locale: string) => boolean | undefined;
      /**
       * The smallest value; the decrement stepper stops at it, and a lower
       * value is invalid.
       */
      min?: number;
      /**
       * The largest value; the increment stepper stops at it, and a higher
       * value is invalid.
       */
      max?: number;
      /**
       * How much a stepper changes the value.
       * @default 1
       */
      step?: number;
      /**
       * The value a step starts from when the input is empty.
       * @default 0
       */
      stepStartValue?: number;
      /**
       * `true` to let the field be empty, rather than invalid. `@onChange`
       * then gets `''` when the user clears it, and `0` without this. With
       * `type="text"`, it gets `NaN` either way.
       * @default false
       */
      allowEmpty?: boolean;
      /**
       * `true` to disable the input and its steppers.
       * @default false
       */
      disabled?: boolean;
      /** `true` to hide the steppers. */
      hideSteppers?: boolean;
      /**
       * The input's height.
       * @default 'md'
       */
      size?: 'xs' | 'sm' | 'md' | 'lg';
      /**
       * `true` to use the light version.
       * @deprecated Use `Layer` to place it on a different background.
       */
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
       * and the direction it moved in. With `type="text"`, only on blur, after
       * the text is parsed and formatted, and on a step.
       */
      onChange?: (event: Event, state: NumberInputChange) => void;
      /**
       * Called when the input or a stepper is clicked. A stepper's click also
       * passes the new value and the direction it moved in, as in Carbon React.
       */
      onClick?: (event: MouseEvent, state?: NumberInputChange) => void;
      /** Called on blur, with the value: the parsed one when `type="text"`. */
      onBlur?: (event: FocusEvent, value?: number | string) => void;
      /** Called when a stepper button loses focus. */
      onStepperBlur?: (event: FocusEvent) => void;
      /**
       * Stops the mouse wheel changing the value while the input has focus.
       * @default false
       */
      disableWheel?: boolean;
      /**
       * Set by FluidNumberInput, as Carbon React's `FormContext`: the fluid
       * style, with a divider above the invalid or warning text.
       * @internal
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
    /**
     * The label, in place of `@label`, when it's more than plain text, such as
     * one with a required marker.
     */
    label: [];
  } & FieldValidationBlocks &
    FieldHelperBlocks;
}

function decimalPlaces(num: number): number {
  const parts = num.toString().split('.');

  return parts[1] ? parts[1].length : 0;
}

function clamp(value: number, min: number, max: number): number {
  return Math.min(Math.max(value, min), max);
}

const parsers = new Map<string, NumberParser>();

function parserFor(locale: string, options?: NumberFormatOptions) {
  const key = `${locale}${JSON.stringify(options ?? {})}`;
  let parser = parsers.get(key);

  if (!parser) {
    parser = new NumberParser(locale, options);
    parsers.set(key, parser);
  }

  return parser;
}

interface Draft {
  text: string;
  base: number;
  // Of the format it's in: `parserFor` keeps one for each.
  parser: NumberParser;
  stale?: boolean;
}

export default class NumberInput extends Component<NumberInputSignature> {
  // The number, uncontrolled: `type="number"`'s, and `type="text"`'s, where
  // `NaN` is empty.
  @tracked internalValue!: number | string;
  @tracked internalNumber!: number;
  // What the user typed, or a step or blur formatted, until the number moves
  // away from `base`, or its format changes: then the number formatted, for
  // good, as Carbon React formats its text again whenever `value` changes.
  @tracked draft: Draft | undefined;
  @tracked isFocused = false;

  guid = guidFor(this);
  featureFlags = new ScopedFeatureFlags(this);
  #appLocale = appLocale(this);
  #defaultValue = this.args.defaultValue;
  // The number last committed (blur or a step), when uncontrolled.
  #committed!: number;
  #input?: HTMLInputElement;

  constructor(owner: Owner, args: NumberInputSignature['Args']) {
    super(owner, args);
    this.#start();
  }

  #start() {
    const initial = this.#defaultValue;

    this.internalValue = initial ?? 0;
    this.internalNumber = initial === undefined ? NaN : this.toNumber(initial);
    this.#committed = this.numberValue;
    this.draft = undefined;
  }

  reset = () => {
    this.#start();

    return this.isText ? this.inputText : this.value;
  };

  setInput = (element: HTMLElement) => {
    this.#input = element as HTMLInputElement;
  };

  // v12 drops the dividers beside the steppers, as Carbon React does.
  get hasDividers() {
    return !this.featureFlags.enabled('enable-v12-release');
  }

  get isText() {
    return this.args.type === 'text';
  }

  get locale(): string {
    return this.args.locale ?? this.#appLocale() ?? 'en-US';
  }

  get numberParser(): NumberParser {
    return parserFor(this.locale, this.args.formatOptions);
  }

  toNumber(value: number | string): number {
    return typeof value === 'string' ? this.numberParser.parse(value) : value;
  }

  // The number `type="text"` holds: `@value` parsed, else the uncontrolled one.
  get numberValue(): number {
    return this.args.value === undefined
      ? this.internalNumber
      : this.toNumber(this.args.value);
  }

  get isControlled() {
    return this.args.value !== undefined;
  }

  format(value: number): string {
    if (Number.isNaN(value) || value === null) {
      return '';
    }

    // Keeps the numerals the user typed, as Carbon React does.
    const numberingSystem = this.numberParser.getNumberingSystem(
      this.draft?.text ?? '',
    );

    return new NumberFormatter(this.locale, {
      ...this.args.formatOptions,
      numberingSystem,
    }).format(value);
  }

  // The text of a `type="text"` input.
  get inputText(): string {
    const { draft } = this;
    const number = this.numberValue;

    if (draft && !draft.stale) {
      const isSameFormat = draft.parser === this.numberParser;

      // Text with no number in it stays, for the user to correct.
      if (
        Object.is(draft.base, number) &&
        (isSameFormat || Number.isNaN(number))
      ) {
        return draft.text;
      }

      // So it doesn't come back with the number. Not tracked: only ever set.
      draft.stale = true;
    }

    return this.format(number);
  }

  get value(): number | string {
    const value = this.args.value ?? this.internalValue;

    return typeof value === 'string' && value !== '' ? Number(value) : value;
  }

  get displayValue(): number | string {
    return this.isText
      ? this.inputText
      : textFor(this.value, this.#input?.value);
  }

  get id() {
    return this.args.id ?? `number-input-${this.guid}`;
  }

  get step() {
    return this.args.step ?? 1;
  }

  // As Carbon React's `getInputValidity`, without the `@invalid` it starts with.
  get isOutOfRange() {
    const { validate, min, max, allowEmpty } = this.args;
    const value = this.isText
      ? validate
        ? this.inputText
        : this.numberValue
      : this.value;

    if (value === '') {
      return !allowEmpty;
    }

    if (this.isText && validate && typeof value === 'string') {
      if (validate(value, this.locale) === false) {
        return true;
      }
    }

    const numeric =
      typeof value === 'string'
        ? parseNumberWithLocale(value, this.locale)
        : value;

    return (
      (max !== undefined && numeric > max) ||
      (min !== undefined && numeric < min)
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
  describedBy = (hasHelperBlock: boolean) => {
    if (this.isInvalid) {
      return this.field.invalidId;
    }

    if (this.isWarn) {
      return this.field.warnId;
    }

    return hasHelperBlock || this.args.helperText
      ? this.field.helperId
      : undefined;
  };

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

  // `type="text"`: the number follows the text, and `@onChange` waits for blur.
  setText(text: string) {
    if (!this.isControlled) {
      this.internalNumber = this.numberParser.parse(text);
    }

    this.setDraft(text);
  }

  setDraft(text: string) {
    this.draft = { text, base: this.numberValue, parser: this.numberParser };
  }

  updateValue = (event: Event) => {
    const input = event.target as HTMLInputElement;
    const raw = input.value;

    if (this.isText) {
      this.setText(raw);

      return;
    }

    // Not a number yet, such as the minus sign of one, which reads as empty.
    if (input.validity.badInput) {
      return;
    }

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
    const value = this.isText ? this.numberValue : this.value;
    const current = typeof value === 'number' ? value : NaN;

    let rawValue: number;

    if (Number.isNaN(current)) {
      if (stepStartValue) {
        rawValue = stepStartValue;
      } else if ((min && min < 0 && max && max > 0) || (!max && !min) || max) {
        rawValue = direction === 'up' ? 1 : -1;
      } else {
        rawValue = min as number;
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

    if (this.isText) {
      // Formatting can round the number, so what the field holds is parsed
      // again from its text.
      const text = this.format(newValue);
      const parsed = this.numberParser.parse(text);

      if (!this.isControlled) {
        this.internalNumber = parsed;
      }

      this.setDraft(text);
      this.#committed = parsed;
      this.args.onChange?.(event, { value: newValue, direction });
    } else {
      this.setValue(newValue, event, direction);
    }

    return { value: newValue, direction };
  };

  handleKeyDown = (event: KeyboardEvent) => {
    if (!this.isText || this.args.readOnly || this.args.disabled) {
      return;
    }

    if (event.key === 'ArrowUp') {
      this.handleStep('up', event);
    } else if (event.key === 'ArrowDown') {
      this.handleStep('down', event);
    }
  };

  handleStepperClick = (
    direction: NumberInputChange['direction'],
    event: MouseEvent,
  ) => {
    const state = this.handleStep(direction, event);

    this.args.onClick?.(event, state);
  };

  handleStepperBlur = (event: FocusEvent) => {
    afterBlur(this, event, () => this.args.onStepperBlur?.(event));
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

  // `type="text"`: formats the number the text holds, and calls `@onChange`
  // with it when the text is valid, as Carbon React does.
  commitText(event: FocusEvent): number {
    const { numberValue } = this;
    // Controlled, `@onChange` hasn't had the text yet: parse it again.
    const current = this.isControlled
      ? this.numberParser.parse(this.inputText)
      : numberValue;
    const formatted = Number.isNaN(current) ? '' : this.format(current);
    const raw = (event.target as HTMLInputElement).value;
    const { validate } = this.args;
    const isValid = validate ? validate(raw, this.locale) : true;
    // Formatting can round the number: what it holds is parsed again.
    const parsed = this.numberParser.parse(formatted);
    const previous = this.isControlled ? numberValue : this.#committed;

    if (!this.isControlled) {
      this.#committed = numberValue;
      this.internalNumber = parsed;
    }

    // Before `@onChange`, as Carbon React sets its text: a number the caller
    // changes there replaces it.
    this.setDraft(isValid ? formatted : raw);

    if (isValid && !(Number.isNaN(previous) && Number.isNaN(parsed))) {
      this.args.onChange?.(event, {
        value: parsed,
        direction: previous < parsed ? 'up' : 'down',
      });
    }

    return parsed;
  }

  handleBlur = (event: FocusEvent) => {
    const input = event.target as HTMLInputElement;

    // Left without a number: back to the one it has.
    if (input.validity.badInput) {
      input.value = String(this.value);
    }

    afterBlur(this, event, () => {
      const value = this.isText ? this.commitText(event) : this.value;

      this.args.onBlur?.(event, value);
    });
  };

  <template>
    {{~this.featureFlags.marker~}}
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
        {{#if (or (has-block "label") @label)}}
          <label
            for={{this.id}}
            class="cds--label
              {{if this.field.disabled 'cds--label--disabled'}}
              {{if this.field.readOnly 'cds--label--readonly'}}
              {{if @hideLabel 'cds--visually-hidden'}}"
            dir="auto"
            {{followTextDirection}}
          >
            {{~unless (has-block "label") @label~}}
            {{~yield to="label"~}}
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
            pattern={{unless this.isText "[0-9]*"}}
            inputmode="decimal"
            aria-describedby={{this.describedBy (has-block "helperText")}}
            disabled={{this.field.disabled}}
            readonly={{this.field.readOnly}}
            ...attributes
            {{describedBy (this.describedBy (has-block "helperText"))}}
            id={{this.id}}
            type={{if this.isText "text" "number"}}
            data-invalid={{if this.isInvalid "true"}}
            aria-invalid={{if this.isInvalid "true" "false"}}
            aria-readonly={{if this.field.readOnly "true"}}
            min={{@min}}
            max={{@max}}
            step={{this.step}}
            value={{this.displayValue}}
            {{controlledValue (unless this.isText this.value)}}
            {{formReset this.reset}}
            {{captureElement this.setInput}}
            {{on "input" this.updateValue}}
            {{on "keydown" this.handleKeyDown}}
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
              {{#if this.hasDividers}}
                <div class="cds--number__rule-divider"></div>
              {{/if}}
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
              {{#if this.hasDividers}}
                <div class="cds--number__rule-divider"></div>
              {{/if}}
            </div>
          {{/unless}}
        </div>
        {{#if @isFluid}}
          <hr class="cds--number-input__divider" />
        {{/if}}
        <FieldMessage
          @field={{this.field}}
          @hasHelper={{or (has-block "helperText") @helperText}}
          @disabled={{@disabled}}
        >
          <:invalidText>
            {{~unless (has-block "invalidText") @invalidText~}}
            {{~yield to="invalidText"~}}
          </:invalidText>
          <:warnText>
            {{~unless (has-block "warnText") @warnText~}}
            {{~yield to="warnText"~}}
          </:warnText>
          <:helperText>
            {{~unless (has-block "helperText") @helperText~}}
            {{~yield to="helperText"~}}
          </:helperText>
        </FieldMessage>
      </div>
    </div>
  </template>
}
