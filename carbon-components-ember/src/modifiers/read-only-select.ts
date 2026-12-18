/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { modifier } from 'ember-modifier';

// The keys Carbon React prevents, which open a <select>'s list.
const OPENING_KEYS = ['ArrowDown', 'ArrowUp', ' '];

/**
 * Keeps a read-only `<select>` at its option: it takes focus but doesn't
 * open, as in Carbon React, and a change any other way, such as type-ahead,
 * is undone before anything hears of it. Goes on the select's parent, whose
 * capture listeners run before the select's own, a caller's `{{on}}` included.
 */
export default modifier(
  (element: HTMLElement, [readOnly]: [readOnly: boolean]) => {
    // Its own select, not one that content beside it renders.
    const select = element.querySelector<HTMLSelectElement>(':scope > select');

    if (!readOnly || !select) {
      return;
    }

    // Its option before a key, a press or focus could change it. A change
    // with none of them first, such as autofill, goes back to the option it
    // had as it became read-only.
    let selectedIndex = select.selectedIndex;

    const handleFocusIn = (event: FocusEvent) => {
      if (event.target === select) {
        selectedIndex = select.selectedIndex;
      }
    };

    const handleMouseDown = (event: MouseEvent) => {
      if (event.target !== select) {
        return;
      }

      selectedIndex = select.selectedIndex;
      event.preventDefault();
      select.focus();
    };

    const handleKeyDown = (event: KeyboardEvent) => {
      if (event.target !== select) {
        return;
      }

      selectedIndex = select.selectedIndex;

      if (OPENING_KEYS.includes(event.key)) {
        event.preventDefault();
      }
    };

    const undoChange = (event: Event) => {
      if (event.target !== select) {
        return;
      }

      select.selectedIndex = selectedIndex;
      event.stopPropagation();
    };

    element.addEventListener('focusin', handleFocusIn, true);
    element.addEventListener('mousedown', handleMouseDown, true);
    element.addEventListener('keydown', handleKeyDown, true);
    element.addEventListener('input', undoChange, true);
    element.addEventListener('change', undoChange, true);

    return () => {
      element.removeEventListener('focusin', handleFocusIn, true);
      element.removeEventListener('mousedown', handleMouseDown, true);
      element.removeEventListener('keydown', handleKeyDown, true);
      element.removeEventListener('input', undoChange, true);
      element.removeEventListener('change', undoChange, true);
    };
  },
);
