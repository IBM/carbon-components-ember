/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { modifier } from 'ember-modifier';

/**
 * Calls back when what's in the element is added, removed or moved. A keyed
 * `{{#each}}` does that without rendering what's around it, or what it moves,
 * so nothing else tells a parent that counts its children.
 */
export default modifier((element: Element, [callback]: [() => void]) => {
  const observer = new MutationObserver(() => callback());

  observer.observe(element, { childList: true, subtree: true });

  return () => observer.disconnect();
});
