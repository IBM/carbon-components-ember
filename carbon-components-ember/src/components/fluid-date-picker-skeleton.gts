/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Calendar from './icons/calendar.ts';

import type { TOC } from '@ember/component/template-only';

export interface FluidDatePickerSkeletonSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * The variant of the DatePicker the skeleton mimics.
     * @default 'single'
     */
    datePickerType?: 'simple' | 'single' | 'range';
  };
}

/** A loading placeholder for a `FluidDatePicker`. */
const FluidDatePickerSkeleton: TOC<FluidDatePickerSkeletonSignature> =
  <template>
    <div
      class="cds--form-item cds--date-picker--fluid__skeleton
        {{if
          (isRange @datePickerType)
          'cds--date-picker--fluid__skeleton--range'
        }}"
      ...attributes
    >
      <div class="cds--date-picker--fluid__skeleton--container">
        <span class="cds--label cds--skeleton"></span>
        <div class="cds--skeleton cds--text-input"></div>
        {{#unless (isSimple @datePickerType)}}
          <Calendar @size="16" @svgClass="cds--date-picker__icon" />
        {{/unless}}
      </div>
      {{#if (isRange @datePickerType)}}
        <div class="cds--date-picker--fluid__skeleton--container">
          <span class="cds--label cds--skeleton"></span>
          <div class="cds--skeleton cds--text-input"></div>
          <Calendar @size="16" @svgClass="cds--date-picker__icon" />
        </div>
      {{/if}}
    </div>
  </template>;

function isRange(type: string | undefined) {
  return type === 'range';
}

function isSimple(type: string | undefined) {
  return type === 'simple';
}

export default FluidDatePickerSkeleton;
