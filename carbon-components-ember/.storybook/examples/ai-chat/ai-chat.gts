import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { registerDestructor } from '@ember/destroyable';
import { trackedMap } from '@ember/reactive/collections';
import { service } from '@ember/service';

import ChatButton from '../../../src/components/ai-chat/chat-button.gts';
import ChatHeader from '../../../src/components/ai-chat/chat-header.gts';
import ChatShell from '../../../src/components/ai-chat/chat-shell.gts';
import InputSendControl from '../../../src/components/ai-chat/input-send-control.gts';
import MessageItemShell from '../../../src/components/ai-chat/message-item-shell.gts';
import MessagesShell from '../../../src/components/ai-chat/messages-shell.gts';
import Processing from '../../../src/components/ai-chat/processing.gts';
import PromptLine from '../../../src/components/ai-chat/prompt-line.gts';
import PromptLineShell from '../../../src/components/ai-chat/prompt-line-shell.gts';
import UserMessageContent from '../../../src/components/ai-chat/user-message-content.gts';
import Restart from '../../../src/components/icons/restart.ts';
import Answer, { AnswerDetails } from './answer.gts';
import { PROMPTS, reply } from './backend.ts';

import './ai-chat.css';

import type Owner from '@ember/owner';
import type { ChatShellSignature } from '../../../src/components/ai-chat/chat-shell.gts';
import type { PromptLineApi } from '../../../src/components/ai-chat/prompt-line.gts';
import type {
  ChatMessage,
  ChatSession,
} from '../../../src/services/ai-chat-session.ts';
import type ChatSessionService from '../../../src/services/ai-chat-session.ts';

// A whole chat from the AI Chat components, with a pretend backend. Copy this
// folder into your app, import the components from the package, and answer from
// your own server in backend.ts:
//
//   import { ChatButton, ChatHeader, … } from 'carbon-components-ember/ai-chat';
//   import { Restart } from 'carbon-components-ember/icons';

export interface AIChatSignature {
  Element: HTMLDivElement;
  Args: {
    /** Names the chat's session, which the `carbon.ai-chat-session` service keeps. */
    instanceId?: string;
    /** Whether the chat has Carbon's AI theme. */
    aiEnabled?: ChatShellSignature['Args']['aiEnabled'];
    /** How long the pretend backend waits before each word, in milliseconds. */
    delay?: number;
    /** Called with each prompt the user sends. */
    onSend?: (prompt: string) => void;
  };
}

/** A prompt as `UserMessageContent` takes it, a paragraph for each line. */
const documentOf = (text: string) => ({
  type: 'doc',
  content: text.split('\n').map((line) => ({
    type: 'paragraph',
    content: line ? [{ type: 'text', text: line }] : [],
  })),
});

export default class AIChat extends Component<AIChatSignature> {
  @service('carbon.ai-chat-session') declare sessions: ChatSessionService;

  session: ChatSession;
  details = trackedMap<string, AnswerDetails>();
  @tracked announcement = '';

  #promptLine?: PromptLineApi;

  constructor(owner: Owner, args: AIChatSignature['Args']) {
    super(owner, args);
    this.session = this.sessions.for(args.instanceId);
    this.session.on('send', this.answer);
    registerDestructor(this, () => {
      this.session.off('send', this.answer);
      this.session.cancelStreaming();
    });
  }

  get actions() {
    return [
      { text: 'Restart conversation', icon: Restart, onClick: this.restart },
    ];
  }

  get hasDraft() {
    return this.session.draft.trim().length > 0;
  }

  /** Whether the assistant has nothing to show yet. */
  get isWaiting() {
    const { streamingMessageId, messages } = this.session;
    const details = this.details.get(streamingMessageId ?? '');

    return Boolean(
      details &&
      !details.thoughts.length &&
      !details.calls.length &&
      !messages.at(-1)?.text,
    );
  }

  detailsOf = (message: ChatMessage) => this.details.get(message.id);

  setPromptLine = (promptLine: PromptLineApi) => {
    this.#promptLine = promptLine;
  };

  send = (prompt?: string) => {
    // One answer at a time.
    if (this.session.isStreaming) {
      return;
    }

    this.session.send(prompt);
    // What was pressed, a suggestion or the send button, is gone.
    this.#promptLine?.focus();
  };

  sendDraft = () => {
    this.send();
  };

  stop = () => {
    this.session.cancelStreaming();
    this.announcement = 'Answer stopped.';
    this.#promptLine?.focus();
  };

  restart = () => {
    this.session.restart();
    this.details.clear();
    this.announcement = '';
    this.#promptLine?.focus();
  };

  answer = ({ text: prompt }: ChatMessage) => {
    this.args.onSend?.(prompt);
    void this.streamReply(prompt);
  };

  async streamReply(prompt: string) {
    const { id } = this.session.receive('', { streaming: true });
    const signal = this.session.getAbortSignal(id);
    const details = new AnswerDetails();

    this.details.set(id, details);
    // Screen readers read the same text again only once it has been away.
    this.announcement = '';

    try {
      for await (const part of reply(prompt, {
        signal,
        delay: this.args.delay,
      })) {
        if (part.type === 'text') {
          this.session.appendChunk(id, part.text);
        } else {
          details.add(part);
        }
      }
    } catch {
      // Stopped by the user, or the chat is gone.
      if (signal?.aborted) {
        return;
      }

      details.failed = true;
    }

    this.session.finalizeStreaming(id);
    this.announcement = details.failed
      ? 'The answer failed.'
      : 'The assistant answered.';
  }

  <template>
    <ChatShell
      class="ai-chat-example"
      @aiEnabled={{@aiEnabled}}
      @showFrame={{true}}
      @cornerAll="round"
      @contentMaxWidth={{true}}
      ...attributes
    >
      <:header>
        <ChatHeader
          @headerTitle="Operations"
          @headerName="Assistant"
          @actions={{this.actions}}
        />
      </:header>
      <:messages>
        {{#if this.session.messages.length}}
          <MessagesShell
            @topHandleLabel="Start of the conversation"
            @bottomHandleLabel="End of the conversation"
            @scrollDownButtonLabel="Newest message"
          >
            <:default as |row|>
              {{#each this.session.messages key="id" as |message|}}
                {{#let (this.detailsOf message) as |details|}}
                  {{#if details}}
                    <Answer
                      class="ai-chat-example__message"
                      id={{message.id}}
                      @message={{message}}
                      @details={{details}}
                      {{row response=true streaming=message.streaming}}
                    />
                  {{else}}
                    <MessageItemShell
                      class="ai-chat-example__message"
                      id={{message.id}}
                      @rowType="request"
                      {{row pinnable=true}}
                    >
                      <:byline as |Byline|><Byline @label="You" /></:byline>
                      <:default>
                        <UserMessageContent
                          @content={{documentOf message.text}}
                        />
                      </:default>
                    </MessageItemShell>
                  {{/if}}
                {{/let}}
              {{/each}}
            </:default>
            <:processing>
              {{#if this.isWaiting}}
                <Processing
                  class="ai-chat-example__waiting"
                  @loop={{true}}
                  @quickLoad={{true}}
                />
              {{/if}}
            </:processing>
          </MessagesShell>
        {{else}}
          <div class="ai-chat-example__welcome">
            <h2 class="ai-chat-example__greeting">Hello! What would you like to
              know?</h2>
            <ul class="ai-chat-example__suggestions">
              {{#each PROMPTS key="@identity" as |prompt|}}
                <li>
                  <ChatButton
                    @isQuickAction={{true}}
                    {{on "click" (fn this.send prompt)}}
                  >{{prompt}}</ChatButton>
                </li>
              {{/each}}
            </ul>
          </div>
        {{/if}}
        <span
          class="cds--visually-hidden"
          aria-live="polite"
        >{{this.announcement}}</span>
      </:messages>
      <:input>
        <div class="ai-chat-example__input">
          <PromptLineShell @rounded={{true}}>
            <:editor>
              <PromptLine
                @content={{this.session.draft}}
                @placeholder="Ask about your services…"
                @ariaLabel="Message"
                @onChange={{this.session.setDraft}}
                @onSendIntent={{this.sendDraft}}
                @onReady={{this.setPromptLine}}
              />
            </:editor>
            <:sendControl>
              <InputSendControl
                @hasValidInput={{this.hasDraft}}
                @isStopStreamingButtonVisible={{this.session.isStreaming}}
                @onSend={{this.sendDraft}}
                @onStopStreaming={{this.stop}}
              />
            </:sendControl>
          </PromptLineShell>
        </div>
      </:input>
    </ChatShell>
  </template>
}
