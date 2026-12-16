/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import PasswordInput from './password-input.gts';
import type { PasswordInputSignature } from './password-input.gts';
import type { TOC } from '@ember/component/template-only';

export interface FluidPasswordInputSignature {
  Args: Pick<
    PasswordInputSignature['Args'],
    | 'defaultValue'
    | 'disabled'
    | 'hidePasswordLabel'
    | 'id'
    | 'invalid'
    | 'invalidText'
    | 'labelText'
    | 'onChange'
    | 'onTogglePasswordVisibility'
    | 'placeholder'
    | 'readOnly'
    | 'showPasswordLabel'
    | 'value'
    | 'warn'
    | 'warnText'
  > & {
    /** Classes for the `<input>`, as Carbon React's `className`. */
    className?: string;
  };
  Blocks: PasswordInputSignature['Blocks'];
  Element: PasswordInputSignature['Element'];
}

/**
 * Carbon React's FluidPasswordInput: a PasswordInput in the fluid style, its
 * label and any invalid or warning text inside the field.
 */
const FluidPasswordInput: TOC<FluidPasswordInputSignature> = <template>
  {{#let
    (component
      PasswordInput
      isFluid=true
      defaultValue=@defaultValue
      disabled=@disabled
      hidePasswordLabel=@hidePasswordLabel
      id=@id
      invalid=@invalid
      invalidText=@invalidText
      labelText=@labelText
      onChange=@onChange
      onTogglePasswordVisibility=@onTogglePasswordVisibility
      placeholder=@placeholder
      readOnly=@readOnly
      showPasswordLabel=@showPasswordLabel
      value=@value
      warn=@warn
      warnText=@warnText
    )
    as |Input|
  }}
    {{! As Carbon React's: the fluid class on the input. }}
    {{#if (has-block "labelText")~}}
      <Input class="cds--text-input--fluid {{@className}}" ...attributes>
        <:labelText>{{yield to="labelText"}}</:labelText>
      </Input>
    {{~else~}}
      <Input class="cds--text-input--fluid {{@className}}" ...attributes />
    {{~/if}}
  {{/let}}
</template>;

export default FluidPasswordInput;
