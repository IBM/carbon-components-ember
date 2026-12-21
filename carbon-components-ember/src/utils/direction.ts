/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { tracked } from '@glimmer/tracking';

let rtl: { value: boolean } | undefined;

/**
 * Whether the page reads right to left (`<html dir="rtl">`), as AI Chat's
 * `isDirectionRTL` checks; a `dir` inside the page doesn't count. A getter
 * or template reading it updates when the page's direction changes.
 */
export function isDirectionRTL(): boolean {
  if (typeof document === 'undefined') {
    return false;
  }

  if (!rtl) {
    const root = document.documentElement;
    const value = tracked(root.dir === 'rtl');

    // One observer for the whole page, never disconnected.
    new MutationObserver(() => {
      value.value = root.dir === 'rtl';
    }).observe(root, { attributeFilter: ['dir'] });
    rtl = value;
  }

  return rtl.value;
}
