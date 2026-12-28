import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';

import ChainOfThought from '../../../src/components/ai-chat/chain-of-thought.gts';
import ChainOfThoughtToggle from '../../../src/components/ai-chat/chain-of-thought-toggle.gts';
import ConversationalSearchShell, {
  insertHighlightMarkdown,
} from '../../../src/components/ai-chat/conversational-search-shell.gts';
import InlineError from '../../../src/components/ai-chat/inline-error.gts';
import Markdown from '../../../src/components/ai-chat/markdown.gts';
import MessageItemShell from '../../../src/components/ai-chat/message-item-shell.gts';
import ReasoningSteps from '../../../src/components/ai-chat/reasoning-steps.gts';
import ReasoningStepsToggle from '../../../src/components/ai-chat/reasoning-steps-toggle.gts';
import ToolCallData from '../../../src/components/ai-chat/tool-call-data.gts';
import Watsonx from '../../../src/components/icons/watsonx.ts';

import type { ChainOfThoughtStepStatus } from '../../../src/components/ai-chat/chain-of-thought.gts';
import type { ChatMessage } from '../../../src/services/ai-chat-session.ts';
import type { ReplyPart, Source, Thought, ToolCall } from './backend.ts';

/** What a reply has besides its text, which the chat session keeps. */
export class AnswerDetails {
  @tracked thoughts: Thought[] = [];
  @tracked calls: ToolCall[] = [];
  @tracked sources: Source[] = [];
  @tracked failed = false;

  add(part: Exclude<ReplyPart, { type: 'text' }>) {
    if (part.type === 'thought') {
      this.thoughts = [...this.thoughts, part.thought];
    } else if (part.type === 'sources') {
      this.sources = part.sources;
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
    /** Missing for an answer the session restored after a reload. */
    details?: AnswerDetails;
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
    <MessageItemShell @rowType="response" ...attributes>
      <:byline as |Byline|>
        {{#if @details.thoughts.length}}
          <Byline @label="Assistant">
            <:avatar><Watsonx @svgClass="ai-chat-example__avatar" /></:avatar>
            <:reasoning>
              <ReasoningStepsToggle
                @open={{this.showsThoughts}}
                @panelId={{this.panelId "thoughts"}}
                @onToggle={{this.toggleThoughts}}
              />
            </:reasoning>
          </Byline>
        {{else}}
          <Byline @label="Assistant">
            <:avatar><Watsonx @svgClass="ai-chat-example__avatar" /></:avatar>
          </Byline>
        {{/if}}
      </:byline>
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
        {{#if @details.failed}}
          <InlineError class="ai-chat-example__failed">The assistant couldn't
            finish this answer. Try again.</InlineError>
        {{/if}}
        {{#if @message.cancelled}}
          <p class="ai-chat-example__stopped">This answer was stopped.</p>
        {{/if}}
      </:default>
    </MessageItemShell>
  </template>
}
