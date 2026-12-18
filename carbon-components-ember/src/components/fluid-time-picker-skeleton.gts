/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import FluidSelectSkeleton from './fluid-select-skeleton.gts';
import FluidTextInputSkeleton from './fluid-text-input-skeleton.gts';

import type { TOC } from '@ember/component/template-only';

export interface FluidTimePickerSkeletonSignature {
  Args: {
    /** Show one select beside the field instead of two. */
    isOnlyTwo?: boolean;
  };
  Element: HTMLDivElement;
}

/** A loading placeholder for a `FluidTimePicker`. */
const FluidTimePickerSkeleton: TOC<FluidTimePickerSkeletonSignature> =
  <template>
    <div
      class="cds--time-picker--fluid--skeleton
        {{if @isOnlyTwo 'cds--time-picker--equal-width'}}"
      ...attributes
    >
      <FluidTextInputSkeleton />
      <FluidSelectSkeleton />
      {{#unless @isOnlyTwo}}
        <FluidSelectSkeleton />
      {{/unless}}
    </div>
  </template>;

export default FluidTimePickerSkeleton;
