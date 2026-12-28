import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';

import ChainOfThought from '../../../src/components/ai-chat/chain-of-thought.gts';
import ChainOfThoughtToggle from '../../../src/components/ai-chat/chain-of-thought-toggle.gts';
import ConversationalSearchShell, {
  insertHighlightMarkdown,
} from '../../../src/components/ai-chat/conversational-search-shell.gts';
import InlineError from '../../../src/components/ai-chat/inline-error.gts';
import Markdown from '../../../src/components/ai-chat/markdown.gts';
import Processing from '../../../src/components/ai-chat/processing.gts';
import ReasoningSteps from '../../../src/components/ai-chat/reasoning-steps.gts';
import ReasoningStepsToggle from '../../../src/components/ai-chat/reasoning-steps-toggle.gts';
import ToolCallData from '../../../src/components/ai-chat/tool-call-data.gts';

import AnswerFeedback from './answer-feedback.gts';
import PlanCard, { PlanProgress } from './plan-card.gts';
import RecordingCard from './recording-card.gts';
import { ReportCard, ReportDraft } from './report.gts';
import ServerSizes from './server-sizes.gts';

import type { ChainOfThoughtStepStatus } from '../../../src/components/ai-chat/chain-of-thought.gts';
import type { SessionShellSignature } from '../../../src/components/ai-chat/session-shell.gts';
import type { ChatMessage } from '../../../src/services/ai-chat-session.ts';
import type { Rating } from './answer-feedback.gts';
import type {
  Recording,
  ReplyPart,
  ServerSize,
  Source,
  Thought,
  ToolCall,
} from './backend.ts';

/** What an answer has besides its text, which the chat session keeps. */
export class AnswerDetails {
  @tracked thoughts: Thought[] = [];
  @tracked calls: ToolCall[] = [];
  @tracked sources: Source[] = [];
  @tracked plan?: PlanProgress;
  @tracked sizes: ServerSize[] = [];
  @tracked recording?: Recording;
  @tracked report?: ReportDraft;
  @tracked rating?: Rating;
  @tracked failed = false;

  add(part: Exclude<ReplyPart, { type: 'text' }>) {
    if (part.type === 'thought') {
      this.thoughts = [...this.thoughts, part.thought];
    } else if (part.type === 'sources') {
      this.sources = part.sources;
    } else if (part.type === 'plan') {
      this.plan = new PlanProgress(part.plan);
    } else if (part.type === 'sizes') {
      this.sizes = part.sizes;
    } else if (part.type === 'recording') {
      this.recording = part.recording;
    } else if (part.type === 'report') {
      this.report = new ReportDraft(part.report);
    } else {
      this.calls = [
        ...this.calls.filter((call) => call.id !== part.call.id),
        part.call,
      ];
    }
  }

  dropUnfinishedCalls() {
    this.calls = this.calls.filter((call) => call.output);
  }
}

export interface AnswerSignature {
  Element: HTMLDivElement;
  Args: {
    message: ChatMessage;
    /** Missing for a past chat's answer that's only text. */
    details?: AnswerDetails;
    /** What `SessionShell` draws the message with. */
    Message: SessionShellSignature['Blocks']['message'][1];
    /** The report the workspace shows. */
    openReport?: ReportDraft;
    /** Called when the user approves the answer's plan. */
    onApprove: (plan: PlanProgress) => void;
    /** Called when the user chooses one of the answer's sizes. */
    onChoose: (size: ServerSize) => void;
    /** Called when the user opens the answer's report. */
    onOpenReport: (report: ReportDraft) => void;
    /** Called when the user says what they think of the answer. */
    onRate: (message: ChatMessage, rating: Rating) => void;
  };
}

/** One of the assistant's messages. */
export default class Answer extends Component<AnswerSignature> {
  // Undefined until the user opens or closes them. Until then, the steps show
  // while they're all there is.
  @tracked openedThoughts?: boolean;
  @tracked openedCalls?: boolean;
  @tracked showsSources = false;
  @tracked source = 0;

  get isWorking() {
    return Boolean(this.args.message.streaming) && !this.args.message.text;
  }

  /** Whether there's nothing to show yet. */
  get isWaiting() {
    const { details } = this.args;

    return (
      this.isWorking && !details?.thoughts.length && !details?.calls.length
    );
  }

  /** Whether to ask what the user thinks of it. */
  get asksFeedback() {
    const { message, details } = this.args;

    return (
      !message.streaming &&
      !message.cancelled &&
      !details?.failed &&
      (details?.plan?.isSettled ?? true)
    );
  }

  get showsThoughts() {
    return this.openedThoughts ?? this.isWorking;
  }

  get showsCalls() {
    return this.openedCalls ?? this.isWorking;
  }

  /** The answer, with the words from the source that shows marked. */
  get text() {
    const { message, details } = this.args;

    return insertHighlightMarkdown(
      message.text,
      this.showsSources ? details?.sources[this.source] : null,
    );
  }

  rate = (rating: Rating) => this.args.onRate(this.args.message, rating);

  toggleThoughts = (open: boolean) => {
    this.openedThoughts = open;
  };

  toggleCalls = (open: boolean) => {
    this.openedCalls = open;
  };

  toggleSources = ({ open }: { open: boolean }) => {
    this.showsSources = open;
  };

  selectSource = ({ index }: { index: number }) => {
    this.source = index;
  };

  status = (call: ToolCall): ChainOfThoughtStepStatus => {
    if (call.output) {
      return 'success';
    }

    return this.args.details?.failed ? 'failure' : 'processing';
  };

  panelId = (name: string) => `${this.args.message.id}-${name}`;

  <template>
    <@Message ...attributes>
      <:reasoning>
        {{#if @details.thoughts.length}}
          <ReasoningStepsToggle
            @open={{this.showsThoughts}}
            @panelId={{this.panelId "thoughts"}}
            @onToggle={{this.toggleThoughts}}
          />
        {{/if}}
      </:reasoning>
      <:default>
        {{#if @details.thoughts.length}}
          <ReasoningSteps
            id={{this.panelId "thoughts"}}
            @open={{this.showsThoughts}}
            as |Step|
          >
            {{#each @details.thoughts key="title" as |thought|}}
              <Step @title={{thought.title}} @open={{true}}>
                <Markdown @markdown={{thought.text}} />
              </Step>
            {{/each}}
          </ReasoningSteps>
        {{/if}}
        {{#if @details.calls.length}}
          <div class="ai-chat-example__calls">
            <ChainOfThoughtToggle
              @open={{this.showsCalls}}
              @panelId={{this.panelId "calls"}}
              @onToggle={{this.toggleCalls}}
            />
            <ChainOfThought
              @open={{this.showsCalls}}
              @panelId={{this.panelId "calls"}}
              as |Step|
            >
              {{#each @details.calls key="id" as |call|}}
                <Step @title={{call.title}} @status={{this.status call}}>
                  {{! A block given always shows its section. }}
                  {{#if call.output}}
                    <ToolCallData @toolName={{call.name}}>
                      <:input><Markdown @markdown={{call.input}} /></:input>
                      <:output><Markdown @markdown={{call.output}} /></:output>
                    </ToolCallData>
                  {{else}}
                    <ToolCallData @toolName={{call.name}}>
                      <:input><Markdown @markdown={{call.input}} /></:input>
                    </ToolCallData>
                  {{/if}}
                </Step>
              {{/each}}
            </ChainOfThought>
          </div>
        {{/if}}
        {{#if @details.sources.length}}
          <ConversationalSearchShell
            @showCitationsToggle={{true}}
            @citationsOpen={{this.showsSources}}
            @selectedCitationIndex={{this.source}}
            @onCitationsToggle={{this.toggleSources}}
            @onCitationsSelect={{this.selectSource}}
          >
            <:default><Markdown @markdown={{this.text}} /></:default>
            <:citations as |CitationCard Carousel|>
              <Carousel>
                {{#each @details.sources key="url" as |source index|}}
                  <CitationCard @index={{index}} @url={{source.url}}>
                    <:title>{{source.title}}</:title>
                    <:body>{{source.text}}</:body>
                  </CitationCard>
                {{/each}}
              </Carousel>
            </:citations>
          </ConversationalSearchShell>
        {{else if @message.text}}
          <Markdown
            @markdown={{@message.text}}
            @streaming={{@message.streaming}}
          />
        {{/if}}
        {{#if @details.plan}}
          <PlanCard @progress={{@details.plan}} @onApprove={{@onApprove}} />
        {{/if}}
        {{#if @details.sizes.length}}
          <ServerSizes @sizes={{@details.sizes}} @onChoose={{@onChoose}} />
        {{/if}}
        {{#if @details.recording}}
          <RecordingCard @recording={{@details.recording}} />
        {{/if}}
        {{#if @details.report}}
          <ReportCard
            @draft={{@details.report}}
            @isOpen={{eq @details.report @openReport}}
            @onOpen={{@onOpenReport}}
          />
        {{/if}}
        {{#if @details.failed}}
          <InlineError class="ai-chat-example__failed">The assistant couldn't
            finish this answer. Try again.</InlineError>
        {{/if}}
        {{#if this.isWaiting}}
          <Processing @loop={{true}} @quickLoad={{true}} />
        {{/if}}
      </:default>
      <:footer>
        {{#if this.asksFeedback}}
          <AnswerFeedback
            @id={{@message.id}}
            @rating={{@details.rating}}
            @onRate={{this.rate}}
          />
        {{/if}}
      </:footer>
    </@Message>
  </template>
}
