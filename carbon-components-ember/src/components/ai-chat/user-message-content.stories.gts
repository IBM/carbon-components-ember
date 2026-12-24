import { tracked } from '@glimmer/tracking';
import { expect, waitFor } from 'storybook/test';

import preview from '#storybook/preview.ts';
import {
  COMMAND_ITEMS,
  filterItems,
  MENTION_ITEMS,
} from '#storybook/fixtures/prompt-line.ts';
import {
  chipContent,
  customNodeContent,
  textContent,
  tileChip,
} from '#storybook/fixtures/user-message-content.ts';
import Tile from '../tile.gts';
import InputSendControl from './input-send-control.gts';
import PromptLine from './prompt-line.gts';
import PromptLineAutocomplete from './prompt-line-autocomplete.gts';
import PromptLineShell from './prompt-line-shell.gts';
import UserMessageContent from './user-message-content.gts';
import { buildCarbonExtensions } from './-prompt-line/tiptap/build-extensions.ts';

import '#storybook/styles/ai-chat/user-message-content.css';

import type { JSONContent } from '@tiptap/core';
import type { PromptLineApi } from './prompt-line.gts';
import type { TriggerSuggestionConfig } from './-prompt-line/tiptap/types.ts';

// Mirrors `@carbon/ai-chat-components`' `user-message-content.stories.js`
// (`Preview/Message item shell/User message content`: Default, WithChip,
// WithCustomNode, TypeSendView). Upstream's `slotPrefix` control has nothing
// to set: the `node` block receives the node's `path` instead of a named slot.

const meta = preview.meta({
  title: 'AI Chat/Message item shell/User message content',
  component: UserMessageContent,
  parameters: {
    docs: {
      description: {
        component:
          "`UserMessageContent` renders a sent user message, which may include text, chips and host-owned custom nodes. It fills the default block of a `MessageItemShell`. A document with only text renders through `Markdown`; one with chips or custom nodes renders each paragraph inline, so text and chips share one wrapping line. A `mention` or `command` node shows a chip, and any other node shows its `label` or `value` attribute, until the `node` block takes it over: it gets the node's `path`, `type` and `attrs`, and a `Default` component for its fallback. HTML in the text shows as escaped source.",
      },
    },
  },
  render: (args) => <template>
    <div class="ai-chat-user-message-content-story__frame">
      <UserMessageContent @content={{args.content}} />
    </div>
  </template>,
});

// Text and markdown only.
export const Default = meta.story({
  args: { content: textContent },
});

Default.test('renders the markdown', async ({ canvas }) => {
  await expect(canvas.getByText('review').tagName).toBe('STRONG');
});

// A mention node shows a chip until the `node` block takes it over.
export const WithChip = meta.story({
  args: { content: chipContent },
});

WithChip.test('shows the chip inline', async ({ canvasElement }) => {
  await expect(
    canvasElement.querySelector('p .cds-aichat--token'),
  ).toHaveTextContent('Jane Smith');
});

// Renders a Carbon tile for a custom block node. An inline node sits in a
// paragraph, so its content must be phrasing content.
export const WithCustomNode = meta.story({
  args: { content: customNodeContent },
  render: (args) => <template>
    <div class="ai-chat-user-message-content-story__frame">
      <UserMessageContent @content={{args.content}}>
        <:node as |node|>
          {{#if (eq node.path "1")}}
            <Tile class="ai-chat-user-message-content-story__tile">
              <strong>{{tileChip.label}}</strong>
              <span>{{tileChip.description}}</span>
            </Tile>
          {{else}}
            <node.Default />
          {{/if}}
        </:node>
      </UserMessageContent>
    </div>
  </template>,
});

WithCustomNode.test('renders the host content', async ({ canvas }) => {
  await expect(canvas.getByText(tileChip.label)).toBeVisible();
});

/** The host of `TypeSendView`: it keeps the draft's document, and sends it. */
class Conversation {
  @tracked draft: JSONContent | string = '';
  @tracked hasText = false;
  @tracked isChoosing = false;
  @tracked sent: JSONContent[] = [];
  @tracked promptLine: PromptLineApi | undefined;

  mention: TriggerSuggestionConfig = {
    trigger: '@',
    items: (query: string) => filterItems(MENTION_ITEMS, query),
  };

  command: TriggerSuggestionConfig = {
    trigger: '/',
    triggerPosition: 'start',
    items: COMMAND_ITEMS,
  };

  extensions = buildCarbonExtensions({
    mention: this.mention,
    command: this.command,
  });

  setPromptLine = (api: PromptLineApi) => {
    this.promptLine = api;
  };

  change = (text: string, document: JSONContent) => {
    this.draft = document;
    this.hasText = text.trim().length > 0;
  };

  navigated = (event: Event) => {
    this.isChoosing = (
      event as CustomEvent<{ navigated: boolean }>
    ).detail.navigated;
  };

  send = () => {
    if (!this.hasText || typeof this.draft === 'string') {
      return;
    }

    this.sent = [...this.sent, this.draft];
    this.draft = '';
    this.hasText = false;
  };
}

// Type a message with a mention, send it, and see its document rendered.
export const TypeSendView = meta.story({
  name: 'Type, Send, View',
  render: () => {
    const conversation = new Conversation();

    return <template>
      <div class="ai-chat-user-message-content-story__composer">
        <p class="ai-chat-user-message-content-story__hint">
          Type
          <code class="ai-chat-user-message-content-story__code">@</code>
          anywhere to mention a team member. Type
          <code class="ai-chat-user-message-content-story__code">/</code>
          at the start of the line to run a command.
        </p>
        {{#each conversation.sent as |message|}}
          <div class="ai-chat-user-message-content-story__sent">
            <UserMessageContent @content={{message}} />
          </div>
        {{/each}}
        <PromptLineShell
          class="ai-chat-user-message-content-story__prompt"
          @rounded={{true}}
          @expanded={{true}}
        >
          <:autocompleteContent>
            <PromptLineAutocomplete
              @promptLine={{conversation.promptLine}}
              @mention={{conversation.mention}}
              @command={{conversation.command}}
              {{on "cds-aichat-autocomplete-navigated" conversation.navigated}}
            />
          </:autocompleteContent>
          <:editor>
            <PromptLine
              @content={{conversation.draft}}
              @placeholder="Type a message..."
              @rich={{true}}
              @extensions={{conversation.extensions}}
              @onChange={{conversation.change}}
              @onSendIntent={{conversation.send}}
              @onReady={{conversation.setPromptLine}}
            />
          </:editor>
          <:sendControl>
            <InputSendControl
              @hasValidInput={{conversation.hasText}}
              @disableSend={{conversation.isChoosing}}
              @onSend={{conversation.send}}
            />
          </:sendControl>
        </PromptLineShell>
      </div>
    </template>;
  },
});

TypeSendView.test(
  'a sent message keeps its mention',
  async ({ canvas, canvasElement, userEvent }) => {
    const editor = await waitFor(() => {
      const element = canvasElement.querySelector<HTMLElement>(
        '.cds-aichat-prompt-line [contenteditable="true"]',
      );

      if (!element) {
        throw new Error('The rich editor has not loaded');
      }

      return element;
    });

    await userEvent.click(editor);
    await userEvent.keyboard('Ask @ali');
    await userEvent.click(
      await canvas.findByRole('option', { name: /Alice Park/ }),
    );
    await userEvent.click(canvas.getByRole('button', { name: /send/i }));

    await waitFor(() =>
      expect(
        canvasElement.querySelector(
          '.ai-chat-user-message-content-story__sent .cds-aichat--token',
        ),
      ).toHaveTextContent('Alice Park'),
    );
    await expect(editor).toHaveTextContent('');
  },
);
