/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Stack from './stack.gts';

import type { TOC } from '@ember/component/template-only';
import type { StackSignature } from './stack.gts';

export interface VStackSignature {
  Element: StackSignature['Element'];
  Args: {
    /** The element type to render the stack as. */
    as?: StackSignature['Args']['as'];
    /** The spacing between items, as `Stack` takes it. */
    gap?: StackSignature['Args']['gap'];
  };
  Blocks: {
    default: [];
  };
}

/** A `Stack` that is always vertical. */
const VStack: TOC<VStackSignature> = <template>
  <Stack @as={{@as}} @gap={{@gap}} @orientation="vertical" ...attributes>
    {{~yield~}}
  </Stack>
</template>;

export default VStack;
