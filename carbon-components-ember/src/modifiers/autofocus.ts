/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { modifier } from 'ember-modifier';

/**
 * Focuses the element once it renders, if `enabled`. Browsers honour the
 * `autofocus` attribute only while the page loads.
 */
export default modifier(
  (element: HTMLElement, [enabled]: [enabled: boolean | undefined]) => {
    if (!enabled) {
      return;
    }

    const frame = requestAnimationFrame(() => element.focus());

    return () => cancelAnimationFrame(frame);
  },
);
