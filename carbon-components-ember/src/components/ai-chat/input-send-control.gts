/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import rightToLeft from '../../modifiers/right-to-left.ts';
import { textDefaults } from '../../utils/translator.ts';
import Button from '../button.gts';
import Send from '../icons/send.ts';
import SendFilled from '../icons/send-filled.ts';
import StopStreamingButton from './stop-streaming-button.gts';
import './input-send-control.scss';

export interface InputSendControlSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * Whether the input has something to send. Without it, the send button is disabled.
     * @default false
     */
    hasValidInput?: boolean;
    /**
     * Whether the whole input is disabled, and the send button with it.
     * @default false
     */
    disabled?: boolean;
    /**
     * Disables only the send button.
     * @default false
     */
    disableSend?: boolean;
    /**
     * Shows the stop button in place of the send button, while a response streams.
     * @default false
     */
    isStopStreamingButtonVisible?: boolean;
    /**
     * Disables the stop button.
     * @default false
     */
    isStopStreamingButtonDisabled?: boolean;
    /**
     * Names the send button, in its tooltip.
     * @default 'Send'
     */
    buttonLabel?: string;
    /**
     * Names the stop button, in its tooltip.
     * @default 'Stop response'
     */
    stopResponseLabel?: string;
    /** The send button's `data-testid`. */
    testId?: string;
    /** Called when the send button is clicked. */
    onSend?: () => void;
    /** Called when the stop button is clicked. */
    onStopStreaming?: () => void;
  };
}

/**
 * Follows whether the user is moving through the suggestions of the
 * `PromptLineAutocomplete` in the same `PromptLineShell`.
 */
const followSuggestions = modifier(
  (element: HTMLElement, [onNavigated]: [(navigated: boolean) => void]) => {
    const source =
      element.closest('.cds-aichat-prompt-line-shell') ?? element.parentElement;

    const handler = (event: Event) =>
      onNavigated(
        (event as CustomEvent<{ navigated: boolean }>).detail.navigated,
      );

    source?.addEventListener('cds-aichat-autocomplete-navigated', handler);

    return () =>
      source?.removeEventListener('cds-aichat-autocomplete-navigated', handler);
  },
);

/**
 * The prompt line's send button, which becomes a stop button while a response
 * streams. It goes in `PromptLineShell`'s `<:sendControl>`. While the user
 * moves through the suggestions of a `PromptLineAutocomplete` in the same
 * shell, where Enter picks one, it doesn't send.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-input-send-control`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/prompt-line).
 */
export default class InputSendControl extends Component<InputSendControlSignature> {
  defaultText = textDefaults(this, 'ai-chat.input-send-control', {
    'button-label': 'Send',
    'stop-response-label': 'Stop response',
  });

  @tracked isRightToLeft = false;
  @tracked isNavigatingSuggestions = false;

  // Pressing the button takes focus from the editor, which closes the
  // suggestions before the click arrives.
  #wasNavigatingOnPress = false;

  get buttonLabel() {
    return this.args.buttonLabel ?? this.defaultText('button-label');
  }

  get stopResponseLabel() {
    return (
      this.args.stopResponseLabel ?? this.defaultText('stop-response-label')
    );
  }

  get isSendDisabled() {
    const { hasValidInput, disabled, disableSend } = this.args;

    return (
      !hasValidInput ||
      Boolean(disabled) ||
      Boolean(disableSend) ||
      this.isNavigatingSuggestions
    );
  }

  setRightToLeft = () => {
    this.isRightToLeft = true;
  };

  setNavigated = (navigated: boolean) => {
    this.isNavigatingSuggestions = navigated;
  };

  handlePress = (event: PointerEvent) => {
    this.#wasNavigatingOnPress = this.isNavigatingSuggestions;

    if (this.isNavigatingSuggestions) {
      // Keeps the focus in the editor.
      event.preventDefault();
    }
  };

  send = (event: MouseEvent) => {
    // The keyboard and assistive technology click without a press.
    const isBlocked = event.detail > 0 && this.#wasNavigatingOnPress;

    this.#wasNavigatingOnPress = false;

    if (!isBlocked && !this.isSendDisabled) {
      this.args.onSend?.();
    }
  };

  stop = () => {
    this.args.onStopStreaming?.();
  };

  <template>
    <div
      class="cds-aichat-input-send-control"
      ...attributes
      {{rightToLeft this.setRightToLeft}}
      {{followSuggestions this.setNavigated}}
      {{! It sees the press before the focus moves, and acts on the click. }}
      {{! eslint-disable-next-line ember/template-no-pointer-down-event-binding }}
      {{on "pointerdown" this.handlePress capture=true}}
    >
      {{~#if @isStopStreamingButtonVisible~}}
        <StopStreamingButton
          @label={{this.stopResponseLabel}}
          @disabled={{@isStopStreamingButtonDisabled}}
          @tooltipAlignment={{if this.isRightToLeft "top-start" "top-end"}}
          {{on "click" this.stop}}
        />
      {{~else~}}
        <Button
          class="cds-aichat-input-send-control__send-button"
          data-testid={{@testId}}
          @kind="ghost"
          @size="sm"
          @hasIconOnly={{true}}
          @iconDescription={{this.buttonLabel}}
          @tooltipAlignment={{if this.isRightToLeft "start" "end"}}
          @disabled={{this.isSendDisabled}}
          {{on "click" this.send}}
        >
          {{~#if @hasValidInput~}}
            <SendFilled @size="16" />
          {{~else~}}
            <Send @size="16" />
          {{~/if~}}
        </Button>
      {{~/if~}}
    </div>
  </template>
}
