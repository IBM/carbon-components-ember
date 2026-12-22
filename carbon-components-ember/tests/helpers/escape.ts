import { find, settled } from '@ember/test-helpers';

const key = (type: string) =>
  new KeyboardEvent(type, {
    key: 'Escape',
    keyCode: 27,
    bubbles: true,
    cancelable: true,
  });

/**
 * Presses Escape as a browser does in a modal `<dialog>`: a keydown, then a
 * `cancel` at the dialog unless something prevented the keydown, then a
 * keyup. Returns how many `cancel`s the dialog got.
 */
export async function pressEscape(target: string | Element): Promise<number> {
  const element = typeof target === 'string' ? find(target)! : target;
  const dialog =
    element.closest('dialog') ?? document.querySelector('dialog[open]')!;
  let cancels = 0;
  const count = () => cancels++;

  dialog.addEventListener('cancel', count);

  if (element.dispatchEvent(key('keydown'))) {
    dialog.dispatchEvent(new Event('cancel', { cancelable: true }));
  }

  (element.isConnected ? element : dialog).dispatchEvent(key('keyup'));
  await settled();
  dialog.removeEventListener('cancel', count);

  return cancels;
}
