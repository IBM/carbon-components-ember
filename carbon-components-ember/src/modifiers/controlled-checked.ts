/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { modifier } from 'ember-modifier';
import { changesOf, countChange } from '../utils/control-changes.ts';

// Picking a radio button unchecks the others the browser groups with it.
function groupOf(input: HTMLInputElement): HTMLInputElement[] {
  if (input.type !== 'radio' || !input.name) {
    return [input];
  }

  const root = input.getRootNode() as Document | DocumentFragment | Element;
  const sameName = root.querySelectorAll<HTMLInputElement>(
    `input[type="radio"][name="${CSS.escape(input.name)}"]`,
  );

  return [...sameName].filter((other) => other.form === input.form);
}

/**
 * Puts a checkbox or radio button back to the state it's given when the user
 * changes it and that state stays as it was, as React does with a controlled
 * `checked`. The template still binds `checked`; undefined leaves it to the
 * user.
 */
export default modifier(
  (
    input: HTMLInputElement,
    [checked]: [checked: boolean | null | undefined],
  ) => {
    if (checked !== undefined && checked !== null) {
      void changesOf(input);
      input.checked = checked;
    }

    // Without a state of its own too, for the others of its group.
    const handleChange = (event: Event) => countChange(event, groupOf(input));

    input.addEventListener('change', handleChange);

    return () => input.removeEventListener('change', handleChange);
  },
);
