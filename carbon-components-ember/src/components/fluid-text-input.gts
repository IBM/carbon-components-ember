/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { concat } from '@ember/helper';
import PasswordInput from './password-input.gts';
import TextInput from './text-input.gts';

import type { TextInputSignature } from './text-input.gts';
import type { TOC } from '@ember/component/template-only';
import type {
  FieldValidationArgs,
  FieldHelperArgs,
  FieldLabelArgs,
} from './-private/field.gts';

export interface FluidTextInputSignature {
  Args: FieldValidationArgs &
    Pick<FieldHelperArgs, 'readOnly'> &
    Pick<FieldLabelArgs, 'labelText'> & {
      /**
       * Classes for the wrapper, or for the `<input>` with `@isPassword`, as
       * Carbon React's `className`.
       */
      className?: string;
      /** The `id` of the `<input>`. Defaults to a generated one. */
      id?: string;
      /** The value. The field goes back to it unless your `input` listener updates it. */
      value?: string;
      /** The initial value, when it isn't controlled by `@value`. */
      defaultValue?: string;
      /** `true` to disable the input. */
      disabled?: boolean;
      /**
       * Shows the count against `@maxCount`, and stops typing at it. Not with
       * `@isPassword`.
       */
      enableCounter?: boolean;
      /**
       * The most characters, announced as the value nears it. Not with
       * `@isPassword`.
       */
      maxCount?: number;
      /** `true` to render a password input, with its show and hide toggle. */
      isPassword?: boolean;
      /**
       * With `@isPassword`, the toggle button's tooltip while the password is
       * hidden.
       * @default 'Show password'
       */
      showPasswordLabel?: string;
      /**
       * With `@isPassword`, the toggle button's tooltip while the password
       * shows.
       * @default 'Hide password'
       */
      hidePasswordLabel?: string;
      /**
       * With `@isPassword`, called with the click event when the toggle button
       * shows or hides the password.
       */
      onTogglePasswordVisibility?: (event: MouseEvent) => void;
      /**
       * Returns the text for each message: what the counter announces, or
       * `undefined` for the app's translation (`carbon.i18n`), else Carbon's
       * English.
       */
      translateWithId?: TextInputSignature['Args']['translateWithId'];
    };
  Blocks: {
    /**
     * The label, in place of `@labelText`, when it's more than plain text,
     * such as formatted text or a required marker.
     */
    labelText: [];
  };
  Element: TextInputSignature['Element'];
}

/**
 * Carbon React's FluidTextInput: a TextInput in the fluid style, or with
 * `@isPassword` a PasswordInput.
 */
const FluidTextInput: TOC<FluidTextInputSignature> = <template>
  {{#if @isPassword}}
    {{#let
      (component
        PasswordInput
        isFluid=true
        id=@id
        labelText=@labelText
        value=@value
        defaultValue=@defaultValue
        disabled=@disabled
        readOnly=@readOnly
        invalid=@invalid
        invalidText=@invalidText
        warn=@warn
        warnText=@warnText
        showPasswordLabel=@showPasswordLabel
        hidePasswordLabel=@hidePasswordLabel
        onTogglePasswordVisibility=@onTogglePasswordVisibility
      )
      as |Input|
    }}
      {{! As Carbon React's: without the class FluidPasswordInput adds. }}
      {{#if (has-block "labelText")~}}
        <Input class={{@className}} ...attributes>
          <:labelText>{{yield to="labelText"}}</:labelText>
        </Input>
      {{~else~}}
        <Input class={{@className}} ...attributes />
      {{~/if}}
    {{/let}}
  {{else}}
    {{#let
      (component
        TextInput
        isFluid=true
        className=(concat "cds--text-input--fluid " @className)
        id=@id
        labelText=@labelText
        value=@value
        defaultValue=@defaultValue
        disabled=@disabled
        readOnly=@readOnly
        invalid=@invalid
        invalidText=@invalidText
        warn=@warn
        warnText=@warnText
        enableCounter=@enableCounter
        maxCount=@maxCount
        translateWithId=@translateWithId
      )
      as |Input|
    }}
      {{#if (has-block "labelText")~}}
        <Input ...attributes>
          <:labelText>{{yield to="labelText"}}</:labelText>
        </Input>
      {{~else~}}
        <Input ...attributes />
      {{~/if}}
    {{/let}}
  {{/if}}
</template>;

export default FluidTextInput;
