/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import './message-byline.scss';

export interface MessageBylineSignature {
  Element: HTMLDivElement;
  Args: {
    /** The sender name to display. */
    label?: string;
    /** The formatted time string for the message. The host formats it. */
    timestamp?: string;
    /**
     * Renders no avatar box, whatever the `avatar` block holds.
     * `MessageItemShell` sets it from its own `@hideAvatar`.
     */
    hideAvatar?: boolean;
  };
  Blocks: {
    /**
     * Optional avatar, centered in a fixed square box. Passing the block
     * renders the box, even when the block renders nothing, so leave it out
     * (or set `@hideAvatar`) when there's no avatar to show.
     */
    avatar: [];
    /**
     * Optional reasoning steps control, such as a `ReasoningStepsToggle`,
     * after a separator. The group hides itself when the block renders no
     * element.
     */
    reasoning: [];
  };
}

/**
 * The top section of a message: an optional avatar, the sender label, a
 * timestamp and optional reasoning controls. It knows nothing about message
 * data; the host supplies every value. Passing the `avatar` block
 * renders its box, so leave it out when there is no avatar to show.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-message-byline`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/message-byline).
 */
export default class MessageByline extends Component<MessageBylineSignature> {
  get text() {
    return [this.args.label, this.args.timestamp].filter(Boolean).join(' ');
  }

  <template>
    <div class="cds-aichat-message-byline" ...attributes>
      {{~#unless @hideAvatar~}}
        {{~#if (has-block "avatar")~}}
          <span class="cds-aichat-message-byline__avatar">
            {{~yield to="avatar"~}}
          </span>
        {{~/if~}}
      {{~/unless~}}
      <span class="cds-aichat-message-byline__label">{{this.text}}</span>
      <span
        class="cds-aichat-message-byline__reasoning"
        hidden={{unless (has-block "reasoning") true}}
      >
        <span
          class="cds-aichat-message-byline__reasoning-separator"
          aria-hidden="true"
        >|</span>
        {{~yield to="reasoning"~}}
      </span>
    </div>
  </template>
}
