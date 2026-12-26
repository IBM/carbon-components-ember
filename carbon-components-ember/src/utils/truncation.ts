/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { observeResize } from './resize-observer.ts';

/**
 * Whether `element`'s content is cut off, as by `text-overflow: ellipsis`
 * (Carbon React's `isEllipsisActive`).
 */
export function isTruncated(element: HTMLElement): boolean {
  return element.offsetWidth < element.scrollWidth;
}

/**
 * Whether `element` cuts off some of its lines, as `-webkit-line-clamp` does.
 * Firefox counts the glyphs that overhang a tight last line as overflow, so
 * less than half a line doesn't count.
 */
export function hidesLines(element: HTMLElement): boolean {
  const hidden = element.scrollHeight - element.offsetHeight;

  return (
    hidden > 0 &&
    // `normal`, which leaves room for the glyphs, has no number.
    hidden > (parseFloat(getComputedStyle(element).lineHeight) || 0) / 2
  );
}

/**
 * Calls `callback` with whether `element`'s content is cut off, once when it
 * starts observing and whenever the element resizes, in the next animation
 * frame (see `observeResize`). Returns the teardown.
 */
export function observeTruncation(
  element: HTMLElement,
  callback: (truncated: boolean) => void,
): () => void {
  return observeResize(element, () => callback(isTruncated(element)));
}

/**
 * Calls `callback` whenever what's in `element` changes, whoever renders it. A
 * clamped element keeps its size as its text grows past the last line, or
 * shrinks back, so `observeResize` doesn't tell. Returns the teardown.
 */
export function observeContent(
  element: HTMLElement,
  callback: () => void,
): () => void {
  const observer = new MutationObserver(callback);

  observer.observe(element, {
    characterData: true,
    childList: true,
    subtree: true,
  });

  return () => observer.disconnect();
}
