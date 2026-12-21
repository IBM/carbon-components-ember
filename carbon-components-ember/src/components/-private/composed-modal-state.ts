/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { tracked } from '@glimmer/tracking';

/**
 * Whether a ComposedModal is open, as Carbon React's
 * `useComposedModalState`: as `@open` says, until it closes itself, and
 * again once `@open` changes.
 */
export class ComposedModalState {
  readonly #open: () => boolean | undefined;
  #lastOpen: boolean;
  // How many times `@open` has changed.
  #changes = 0;

  // The change it closed itself after.
  @tracked dismissedAt = -1;

  constructor(open: () => boolean | undefined) {
    this.#open = open;
    this.#lastOpen = !!open();
  }

  get isOpen(): boolean {
    const open = !!this.#open();

    if (open !== this.#lastOpen) {
      this.#lastOpen = open;
      this.#changes += 1;
    }

    return open && this.dismissedAt !== this.#changes;
  }

  dismiss() {
    this.dismissedAt = this.#changes;
  }
}
