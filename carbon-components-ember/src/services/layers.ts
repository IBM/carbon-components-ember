/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Service from '@ember/service';
import { tracked } from '@glimmer/tracking';
import { afterRender } from '../utils/after-render.ts';

/**
 * Where menus, portals and toasts render, so they stay usable over an open
 * `Modal`. A modal `<dialog>` makes the rest of the page inert, even a
 * popover shown after it, so they render inside the topmost open one.
 */
export default class LayersService extends Service {
  /** The open modals' dialogs, the topmost last. */
  @tracked modals: readonly HTMLDialogElement[] = [];

  /**
   * Where layers render while no modal is open, instead of `document.body`,
   * as do DatePicker calendars. `setupCarbon` from
   * `carbon-components-ember/test-support` sets it to the test root, so
   * `click`, `find` and `assert.dom` find an open menu or calendar.
   */
  @tracked root: Element | null = null;

  /** The topmost open modal's dialog. */
  get modal(): HTMLDialogElement | undefined {
    return this.modals.at(-1);
  }

  /**
   * Where to render a layer: the topmost open modal, else `root`, else
   * `document.body`.
   */
  get target(): Element {
    return this.modal ?? this.root ?? document.body;
  }

  /**
   * The modal to render content into when it may hold modals itself, which
   * `holds` says: the topmost one below them, as the content can't move into
   * its own, and moving above them would cover them.
   */
  modalOutside(
    holds: (modal: HTMLDialogElement) => boolean,
  ): HTMLDialogElement | undefined {
    const own = this.modals.findIndex(holds);

    return own < 0 ? this.modal : this.modals[own - 1];
  }

  /** `target`, for content that may hold modals itself. */
  targetOutside(holds: (modal: HTMLDialogElement) => boolean): Element {
    return this.modalOutside(holds) ?? this.root ?? document.body;
  }

  /**
   * Puts an open modal's dialog on top. Returns a function that takes it off.
   * Both apply after the render opening or closing it, which may read them.
   */
  addModal(dialog: HTMLDialogElement): () => void {
    afterRender(this, () => {
      this.modals = [...this.modals, dialog];
    });

    return () => {
      afterRender(this, () => {
        this.modals = this.modals.filter((open) => open !== dialog);
      });
    };
  }
}
