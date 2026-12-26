/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { modifier } from 'ember-modifier';
import { changesOf, countChange } from '../utils/control-changes.ts';
import { textFor } from '../utils/text-for.ts';

/**
 * Puts a text field back to the value it's given when the user types and that
 * value stays as it was, as React does with a controlled `value`. The
 * template still binds `value`; undefined leaves the field to the user.
 */
export default modifier(
  (
    control: HTMLInputElement | HTMLTextAreaElement,
    [value]: [value: string | number | null | undefined],
  ) => {
    if (value === undefined || value === null) {
      return;
    }

    void changesOf(control);

    const text = textFor(value, control.value);

    // Setting the text it has would move the caret.
    if (control.value !== text) {
      control.value = text;
    }

    // Text that isn't a number yet, such as the minus sign of one, stays.
    const handleInput = (event: Event) => {
      if (!control.validity.badInput) {
        countChange(event);
      }
    };

    control.addEventListener('input', handleInput);

    return () => control.removeEventListener('input', handleInput);
  },
);
