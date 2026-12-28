/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { concat } from '@ember/helper';
import MessageByline from './message-byline.gts';
import './message-item-shell.scss';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';

/** Whether a row is sent by the user or received from the assistant. */
export type MessageItemShellRowType = 'request' | 'response';

export interface MessageItemShellSignature {
  Element: HTMLDivElement;
  Args: {
    /** Whether the row is a request (outbound) or a response (inbound). Controls the layout direction. */
    rowType?: MessageItemShellRowType;
    /**
     * Breaks the content out of the inset column.
     * @default false
     */
    fullWidth?: boolean;
    /**
     * Hides the avatar in the byline. The label and timestamp remain visible. Applies to both row types.
     * @default false
     */
    hideAvatar?: boolean;
  };
  Blocks: {
    /** The byline area, yielding a `MessageByline` that follows `@hideAvatar`. */
    byline: [MessageByline: WithBoundArgs<typeof MessageByline, 'hideAvatar'>];
    /** The message content. */
    default: [];
    /** File upload chips or other attachments. The shell adds no announcements; the content decides what screen readers hear. */
    attachment: [];
    /** Footer content from the host. */
    footer: [];
  };
}

/**
 * The frame for one message row, with places for the byline, content,
 * attachments and footer. It knows nothing about message data or response
 * types: request and response rows use the same shell, and `@rowType`
 * controls the layout.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-message-item-shell`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/message-item-shell).
 */
const MessageItemShell: TOC<MessageItemShellSignature> = <template>
  <div
    class="cds-aichat-message-item-shell
      {{if @rowType (concat 'cds-aichat-message-item-shell--' @rowType)}}
      {{if @fullWidth 'cds-aichat-message-item-shell--full-width'}}
      {{if @hideAvatar 'cds-aichat-message-item-shell--hide-avatar'}}"
    ...attributes
  >
    <div class="cds-aichat-message-item-shell__byline">
      {{~yield (component MessageByline hideAvatar=@hideAvatar) to="byline"~}}
    </div>
    <div class="cds-aichat-message-item-shell__body">
      <div class="cds-aichat-message-item-shell__content">
        {{~yield~}}
      </div>
      <div class="cds-aichat-message-item-shell__attachment">
        {{~yield to="attachment"~}}
      </div>
      <div class="cds-aichat-message-item-shell__footer">
        {{~yield to="footer"~}}
      </div>
    </div>
  </div>
</template>;

export default MessageItemShell;
