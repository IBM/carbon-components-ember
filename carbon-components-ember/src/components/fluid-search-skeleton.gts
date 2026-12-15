/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import FluidTextInputSkeleton from './fluid-text-input-skeleton.gts';

import type { TOC } from '@ember/component/template-only';
import type { FluidTextInputSkeletonSignature } from './fluid-text-input-skeleton.gts';

export interface FluidSearchSkeletonSignature {
  Element: FluidTextInputSkeletonSignature['Element'];
}

/**
 * A loading placeholder for a `FluidSearch`. Carbon React renders the same
 * markup as its `FluidTextInputSkeleton`.
 */
const FluidSearchSkeleton: TOC<FluidSearchSkeletonSignature> = <template>
  <FluidTextInputSkeleton ...attributes />
</template>;

export default FluidSearchSkeleton;
