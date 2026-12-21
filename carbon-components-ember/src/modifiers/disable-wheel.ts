/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { modifier } from 'ember-modifier';

const preventWheel = (event: WheelEvent) => {
  event.preventDefault();
};

/**
 * Stops the mouse wheel changing a number input while it has focus, as Carbon
 * React's `disableWheel`.
 */
export default modifier(
  (element: HTMLInputElement, [disabled]: [disabled: boolean | undefined]) => {
    if (!disabled) {
      return;
    }

    const add = () =>
      element.addEventListener('wheel', preventWheel, { passive: false });
    const remove = () => element.removeEventListener('wheel', preventWheel);

    // Inside a shadow root, the document's activeElement is the host.
    if (
      (element.getRootNode() as Document | ShadowRoot).activeElement === element
    ) {
      add();
    }

    element.addEventListener('focus', add);
    element.addEventListener('blur', remove);

    return () => {
      element.removeEventListener('focus', add);
      element.removeEventListener('blur', remove);
      remove();
    };
  },
);
