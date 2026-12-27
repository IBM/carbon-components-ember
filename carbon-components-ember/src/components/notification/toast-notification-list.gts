/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { service } from '@ember/service';
import { modifier } from 'ember-modifier';
import setAttributes from '../../modifiers/set-attributes.ts';
import ActionableNotification from './actionable-notification.gts';
import ToastNotification from './toast-notification.gts';
import { ContextBridge } from '../../utils/context.ts';
import './toast-notification-list.scss';

import type LayersService from '../../services/layers.ts';
import type NotificationService from '../../services/notifications.ts';
import type { Toast } from '../../services/notifications.ts';

// A toast's role is `role`'s, never its attributes'.
const TOAST_OWN = ['role'];

// The list announces its toasts: a status added to the page with its text
// already in it isn't read.
const plainRole = (role?: string) => (role === 'status' ? undefined : role);

// These are read on their own, so NVDA would read them twice.
const liveFor = (role?: string) =>
  role === 'alert' || role === 'alertdialog' ? 'off' : undefined;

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

  // Moving the list, rather than rendering it into the modal, keeps its
  // toasts' countdowns and focus. It moves only to go elsewhere: a move
  // closes a toast's own modal and opens it again.
  moveIntoModal = modifier((list: HTMLDivElement) => {
    this.#home ??= list.parentElement;
    // A toast's own modal can't hold the list.
    const parent = this.layers.modalOutside(this.bridge.holds) ?? this.#home;

    if (list.parentElement !== parent) {
      parent?.append(list);
    }
  });

  // Its parent is never moved, so Glimmer can remove the list from there.
  returnHome = modifier((list: HTMLDivElement) => () => {
    this.#home?.append(list);
  });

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
      >
        {{~(this.bridge.start)~}}
        {{~#each this.notifications.toasts key="@identity" as |toast|}}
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
