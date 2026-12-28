/**
 * Copyright IBM Corp. 2025, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { service } from '@ember/service';
import { buildWaiter } from '@ember/test-waiters';
import { modifier } from 'ember-modifier';
import DialogBody from './dialog/dialog-body.gts';
import DialogCloseButton from './dialog/dialog-close-button.gts';
import DialogControls from './dialog/dialog-controls.gts';
import DialogFooter from './dialog/dialog-footer.gts';
import DialogHeader from './dialog/dialog-header.gts';
import DialogSubtitle from './dialog/dialog-subtitle.gts';
import DialogTitle from './dialog/dialog-title.gts';
import EscapeWatch from './-private/escape-watch.ts';
import { afterRender } from '../utils/after-render.ts';
import { showModal } from '../utils/top-layer.ts';
import stayModal from '../modifiers/stay-modal.ts';

import type LayersService from '../services/layers.ts';
import type { WithBoundArgs } from '@glint/template';

const waiter = buildWaiter('carbon-components-ember:dialog');

export interface DialogSignature {
  Element: HTMLDialogElement;
  Args: {
    /** Provide an element to return focus to once the dialog is closed. */
    focusAfterCloseRef?: HTMLElement | null;
    /**
     * Specifies whether the dialog is modal or non-modal. This cannot be
     * changed while `@open` is true.
     */
    modal?: boolean;
    /**
     * Specify a handler for closing Dialog: a click on a modal dialog's
     * backdrop calls it, before the dialog's own click handlers. The handler
     * should take care of closing Dialog, e.g. changing `@open`.
     */
    onRequestClose?: (event: Event) => void;
    /**
     * Specify whether the Dialog is currently open
     * @default false
     */
    open?: boolean;
  };
  Blocks: {
    /** The dialog's parts, each connected to it. */
    default: [
      {
        Header: typeof DialogHeader;
        Controls: typeof DialogControls;
        CloseButton: typeof DialogCloseButton;
        Title: WithBoundArgs<typeof DialogTitle, 'dialog'>;
        Subtitle: WithBoundArgs<typeof DialogSubtitle, 'dialog'>;
        Body: WithBoundArgs<typeof DialogBody, 'dialog'>;
        Footer: WithBoundArgs<typeof DialogFooter, 'dialog'>;
      },
    ];
  };
}

/**
 * Carbon React's `Dialog`: a native `<dialog>`, opened with `showModal()` when
 * it's `@modal`, else with `show()`, and built from the parts it yields.
 *
 * It doesn't close itself. Escape closes a modal one, as the browser does,
 * which `{{on "cancel"}}` and `{{on "close"}}` on it report, and a click on
 * its backdrop calls `@onRequestClose`; keep `@open` in step with them. An
 * Escape that a component in it used, such as an open menu, leaves it open.
 */
export default class Dialog extends Component<DialogSignature> {
  @service('carbon.layers') declare layers: LayersService;

  guid = guidFor(this);

  /** @internal The id of the `DialogTitle` in it. */
  @tracked titleId?: string;

  /** @internal The id of the `DialogSubtitle` in it. */
  @tracked subtitleId?: string;

  #wasOpen = !!this.args.open;
  #removeLayer?: () => void;

  /** @internal Whether it's open. */
  get isOpen() {
    return !!this.args.open;
  }

  /**
   * @internal Called by a `DialogTitle` with the id it renders, which the
   * dialog takes once the current render is done. Returns a function that
   * gives it back.
   */
  registerTitle(id: string) {
    return this.#claim('titleId', id);
  }

  /** @internal As `registerTitle`, for a `DialogSubtitle`. */
  registerSubtitle(id: string) {
    return this.#claim('subtitleId', id);
  }

  #claim(field: 'titleId' | 'subtitleId', id: string) {
    const cancel = afterRender(this, () => {
      this[field] = id;
    });

    return () => {
      cancel();
      afterRender(this, () => {
        if (this[field] === id) {
          this[field] = undefined;
        }
      });
    };
  }

  // Opens and closes the <dialog> with `@open`. A modal one is where menus,
  // portals and toasts render while it's open.
  syncOpen = modifier(
    (
      dialog: HTMLDialogElement,
      [open, modal]: [open: boolean | undefined, modal: boolean | undefined],
    ) => {
      if (open) {
        // Showing one that's already open throws, as it is once Escape closes
        // it and `@open` stays true.
        if (!dialog.open) {
          if (modal) {
            showModal(dialog);
          } else {
            dialog.show();
          }
        }
      } else if (dialog.open) {
        const token = waiter.beginAsync();

        dialog.addEventListener('close', () => waiter.endAsync(token), {
          once: true,
        });
        dialog.close();
      }

      // Added once, so a modal opened after it stays on top, and kept while a
      // move has taken it out of the top layer.
      if (open && (this.#removeLayer || dialog.matches(':modal'))) {
        this.#removeLayer ??= this.layers.addModal(dialog);
      } else {
        this.#releaseLayer();
      }
    },
  );

  #releaseLayer() {
    this.#removeLayer?.();
    this.#removeLayer = undefined;
  }

  // The browser closes it too. With no arguments, this one never runs again,
  // so `@open` running `syncOpen` again keeps the layer.
  releaseOnClose = modifier((dialog: HTMLDialogElement) => {
    // A close queued before it opened again comes late.
    const handleClose = () => {
      if (!dialog.open) {
        this.#releaseLayer();
      }
    };

    dialog.addEventListener('close', handleClose);

    return () => {
      dialog.removeEventListener('close', handleClose);
      this.#releaseLayer();
    };
  });

  // Once it closes, as the browser's own focus return lands first.
  returnFocus = modifier(
    (_dialog: HTMLDialogElement, [open]: [open: boolean | undefined]) => {
      const closed = this.#wasOpen && !open;

      this.#wasOpen = !!open;

      if (closed) {
        afterRender(this, () => this.args.focusAfterCloseRef?.focus());
      }
    },
  );

  // As in Carbon React, the title names the dialog, unless the dialog has a
  // nonempty `aria-label` or `aria-labelledby` of its own. Those come through
  // `...attributes`, whose changes no modifier sees, so it watches them.
  nameFromTitle = modifier(
    (dialog: HTMLDialogElement, [titleId]: [titleId: string | undefined]) => {
      let set: string | undefined;

      const sync = () => {
        const current = dialog.getAttribute('aria-labelledby');
        const own = set !== undefined && current === set;
        const named =
          !!dialog.getAttribute('aria-label') || (!!current && !own);

        if (titleId && !named) {
          if (!own) {
            dialog.setAttribute('aria-labelledby', titleId);
          }

          set = titleId;
        } else if (own) {
          dialog.removeAttribute('aria-labelledby');
          set = undefined;
        }
      };

      sync();
      const observer = new MutationObserver(sync);

      observer.observe(dialog, {
        attributeFilter: ['aria-label', 'aria-labelledby'],
      });

      return () => {
        observer.disconnect();

        // Only its own: the caller may have named the dialog since.
        if (
          set !== undefined &&
          dialog.getAttribute('aria-labelledby') === set
        ) {
          dialog.removeAttribute('aria-labelledby');
        }
      };
    },
  );

  escapes = new EscapeWatch();

  // Whether the click that follows began inside, in a drag out to the
  // backdrop.
  #pressedInside = false;

  // Ahead of the caller's handlers, which then never hear of an Escape a
  // component in it used. One the browser won't let us prevent closes it.
  handleCancel = (event: Event) => {
    if (this.escapes.used() && event.cancelable) {
      event.preventDefault();
      event.stopImmediatePropagation();
    }
  };

  handlePointerDown = (event: PointerEvent) => {
    this.#pressedInside = event.target !== event.currentTarget;
  };

  // Around a modal dialog's box is the dialog itself, which a click on its
  // backdrop targets. Captured, as Carbon React asks to close before its
  // `onClick`.
  handleClick = (event: MouseEvent) => {
    const pressedInside = this.#pressedInside && event.detail > 0;

    this.#pressedInside = false;

    if (
      !pressedInside &&
      this.args.open &&
      this.args.modal &&
      event.target === event.currentTarget
    ) {
      this.args.onRequestClose?.(event);
    }
  };

  <template>
    {{! eslint-disable-next-line ember/template-no-invalid-interactive -- a dialog's backdrop click is its own, and Escape reaches the keyboard }}
    <dialog
      class="cds--dialog {{if @modal 'cds--dialog--modal'}}"
      ...attributes
      {{this.syncOpen @open @modal}}
      {{this.releaseOnClose}}
      {{stayModal this.layers.modal}}
      {{this.returnFocus @open}}
      {{this.nameFromTitle this.titleId}}
      {{on "keydown" this.escapes.note capture=true}}
      {{on "keydown" this.escapes.reach}}
      {{on "keyup" this.escapes.forget capture=true}}
      {{on "cancel" this.handleCancel capture=true}}
      {{! eslint-disable-next-line ember/template-no-pointer-down-event-binding -- only the press shows a drag out of the dialog, which isn't a backdrop click }}
      {{on "pointerdown" this.handlePointerDown}}
      {{on "click" this.handleClick capture=true}}
    ><div class="cds--dialog-container">
        {{~yield
          (hash
            Header=DialogHeader
            Controls=DialogControls
            CloseButton=DialogCloseButton
            Title=(component DialogTitle dialog=this)
            Subtitle=(component DialogSubtitle dialog=this)
            Body=(component DialogBody dialog=this)
            Footer=(component DialogFooter dialog=this)
          )
        ~}}
      </div></dialog>
  </template>
}
