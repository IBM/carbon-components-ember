/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { modifier } from 'ember-modifier';
import { restoreModal, watchMoves } from '../utils/top-layer.ts';

// What last had the focus in each, as a move takes it away, and only Chrome
// tells. Not in the modifier, which can run again between the two.
const focused = new WeakMap<HTMLDialogElement, Element>();

/**
 * Keeps an open modal `<dialog>` modal when a keyed `{{#each}}` moves it, with
 * focus where it was. `topmost` is the topmost open one: one below it waits
 * until it's on top, or it would cover those above it.
 */
export default modifier(
  (
    dialog: HTMLDialogElement,
    [topmost]: [topmost: HTMLDialogElement | undefined],
  ) => {
    if (dialog !== topmost) {
      return;
    }

    const noteFocus = () => {
      const { activeElement } = document;

      if (activeElement && dialog.contains(activeElement)) {
        focused.set(dialog, activeElement);
      }
    };

    const putBack = () => {
      if (!dialog.isConnected || !dialog.open || dialog.matches(':modal')) {
        return;
      }

      const last = focused.get(dialog);

      restoreModal(dialog);

      if (last instanceof HTMLElement && dialog.contains(last)) {
        last.focus();
      }
    };

    noteFocus();
    dialog.addEventListener('focusin', noteFocus);
    const stopWatching = watchMoves(putBack);

    // Moved while another was above it.
    putBack();

    return () => {
      stopWatching();
      dialog.removeEventListener('focusin', noteFocus);
    };
  },
);
