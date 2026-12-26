/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

/**
 * An element's text to copy: a form control's value, or its text content
 * without the visually hidden parts.
 */
export function textOf(element: Element): string {
  if (
    element instanceof HTMLInputElement ||
    element instanceof HTMLTextAreaElement ||
    element instanceof HTMLSelectElement
  ) {
    return element.value;
  }

  const clone = element.cloneNode(true) as Element;

  for (const hidden of clone.querySelectorAll('.cds--visually-hidden')) {
    hidden.remove();
  }

  return clone.textContent ?? '';
}

/**
 * An element's text as it's shown, with the line breaks of `<br>` and block
 * elements, without the visually hidden parts.
 */
export function renderedTextOf(element: HTMLElement): string {
  const concealed = element.querySelectorAll(
    '.cds--visually-hidden:not([hidden])',
  );

  // `innerText` reads only what's rendered, so not from a detached clone.
  for (const hidden of concealed) {
    hidden.toggleAttribute('hidden', true);
  }

  const text = element.innerText;

  for (const hidden of concealed) {
    hidden.toggleAttribute('hidden', false);
  }

  return text;
}

// Runs `callback` with something selected, then puts the selection back.
// Focus stays where it is.
function withSelection(callback: () => void) {
  const selection = document.getSelection();
  const range = selection?.rangeCount ? selection.getRangeAt(0) : undefined;

  selection?.selectAllChildren(document.body);
  callback();
  selection?.removeAllRanges();

  if (range) {
    selection?.addRange(range);
  }
}

// Hands `text` to the `copy` event, so focus doesn't move.
function copyWithExecCommand(text: string): boolean {
  let written = false;

  const write = (event: ClipboardEvent) => {
    if (!event.clipboardData) {
      return;
    }

    event.clipboardData.setData('text/plain', text);
    event.preventDefault();
    // The page's own handlers would replace it.
    event.stopImmediatePropagation();
    written = true;
  };

  window.addEventListener('copy', write, { capture: true });

  try {
    document.execCommand('copy');

    if (!written) {
      // Safari sends the event only while something is selected.
      withSelection(() => document.execCommand('copy'));
    }

    return written;
  } catch {
    return written;
  } finally {
    window.removeEventListener('copy', write, { capture: true });
  }
}

/**
 * Writes `text` to the clipboard. The Clipboard API is missing outside secure
 * contexts and rejects where the permission is denied (an Electron app's
 * permission handler, for one), so both fall back to `execCommand('copy')`.
 * Rejects with the Clipboard API's error when that fails too.
 */
export async function writeToClipboard(text: string): Promise<void> {
  try {
    await navigator.clipboard.writeText(text);
  } catch (error) {
    if (!copyWithExecCommand(text)) {
      throw error;
    }
  }
}
