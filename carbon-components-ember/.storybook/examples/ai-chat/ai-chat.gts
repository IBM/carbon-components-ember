import Component from '@glimmer/component';
import { registerDestructor } from '@ember/destroyable';
import { service } from '@ember/service';

import ChatButton from '../../../src/components/ai-chat/chat-button.gts';
import SessionShell from '../../../src/components/ai-chat/session-shell.gts';
import AddComment from '../../../src/components/icons/add-comment.ts';
import Answer, { AnswerDetails } from './answer.gts';
import { PROMPTS, reply, upload } from './backend.ts';
import { Chat, Chats } from './chats.ts';
import { ReportWorkspace } from './report.gts';

import './ai-chat.css';

import type Owner from '@ember/owner';
import type { SessionShellSignature } from '../../../src/components/ai-chat/session-shell.gts';
import type {
  ChatMessage,
  ChatSession,
} from '../../../src/services/ai-chat-session.ts';
import type ChatSessionService from '../../../src/services/ai-chat-session.ts';
import type { Rating } from './answer-feedback.gts';
import type { ServerSize } from './backend.ts';
import type { PlanProgress } from './plan-card.gts';
import type { ReportDraft } from './report.gts';

// A whole chat from the AI Chat components, with a pretend backend. Copy this
// folder into your app, import the components from the package, answer from your
// own server in backend.ts and keep the chats there in chats.ts:
//
//   import { ChatButton, SessionShell, … } from 'carbon-components-ember/ai-chat';
//   import { AddComment } from 'carbon-components-ember/icons';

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
    /**
     * Called when the user rates an answer, and again if they change their
     * mind: send it to your server.
     */
    onFeedback?: (answer: ChatMessage, rating: Rating) => void;
  };
}

// Each session's chats. Kept as long as the session, so an `AIChat` that's drawn
// again still has them.
const CHATS = new WeakMap<ChatSession, Chats>();

export default class AIChat extends Component<AIChatSignature> {
  @service('carbon.ai-chat-session') declare sessions: ChatSessionService;

  session: ChatSession;
  chats: Chats;

  upload = {
    accept: 'image/*,.csv,.json,.log,.md,.pdf,.txt',
    maxFileSizeBytes: 5 * 1024 ** 2,
    maxFiles: 5,
    onFileUpload: (file: File, signal: AbortSignal) =>
      upload(file, signal, this.args.delay),
  };

  constructor(owner: Owner, args: AIChatSignature['Args']) {
    super(owner, args);
    this.session = this.sessions.for(args.instanceId);

    let chats = CHATS.get(this.session);

    if (!chats) {
      chats = new Chats();
      CHATS.set(this.session, chats);
      // The example starts open. Without this, it starts as its launcher.
      this.session.open = true;
    }

    this.chats = chats;
    this.session.on('send', this.answer);
    registerDestructor(this, () => {
      this.session.off('send', this.answer);
      this.session.cancelStreaming();
    });
  }

  get actions() {
    return [{ text: 'New chat', icon: AddComment, onClick: this.startChat }];
  }

  get openReport() {
    return this.session.showWorkspace ? this.chats.report : undefined;
  }

  detailsOf = (message: ChatMessage) =>
    this.chats.current.details.get(message.id);

  // Before another chat shows.
  keepMessages() {
    this.session.cancelStreaming();
    this.closeWorkspace();
    this.chats.current.messages = this.session.messages;
  }

  startChat = () => {
    this.keepMessages();
    this.chats.current = new Chat();
    this.session.restart();
  };

  selectChat = (id: string) => {
    const chat = this.chats.find(id);

    if (chat && chat !== this.chats.current) {
      this.keepMessages();
      this.chats.current = chat;
      this.session.load(chat.messages);
    }
  };

  deleteChat = (id: string) => {
    this.chats.delete(id);

    if (id === this.chats.current.id) {
      this.startChat();
    }
  };

  closeWorkspace() {
    if (this.session.showWorkspace) {
      this.session.toggleWorkspace();
    }
  }

  showReport = (report: ReportDraft) => {
    this.chats.report = report;

    if (!this.session.showWorkspace) {
      this.session.toggleWorkspace();
    }
  };

  closeReport = () => {
    this.chats.report?.focusTitle();
    this.closeWorkspace();
  };

  choose = ({ name }: ServerSize) => {
    this.session.send(`Use the ${name} size`);
  };

  approve = (plan: PlanProgress) => void plan.run(this.args.delay);

  rate = (message: ChatMessage, rating: Rating) => {
    const { details } = this.chats.current;
    const answer = details.get(message.id) ?? new AnswerDetails();

    // A past chat's answer has no details until it's rated.
    details.set(message.id, answer);
    answer.rating = rating;
    this.args.onFeedback?.(message, rating);
  };

  answer = (question: ChatMessage) => {
    const { text, attachments = [] } = question;

    // One answer at a time: a new question stops the last one's.
    this.session.cancelStreaming();
    // Files can come without a question.
    this.chats.keepCurrent(text || (attachments[0]?.name ?? ''));
    this.args.onSend?.(text);
    void this.streamReply(question);
  };

  async streamReply({ text: prompt, attachments: files }: ChatMessage) {
    const { id } = this.session.receive('', { streaming: true });
    const signal = this.session.getAbortSignal(id);
    const details = new AnswerDetails();

    this.chats.current.details.set(id, details);

    try {
      for await (const part of reply(prompt, {
        files,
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
      @historyItems={{this.chats.past}}
      @selectedHistoryItemId={{this.chats.current.id}}
      @onHistoryItemSelect={{this.selectChat}}
      @onHistoryItemRename={{this.chats.rename}}
      @onHistoryItemDelete={{this.deleteChat}}
      @onNewChat={{this.startChat}}
      @upload={{this.upload}}
      class="ai-chat-example"
      ...attributes
    >
      <:header as |Header|>
        <Header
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
            @openReport={{this.openReport}}
            @onApprove={{this.approve}}
            @onChoose={{this.choose}}
            @onOpenReport={{this.showReport}}
            @onRate={{this.rate}}
          />
        {{else}}
          <Message />
        {{/if}}
      </:message>
      <:workspace>
        {{#if this.chats.report}}
          <ReportWorkspace
            @draft={{this.chats.report}}
            @onClose={{this.closeReport}}
          />
        {{/if}}
      </:workspace>
    </SessionShell>
  </template>
}
