/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

// What `showInTopLayer` shows. An app's own popovers aren't ours to move.
const shown = new WeakSet<Element>();

// What enters the top layer last is on top, and those that open in the same
// render as `container` entered it first, as inner modifiers run first.
function raiseInside(container: Element) {
  for (const popover of container.querySelectorAll<HTMLElement>(
    ':popover-open',
  )) {
    if (shown.has(popover)) {
      popover.hidePopover();
      popover.showPopover();
    }
  }
}

/** Opens a modal `<dialog>`, below what floats from inside it. */
export function showModal(dialog: HTMLDialogElement) {
  dialog.showModal();
  raiseInside(dialog);
}

/**
 * Renders `element` in the top layer (`popover="manual"`), below what floats
 * from inside it. Returns the teardown.
 */
export function showInTopLayer(element: HTMLElement): () => void {
  element.popover = 'manual';
  element.showPopover();
  shown.add(element);
  raiseInside(element);

  return () => {
    shown.delete(element);

    if (element.matches(':popover-open')) {
      element.hidePopover();
    }

    element.removeAttribute('popover');
  };
}
