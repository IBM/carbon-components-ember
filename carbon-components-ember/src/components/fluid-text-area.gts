/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { concat } from '@ember/helper';
import TextArea from './text-area.gts';
import type { TextAreaSignature } from './text-area.gts';
import type { TOC } from '@ember/component/template-only';

export interface FluidTextAreaSignature {
  Args: Pick<
    TextAreaSignature['Args'],
    | 'cols'
    | 'defaultValue'
    | 'disabled'
    | 'enableCounter'
    | 'helperText'
    | 'hideLabel'
    | 'id'
    | 'invalid'
    | 'invalidText'
    | 'labelText'
    | 'light'
    | 'maxCount'
    | 'onChange'
    | 'placeholder'
    | 'readOnly'
    | 'rows'
    | 'translateWithId'
    | 'value'
    | 'warn'
    | 'warnText'
  > & {
    /** Classes for the wrapper, after Carbon's `cds--text-area--fluid`. */
    className?: string;
  };
  Element: TextAreaSignature['Element'];
}

/**
 * Carbon React's FluidTextArea: a TextArea in the fluid style, its label and
 * any invalid or warning text inside the field.
 */
const FluidTextArea: TOC<FluidTextAreaSignature> = <template>
  <TextArea
    @isFluid={{true}}
    @className={{concat "cds--text-area--fluid " @className}}
    @cols={{@cols}}
    @defaultValue={{@defaultValue}}
    @disabled={{@disabled}}
    @enableCounter={{@enableCounter}}
    @helperText={{@helperText}}
    @hideLabel={{@hideLabel}}
    @id={{@id}}
    @invalid={{@invalid}}
    @invalidText={{@invalidText}}
    @labelText={{@labelText}}
    @light={{@light}}
    @maxCount={{@maxCount}}
    @onChange={{@onChange}}
    @placeholder={{@placeholder}}
    @readOnly={{@readOnly}}
    @rows={{@rows}}
    @translateWithId={{@translateWithId}}
    @value={{@value}}
    @warn={{@warn}}
    @warnText={{@warnText}}
    ...attributes
  />
</template>;

export default FluidTextArea;
