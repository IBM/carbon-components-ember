import Component from '@glimmer/component';
import { registerDestructor } from '@ember/destroyable';
import { trackedMap } from '@ember/reactive/collections';
import { service } from '@ember/service';

import ChatButton from '../../../src/components/ai-chat/chat-button.gts';
import ChatHeader from '../../../src/components/ai-chat/chat-header.gts';
import SessionShell from '../../../src/components/ai-chat/session-shell.gts';
import Restart from '../../../src/components/icons/restart.ts';
import Answer, { AnswerDetails } from './answer.gts';
import { PROMPTS, reply } from './backend.ts';

import './ai-chat.css';

import type Owner from '@ember/owner';
import type { SessionShellSignature } from '../../../src/components/ai-chat/session-shell.gts';
import type {
  ChatMessage,
  ChatSession,
} from '../../../src/services/ai-chat-session.ts';
import type ChatSessionService from '../../../src/services/ai-chat-session.ts';

// A whole chat from the AI Chat components, with a pretend backend. Copy this
// folder into your app, import the components from the package, and answer from
// your own server in backend.ts:
//
//   import { ChatHeader, SessionShell, … } from 'carbon-components-ember/ai-chat';
//   import { Restart } from 'carbon-components-ember/icons';

export interface AIChatSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * Names the chat's session, which the `carbon.ai-chat-session` service
     * keeps. It's read once, so give another session another `AIChat`.
     */
    instanceId?: string;
    /** Whether the chat has Carbon's AI theme. */
    aiEnabled?: SessionShellSignature['Args']['aiEnabled'];
    /** How long the pretend backend waits before each word, in milliseconds. */
    delay?: number;
    /** Called with each prompt the user sends. */
    onSend?: (prompt: string) => void;
  };
}

// What the answers have besides their text. Kept as long as the session, so a
// chat that's drawn again still has it.
const DETAILS = new WeakMap<ChatSession, Map<string, AnswerDetails>>();

export default class AIChat extends Component<AIChatSignature> {
  @service('carbon.ai-chat-session') declare sessions: ChatSessionService;

  session: ChatSession;
  details: Map<string, AnswerDetails>;

  constructor(owner: Owner, args: AIChatSignature['Args']) {
    super(owner, args);
    this.session = this.sessions.for(args.instanceId);

    let details = DETAILS.get(this.session);

    if (!details) {
      details = trackedMap();
      DETAILS.set(this.session, details);
      // The example starts open. Without this, it starts as its launcher.
      this.session.open = true;
    }

    this.details = details;
    this.session.on('send', this.answer);
    this.session.on('restart', this.forget);
    registerDestructor(this, () => {
      this.session.off('send', this.answer);
      this.session.off('restart', this.forget);
      this.session.cancelStreaming();
    });
  }

  get actions() {
    return [
      {
        text: 'Restart conversation',
        icon: Restart,
        onClick: this.session.restart,
      },
    ];
  }

  detailsOf = (message: ChatMessage) => this.details.get(message.id);

  forget = () => this.details.clear();

  answer = ({ text: prompt }: ChatMessage) => {
    // One answer at a time: a new question stops the last one's.
    this.session.cancelStreaming();
    this.args.onSend?.(prompt);
    void this.streamReply(prompt);
  };

  async streamReply(prompt: string) {
    const { id } = this.session.receive('', { streaming: true });
    const signal = this.session.getAbortSignal(id);
    const details = new AnswerDetails();

    this.details.set(id, details);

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
        details.dropUnfinishedCalls();

        return;
      }

      details.failed = true;
    }

    this.session.finalizeStreaming(id);
  }

  <template>
    <SessionShell
      @instanceId={{@instanceId}}
      @aiEnabled={{@aiEnabled}}
      @showFrame={{true}}
      @cornerAll="round"
      ...attributes
    >
      <:header>
        <ChatHeader
          @headerTitle="Operations"
          @headerName="Assistant"
          @actions={{this.actions}}
        />
      </:header>
      <:homeScreen as |send|>
        <div class="ai-chat-example__welcome">
          <h2 class="ai-chat-example__greeting">Hello! What would you like to
            know?</h2>
          <ul class="ai-chat-example__suggestions">
            {{#each PROMPTS key="@identity" as |prompt|}}
              <li>
                <ChatButton
                  @isQuickAction={{true}}
                  {{on "click" (fn send prompt)}}
                >{{prompt}}</ChatButton>
              </li>
            {{/each}}
          </ul>
        </div>
      </:homeScreen>
      <:message as |message Message|>
        {{#if (eq message.role "assistant")}}
          <Answer
            @message={{message}}
            @details={{this.detailsOf message}}
            @Message={{Message}}
          />
        {{else}}
          <Message />
        {{/if}}
      </:message>
    </SessionShell>
  </template>
}
