/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { afterRender } from './after-render.ts';

/**
 * Runs `callback` for a `blur` or `focusout` a component handles, once any
 * render is done, unless that removed the element: Chrome moves focus out of
 * what a render removes, before Ember destroys its component. As in React,
 * a component that's going away then changes and reports nothing.
 */
export function afterBlur(
  component: object,
  event: FocusEvent,
  callback: () => void,
) {
  const currentTarget = event.currentTarget as Element;

  afterRender(component, () => {
    if (!currentTarget.isConnected) {
      return;
    }

    // The browser clears it once the event is over, and callers read it.
    Object.defineProperty(event, 'currentTarget', {
      configurable: true,
      value: currentTarget,
    });

    try {
      callback();
    } finally {
      Reflect.deleteProperty(event, 'currentTarget');
    }
  });
}
