/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { concat } from '@ember/helper';
import Select from './select.gts';

import type { SelectSignature } from './select.gts';
import type { TOC } from '@ember/component/template-only';
import type { WithoutTextBlocks } from './-private/field.gts';

export interface FluidSelectSignature {
  Args: Pick<
    SelectSignature['Args'],
    | 'defaultValue'
    | 'disabled'
    | 'id'
    | 'invalid'
    | 'invalidText'
    | 'labelText'
    | 'readOnly'
    | 'warn'
    | 'warnText'
  > & {
    /** Classes for the wrapper, after Carbon's `cds--select--fluid`. */
    className?: string;
  };
  Blocks: WithoutTextBlocks<SelectSignature['Blocks'], 'labelText'>;
  Element: SelectSignature['Element'];
}

/**
 * Carbon React's FluidSelect: a Select in the fluid style, its label and any
 * invalid or warning text inside the field.
 */
const FluidSelect: TOC<FluidSelectSignature> = <template>
  {{#let
    (component
      Select
      isFluid=true
      className=(concat "cds--select--fluid " @className)
      defaultValue=@defaultValue
      disabled=@disabled
      id=@id
      invalid=@invalid
      invalidText=@invalidText
      labelText=@labelText
      readOnly=@readOnly
      warn=@warn
      warnText=@warnText
    )
    as |FluidSelect|
  ~}}
    {{#if (has-block "decorator")~}}
      <FluidSelect ...attributes>
        <:default as |SelectItem|>{{yield SelectItem}}</:default>
        <:decorator as |AILabel|>{{yield AILabel to="decorator"}}</:decorator>
      </FluidSelect>
    {{~else~}}
      <FluidSelect ...attributes as |SelectItem|>{{yield
          SelectItem
        }}</FluidSelect>
    {{~/if}}
  {{~/let}}
</template>;

export default FluidSelect;
