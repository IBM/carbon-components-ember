/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import type { DatePickerState } from '../date-picker-input.gts';

/** As Carbon React's DatePicker merges it: the picker's `invalid` wins. */
export const mergedInvalid = (
  picker: DatePickerState | undefined,
  own: boolean | undefined,
) => picker?.invalid ?? own;

/** The picker's `warn` wins too, and an invalid field isn't also a warning. */
export const mergedWarn = (
  picker: DatePickerState | undefined,
  invalid: boolean | undefined,
  own: boolean | undefined,
) => (invalid ? false : (picker?.warn ?? own));
