/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { tracked } from '@glimmer/tracking';

const counts = new WeakMap<EventTarget, { value: number }>();

function countOf(control: EventTarget) {
  let count = counts.get(control);

  if (!count) {
    count = tracked(0);
    counts.set(control, count);
  }

  return count;
}

/**
 * How many changes `countChange` has counted for a native control. A modifier
 * that reads it runs again after each one, in the same render as what the
 * change set, so it can put the control back if that set nothing.
 */
export function changesOf(control: EventTarget): number {
  return countOf(control).value;
}

/**
 * Counts a change to the event's control, or to `controls`, once every
 * listener has heard it, an ancestor's included. A render before that would
 * show them the old value.
 */
export function countChange(
  event: Event,
  controls: EventTarget[] = [event.currentTarget!],
): void {
  // The window, or the shadow root an event stays inside.
  const last = event.composedPath().at(-1);

  const finish = () => {
    cancelAnimationFrame(frame);
    last?.removeEventListener(event.type, hear);
    controls.forEach((control) => countOf(control).value++);
  };

  const hear = (heard: Event) => {
    if (heard === event) {
      finish();
    }
  };

  last?.addEventListener(event.type, hear);

  // A listener that stops the event keeps it from getting there.
  const frame = requestAnimationFrame(finish);
}
