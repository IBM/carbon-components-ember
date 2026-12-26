import type { UserEventObject } from 'storybook/test';

type Keyboard = (keys: string) => Promise<unknown>;

let press: Keyboard | undefined;

// Holding a key for the clicks that follow, and letting go of it. A key held for
// other keys goes in the same string as them: `{Shift>}{Tab}{/Shift}`.
const holdsOrReleases = /^\{(\/[^}]+|[^}]+>)\}$/;

// After focusing a field, user-event moves the page's selection onto the field
// itself, so the browser has no caret in it to type at. Puts it at the end.
function placeCaret(field: Element | null) {
  if (!(
    field instanceof HTMLInputElement || field instanceof HTMLTextAreaElement
  )) {
    return;
  }

  // A checkbox has none, and a number field's can't be read.
  if (field.selectionStart !== null) {
    field.setSelectionRange(field.value.length, field.value.length);
  } else if (['email', 'number'].includes(field.type)) {
    field.select();
    document.getSelection()?.modify('move', 'forward', 'character');
  }
}

/** Makes the stories press keys with `keyboard`. */
export function pressKeysWith(keyboard: Keyboard) {
  press = keyboard;
}

/** Whether the browser does what it does for a key by itself. */
export const pressesRealKeys = () => press !== undefined;

/**
 * A story's `userEvent` sends synthetic events, which start nothing the
 * browser does by itself: Escape closing a modal dialog, the arrow keys moving
 * between radio buttons, the browser's own tab order. The story tests run in a
 * browser that Playwright types into (see vitest.setup.ts), so there the keys
 * are real. In Storybook itself they stay synthetic.
 */
export function useRealKeys({ userEvent }: { userEvent: UserEventObject }) {
  const keyboard = press;

  if (!keyboard) {
    return;
  }

  // Playwright types into the frame that has the focus, and Vitest focuses
  // the story's only while nothing in it is focused.
  window.focus();

  const synthetic = {
    clear: userEvent.clear,
    click: userEvent.click,
    keyboard: userEvent.keyboard,
  };

  const type: UserEventObject['keyboard'] = async (keys) => {
    // The clicks are synthetic, so they look for the key there.
    await (holdsOrReleases.test(keys)
      ? synthetic.keyboard(keys)
      : keyboard(keys));
  };

  Object.assign(userEvent, {
    clear: async (element: Element) => {
      await synthetic.clear(element);
      placeCaret(element);
    },
    click: async (element: Element) => {
      const focused = document.activeElement;

      await synthetic.click(element);

      if (document.activeElement !== focused) {
        placeCaret(document.activeElement);
      }
    },
    keyboard: type,
    tab: ({ shift } = { shift: false }) =>
      type(shift ? '{Shift>}{Tab}{/Shift}' : '{Tab}'),
    type: async (element: Element, keys: string) => {
      await userEvent.click(element);
      placeCaret(element);
      await type(keys);
    },
  });
}
