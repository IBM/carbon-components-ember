/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

// What puts back what a move took out of the top layer. A keyed `{{#each}}`
// moves an element by taking it off the page and putting it in again, and the
// browser leaves it out of the top layer then, without an event.
const watched = new Set<() => void>();
let moves: MutationObserver | undefined;

// Not inside `watchMoves`, whose scope the observer would then keep, and with
// it the first element watched.
function putAllBack() {
  for (const putBack of watched) {
    putBack();
  }
}

/**
 * Calls `putBack` whenever elements are added to, removed from or moved in the
 * page, which nothing else tells. Returns a function that stops it.
 */
export function watchMoves(putBack: () => void): () => void {
  moves ??= new MutationObserver(putAllBack);

  if (watched.size === 0) {
    moves.observe(document, { childList: true, subtree: true });
  }

  watched.add(putBack);

  return () => {
    watched.delete(putBack);

    if (watched.size === 0) {
      moves?.disconnect();
    }
  };
}

// What had the focus when a dialog opened, for the browser to return it to.
const openers = new WeakMap<HTMLDialogElement, Element | null>();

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
  openers.set(dialog, document.activeElement);
  dialog.showModal();
  raiseInside(dialog);
}

/**
 * Makes an open dialog modal again once a move has taken it out of the top
 * layer. Taking `open` off, rather than closing it, sends no `close` event.
 */
export function restoreModal(dialog: HTMLDialogElement) {
  const opener = openers.get(dialog);

  // The browser returns focus to what has it as the dialog opens.
  if (opener instanceof HTMLElement) {
    opener.focus({ preventScroll: true });
  }

  dialog.removeAttribute('open');
  dialog.showModal();
  raiseInside(dialog);
  // What floats from inside it waited for it.
  putAllBack();
}

// Whether a move has taken the modal `element` is in out of the top layer.
function isInMovedModal(element: Element) {
  const dialog = element.closest<HTMLDialogElement>('dialog[open]');

  return !!dialog && openers.has(dialog) && !dialog.matches(':modal');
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

  const stopWatching = watchMoves(() => {
    if (
      element.isConnected &&
      !element.matches(':popover-open') &&
      !isInMovedModal(element)
    ) {
      element.showPopover();
      raiseInside(element);
    }
  });

  return () => {
    stopWatching();
    shown.delete(element);

    if (element.matches(':popover-open')) {
      element.hidePopover();
    }

    element.removeAttribute('popover');
  };
}
