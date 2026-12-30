/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { cached } from '@glimmer/tracking';
import { concat } from '@ember/helper';
import { guidFor } from '@ember/object/internals';
import { followTextDirection } from './-private/text-direction.ts';
import AILabel from './ai-label.gts';
import InlineLoading from './inline-loading.gts';
import ModalCloseButton from './-private/modal-close-button.gts';
import ModalContentSize from './-private/modal-content-size.ts';
import ModalDialog from './-private/modal-dialog.gts';
import { LayerContext } from './-private/layer-context.ts';
import { ModalPresenceContext, Presence } from './-private/presence.ts';
import { ContextConsumer, ContextProvider } from '../utils/context.ts';
import { ScopedFeatureFlags } from '../utils/feature-flags.ts';
import { textDefaults } from '../utils/translator.ts';

import type { InlineLoadingSignature } from './inline-loading.gts';
import type { LayerLevel } from './layer.gts';
import type { PresenceScope } from './-private/presence.ts';
import type { WithBoundArgs } from '@glint/template';

export interface ModalSecondaryButton {
  buttonText?: string;
  onClick?: (event: MouseEvent) => void;
}

export interface ModalSignature {
  Element: HTMLDialogElement;
  Args: {
    /**
     * Specify whether the Modal is displaying an alert, error or warning
     * Should go hand in hand with the danger prop.
     */
    alert?: boolean;
    /**
     * Specify label for the close button of the modal
     * @default 'Close'
     */
    closeButtonLabel?: string;
    /**
     * Specify whether the Modal is for dangerous actions
     */
    danger?: boolean;
    /**
     * Specify the message read by screen readers for the danger primary
     * button. Defaults to an empty string; provide localized text to opt in.
     */
    dangerDescription?: string;
    /**
     * Specify whether the modal contains scrolling content
     */
    hasScrollingContent?: boolean;
    /**
     * Specify the DOM element ID of the top-level node.
     */
    id?: string;
    /**
     * Specify whether or not the Modal content should have any inner padding.
     */
    isFullWidth?: boolean;
    /**
     * The element to return focus to once the modal closes. It needs one only
     * when the element that had focus as it opened is gone by then, as a
     * button in a popover that closes is.
     */
    launcherButtonRef?: HTMLElement | null;
    /** What the primary button says while `@loadingStatus` isn't `inactive`. */
    loadingDescription?: string;
    /** Labels the loading icon. Defaults to "loading", or to the status when it's finished or an error. */
    loadingIconDescription?: string;
    /**
     * Any status but `inactive`, the default, shows an InlineLoading in the
     * primary button, and disables it and `@secondaryButtonText`'s, though not
     * those of `@secondaryButtons`.
     * @default 'inactive'
     */
    loadingStatus?: InlineLoadingSignature['Args']['status'];
    /**
     * Specify a label to be read by screen readers on the modal root node
     */
    modalAriaLabel?: string;
    /**
     * Specify the content of the modal header title.
     */
    modalHeading?: string;
    /**
     * Specify the content of the modal header label.
     */
    modalLabel?: string;
    /** Called 1.5 seconds after `@loadingStatus` becomes `finished`, to close the modal, for example. */
    onLoadingSuccess?: () => void;
    /**
     * Specify a handler for closing modal. The handler should take care of
     * closing modal, e.g. changing `@open`.
     */
    onRequestClose?: (event: Event) => void;
    /**
     * Specify a handler for "submitting" modal. The handler should take care
     * of closing modal, e.g. changing `@open`, if necessary.
     */
    onRequestSubmit?: (event: Event) => void;
    /**
     * Specify a handler for the secondary button. Useful if separate handler
     * from `onRequestClose` is desirable
     */
    onSecondarySubmit?: (event: MouseEvent) => void;
    /**
     * Specify whether the Modal is currently open
     */
    open?: boolean;
    /**
     * Specify whether the modal should be button-less
     */
    passiveModal?: boolean;
    /**
     * Prevent closing on click outside of modal. A passive modal closes on
     * one unless this is set; any other closes only when it's `false`.
     */
    preventCloseOnClickOutside?: boolean;
    /**
     * Specify whether the Button should be disabled, or not
     */
    primaryButtonDisabled?: boolean;
    /**
     * Specify the text for the primary button
     */
    primaryButtonText?: string;
    /**
     * Specify the text for the secondary button
     */
    secondaryButtonText?: string;
    /**
     * Specify an array of config objects for secondary buttons, at most two
     */
    secondaryButtons?: ModalSecondaryButton[];
    /**
     * Specify a CSS selector that matches the DOM element that should be
     * focused when the Modal opens
     * @default '[data-modal-primary-focus]'
     */
    selectorPrimaryFocus?: string;
    /**
     * Specify if Enter key should be used as "submit" action. It isn't while
     * the primary button is disabled or loading.
     */
    shouldSubmitOnEnter?: boolean;
    /**
     * Specify the size variant.
     */
    size?: 'xs' | 'sm' | 'md' | 'lg';
  };
  Blocks: {
    /** The modal's content. */
    default: [];
    /**
     * **Experimental:** an AI label, or any other decorator, shown in the
     * header. Yields an `AILabel` already set up for it.
     */
    decorator: [AILabel: WithBoundArgs<typeof AILabel, 'size'>];
  };
}

export default class Modal extends Component<ModalSignature> {
  flags = new ScopedFeatureFlags(this);
  presenceContext = new ContextConsumer(ModalPresenceContext);
  ownPresence = new Presence(() => !!this.args.open);

  content = new ModalContentSize();
  // Like Carbon React's, the body is a Layer: one inside is the third.
  bodyLayer = new ContextProvider(LayerContext, (): LayerLevel => 2);

  guid = guidFor(this);

  defaultText = textDefaults(this, 'modal', { 'close-button-label': 'Close' });

  get closeButtonLabel() {
    return this.args.closeButtonLabel ?? this.defaultText('close-button-label');
  }

  // As in Carbon React: the ModalPresence it's in, if no other modal took
  // it first, else its own, with the `enable-presence` flag on or in one.
  @cached
  get presence(): PresenceScope | undefined {
    const outer = this.presenceContext.value;

    if (outer?.presence.claim(this)) {
      return outer;
    }

    if (outer || this.flags.enabled('enable-presence')) {
      return { presence: this.ownPresence, autoEnable: !!outer };
    }

    return undefined;
  }

  get labelId() {
    return `cds--modal-header__label--modal-${this.guid}`;
  }

  get headingId() {
    return `cds--modal-header__heading--modal-${this.guid}`;
  }

  get bodyId() {
    return `cds--modal-body--modal-${this.guid}`;
  }

  get ariaLabel() {
    return (
      this.args.modalLabel || this.args.modalAriaLabel || this.args.modalHeading
    );
  }

  // alertdialog is the only role a <dialog> may take; a passive alert marks
  // its container instead.
  get role() {
    return this.args.alert && !this.args.passiveModal
      ? 'alertdialog'
      : undefined;
  }

  get containerRole() {
    return this.args.alert && this.args.passiveModal ? 'alert' : undefined;
  }

  get loading() {
    return (this.args.loadingStatus ?? 'inactive') !== 'inactive';
  }

  get scrollContent() {
    return !!this.args.hasScrollingContent || this.content.scrollable;
  }

  get threeButtons() {
    return this.args.secondaryButtons?.length === 2;
  }

  // An array of at most two replaces `@secondaryButtonText`, even an empty
  // one, as in Carbon React.
  get secondaryButtons() {
    const buttons = this.args.secondaryButtons;

    return Array.isArray(buttons) && buttons.length <= 2 ? buttons : undefined;
  }

  get hasSecondaryButtons() {
    return this.secondaryButtons !== undefined;
  }

  get closesOnOutsideClick() {
    const { passiveModal, preventCloseOnClickOutside } = this.args;

    return passiveModal
      ? !preventCloseOnClickOutside
      : preventCloseOnClickOutside === false;
  }

  // As in Carbon React: the `@selectorPrimaryFocus` match, else a danger
  // modal's secondary button, else its primary button, or a passive modal's
  // close button (React's ref, on both: the footer's wins). Only this modal's
  // own buttons count, not those of a modal in its body. If the target is
  // disabled, the container: React leaves focus outside, inert here.
  focusTarget = (dialog: HTMLDialogElement) => {
    const container = dialog.querySelector<HTMLElement>(
      '.cds--modal-container',
    );

    if (!container) {
      return;
    }

    const selector =
      this.args.selectorPrimaryFocus ?? '[data-modal-primary-focus]';
    const target =
      container.querySelector<HTMLElement>(selector) ??
      (this.args.danger
        ? container.querySelector<HTMLElement>(
            ':scope > .cds--modal-footer > .cds--btn--secondary',
          )
        : null) ??
      container.querySelector<HTMLElement>(
        this.args.passiveModal
          ? ':scope > .cds--modal-header .cds--modal-close'
          : ':scope > .cds--modal-footer > .cds--btn:last-child',
      );

    return target?.matches(':disabled') ? container : target;
  };

  get focusKey() {
    return `${!!this.args.danger} ${this.args.selectorPrimaryFocus ?? ''}`;
  }

  // Not while its button is disabled, as a browser submits a form, nor on an
  // Enter that something in it used or that ends an IME composition (229 in
  // Safari). Carbon React submits on all of them.
  submitsOn(event: KeyboardEvent) {
    return (
      !!this.args.shouldSubmitOnEnter &&
      event.key === 'Enter' &&
      !event.defaultPrevented &&
      !event.isComposing &&
      event.keyCode !== 229 &&
      !this.args.primaryButtonDisabled &&
      !this.loading
    );
  }

  handleKeyDown = (event: KeyboardEvent) => {
    const target = event.target;
    const container = (event.currentTarget as HTMLElement).querySelector(
      '.cds--modal-container',
    );

    if (
      this.submitsOn(event) &&
      target instanceof Element &&
      container?.contains(target) &&
      !this.isCloseButton(target) &&
      !target.closest('.cds--modal-footer .cds--btn:last-child')
    ) {
      event.stopPropagation();
      this.args.onRequestSubmit?.(event);
    }
  };

  isCloseButton(element: Element) {
    return (
      element.classList.contains('cds--modal-close') ||
      (!this.args.onSecondarySubmit &&
        element.classList.contains('cds--btn--secondary'))
    );
  }

  handleSecondaryClick = (event: MouseEvent) => {
    if (this.args.onSecondarySubmit) {
      this.args.onSecondarySubmit(event);
    } else {
      this.args.onRequestClose?.(event);
    }
  };

  handleCloseClick = (event: MouseEvent) => {
    this.args.onRequestClose?.(event);
  };

  handlePrimaryClick = (event: MouseEvent) => {
    this.args.onRequestSubmit?.(event);
  };

  handleSecondaryButtonClick = (
    button: ModalSecondaryButton,
    event: MouseEvent,
  ) => {
    button.onClick?.(event);
  };

  <template>
    {{~this.flags.marker~}}
    {{~this.presenceContext.marker~}}
    <ModalDialog
      @open={{@open}}
      @presence={{this.presence}}
      @onRequestClose={{@onRequestClose}}
      @closesOnOutsideClick={{this.closesOnOutsideClick}}
      @focusTarget={{this.focusTarget}}
      @focusKey={{this.focusKey}}
      @launcherButtonRef={{@launcherButtonRef}}
      id={{@id}}
      class="{{unless @passiveModal 'cds--modal-tall'}}
        {{if @danger 'cds--modal--danger'}}
        {{if (has-block 'decorator') 'cds--modal--decorator'}}"
      role={{this.role}}
      aria-label={{this.ariaLabel}}
      aria-describedby={{if this.role this.bodyId}}
      ...attributes
      {{on "keydown" this.handleKeyDown}}
    ><div
        class="cds--modal-container
          {{if @size (concat 'cds--modal-container--' @size)}}
          {{if @isFullWidth 'cds--modal-container--full-width'}}"
        role={{this.containerRole}}
        tabindex="-1"
      >
        <div class="cds--modal-header">
          {{! A passive modal has its close button first, as in Carbon React. }}
          {{#if @passiveModal}}
            <ModalCloseButton
              @label={{this.closeButtonLabel}}
              @onClick={{this.handleCloseClick}}
            />
          {{/if}}
          {{#if @modalLabel}}
            <h2
              id={{this.labelId}}
              class="cds--modal-header__label"
              dir="auto"
              {{followTextDirection}}
            >{{@modalLabel}}</h2>
          {{/if}}
          <h2
            id={{this.headingId}}
            class="cds--modal-header__heading"
            dir="auto"
            {{followTextDirection}}
          >{{@modalHeading}}</h2>
          {{#if (has-block "decorator")}}
            <div class="cds--modal--inner__decorator">
              {{~yield (component AILabel size="sm") to="decorator"~}}
            </div>
          {{/if}}
          {{#unless @passiveModal}}
            <ModalCloseButton
              @label={{this.closeButtonLabel}}
              @onClick={{this.handleCloseClick}}
            />
          {{/unless}}
        </div>
        <div
          id={{this.bodyId}}
          class="cds--modal-content cds--layer-two
            {{if this.scrollContent 'cds--modal-scroll-content'}}
            {{if
              (lte this.content.height 300)
              'cds--modal-scroll-content--no-fade'
            }}"
          tabindex={{if this.scrollContent "0"}}
          role={{if this.scrollContent "region"}}
          aria-label={{if this.scrollContent this.ariaLabel}}
          aria-labelledby={{if
            this.scrollContent
            (if @modalLabel this.labelId this.headingId)
          }}
          {{this.content.measure}}
        >
          {{~this.bodyLayer.start~}}
          {{~yield~}}
        </div>
        {{#unless @passiveModal}}
          <div
            class="cds--btn-set cds--modal-footer
              {{if this.threeButtons 'cds--modal-footer--three-button'}}"
            aria-busy={{if this.loading "true" "false"}}
          >
            {{#if this.hasSecondaryButtons}}
              {{#each this.secondaryButtons key="@index" as |secondary|}}
                <button
                  class="cds--btn cds--btn--secondary"
                  type="button"
                  {{on "click" (fn this.handleSecondaryButtonClick secondary)}}
                >{{secondary.buttonText}}</button>
              {{/each}}
            {{else if @secondaryButtonText}}
              <button
                class="cds--btn cds--btn--secondary"
                type="button"
                disabled={{this.loading}}
                {{on "click" this.handleSecondaryClick}}
              >{{@secondaryButtonText}}</button>
            {{/if}}
            <button
              class="cds--btn
                {{if @danger 'cds--btn--danger' 'cds--btn--primary'}}
                {{if this.loading 'cds--btn--loading'}}"
              type="button"
              disabled={{or this.loading @primaryButtonDisabled}}
              aria-describedby={{if
                (and @danger @dangerDescription)
                (concat this.guid "-danger-description")
              }}
              {{on "click" this.handlePrimaryClick}}
            >
              {{~#if (and @danger @dangerDescription)~}}
                <span
                  id="{{this.guid}}-danger-description"
                  class="cds--visually-hidden"
                >{{@dangerDescription}}</span>
              {{~/if~}}
              {{~#if this.loading~}}
                <InlineLoading
                  @status={{@loadingStatus}}
                  @description={{@loadingDescription}}
                  @iconDescription={{@loadingIconDescription}}
                  @onSuccess={{@onLoadingSuccess}}
                  class="cds--inline-loading--btn"
                />
              {{~else~}}
                {{@primaryButtonText}}
              {{~/if~}}
            </button>
          </div>
        {{/unless}}
      </div></ModalDialog>
  </template>
}
