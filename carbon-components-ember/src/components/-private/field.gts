/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { followTextDirection } from './text-direction.ts';

import type { TOC } from '@ember/component/template-only';

export interface FieldState {
  disabled: boolean;
  readOnly: boolean;
  invalid: boolean;
  warn: boolean;
  invalidId: string;
  warnId: string;
  helperId: string;
}

/**
 * A form control's state, as Carbon React's `useNormalizedInputProps`
 * works it out: a disabled control isn't read-only, neither is invalid or
 * warning, and invalid wins over warn. The ids are for the texts
 * `FieldMessage` renders, which the control's `aria-*` attributes point at.
 */
export function fieldState(
  id: string,
  {
    disabled = false,
    readOnly = false,
    invalid = false,
    warn = false,
  }: {
    disabled?: boolean;
    readOnly?: boolean;
    invalid?: boolean;
    warn?: boolean;
  },
): FieldState {
  return {
    disabled,
    readOnly: readOnly && !disabled,
    invalid: !readOnly && !disabled && invalid,
    warn: !readOnly && !disabled && !invalid && warn,
    invalidId: `${id}-error-msg`,
    warnId: `${id}-warn-msg`,
    helperId: `${id}-helper-text`,
  };
}

/** The args that put a form control in an invalid or warning state. */
export interface FieldValidationArgs {
  /**
   * Specify whether the control is currently invalid.
   * @default false
   */
  invalid?: boolean;
  /** Provide the text that is displayed when the control is in an invalid state. */
  invalidText?: string;
  /**
   * Specify whether the control is currently in warning state.
   * @default false
   */
  warn?: boolean;
  /** Provide the text that is displayed when the control is in warning state. */
  warnText?: string;
}

/**
 * The blocks that take the place of `@invalidText` and `@warnText`, for text
 * with markup in it.
 */
export interface FieldValidationBlocks {
  /**
   * The text of the invalid state, in place of `@invalidText`, when it's more
   * than plain text, such as one with a link.
   */
  invalidText: [];
  /**
   * The text of the warning state, in place of `@warnText`, when it's more
   * than plain text, such as one with a link.
   */
  warnText: [];
}

/** The block that takes the place of `@helperText`. */
export interface FieldHelperBlocks {
  /**
   * The helper text, in place of `@helperText`, when it's more than plain
   * text, such as one with a link.
   */
  helperText: [];
}

/**
 * A field's blocks without the ones for its texts, and `Label`, the one for its
 * label, for the fluid fields, which don't pass those on.
 */
export type WithoutTextBlocks<
  Blocks,
  Label extends keyof Blocks = never,
> = Omit<Blocks, keyof FieldValidationBlocks | keyof FieldHelperBlocks | Label>;

/** The args for a form control's helper text and read-only state. */
export interface FieldHelperArgs {
  /**
   * Provide text that is used alongside the control label for additional
   * help.
   */
  helperText?: string;
  /**
   * Whether the control can be read and focused, but not changed.
   * @default false
   */
  readOnly?: boolean;
}

/** The args for a form control's label. */
export interface FieldLabelArgs {
  /** The label's text, shown with the control and read by assistive technology. */
  labelText?: string;
  /**
   * Specify whether you want the label (`@labelText`, or a list box's
   * `@titleText`) to be visually hidden. Assistive technology still reads it.
   * @default false
   */
  hideLabel?: boolean;
}

/** The block that takes the place of `@labelText`. */
export interface FieldLabelBlocks {
  /**
   * The label, in place of `@labelText`, when it's more than plain text, such
   * as one with a required marker.
   */
  labelText: [];
}

/** The block that takes the place of a list box's `@titleText`. */
export interface FieldTitleBlocks {
  /**
   * The label, in place of `@titleText`, when it's more than plain text, such
   * as one with a required marker.
   */
  titleText: [];
}

/** The block that takes the place of a group's `@legendText`. */
export interface FieldLegendBlocks {
  /**
   * The legend, in place of `@legendText`, when it's more than plain text, such
   * as one with a required marker. An AI label goes in `<:decorator>`, where
   * the group has one, so the group's name leaves it out.
   */
  legendText: [];
}

export interface FieldMessageSignature {
  Args: {
    field: FieldState;
    /** Whether there's a helper text. The text itself will do. */
    hasHelper?: boolean | string;
    /** Greys out the helper text. */
    disabled?: boolean;
    /** The invalid or warning text's role, as TextArea's `alert`. */
    role?: string;
    /** A plain helper text, without `dir`, as PasswordInput's in React. */
    plainHelper?: boolean;
    /**
     * Wraps the text in Carbon React's inline `label-helper-wrapper` div,
     * which is there even when empty, and classes the helper text.
     */
    inline?: boolean;
  };
  Blocks: FieldValidationBlocks & FieldHelperBlocks;
}

/**
 * The invalid or warning text, or else the helper text, each with its id
 * from `fieldState`, as Carbon React's `Text` divs.
 */
// eslint-disable-next-line ember/template-require-splattributes -- one of three texts; the control takes the attributes
export const FieldMessage: TOC<FieldMessageSignature> = <template>
  {{~#let (element (if @inline "div" "")) as |Wrapper|~}}
    <Wrapper class="cds--text-input__label-helper-wrapper">
      {{~#if @field.invalid~}}
        <div
          class="cds--form-requirement"
          id={{@field.invalidId}}
          role={{@role}}
          dir="auto"
          {{followTextDirection}}
        >{{yield to="invalidText"}}</div>
      {{~else if @field.warn~}}
        <div
          class="cds--form-requirement"
          id={{@field.warnId}}
          role={{@role}}
          dir="auto"
          {{followTextDirection}}
        >{{yield to="warnText"}}</div>
      {{~else if @hasHelper~}}
        <div
          id={{@field.helperId}}
          class="cds--form__helper-text
            {{if @disabled 'cds--form__helper-text--disabled'}}
            {{if @inline 'cds--form__helper-text--inline'}}"
          dir={{unless @plainHelper "auto"}}
          {{followTextDirection}}
        >{{yield to="helperText"}}</div>
      {{~/if~}}
    </Wrapper>
  {{~/let~}}
</template>;

export interface LabelHelperWrapperSignature {
  Args: {
    /** Wraps the content in Carbon React's inline `label-helper-wrapper` div. */
    inline?: boolean;
  };
  Blocks: { default: [] };
}

// eslint-disable-next-line ember/template-require-splattributes -- Carbon React's wrapper takes no props
export const LabelHelperWrapper: TOC<LabelHelperWrapperSignature> = <template>
  {{~#if @inline~}}
    <div class="cds--text-input__label-helper-wrapper">{{yield}}</div>
  {{~else~}}
    {{yield}}
  {{~/if~}}
</template>;
