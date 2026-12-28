/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { ArgState } from '../../utils/arg-state.ts';
import { textDefaults } from '../../utils/translator.ts';
import IconButton from '../icon-button.gts';
import ChevronDown from '../icons/chevron-down.ts';
import ChevronUp from '../icons/chevron-up.ts';
import WarningFilled from '../icons/warning-filled.ts';
import './error-message.scss';

export interface ErrorMessageSignature {
  Element: HTMLDivElement;
  Args: {
    /** What went wrong, in a few words. */
    title?: string;
    /** A longer description, on the line below the title. */
    description?: string;
    /**
     * Starts with the description hidden, and adds a button that shows and hides it.
     * @default false
     */
    collapsible?: boolean;
    /**
     * Puts the icon after the text, as in a fullscreen chat.
     * @default false
     */
    fullscreen?: boolean;
  };
}

/**
 * An error above the prompt line, for `PromptLineShell`'s `<:fieldMessaging>`.
 * Upstream doesn't announce it, so pass `role="alert"` where nothing else in
 * the chat does, unless it's `@collapsible`: the alert would include its
 * button's label.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-error-message`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/prompt-line).
 */
export default class ErrorMessage extends Component<ErrorMessageSignature> {
  defaultText = textDefaults(this, 'ai-chat.error-message', {
    collapse: 'Collapse error message',
    expand: 'Expand error message',
  });

  #collapsed = new ArgState(() => Boolean(this.args.collapsible));

  get isExpanded() {
    return !this.#collapsed.value;
  }

  get hasToggle() {
    return Boolean(this.args.collapsible && this.args.description);
  }

  get toggleLabel() {
    return this.defaultText(this.isExpanded ? 'collapse' : 'expand');
  }

  toggle = () => {
    this.#collapsed.value = this.isExpanded;
  };

  <template>
    <div class="cds-aichat-error-message" ...attributes>
      <div
        class="cds-aichat-error-message__content
          {{unless
            this.hasToggle
            'cds-aichat-error-message__content--no-toggle'
          }}
          {{if this.isExpanded 'cds-aichat-error-message__content--expanded'}}"
      >
        {{#unless @fullscreen}}
          <span class="cds-aichat-error-message__icon"><WarningFilled
              @size="16"
            /></span>
        {{/unless}}
        <div
          class="cds-aichat-error-message__text
            {{if this.isExpanded 'cds-aichat-error-message__text--expanded'}}"
        >
          {{~@title}}<br />{{if this.isExpanded @description~}}
        </div>
        {{#if @fullscreen}}
          <span class="cds-aichat-error-message__icon"><WarningFilled
              @size="16"
            /></span>
        {{/if}}
      </div>
      {{#if this.hasToggle}}
        <IconButton
          class="cds-aichat-error-message__toggle"
          @kind="ghost"
          @size="sm"
          @align="top-end"
          @label={{this.toggleLabel}}
          {{on "click" this.toggle}}
        >
          {{~#if this.isExpanded~}}
            <ChevronUp @size="16" />
          {{~else~}}
            <ChevronDown @size="16" />
          {{~/if~}}
        </IconButton>
      {{/if}}
    </div>
  </template>
}
