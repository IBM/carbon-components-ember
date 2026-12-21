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
import { textDefaults } from '../utils/translator.ts';

import type Owner from '@ember/owner';
import type { NewPopoverAlignment } from './popover.gts';
import type {
  FieldValidationArgs,
  FieldHelperArgs,
  FieldLabelArgs,
} from './-private/field.gts';

export interface PasswordInputSignature {
  Args: FieldValidationArgs &
    FieldHelperArgs &
    FieldLabelArgs & {
      id?: string;
      value?: string;
      defaultValue?: string;
      type?: 'password' | 'text';
      size?: 'xs' | 'sm' | 'md' | 'lg';
      disabled?: boolean;
      inline?: boolean;
      light?: boolean;
      hidePasswordLabel?: string;
      showPasswordLabel?: string;
      tooltipPosition?: 'top' | 'right' | 'bottom' | 'left';
      tooltipAlignment?: 'start' | 'center' | 'end';
      onTogglePasswordVisibility?: (event: MouseEvent) => void;
      /**
       * @internal Set by FluidTextInput, as Carbon React's `FormContext`: the
       * fluid style, with the invalid or warning text inside the field.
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
  };
}

export default class PasswordInput extends Component<PasswordInputSignature> {
  @tracked internalValue: string;
  @tracked passwordVisible: boolean;

  guid = guidFor(this);

  defaultText = textDefaults(this, 'password-input', {
    'hide-password-label': 'Hide password',
    'show-password-label': 'Show password',
  });

  constructor(owner: Owner, args: PasswordInputSignature['Args']) {
    super(owner, args);
    this.internalValue = args.defaultValue ?? '';
    this.passwordVisible = (args.type ?? 'password') === 'text';
  }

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

  get inputType() {
    return this.passwordVisible ? 'text' : 'password';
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
  get describedBy() {
    if (this.isInvalid) {
      return this.field.invalidId;
    }

    if (this.isWarn) {
      return this.field.warnId;
    }

    return this.args.helperText ? this.field.helperId : undefined;
  }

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

  toggleVisibility = (event: MouseEvent) => {
    this.passwordVisible = !this.passwordVisible;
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
            aria-describedby={{this.describedBy}}
            aria-errormessage={{if this.isInvalid this.field.invalidId}}
            disabled={{@disabled}}
            readonly={{this.field.readOnly}}
            ...attributes
            id={{this.id}}
            type={{this.inputType}}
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
            <FieldMessage
              @field={{this.field}}
              @invalidText={{@invalidText}}
              @warnText={{@warnText}}
            />
          {{/if}}
        </div>
        {{#unless (or @isFluid @inline)}}
          <FieldMessage
            @field={{this.field}}
            @invalidText={{@invalidText}}
            @warnText={{@warnText}}
            @helperText={{@helperText}}
            @disabled={{@disabled}}
            @plainHelper={{true}}
          />
        {{/unless}}
      </div>
      {{#if (and @inline (not @isFluid))}}
        <FieldMessage
          @field={{this.field}}
          @invalidText={{@invalidText}}
          @warnText={{@warnText}}
          @helperText={{@helperText}}
          @disabled={{@disabled}}
          @plainHelper={{true}}
          @inline={{true}}
        />
      {{/if}}
    </div>
  </template>
}
