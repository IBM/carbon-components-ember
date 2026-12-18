/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

/**
 * Whether the Escape behind a `<dialog>`'s `cancel` was used by a component
 * in it, such as an open menu, which stops the keydown on its way back up.
 */
export default class EscapeWatch {
  #escape?: { reached: boolean };

  /** The dialog's keydown listener in the capture phase. */
  note = (event: KeyboardEvent) => {
    if (event.key === 'Escape') {
      this.#escape = { reached: false };
    }
  };

  /** The dialog's keydown listener, as the event bubbles back up. */
  reach = (event: KeyboardEvent) => {
    if (event.key === 'Escape' && this.#escape) {
      this.#escape.reached = true;
    }
  };

  /**
   * The dialog's keyup listener in the capture phase: a `cancel` comes before
   * its Escape's keyup, so one after it has another cause.
   */
  forget = (event: KeyboardEvent) => {
    if (event.key === 'Escape') {
      this.#escape = undefined;
    }
  };

  /** Called on `cancel`: whether its Escape was used. */
  used() {
    const escape = this.#escape;

    this.#escape = undefined;

    return !!escape && !escape.reached;
  }
}
