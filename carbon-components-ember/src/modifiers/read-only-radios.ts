/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { modifier } from 'ember-modifier';

/**
 * Keeps the radio buttons inside a read-only element at their selection. It
 * cancels a radio button's click, which the browser also sends for the arrow
 * keys, so the browser puts the selection back and no `change` follows. Goes
 * on their parent, whose capture listener runs before a caller's `{{on}}`.
 */
export default modifier(
  (element: HTMLElement, [readOnly]: [readOnly: boolean | undefined]) => {
    if (!readOnly) {
      return;
    }

    const cancelClick = (event: MouseEvent) => {
      const { target } = event;

      if (target instanceof HTMLInputElement && target.type === 'radio') {
        event.preventDefault();
      }
    };

    element.addEventListener('click', cancelClick, true);

    return () => element.removeEventListener('click', cancelClick, true);
  },
);
