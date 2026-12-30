import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { concat } from '@ember/helper';
import { followTextDirection } from './-private/text-direction.ts';
import WarningFilled from './icons/warning-filled.ts';
import WarningAltFilled from './icons/warning-alt-filled.ts';
import AILabel from './ai-label.gts';
import {
  FieldMessage,
  LabelHelperWrapper,
  fieldState,
} from './-private/field.gts';
import CounterAlert, {
  counterAnnouncement,
} from './-private/counter-alert.gts';
import describedBy from '../modifiers/described-by.ts';
import controlledValue from '../modifiers/controlled-value.ts';
import formReset from '../modifiers/form-reset.ts';
import { translator } from '../utils/translator.ts';

import type { WithBoundArgs } from '@glint/template';
import type {
  FieldValidationArgs,
  FieldHelperArgs,
  FieldLabelArgs,
  FieldValidationBlocks,
  FieldHelperBlocks,
} from './-private/field.gts';
import type { CounterTranslationArgs } from './-private/counter-alert.gts';

/** The messages of a TextInput's counter, as Carbon React's. */
export type TextInputTranslationId =
  | 'carbon.text-input.counter.characters.remaining'
  | 'carbon.text-input.counter.characters.max-reached';

const defaultTranslateWithId = (
  id: TextInputTranslationId,
  { count = 0 }: Partial<CounterTranslationArgs> = {},
) =>
  id === 'carbon.text-input.counter.characters.remaining'
    ? `${count} ${count === 1 ? 'character' : 'characters'} left.`
    : 'Maximum characters reached.';

export interface TextInputSignature {
  Args: FieldValidationArgs &
    FieldHelperArgs &
    FieldLabelArgs & {
      /**
       * Classes for the wrapper, as Carbon React's `className`. `class` and the
       * other attributes go on the `<input>`.
       */
      className?: string;
      /** The `id` of the `<input>`. Defaults to a generated one. */
      id?: string;
      /** The value. The field goes back to it unless your `input` listener updates it. */
      value?: string;
      /** The initial value, when it isn't controlled by `@value`. */
      defaultValue?: string;
      /**
       * The input's height.
       * @default 'md'
       */
      size?: 'xs' | 'sm' | 'md' | 'lg';
      /**
       * `true` to use the inline version.
       * @default false
       */
      inline?: boolean;
      /**
       * `true` to disable the input.
       * @default false
       */
      disabled?: boolean;
      /**
       * Shows the count against `@maxCount`, and stops typing at it.
       * @default false
       */
      enableCounter?: boolean;
      /** The most characters, announced as the value nears it. */
      maxCount?: number;
      /**
       * `true` to use the light version.
       * @deprecated Use `Layer` to place it on a different background.
       */
      light?: boolean;
      /**
       * Returns the text for each message: what the counter announces, or
       * `undefined` for the app's translation (`carbon.i18n`), else Carbon's
       * English.
       */
      translateWithId?: (
        id: TextInputTranslationId,
        args?: CounterTranslationArgs,
      ) => string | undefined;
      /**
       * Set by FluidTextInput, as Carbon React's `FormContext`: the fluid style,
       * with the invalid or warning text inside the field.
       * @internal
       */
      isFluid?: boolean;
    };
  Element: HTMLInputElement;
  Blocks: {
    /**
     * The label, in place of `@labelText`, when it's more than plain text,
     * such as formatted text or a required marker.
     */
    labelText: [];
    /**
     * **Experimental:** an AI label, or any other decorator, shown in the field.
     * Yields an `AILabel` already set up for it.
     */
    decorator: [AILabel: WithBoundArgs<typeof AILabel, 'size'>];
  } & FieldValidationBlocks &
    FieldHelperBlocks;
}

export default class TextInput extends Component<TextInputSignature> {
  #defaultValue = this.args.defaultValue ?? '';

  @tracked internalValue = this.#defaultValue;

  guid = guidFor(this);

  get value() {
    return this.args.value ?? this.internalValue;
  }

  // Ember 7 writes a `value=""` attribute for an empty initial value; bind
  // `undefined` instead so the input renders like Carbon React (no attribute).
  get boundValue() {
    return this.value === '' ? undefined : this.value;
  }

  get id() {
    return this.args.id ?? `text-input-${this.guid}`;
  }

  get field() {
    return fieldState(this.id, this.args);
  }

  get isInvalid() {
    return this.field.invalid;
  }

  get isWarn() {
    return this.field.warn;
  }

  // The invalid or warning text, else the helper text. Carbon React only
  // makes the invalid text the error message, which nothing announces.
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

  get count() {
    return this.value.length;
  }

  get showCounter() {
    return !!this.args.enableCounter && this.args.maxCount !== undefined;
  }

  get maxLength() {
    return this.showCounter ? this.args.maxCount : undefined;
  }

  get announcement() {
    return counterAnnouncement(
      this.count,
      this.args.maxCount,
      {
        remaining: 'carbon.text-input.counter.characters.remaining',
        maxReached: 'carbon.text-input.counter.characters.max-reached',
      },
      this.t,
    );
  }

  t = translator<TextInputTranslationId, CounterTranslationArgs>(
    this,
    'text-input',
    () => this.args.translateWithId,
    defaultTranslateWithId,
  );

  updateValue = (event: Event) => {
    this.internalValue = (event.target as HTMLInputElement).value;
  };

  reset = () => {
    this.internalValue = this.#defaultValue;

    return this.value;
  };

  <template>
    <div
      class="cds--form-item cds--text-input-wrapper
        {{if this.field.readOnly 'cds--text-input-wrapper--readonly'}}
        {{if @light 'cds--text-input-wrapper--light'}}
        {{if @inline 'cds--text-input-wrapper--inline'}}
        {{if
          (and @inline this.isInvalid)
          'cds--text-input-wrapper--inline--invalid'
        }}
        {{@className}}"
    >
      <LabelHelperWrapper @inline={{@inline}}>
        <div class="cds--text-input__label-wrapper">
          {{#if (or (has-block "labelText") @labelText)}}
            <label
              for={{this.id}}
              class="cds--label
                {{if @hideLabel 'cds--visually-hidden'}}
                {{if this.field.disabled 'cds--label--disabled'}}
                {{if this.field.readOnly 'cds--label--readonly'}}
                {{if @inline 'cds--label--inline'}}
                {{if
                  (and @inline @size)
                  (concat 'cds--label--inline--' @size)
                }}"
              dir="auto"
              {{followTextDirection}}
            >
              {{~#if (has-block "labelText")~}}
                {{yield to="labelText"}}
              {{~else~}}
                {{@labelText}}
              {{~/if~}}
            </label>
          {{/if}}
          {{#if this.showCounter}}
            <div
              class="cds--label
                {{if this.field.disabled 'cds--label--disabled'}}
                cds--text-input__label-counter"
              dir="auto"
              {{followTextDirection}}
            >{{this.count}}/{{@maxCount}}</div>
          {{/if}}
        </div>
      </LabelHelperWrapper>
      <div
        class="cds--text-input__field-outer-wrapper
          {{if @inline 'cds--text-input__field-outer-wrapper--inline'}}"
      >
        <div
          class="cds--text-input__field-wrapper
            {{if this.isWarn 'cds--text-input__field-wrapper--warning'}}
            {{if
              (has-block 'decorator')
              'cds--text-input__field-wrapper--decorator'
            }}"
          data-invalid={{if this.isInvalid "true"}}
        >
          <input
            maxlength={{this.maxLength}}
            aria-describedby={{this.describedBy (has-block "helperText")}}
            aria-errormessage={{if this.isInvalid this.field.invalidId}}
            type="text"
            disabled={{this.field.disabled}}
            readonly={{this.field.readOnly}}
            ...attributes
            {{describedBy (this.describedBy (has-block "helperText"))}}
            id={{this.id}}
            class="cds--text-input
              {{if @size (concat 'cds--text-input--' @size)}}
              {{if @size (concat 'cds--layout--size-' @size)}}
              {{if @light 'cds--text-input--light'}}
              {{if this.isInvalid 'cds--text-input--invalid'}}
              {{if this.isWarn 'cds--text-input--warning'}}"
            aria-invalid={{if this.isInvalid "true"}}
            data-invalid={{if this.isInvalid "true"}}
            value={{this.boundValue}}
            {{controlledValue @value}}
            {{formReset this.reset}}
            {{on "input" this.updateValue}}
          />
          {{#if this.isInvalid}}
            <WarningFilled
              @size="16"
              @svgClass="cds--text-input__invalid-icon"
            />
          {{else if this.isWarn}}
            <WarningAltFilled
              @size="16"
              @svgClass="cds--text-input__invalid-icon cds--text-input__invalid-icon--warning"
            />
          {{/if}}
          {{#if (has-block "decorator")}}
            <div class="cds--text-input__field-inner-wrapper--decorator">
              {{~yield (component AILabel size="mini") to="decorator"~}}
            </div>
          {{/if}}
          <CounterAlert
            class="cds--text-input__counter-alert"
            @message={{this.announcement}}
            @delay={{1000}}
          />
          {{#if @isFluid}}
            <hr class="cds--text-input__divider" />
            {{#unless @inline}}
              <FieldMessage @field={{this.field}}>
                <:invalidText>
                  {{~unless (has-block "invalidText") @invalidText~}}
                  {{~yield to="invalidText"~}}
                </:invalidText>
                <:warnText>
                  {{~unless (has-block "warnText") @warnText~}}
                  {{~yield to="warnText"~}}
                </:warnText>
              </FieldMessage>
            {{/unless}}
          {{/if}}
        </div>
        {{#unless (or @isFluid @inline)}}
          <FieldMessage
            @field={{this.field}}
            @hasHelper={{or (has-block "helperText") @helperText}}
            @disabled={{this.field.disabled}}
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
        {{/unless}}
      </div>
      {{#if (and @inline (not @isFluid))}}
        <FieldMessage
          @field={{this.field}}
          @hasHelper={{or (has-block "helperText") @helperText}}
          @disabled={{this.field.disabled}}
          @inline={{true}}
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
      {{/if}}
    </div>
  </template>
}
