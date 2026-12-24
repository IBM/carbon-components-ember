/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

/**
 * Tells a keyboard focus of the editor from a pointer's or a programmatic one,
 * as `@carbon/ai-chat-components`' `MouseFocusController` does, since
 * `:focus-visible` matches a text field however it was focused. It sends the
 * same `cds-aichat-prompt-focus` event, which `PromptLineShell` listens for.
 */
export class FocusOrigin {
  private keyboard = false;
  private pressed = false;
  private next: boolean | null = null;

  /** Has the next focus count as a programmatic one, which shows no ring. */
  expectProgrammatic() {
    this.next = false;
  }

  /** Has the next focus count as the last one did, as it gives that one back. */
  expectRestored() {
    this.next = this.keyboard;
  }

  attach(host: HTMLElement): () => void {
    // A press in the focused editor doesn't focus it, so it says nothing about
    // the next focus.
    const press = () => {
      this.pressed = !host.matches(':focus-within');
    };

    // The press is over, whether it focused the editor or not, as in one that's
    // disabled.
    const release = () => {
      this.pressed = false;
    };

    const focusIn = (event: FocusEvent) => {
      if (host.contains(event.relatedTarget as Node | null)) {
        return;
      }

      this.keyboard = this.next ?? !this.pressed;
      this.next = null;
      this.pressed = false;
      host.dispatchEvent(
        new CustomEvent('cds-aichat-prompt-focus', {
          bubbles: true,
          detail: { keyboard: this.keyboard },
        }),
      );
    };

    // Captured, since the rich editor focuses itself while it handles a press.
    const options = { capture: true, passive: true };
    const presses = ['pointerdown', 'mousedown', 'touchstart'] as const;

    for (const type of presses) {
      host.addEventListener(type, press, options);
    }

    host.addEventListener('click', release, options);
    host.addEventListener('focusin', focusIn);

    return () => {
      for (const type of presses) {
        host.removeEventListener(type, press, options);
      }

      host.removeEventListener('click', release, options);
      host.removeEventListener('focusin', focusIn);
    };
  }
}
