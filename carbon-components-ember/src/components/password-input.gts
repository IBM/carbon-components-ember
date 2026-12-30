/**
 * Copyright IBM Corp. 2016, 2023
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { concat } from '@ember/helper';
import View from './icons/view.ts';
import ViewOff from './icons/view-off.ts';
import WarningFilled from './icons/warning-filled.ts';
import WarningAltFilled from './icons/warning-alt-filled.ts';
import Tooltip from './tooltip.gts';
import {
  FieldMessage,
  LabelHelperWrapper,
  fieldState,
} from './-private/field.gts';
import describedBy from '../modifiers/described-by.ts';
import controlledValue from '../modifiers/controlled-value.ts';
import formReset from '../modifiers/form-reset.ts';
import { ArgState } from '../utils/arg-state.ts';
import { textDefaults } from '../utils/translator.ts';

import type { NewPopoverAlignment } from './popover.gts';
import type {
  FieldValidationArgs,
  FieldHelperArgs,
  FieldLabelArgs,
  FieldValidationBlocks,
  FieldHelperBlocks,
} from './-private/field.gts';

export interface PasswordInputSignature {
  Args: FieldValidationArgs &
    FieldHelperArgs &
    FieldLabelArgs & {
      /** The `id` of the `<input>`. Defaults to a generated one. */
      id?: string;
      /** The value. The field goes back to it unless your `input` listener updates it. */
      value?: string;
      /** The initial value, when it isn't controlled by `@value`. */
      defaultValue?: string;
      /**
       * `'text'` shows the password, and `'password'` hides it, until the
       * toggle button switches it.
       * @default 'password'
       */
      type?: 'password' | 'text';
      /**
       * The input's height.
       * @default 'md'
       */
      size?: 'xs' | 'sm' | 'md' | 'lg';
      /**
       * `true` to disable the input and its toggle.
       * @default false
       */
      disabled?: boolean;
      /** `true` to use the inline version. */
      inline?: boolean;
      /**
       * `true` to use the light version.
       * @deprecated Use `Layer` to place it on a different background.
       */
      light?: boolean;
      /**
       * The toggle button's tooltip while the password shows.
       * @default 'Hide password'
       */
      hidePasswordLabel?: string;
      /**
       * The toggle button's tooltip while the password is hidden.
       * @default 'Show password'
       */
      showPasswordLabel?: string;
      /**
       * Where the toggle button's tooltip opens.
       * @default 'bottom'
       */
      tooltipPosition?: 'top' | 'right' | 'bottom' | 'left';
      /**
       * How the toggle button's tooltip aligns to it.
       * @default 'end'
       */
      tooltipAlignment?: 'start' | 'center' | 'end';
      /**
       * Called with the click event when the toggle button shows or hides the
       * password.
       */
      onTogglePasswordVisibility?: (event: MouseEvent) => void;
      /**
       * Set by FluidTextInput and FluidPasswordInput, as Carbon React's
       * `FormContext`: the fluid style, with the invalid or warning text
       * inside the field.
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
  } & FieldValidationBlocks &
    FieldHelperBlocks;
}

export default class PasswordInput extends Component<PasswordInputSignature> {
  #defaultValue = this.args.defaultValue ?? '';

  @tracked internalValue = this.#defaultValue;

  // `@type`, until the button switches it.
  type = new ArgState(() => this.args.type ?? 'password');

  guid = guidFor(this);

  defaultText = textDefaults(this, 'password-input', {
    'hide-password-label': 'Hide password',
    'show-password-label': 'Show password',
  });

  get value() {
    return this.args.value ?? this.internalValue;
  }

  // Ember 7 writes a `value=""` attribute for an empty initial value; bind
  // `undefined` instead so the input renders like Carbon React (no attribute).
  get boundValue() {
    return this.value === '' ? undefined : this.value;
  }

  get id() {
    return this.args.id ?? `password-input-${this.guid}`;
  }

  get passwordVisible() {
    return this.type.value === 'text';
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

  get hidePasswordLabel() {
    return (
      this.args.hidePasswordLabel ?? this.defaultText('hide-password-label')
    );
  }

  get showPasswordLabel() {
    return (
      this.args.showPasswordLabel ?? this.defaultText('show-password-label')
    );
  }

  get toggleLabel() {
    return this.passwordVisible
      ? this.hidePasswordLabel
      : this.showPasswordLabel;
  }

  get tooltipPosition() {
    return this.args.tooltipPosition ?? 'bottom';
  }

  get tooltipAlignment() {
    return this.args.tooltipAlignment ?? 'end';
  }

  // Carbon's old tooltip classes, which Carbon React still puts on it.
  get toggleClasses() {
    return `cds--tooltip--${this.tooltipPosition} cds--tooltip--align-${this.tooltipAlignment}`;
  }

  get tooltipAlign(): NewPopoverAlignment {
    const position = this.tooltipPosition;
    const alignment = this.tooltipAlignment;

    if (position === 'top' || position === 'bottom') {
      return alignment === 'center' ? position : `${position}-${alignment}`;
    }

    return position;
  }

  updateValue = (event: Event) => {
    this.internalValue = (event.target as HTMLInputElement).value;
  };

  reset = () => {
    this.internalValue = this.#defaultValue;

    return this.value;
  };

  toggleVisibility = (event: MouseEvent) => {
    this.type.value = this.passwordVisible ? 'password' : 'text';
    this.args.onTogglePasswordVisibility?.(event);
  };

  <template>
    <div
      class="cds--form-item cds--text-input-wrapper cds--password-input-wrapper
        {{if this.field.readOnly 'cds--text-input-wrapper--readonly'}}
        {{if @light 'cds--text-input-wrapper--light'}}
        {{if @inline 'cds--text-input-wrapper--inline'}}
        {{if
          (and @inline this.isInvalid)
          'cds--text-input-wrapper--inline--invalid'
        }}
        {{if @isFluid 'cds--text-input--fluid'}}"
    >
      <LabelHelperWrapper @inline={{@inline}}>
        {{~#if (or (has-block "labelText") @labelText)~}}
          <label
            for={{this.id}}
            class="cds--label
              {{if @hideLabel 'cds--visually-hidden'}}
              {{if @disabled 'cds--label--disabled'}}
              {{if this.field.readOnly 'cds--label--readonly'}}
              {{if @inline 'cds--label--inline'}}
              {{if (and @inline @size) (concat 'cds--label--inline--' @size)}}"
          >
            {{~#if (has-block "labelText")~}}
              {{yield to="labelText"}}
            {{~else~}}
              {{@labelText}}
            {{~/if~}}
          </label>
        {{~/if~}}
      </LabelHelperWrapper>
      <div
        class="cds--text-input__field-outer-wrapper
          {{if @inline 'cds--text-input__field-outer-wrapper--inline'}}"
      >
        <div
          class="cds--text-input__field-wrapper
            {{if this.isWarn 'cds--text-input__field-wrapper--warning'}}
            {{if @size (concat 'cds--layout--size-' @size)}}"
          data-invalid={{if this.isInvalid "true"}}
        >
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
          <input
            aria-describedby={{this.describedBy (has-block "helperText")}}
            aria-errormessage={{if this.isInvalid this.field.invalidId}}
            disabled={{@disabled}}
            readonly={{this.field.readOnly}}
            ...attributes
            {{describedBy (this.describedBy (has-block "helperText"))}}
            id={{this.id}}
            type={{this.type.value}}
            class="cds--text-input cds--password-input
              {{if @size (concat 'cds--text-input--' @size)}}
              {{if @light 'cds--text-input--light'}}
              {{if this.isInvalid 'cds--text-input--invalid'}}
              {{if this.isWarn 'cds--text-input--warning'}}"
            aria-invalid={{if this.isInvalid "true"}}
            data-invalid={{if this.isInvalid "true"}}
            data-toggle-password-visibility={{if
              this.passwordVisible
              "false"
              "true"
            }}
            value={{this.boundValue}}
            {{controlledValue @value}}
            {{formReset this.reset}}
            {{on "input" this.updateValue}}
          />
          {{#if @isFluid}}
            <hr class="cds--text-input__divider" />
          {{/if}}
          <Tooltip
            @label={{this.toggleLabel}}
            @align={{this.tooltipAlign}}
            class="cds--toggle-password-tooltip cds--icon-tooltip"
            as |trigger|
          >
            <button
              type="button"
              class="cds--text-input--password__visibility__toggle cds--btn cds--tooltip__trigger cds--tooltip--a11y
                {{this.toggleClasses}}"
              disabled={{@disabled}}
              {{on "click" this.toggleVisibility}}
              {{trigger}}
            >
              {{#if this.passwordVisible}}
                <ViewOff @size="16" @svgClass="cds--icon-visibility-off" />
              {{else}}
                <View @size="16" @svgClass="cds--icon-visibility-on" />
              {{/if}}
            </button>
          </Tooltip>
          {{#if (and @isFluid (not @inline))}}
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
          {{/if}}
        </div>
        {{#unless (or @isFluid @inline)}}
          <FieldMessage
            @field={{this.field}}
            @hasHelper={{or (has-block "helperText") @helperText}}
            @disabled={{@disabled}}
            @plainHelper={{true}}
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
          @disabled={{@disabled}}
          @plainHelper={{true}}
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
