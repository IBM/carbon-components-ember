/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { concat } from '@ember/helper';
import NumberInput from './number-input.gts';

import type { NumberInputSignature } from './number-input.gts';
import type { TOC } from '@ember/component/template-only';

export interface FluidNumberInputSignature {
  Args: Pick<
    NumberInputSignature['Args'],
    | 'allowEmpty'
    | 'defaultValue'
    | 'disableWheel'
    | 'disabled'
    | 'formatOptions'
    | 'iconDescription'
    | 'id'
    | 'invalid'
    | 'invalidText'
    | 'label'
    | 'locale'
    | 'max'
    | 'min'
    | 'onChange'
    | 'onClick'
    | 'readOnly'
    | 'step'
    | 'translateWithId'
    | 'type'
    | 'validate'
    | 'value'
    | 'warn'
    | 'warnText'
  > & {
    /** Classes for the wrapper, after Carbon's `cds--number-input--fluid`. */
    className?: string;
  };
  Element: NumberInputSignature['Element'];
}

/**
 * Carbon React's FluidNumberInput: a NumberInput in the fluid style, its
 * label inside the field.
 */
const FluidNumberInput: TOC<FluidNumberInputSignature> = <template>
  <NumberInput
    @isFluid={{true}}
    @className={{concat "cds--number-input--fluid " @className}}
    @allowEmpty={{@allowEmpty}}
    @defaultValue={{@defaultValue}}
    @disableWheel={{@disableWheel}}
    @disabled={{@disabled}}
    @formatOptions={{@formatOptions}}
    @iconDescription={{@iconDescription}}
    @id={{@id}}
    @invalid={{@invalid}}
    @invalidText={{@invalidText}}
    @label={{@label}}
    @locale={{@locale}}
    @max={{@max}}
    @min={{@min}}
    @onChange={{@onChange}}
    @onClick={{@onClick}}
    @readOnly={{@readOnly}}
    @step={{@step}}
    @translateWithId={{@translateWithId}}
    @type={{@type}}
    @validate={{@validate}}
    @value={{@value}}
    @warn={{@warn}}
    @warnText={{@warnText}}
    ...attributes
  />
</template>;

export default FluidNumberInput;
