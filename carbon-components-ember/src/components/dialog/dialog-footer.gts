/**
 * Copyright IBM Corp. 2025, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import Button from '../button.gts';
import ButtonSet from '../button-set.gts';
import InlineLoading from '../inline-loading.gts';
import modifierByValue from '../../modifiers/modifier-by-value.ts';
import { textDefaults } from '../../utils/translator.ts';

import type Dialog from '../dialog.gts';
import type { ButtonSetSignature } from '../button-set.gts';
import type { InlineLoadingSignature } from '../inline-loading.gts';

export interface DialogSecondaryButton {
  /** The button's text. */
  buttonText: string;
  /** Called when the button is clicked. */
  onClick: (event: MouseEvent) => void;
}

export interface DialogFooterSignature {
  Element: ButtonSetSignature['Element'];
  Args: {
    /** @internal The dialog, bound by `Dialog`, whose opening focuses a danger footer's secondary button. */
    dialog?: Dialog;
    /**
     * Specify whether the Dialog is for dangerous actions
     * @default false
     */
    danger?: boolean;
    /**
     * Specify the message read by screen readers for the danger primary
     * button. Defaults to an empty string; provide localized text to opt in.
     */
    dangerDescription?: string;
    /** Specify the description for the loading text */
    loadingDescription?: string;
    /** Specify the description for the loading icon */
    loadingIconDescription?: string;
    /**
     * Specify loading status.
     * @default 'inactive'
     */
    loadingStatus?: InlineLoadingSignature['Args']['status'];
    /** Provide an optional handler to be invoked when loading is successful */
    onLoadingSuccess?: () => void;
    /** Specify a handler for closing dialog (secondary button) */
    onRequestClose?: (event: MouseEvent) => void;
    /** Specify a handler for submitting dialog (primary button) */
    onRequestSubmit?: (event: MouseEvent) => void;
    /**
     * Specify a handler for the secondary button. Useful if separate handler
     * from `@onRequestClose` is desirable
     */
    onSecondarySubmit?: (event: MouseEvent) => void;
    /**
     * Specify whether the Button should be disabled, or not
     * @default false
     */
    primaryButtonDisabled?: boolean;
    /**
     * Specify the text for the primary button.
     * @default 'Save'
     */
    primaryButtonText?: string;
    /**
     * Specify the text for the secondary button.
     * @default 'Cancel'
     */
    secondaryButtonText?: string;
    /**
     * Specify an array of config objects for secondary buttons, at most two.
     * They replace `@secondaryButtonText`.
     */
    secondaryButtons?: DialogSecondaryButton[];
  };
  Blocks: {
    /** Your own buttons, in place of the ones its arguments make. */
    default: [];
  };
}

/**
 * A `Dialog`'s footer: a secondary and a primary button, which a block
 * replaces. A loading primary button shows an `InlineLoading`.
 */
export default class DialogFooter extends Component<DialogFooterSignature> {
  defaultText = textDefaults(this, 'dialog-footer', {
    'primary-button-text': 'Save',
    'secondary-button-text': 'Cancel',
  });

  get isOpen() {
    return !!this.args.dialog?.isOpen;
  }

  get loading() {
    return (this.args.loadingStatus ?? 'inactive') !== 'inactive';
  }

  get primaryButtonText() {
    return (
      this.args.primaryButtonText ?? this.defaultText('primary-button-text')
    );
  }

  get secondaryButtonText() {
    return (
      this.args.secondaryButtonText ?? this.defaultText('secondary-button-text')
    );
  }

  // An array of at most two replaces `@secondaryButtonText`, even an empty
  // one, as in Carbon React.
  get secondaryButtons() {
    const buttons = this.args.secondaryButtons;

    return Array.isArray(buttons) && buttons.length <= 2 ? buttons : undefined;
  }

  get threeButtons() {
    return this.args.secondaryButtons?.length === 2;
  }

  // As in Carbon React, a danger footer's secondary button takes focus when
  // its dialog opens, as the safer choice.
  focusSecondary = modifierByValue(
    (footer: HTMLElement, danger: boolean | undefined, open: boolean) => {
      void open;

      if (!danger) {
        return;
      }

      const frame = requestAnimationFrame(() =>
        footer.querySelector<HTMLElement>('.cds--btn--secondary')?.focus(),
      );

      return () => cancelAnimationFrame(frame);
    },
  );

  handleSecondaryClick = (event: MouseEvent) => {
    const { onSecondarySubmit, onRequestClose } = this.args;

    (onSecondarySubmit ?? onRequestClose)?.(event);
  };

  handleSecondaryButtonClick = (
    button: DialogSecondaryButton,
    event: MouseEvent,
  ) => {
    button.onClick?.(event);
  };

  handlePrimaryClick = (event: MouseEvent) => {
    this.args.onRequestSubmit?.(event);
  };

  <template>
    {{#if (has-block)}}
      <ButtonSet
        class="cds--dialog-footer
          {{if this.threeButtons 'cds--dialog-footer--three-button'}}"
        ...attributes
      >{{yield}}</ButtonSet>
    {{else}}
      <ButtonSet
        class="cds--dialog-footer
          {{if this.threeButtons 'cds--dialog-footer--three-button'}}"
        aria-busy={{if this.loading "true" "false"}}
        ...attributes
        {{this.focusSecondary @danger this.isOpen}}
      >
        {{~#if (eq this.secondaryButtons undefined)~}}
          {{~#if this.secondaryButtonText~}}
            <Button
              @kind="secondary"
              @disabled={{this.loading}}
              {{on "click" this.handleSecondaryClick}}
            >{{this.secondaryButtonText}}</Button>
          {{~/if~}}
        {{~else~}}
          {{~#each this.secondaryButtons key="@index" as |secondary|~}}
            <Button
              @kind="secondary"
              {{on "click" (fn this.handleSecondaryButtonClick secondary)}}
            >{{secondary.buttonText}}</Button>
          {{~/each~}}
        {{~/if~}}
        <Button
          @kind={{if @danger "danger" "primary"}}
          @dangerDescription={{@dangerDescription}}
          @disabled={{or this.loading @primaryButtonDisabled}}
          class={{if this.loading "cds--btn--loading"}}
          {{on "click" this.handlePrimaryClick}}
        >
          {{~#if this.loading~}}
            <InlineLoading
              @status={{@loadingStatus}}
              @description={{@loadingDescription}}
              @iconDescription={{@loadingIconDescription}}
              @onSuccess={{@onLoadingSuccess}}
              class="cds--inline-loading--btn"
            />
          {{~else~}}
            {{this.primaryButtonText}}
          {{~/if~}}
        </Button>
      </ButtonSet>
    {{/if}}
  </template>
}
