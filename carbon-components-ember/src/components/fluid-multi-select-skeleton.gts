/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import type { TOC } from '@ember/component/template-only';

export interface FluidMultiSelectSkeletonSignature {
  Element: HTMLDivElement;
}

/** A loading placeholder for a `FluidMultiSelect`. */
const FluidMultiSelectSkeleton: TOC<FluidMultiSelectSkeletonSignature> =
  <template>
    <div class="cds--list-box__wrapper--fluid" ...attributes>
      <div class="cds--skeleton cds--list-box">
        <span class="cds--list-box__label"></span>
        <div class="cds--list-box__field"></div>
      </div>
    </div>
  </template>;

export default FluidMultiSelectSkeleton;
