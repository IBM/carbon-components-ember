/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Form from './form.gts';
import type { FormSignature } from './form.gts';
import type { TOC } from '@ember/component/template-only';

export interface FluidFormSignature {
  Blocks: FormSignature['Blocks'];
  Element: FormSignature['Element'];
}

/**
 * Carbon React's FluidForm: a Form in the fluid style. Fill it with the
 * fluid components, such as `FluidTextInput` and `FluidSelect`: Ember has no
 * context to make the others fluid, as Carbon React's FluidForm does.
 */
const FluidForm: TOC<FluidFormSignature> = <template>
  <Form class="cds--form--fluid" ...attributes>{{yield}}</Form>
</template>;

export default FluidForm;
