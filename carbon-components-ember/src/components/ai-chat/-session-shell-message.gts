/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { cached } from '@glimmer/tracking';
import FileUploadItem from './file-upload-item.gts';
import Markdown from './markdown.gts';
import MessageItemShell from './message-item-shell.gts';
import Processing from './processing.gts';
import SystemMessage from './system-message.gts';
import UserAvatar from './user-avatar.gts';
import UserMessageContent from './user-message-content.gts';
import ChatBot from '../icons/chat-bot.ts';
import { textDefaults } from '../../utils/translator.ts';

import type { ChatMessage } from '../../services/ai-chat-session.ts';
import type { MessageItemShellSignature } from './message-item-shell.gts';
import type { SessionShellSignature } from './session-shell.gts';

export interface SessionShellMessageSignature {
  Element: MessageItemShellSignature['Element'];
  Args: {
    message: ChatMessage;
    /** The id of what describes the message's button. */
    contentId: string;
    assistantName: string;
    assistantAvatarUrl: SessionShellSignature['Args']['assistantAvatarUrl'];
  };
  Blocks: {
    /** Replaces the message's text. */
    default: [];
    /** Beside the sender's name, such as a `ReasoningStepsToggle`. */
    reasoning: [];
    /** Below the content, in place of the files sent with it. */
    attachment: [];
    /** Below everything else, such as `FeedbackButtons`. */
    footer: [];
  };
}

/** One of `SessionShell`'s messages, with who it's from. */
export default class SessionShellMessage extends Component<SessionShellMessageSignature> {
  defaultText = textDefaults(this, 'ai-chat.session-shell', {
    attachments: 'Attachments',
    stopped: 'Response stopped',
    you: 'You',
  });

  get isAnswer() {
    return this.args.message.role === 'assistant';
  }

  get sender() {
    return this.isAnswer ? this.args.assistantName : this.defaultText('you');
  }

  // A paragraph for each line.
  @cached
  get content() {
    return {
      type: 'doc',
      content: this.args.message.text.split('\n').map((line) => ({
        type: 'paragraph',
        content: line ? [{ type: 'text', text: line }] : [],
      })),
    };
  }

  <template>
    <MessageItemShell
      @rowType={{if this.isAnswer "response" "request"}}
      ...attributes
    >
      <:byline as |Byline|>
        {{#if this.isAnswer}}
          <Byline @label={{this.sender}}>
            <:avatar>
              {{#if @assistantAvatarUrl}}
                <UserAvatar
                  @name={{this.sender}}
                  @image={{@assistantAvatarUrl}}
                  @width="28px"
                  @height="28px"
                />
              {{else}}
                <ChatBot @svgClass="cds-aichat-session-shell__avatar" />
              {{/if}}
            </:avatar>
            <:reasoning>{{yield to="reasoning"}}</:reasoning>
          </Byline>
        {{else}}
          <Byline @label={{this.sender}} />
        {{/if}}
      </:byline>
      <:default>
        <div id={{@contentId}}>
          {{~#if (has-block)~}}
            {{~yield~}}
          {{~else if this.isAnswer~}}
            {{~#if @message.text~}}
              <Markdown
                @markdown={{@message.text}}
                @streaming={{@message.streaming}}
              />
            {{~else if @message.streaming~}}
              <Processing @loop={{true}} @quickLoad={{true}} />
            {{~/if~}}
          {{~else if @message.text~}}
            <UserMessageContent @content={{this.content}} />
          {{~/if~}}
          {{~#if @message.cancelled~}}
            <SystemMessage
              class="cds-aichat-session-shell__stopped"
              @inline={{true}}
              @responseStopped={{true}}
            >{{this.defaultText "stopped"}}</SystemMessage>
          {{~/if~}}
        </div>
      </:default>
      <:attachment>
        {{~#if @message.attachments.length~}}
          {{! The message's handle is described by it, a caller's block too. }}
          <div
            id="{{@contentId}}-files"
            class="cds-aichat-session-shell__files"
          >
            {{~#if (has-block "attachment")~}}
              {{~yield to="attachment"~}}
            {{~else~}}
              {{! Safari takes a list without markers for no list. }}
              <ul
                role="list"
                class="cds-aichat-session-shell__attachments"
                aria-label={{this.defaultText "attachments"}}
              >
                {{#each @message.attachments key="id" as |attachment|}}
                  <li>
                    <FileUploadItem @upload={{attachment}} @readOnly={{true}} />
                  </li>
                {{/each}}
              </ul>
            {{~/if~}}
          </div>
        {{~else~}}
          {{~yield to="attachment"~}}
        {{~/if~}}
      </:attachment>
      <:footer>{{yield to="footer"}}</:footer>
    </MessageItemShell>
  </template>
}
