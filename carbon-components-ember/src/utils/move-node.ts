/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

/**
 * Moves `node` into `parent`, before `before` or last. Where the browser has
 * `moveBefore`, it keeps its focus, scroll position and other state.
 */
export function moveNode(
  parent: ParentNode & Node,
  node: Node,
  before: Node | null = null,
): void {
  if ('moveBefore' in parent && parent.isConnected && node.isConnected) {
    parent.moveBefore(node, before);
  } else {
    parent.insertBefore(node, before);
  }
}
