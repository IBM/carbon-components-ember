/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { concat } from '@ember/helper';
import Search from './search.gts';

import type { TOC } from '@ember/component/template-only';
import type { SearchSignature } from './search.gts';

export interface FluidSearchSignature {
  Args: Pick<
    SearchSignature['Args'],
    | 'autoComplete'
    | 'className'
    | 'closeButtonLabelText'
    | 'defaultValue'
    | 'disabled'
    | 'id'
    | 'onChange'
    | 'onClear'
    | 'placeholder'
    | 'type'
    | 'value'
  > & {
    /** The field's label, shown inside it. */
    labelText?: SearchSignature['Args']['labelText'];
  };
  Element: SearchSignature['Element'];
}

/** Carbon React's FluidSearch: a Search in the fluid style, for fluid forms. */
const FluidSearch: TOC<FluidSearchSignature> = <template>
  <Search
    @className={{concat "cds--search--fluid " @className}}
    @autoComplete={{@autoComplete}}
    @closeButtonLabelText={{@closeButtonLabelText}}
    @defaultValue={{@defaultValue}}
    @disabled={{@disabled}}
    @id={{@id}}
    @labelText={{@labelText}}
    @onChange={{@onChange}}
    @onClear={{@onClear}}
    @placeholder={{@placeholder}}
    @type={{@type}}
    @value={{@value}}
    ...attributes
  />
</template>;

export default FluidSearch;
