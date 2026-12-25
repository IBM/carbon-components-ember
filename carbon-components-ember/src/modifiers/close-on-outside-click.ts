/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { modifier } from 'ember-modifier';

export interface CloseOnOutsideClickOptions {
  /**
   * Listen for the click during the capture phase instead of the bubble
   * phase. Defaults to `false`.
   */
  capture?: boolean;
  /**
   * Also invoke the callback when the window loses focus entirely (e.g. the
   * user switches to another application or browser tab).
   */
  onWindowBlur?: boolean;
  /**
   * Counts other nodes as inside too, such as content rendered elsewhere:
   * asked about the node clicked and each one around it.
   */
  inside?: (node: Node) => boolean;
}

/**
 * Invokes `onOutsideClick` when a click both starts and ends outside the
 * modified element, and (optionally) when the window loses focus.
 */
export default modifier(
  (
    element: HTMLElement,
    [onOutsideClick]: [(event?: MouseEvent) => void],
    {
      capture = false,
      onWindowBlur = false,
      inside,
    }: CloseOnOutsideClickOptions = {},
  ) => {
    // By the event's path, as it was when it started. The document sees an
    // event from a shadow root as its host's, and Ember renders between an
    // event's listeners, which can take its target out of the page.
    const isInside = (event: Event) =>
      event
        .composedPath()
        .some(
          (node) =>
            node === element || (node instanceof Node && !!inside?.(node)),
        );
    // A drag from inside to outside (selecting text) fires its click on a
    // common ancestor, outside the element. Keyboard and programmatic clicks
    // (`detail` 0) have no press of their own, so they always count.
    let pressedInside = false;

    const handlePointerDown = (event: PointerEvent) => {
      pressedInside = isInside(event);
    };

    const handleClick = (event: MouseEvent) => {
      const dragged = pressedInside && event.detail > 0;

      if (!dragged && !isInside(event)) {
        onOutsideClick(event);
      }
    };

    const handleWindowBlur = () => onOutsideClick();

    document.addEventListener('pointerdown', handlePointerDown, true);
    document.addEventListener('click', handleClick, capture);

    if (onWindowBlur) {
      window.addEventListener('blur', handleWindowBlur);
    }

    return () => {
      document.removeEventListener('pointerdown', handlePointerDown, true);
      document.removeEventListener('click', handleClick, capture);

      if (onWindowBlur) {
        window.removeEventListener('blur', handleWindowBlur);
      }
    };
  },
);
