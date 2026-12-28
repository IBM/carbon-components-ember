/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import Button from '../button.gts';
import ChevronLeft from '../icons/chevron-left.ts';
import { textDefaults } from '../../utils/translator.ts';
import './chat-history.scss';

export interface ChatHistoryHeaderSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * The title.
     * @default 'Chats'
     */
    headerTitle?: string;
    /**
     * The close button's label.
     * @default 'Close chat history'
     */
    closeButtonLabel?: string;
    /**
     * Renders the close button.
     * @default false
     */
    showCloseAction?: boolean;
    /** Called when the close button is clicked. */
    onClose?: () => void;
  };
}

/**
 * Title bar for a `ChatHistoryShell`, with an optional close button.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-history-header`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/chat-history).
 */
export default class ChatHistoryHeader extends Component<ChatHistoryHeaderSignature> {
  defaultText = textDefaults(this, 'ai-chat.chat-history-header', {
    'close-button-label': 'Close chat history',
    'header-title': 'Chats',
  });

  handleClose = () => this.args.onClose?.();

  <template>
    <div class="cds-aichat-history-header" ...attributes>
      {{#if @showCloseAction}}
        <Button
          @kind="ghost"
          @hasIconOnly={{true}}
          @iconDescription={{or
            @closeButtonLabel
            (this.defaultText "close-button-label")
          }}
          @tooltipPosition="bottom"
          @size="md"
          class="cds-aichat-history-header__close-button"
          {{on "click" this.handleClose}}
        >
          <ChevronLeft @size="16" />
        </Button>
      {{/if}}
      <span class="cds-aichat-history-header__title">{{or
          @headerTitle
          (this.defaultText "header-title")
        }}</span>
    </div>
  </template>
}
