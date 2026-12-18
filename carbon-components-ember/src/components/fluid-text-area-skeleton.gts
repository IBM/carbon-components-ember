/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import type { TOC } from '@ember/component/template-only';

export interface FluidTextAreaSkeletonSignature {
  Element: HTMLDivElement;
}

/** A loading placeholder for a `FluidTextArea`. */
const FluidTextAreaSkeleton: TOC<FluidTextAreaSkeletonSignature> = <template>
  <div class="cds--form-item cds--text-area--fluid__skeleton" ...attributes>
    <span class="cds--label cds--skeleton"></span>
    <div class="cds--skeleton cds--text-area"></div>
  </div>
</template>;

export default FluidTextAreaSkeleton;
