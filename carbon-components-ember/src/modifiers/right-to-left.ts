/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { modifier } from 'ember-modifier';
import { afterRender } from '../utils/after-render.ts';

/**
 * Calls `onRightToLeft` once the element renders, if it's laid out right to
 * left: by a `dir` on the page, as Carbon React reads `document.dir` when a
 * component mounts, on any element around it, or on the element itself.
 */
export default modifier((element: HTMLElement, [onRightToLeft]: [() => void]) =>
  afterRender(element, () => {
    if (getComputedStyle(element).direction === 'rtl') {
      onRightToLeft();
    }
  }),
);
