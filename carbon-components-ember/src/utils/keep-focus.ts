/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { renderSettled } from '@ember/renderer';
import { waitForPromise } from '@ember/test-waiters';

const rootOf = (container: Element) =>
  container.getRootNode() as Document | ShadowRoot;

/** Whether the focus is in `container`, in a shadow root too. */
export function hasFocus(container: Element | undefined): boolean {
  return Boolean(
    container && container.contains(rootOf(container).activeElement),
  );
}

/**
 * Runs `action`. If the focus was in `container` and the render after it
 * removes the focused element, focuses what `target` returns, so the focus
 * doesn't drop to the page.
 */
export function keepFocus(
  container: Element | undefined,
  action: () => void,
  target: () => HTMLElement | null | undefined,
): void {
  const root = container && rootOf(container);
  const focused = hasFocus(container) ? root?.activeElement : null;

  action();

  if (!root || !focused) {
    return;
  }

  // Not `afterRender`, whose callback would run before this render.
  void waitForPromise(
    renderSettled().then(() => {
      const current = root.activeElement;

      // Not from where something else has put it since.
      if (!focused.isConnected && (!current || current === document.body)) {
        target()?.focus();
      }
    }),
  );
}
