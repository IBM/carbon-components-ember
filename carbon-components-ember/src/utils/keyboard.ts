/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

/** Whether `event` is Enter or Space, the keys that activate a control. */
export function isActivationKey(event: KeyboardEvent): boolean {
  return event.key === 'Enter' || event.key === ' ';
}

/**
 * Keeps a key a component used from what's around it: stops it, and prevents
 * an Escape too, so a Modal's `<dialog>` gets no `cancel` for it.
 */
export function stopKey(event: KeyboardEvent): void {
  event.stopPropagation();

  if (event.key === 'Escape') {
    event.preventDefault();
  }
}
