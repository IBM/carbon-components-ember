/**
 * Copyright IBM Corp. 2025, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { modifier } from 'ember-modifier';

const DRAG_THRESHOLD = 5;

/**
 * Calls `triggerCollapse(true)` as the user scrolls or drags down in the
 * element, and `triggerCollapse(false)` as they go back up, as Carbon React's
 * `useCollapsible`. It listens for the gestures, not for `scroll` events:
 * collapsing a header can remove the room to scroll, so no more would come.
 */
export default modifier(
  (
    container: HTMLElement,
    [triggerCollapse, disabled]: [
      triggerCollapse: (collapse: boolean) => void,
      disabled?: boolean,
    ],
  ) => {
    if (disabled) {
      return;
    }

    let startY: number | null = null;
    let dragging = false;

    const onPointerDown = (event: PointerEvent) => {
      startY = event.clientY;
      dragging = true;
    };

    const onPointerMove = (event: PointerEvent) => {
      if (!dragging || startY === null) {
        return;
      }

      const diffY = startY - event.clientY;

      if (diffY > DRAG_THRESHOLD) {
        triggerCollapse(true);
      } else if (diffY < -DRAG_THRESHOLD) {
        triggerCollapse(false);
      }
    };

    const onPointerUp = () => {
      dragging = false;
      startY = null;
    };

    const onWheel = (event: WheelEvent) => {
      triggerCollapse(event.deltaY > 0);
    };

    container.addEventListener('pointerdown', onPointerDown);
    container.addEventListener('pointermove', onPointerMove);
    // A press can end outside it, or the browser can take it over.
    window.addEventListener('pointerup', onPointerUp, true);
    window.addEventListener('pointercancel', onPointerUp, true);
    container.addEventListener('wheel', onWheel, { passive: true });

    return () => {
      container.removeEventListener('pointerdown', onPointerDown);
      container.removeEventListener('pointermove', onPointerMove);
      window.removeEventListener('pointerup', onPointerUp, true);
      window.removeEventListener('pointercancel', onPointerUp, true);
      container.removeEventListener('wheel', onWheel);
    };
  },
);
