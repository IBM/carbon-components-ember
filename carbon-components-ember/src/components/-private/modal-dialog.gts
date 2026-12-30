/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { service } from '@ember/service';
import { buildWaiter } from '@ember/test-waiters';
import { modifier } from 'ember-modifier';
import { afterRender } from '../../utils/after-render.ts';
import { tabbables } from '../../utils/tabbable.ts';
import EscapeWatch from './escape-watch.ts';
import { LayerContext } from './layer-context.ts';
import { ContextProvider } from '../../utils/context.ts';
import { showModal } from '../../utils/top-layer.ts';
import stayModal from '../../modifiers/stay-modal.ts';
import '../modal.scss';

import type LayersService from '../../services/layers.ts';
import type { LayerLevel } from '../layer.gts';
import type { Presence, PresenceScope } from './presence.ts';

const waiter = buildWaiter('carbon-components-ember:modal');

export interface ModalDialogSignature {
  Element: HTMLDialogElement;
  Args: {
    /** Shows it. */
    open?: boolean;
    /** Escape, the browser closing it, or a click outside it. */
    onRequestClose?: (event: Event) => void;
    /** A click outside it calls `@onRequestClose`. */
    closesOnOutsideClick?: boolean;
    /** The element to focus once it opens. */
    focusTarget: (dialog: HTMLDialogElement) => HTMLElement | null | undefined;
    /** When it changes while it's open, `@focusTarget`'s element is focused. */
    focusKey?: string;
    /** The element to focus once it closes, instead of what had focus. */
    launcherButtonRef?: HTMLElement | null;
    /**
     * Renders it only while it's present, open while it is, as Carbon React's
     * presence does. `@open` is ignored.
     */
    presence?: PresenceScope;
  };
  Blocks: {
    default: [];
  };
}

/**
 * Modal and ComposedModal's overlay: a native `<dialog>` opened with
 * `showModal()`, which Carbon styles as `.cds--modal`.
 */
export default class ModalDialog extends Component<ModalDialogSignature> {
  // Like Carbon React's `<Layer level={0}>`, a Layer inside is the second.
  layerProvider = new ContextProvider(LayerContext, (): LayerLevel => 1);
  @service('carbon.layers') declare layers: LayersService;

  dialog?: HTMLDialogElement;

  // The element focused when the modal opened, for focus to go back to.
  opener?: HTMLElement;

  pressedInside = false;

  // Closes we started whose `close` events are on their way, so they
  // aren't taken for the browser's.
  closing = 0;

  // A component in it that closes on Escape, such as an open menu, stops
  // it on the way back up, as in Carbon React.
  escapes = new EscapeWatch();

  // The browser closes the dialog on an Escape that a component in it used.
  keepOpen = false;

  // Where focus was when the browser closed it, for when it opens again.
  refocus?: HTMLElement;

  // Takes it out of the open modals, while it's in them.
  #removeLayer?: () => void;

  get open() {
    return this.args.presence ? true : this.args.open;
  }

  get present() {
    return this.args.presence?.presence.isPresent ?? true;
  }

  // Whether to open it again when the browser closes it: with a presence,
  // until its exit starts.
  get stayOpen() {
    const presence = this.args.presence?.presence;

    return presence ? !presence.isExiting : this.args.open;
  }

  // Opens and closes the <dialog> with `this.open`: `@open`, or open while
  // it's present. Closing it returns focus to where it was. While it's open,
  // menus, portals and toasts render into it.
  syncOpen = modifier(
    (dialog: HTMLDialogElement, [open]: [open: boolean | undefined]) => {
      // Rendered again after its exit: the `close` events of the one before
      // never reached `handleClose`.
      if (dialog !== this.dialog) {
        this.dialog = dialog;
        this.closing = 0;
        this.keepOpen = false;
        this.refocus = undefined;
      }

      if (open && !dialog.open) {
        this.opener =
          document.activeElement instanceof HTMLElement
            ? document.activeElement
            : undefined;
        showModal(dialog);
        afterRender(this, this.focusInitial);
      } else if (!open && dialog.open) {
        this.close(dialog);
      }

      // Added once, so a modal opened after it stays on top.
      if (open) {
        this.#removeLayer ??= this.layers.addModal(dialog);
      } else {
        this.#removeLayer?.();
        this.#removeLayer = undefined;
      }
    },
  );

  // Closes it, and takes it out of the open modals, as it goes. With no
  // arguments, this one never runs again, so `@open` running `syncOpen` again
  // while it's open leaves it open.
  closeOnRemove = modifier((dialog: HTMLDialogElement) => () => {
    this.#removeLayer?.();
    this.#removeLayer = undefined;

    if (dialog.open) {
      this.close(dialog);
    }
  });

  watchPresence = modifier(
    (dialog: HTMLDialogElement, [presence]: [presence: Presence | undefined]) =>
      presence?.watch(dialog),
  );

  #focusKey = this.args.focusKey;

  // As in Carbon React, whose effect for the initial focus runs again.
  followFocusKey = modifier(
    (_dialog: HTMLElement, [key]: [key: string | undefined]) => {
      if (key !== this.#focusKey) {
        this.#focusKey = key;
        afterRender(this, () => {
          if (this.stayOpen) {
            this.focusInitial();
          }
        });
      }
    },
  );

  close(dialog: HTMLDialogElement) {
    const token = waiter.beginAsync();

    dialog.addEventListener('close', () => waiter.endAsync(token), {
      once: true,
    });
    this.closing += 1;
    dialog.close();

    this.returnFocus();
  }

  returnFocus() {
    const launcher = this.args.launcherButtonRef;

    if (launcher) {
      // Or the first thing in it that Tab can reach, as in Carbon React.
      const inside = launcher.tabIndex < 0 ? tabbables(launcher)[0] : undefined;

      (inside ?? launcher).focus();
    }

    // A dialog removed while open doesn't return focus by itself.
    if (document.activeElement === document.body && this.opener?.isConnected) {
      this.opener.focus();
    }
  }

  focusInitial = () => {
    const dialog = this.dialog;

    if (dialog?.open) {
      this.args.focusTarget(dialog)?.focus();
    }
  };

  // Escape asks to close; `@open` decides.
  handleCancel = (event: Event) => {
    event.preventDefault();
    const used = this.escapes.used();

    // One the browser won't let us prevent is followed by `close`.
    if (!event.cancelable) {
      this.keepOpen = used;
      this.refocus =
        document.activeElement instanceof HTMLElement
          ? document.activeElement
          : undefined;
    } else if (!used) {
      this.args.onRequestClose?.(event);
    }
  };

  // The browser can still close it: a second Escape skips a cancelled
  // `cancel`, and so does a form with `method="dialog"`. Ask to close, and
  // open it again if it should stay open.
  handleClose = (event: Event) => {
    if (this.closing > 0) {
      this.closing -= 1;

      return;
    }

    if (this.keepOpen) {
      this.keepOpen = false;
    } else {
      this.args.onRequestClose?.(event);
    }

    const dialog = event.currentTarget as HTMLDialogElement;
    const refocus = this.refocus;

    this.refocus = undefined;

    if (!this.stayOpen) {
      this.returnFocus();
    } else if (dialog.isConnected && !dialog.open) {
      showModal(dialog);

      if (refocus && dialog.contains(refocus)) {
        refocus.focus();
      } else {
        this.focusInitial();
      }
    }
  };

  // A press that starts in the modal and ends outside it, as when selecting
  // text, isn't a click outside.
  handlePointerDown = (event: PointerEvent) => {
    this.pressedInside = this.isInside(event.target);
  };

  handleClick = (event: MouseEvent) => {
    const pressedInside = this.pressedInside && event.detail > 0;

    this.pressedInside = false;

    // Around the modal's box is the dialog itself. Asking whether it contains
    // the target would take one a render has removed, such as a button that
    // goes away as it's activated, for one outside.
    if (
      this.args.closesOnOutsideClick &&
      !pressedInside &&
      event.target === event.currentTarget
    ) {
      this.args.onRequestClose?.(event);
    }
  };

  // Focus moving to a field that scrolling content hides or fades out brings it
  // into view, as in Carbon React. A field being pressed stays where it is, or
  // the click would miss it.
  handleFocusOut = (event: FocusEvent) => {
    const next = event.relatedTarget;

    if (
      !(next instanceof HTMLElement) ||
      !this.isInside(next) ||
      next.matches(':active')
    ) {
      return;
    }

    const content = next.closest('.cds--modal-scroll-content');

    if (!content) {
      return;
    }

    const box = content.getBoundingClientRect();
    const { top, bottom } = next.getBoundingClientRect();
    // Carbon's mask fades out the last 80px.
    const fade = getComputedStyle(content).maskImage === 'none' ? 0 : 80;

    if (top < box.top || bottom > box.bottom - fade) {
      next.scrollIntoView({ block: 'center' });
    }
  };

  // Around the modal's box is the dialog itself. A menu or toast rendered
  // into it is inside.
  isInside(target: EventTarget | null) {
    const dialog = this.dialog;

    return (
      target instanceof Node && target !== dialog && !!dialog?.contains(target)
    );
  }

  <template>
    {{#if this.present~}}
      {{! eslint-disable-next-line ember/template-no-invalid-interactive -- a modal dialog's cancel, close and backdrop clicks are its own ~}}
      <dialog
        class="cds--modal cds--ember-modal cds--layer-one
          {{if this.open 'is-visible'}}
          {{if @presence.autoEnable 'cds--modal--enable-presence'}}"
        data-exiting={{if @presence.presence.isExiting "true"}}
        ...attributes
        {{this.syncOpen this.open}}
        {{this.followFocusKey @focusKey}}
        {{this.closeOnRemove}}
        {{stayModal this.layers.modal}}
        {{this.watchPresence @presence.presence}}
        {{on "cancel" this.handleCancel}}
        {{on "close" this.handleClose}}
        {{! eslint-disable-next-line ember/template-no-pointer-down-event-binding -- only the press shows a drag out of the modal, which isn't a click outside }}
        {{on "pointerdown" this.handlePointerDown}}
        {{on "click" this.handleClick}}
        {{on "keydown" this.escapes.note capture=true}}
        {{on "keydown" this.escapes.reach}}
        {{on "keyup" this.escapes.forget capture=true}}
        {{on "focusout" this.handleFocusOut}}
      >{{this.layerProvider.start}}{{yield}}</dialog>
    {{~/if}}
  </template>
}
