/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import type { TOC } from '@ember/component/template-only';

export interface PreviewDatePickerSkeletonSignature {
  Element: HTMLDivElement;
  Args: {
    /** Classes for the date picker inside the form item, as Carbon React's `className`. */
    className?: string;
    /**
     * Shows two inputs, for a date range.
     * @default false
     */
    range?: boolean;
  };
}

const SINGLE = [1];
const RANGE = [1, 2];

/** A loading placeholder for a `PreviewDatePicker`. */
const PreviewDatePickerSkeleton: TOC<PreviewDatePickerSkeletonSignature> =
  <template>
    <div class="cds--form-item" ...attributes>
      <div
        class="cds--date-picker cds--date-picker--next cds--skeleton
          {{if @range 'cds--date-picker--range' 'cds--date-picker--single'}}
          {{@className}}"
      >
        {{#each (if @range RANGE SINGLE) key="@index"}}
          <div class="cds--date-picker-container">
            <span class="cds--label cds--skeleton"></span>
            <div class="cds--date-picker__input cds--skeleton"></div>
          </div>
        {{/each}}
      </div>
    </div>
  </template>;

export default PreviewDatePickerSkeleton;
