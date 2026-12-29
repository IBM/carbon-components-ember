/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { service } from '@ember/service';
import { tracked } from '@glimmer/tracking';
import { task, timeout } from 'ember-concurrency';
import { modifier } from 'ember-modifier';
import setAttributes from '../../modifiers/set-attributes.ts';
import ActionableNotification from './actionable-notification.gts';
import ToastNotification from './toast-notification.gts';
import { afterRender } from '../../utils/after-render.ts';
import { ContextBridge } from '../../utils/context.ts';
import { hasFocus } from '../../utils/keep-focus.ts';
import { tabbables } from '../../utils/tabbable.ts';
import './toast-notification-list.scss';

import type LayersService from '../../services/layers.ts';
import type NotificationService from '../../services/notifications.ts';
import type { Toast } from '../../services/notifications.ts';

// A toast's role is `role`'s, never its attributes'.
const TOAST_OWN = ['role'];

// The list announces its toasts: a status added to the page with its text
// already in it isn't read.
const plainRole = (role?: string) => (role === 'status' ? undefined : role);

// VoiceOver says nothing of a toast added as focus moves, as it does when a
// Modal or a menu closes. After a Modal, 150 ms is still too soon in Safari.
const WAIT = 250;

const takesFocus = ({ actionButtonLabel, role = 'alertdialog' }: Toast) =>
  Boolean(actionButtonLabel) && role === 'alertdialog';

// These are read on their own, so NVDA would read them twice.
const liveFor = (role?: string) =>
  role === 'alert' || role === 'alertdialog' ? 'off' : undefined;

const isDialog = (toast: Element) =>
  toast.getAttribute('role') === 'alertdialog';

// What takes focus in a toast: the action, if it needs an answer.
const entryOf = (toast: HTMLElement) =>
  isDialog(toast)
    ? toast.querySelector<HTMLElement>(
        '.cds--actionable-notification__action-button',
      )
    : tabbables(toast)[0];

const isClosed = (parent: Element | null) =>
  parent instanceof HTMLDialogElement && !(parent.isConnected && parent.open);

export interface ToastNotificationListSignature {
  Element: HTMLDivElement;
}

/**
 * Shows the toasts of the `carbon.notifications` service, newest first, at
 * the top right of the window, below the UI Shell header. Render it once, in
 * the application template. While a `Modal` is open, the list moves into it,
 * so its toasts can be used over the modal.
 */
export default class ToastNotificationList extends Component<ToastNotificationListSignature> {
  @service('carbon.layers') declare layers: LayersService;
  @service('carbon.notifications') declare notifications: NotificationService;

  // Toasts see the context around the list, wherever it is.
  bridge = new ContextBridge();

  #home?: HTMLElement | null;

  // The toast with focus, what has it in there, whether a key brought it, and
  // what had it before the list.
  #focused?: HTMLElement;
  #control?: HTMLElement;
  #byKey = false;
  #before?: HTMLElement;
  #elements: HTMLElement[] = [];

  // The toasts that have waited.
  @tracked ready: readonly Toast[] = [];

  // One that takes focus is read anyway.
  get toasts() {
    const { ready } = this;

    return this.notifications.toasts.filter(
      (toast) => takesFocus(toast) || ready.includes(toast),
    );
  }

  getReady = task(async (toasts: readonly Toast[]) => {
    await timeout(WAIT);
    this.ready = toasts;
  });

  wait = modifier(
    (
      list: HTMLDivElement,
      [toasts, ready]: [readonly Toast[], readonly Toast[]],
    ) => {
      if (toasts.some((toast) => !ready.includes(toast))) {
        void this.getReady.perform(toasts);
      }
    },
  );

  // Moving the list, rather than rendering it into the modal, keeps its
  // toasts' countdowns and focus. It moves only to go elsewhere: a move
  // closes a toast's own modal and opens it again.
  moveIntoModal = modifier((list: HTMLDivElement) => {
    this.#home ??= list.parentElement;
    // A toast's own modal can't hold the list.
    const parent = this.layers.modalOutside(this.bridge.holds) ?? this.#home;

    const left = list.parentElement;

    if (left === parent) {
      return;
    }

    parent?.append(list);

    if (hasFocus(list)) {
      return;
    }

    // A Modal that closes gives focus to what opened it, even if a toast that
    // needs an answer had just taken it. With nothing to give it to, it stays
    // where it was in its toast.
    if (isClosed(left) && this.#focused) {
      if (isDialog(this.#focused)) {
        entryOf(this.#focused)?.focus();
      } else if (document.activeElement === document.body) {
        this.#control?.focus();
      }
    }

    if (!hasFocus(list)) {
      this.#focused = this.#before = undefined;
    }
  });

  // Its parent is never moved, so Glimmer can remove the list from there.
  returnHome = modifier((list: HTMLDivElement) => () => {
    this.#home?.append(list);
  });

  trackFocus = modifier((list: HTMLDivElement) => {
    const onFocusIn = (event: FocusEvent) => {
      const target = event.target as HTMLElement;
      const from = event.relatedTarget as HTMLElement | null;

      this.#focused = ([...list.children] as HTMLElement[]).find((toast) =>
        toast.contains(target),
      );
      this.#control = target;
      this.#byKey = target.matches(':focus-visible');

      if (from && !list.contains(from)) {
        this.#before = from;
      }
    };

    // Later, as Chrome sends it for a toast that a render removes too. A
    // Modal that closes around the list is `moveIntoModal`'s to handle.
    const onFocusOut = () =>
      afterRender(this, () => {
        if (
          this.#focused?.isConnected &&
          !hasFocus(list) &&
          !isClosed(list.parentElement)
        ) {
          this.#focused = this.#before = undefined;
        }
      });

    list.addEventListener('focusin', onFocusIn);
    list.addEventListener('focusout', onFocusOut);

    return () => {
      list.removeEventListener('focusin', onFocusIn);
      list.removeEventListener('focusout', onFocusOut);
    };
  });

  // When the toast with focus goes, focus moves to the next one, or back to
  // where it was. It goes back at once from a toast that took focus itself, or
  // after a click, as focus on the next toast would keep it from timing out.
  handOnFocus = modifier(
    (list: HTMLDivElement, [toasts]: [readonly Toast[]]) => {
      void toasts;

      const elements = this.#elements;
      const focused = this.#focused;

      this.#elements = [...list.children] as HTMLElement[];

      if (!focused || focused.isConnected) {
        // Out of the page with a Modal that a render removes, it can't have
        // focus until the list moves.
        if (!list.isConnected) {
          this.#focused = this.#elements.find(
            (toast) => isDialog(toast) && !elements.includes(toast),
          );
        }

        return;
      }

      const at = elements.indexOf(focused);
      const others = [
        ...elements.slice(at + 1),
        ...elements.slice(0, at).reverse(),
      ].filter((toast) => toast.isConnected);
      const next = isDialog(focused)
        ? others.filter(isDialog)
        : others.filter(() => this.#byKey);

      // Where it was may be gone, or in a Modal that has closed.
      for (const target of [
        next.map(entryOf).find(Boolean),
        this.#before,
        this.#byKey ? others.map(entryOf).find(Boolean) : undefined,
      ]) {
        // Not from where something else has put it since.
        if (document.activeElement === document.body) {
          target?.focus();
        }
      }

      this.#focused = this.#elements.find(hasFocus);

      if (!this.#focused) {
        this.#before = undefined;
      }
    },
  );

  close = (toast: Toast, event?: Event) => {
    // A timeout closes the toast whatever onClose returns, as in Carbon React.
    if (toast.onClose?.(event) === false && event) {
      return false;
    }

    this.notifications.remove(toast);
  };

  <template>
    <div class="cds--ember-toast-notification-list__home">
      {{~this.bridge.outer~}}
      <div
        aria-live="polite"
        class="cds--ember-toast-notification-list"
        ...attributes
        {{this.moveIntoModal}}
        {{this.returnHome}}
        {{this.trackFocus}}
        {{this.handOnFocus this.toasts}}
        {{this.wait this.notifications.toasts this.ready}}
      >
        {{~(this.bridge.start)~}}
        {{~#each this.toasts key="@identity" as |toast|}}
          {{#if toast.actionButtonLabel}}
            <ActionableNotification
              @actionButtonLabel={{toast.actionButtonLabel}}
              @ariaLabel={{toast.ariaLabel}}
              @caption={{toast.caption}}
              @closeOnEscape={{toast.closeOnEscape}}
              @hideCloseButton={{toast.hideCloseButton}}
              @kind={{toast.kind}}
              @lowContrast={{toast.lowContrast}}
              @onActionButtonClick={{toast.onActionButtonClick}}
              @onClose={{fn this.close toast}}
              @role={{toast.role}}
              @statusIconDescription={{toast.statusIconDescription}}
              @subtitle={{toast.subtitle}}
              @title={{toast.title}}
              aria-live={{liveFor (or toast.role "alertdialog")}}
              class={{toast.attributes.class}}
              {{setAttributes toast.attributes TOAST_OWN}}
            >{{#if toast.content}}<toast.content
                />{{/if}}</ActionableNotification>
          {{else}}
            <ToastNotification
              @ariaLabel={{toast.ariaLabel}}
              @caption={{toast.caption}}
              @hideCloseButton={{toast.hideCloseButton}}
              @kind={{toast.kind}}
              @lowContrast={{toast.lowContrast}}
              @onClose={{fn this.close toast}}
              @statusIconDescription={{toast.statusIconDescription}}
              @subtitle={{toast.subtitle}}
              @timeout={{toast.timeout}}
              @title={{toast.title}}
              role={{plainRole toast.role}}
              aria-live={{liveFor toast.role}}
              class={{toast.attributes.class}}
              {{setAttributes toast.attributes TOAST_OWN}}
            >{{#if toast.content}}<toast.content />{{/if}}</ToastNotification>
          {{/if}}
        {{/each~}}
      </div></div>
  </template>
}
