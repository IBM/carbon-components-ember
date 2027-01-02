# Message item shell/User message content

`UserMessageContent` renders a sent user message, which may include text, chips and host-owned custom nodes. It fills the default block of a `MessageItemShell`. A document with only text renders through `Markdown`; one with chips or custom nodes renders each paragraph inline, so text and chips share one wrapping line. A `mention` or `command` node shows a chip, and any other node shows its `label` or `value` attribute, until the `node` block takes it over: it gets the node's `path`, `type` and `attrs`, and a `Default` component for its fallback. HTML in the text shows as escaped source.

```js
import { UserMessageContent } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@content` | `JSONContent` |  | The sent user message to render, as a document of text and other nodes. |
| `@customRenderers` | `MarkdownCustomRenderers` |  | Changes how the text's links, images and task list checkboxes render, as `Markdown`'s. Upstream's `table` and `codeBlock` are the blocks of the same names. |
| `@markdownItPlugins` | `MarkdownItPlugin[]` |  | markdown-it plugins for the text, as `Markdown`'s. Keep the same array between renders: a new one makes a new markdown-it instance. |

## Blocks

- `<:table>`: Renders each table of a document with only text, as `Markdown`'s.
  - yields `table` (`MarkdownRendererTableArgs`)
  - yields `Default` (component)
- `<:codeBlock>`: Renders each code block of a document with only text, as `Markdown`'s.
  - yields `codeBlock` (`MarkdownRendererCodeBlockArgs`)
  - yields `Default` (component)
- `<:node>`: Content for a node that isn't text, such as a mention, command or host-owned custom node, in document order. `path` is the node's place: `${blockIndex}` for a block node, `${paragraphIndex}.${inlineIndex}` for an inline one. Yield `Default` for the node's fallback, a chip for a `mention` or `command` and its `label` or `value` for any other. Without the block every node shows its fallback. An inline node's content sits in a paragraph, so it must be phrasing content (a `span`, not a `div` or a `Tile`); only a block node, whose path has no dot, can hold block content.
  - yields `node` (`{ path: string; type: string; attrs: Record<string, any>; Default: Invokable<(named?: PrebindNamedArgs<{ node: NodeView; }, "node"> \| undefined) => ComponentReturn<FlattenBlockParams<{}>, unknown>>; }`)

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { UserMessageContent } from 'carbon-components-ember/ai-chat';
import { textContent } from '../fixtures/user-message-content.ts';

<template>
  <div class="ai-chat-user-message-content-story__frame">
    <UserMessageContent @content={{textContent}} />
  </div>
</template>

// app/fixtures/user-message-content.ts
import type { JSONContent } from '@tiptap/core';

/** Text only. A document without chips or custom nodes renders as markdown. */
export const textContent: JSONContent = {
  type: 'doc',
  content: [
    {
      type: 'paragraph',
      content: [
        { type: 'text', text: 'Please **review** the draft and send notes' },
      ],
    },
  ],
};
```

### With Chip

```gts
import { UserMessageContent } from 'carbon-components-ember/ai-chat';
import { chipContent } from '../fixtures/user-message-content.ts';

<template>
  <div class="ai-chat-user-message-content-story__frame">
    <UserMessageContent @content={{chipContent}} />
  </div>
</template>

// app/fixtures/user-message-content.ts
import type { JSONContent } from '@tiptap/core';

/** Text with a mention chip. Without a `node` block it shows the chip. */
export const chipContent: JSONContent = {
  type: 'doc',
  content: [
    {
      type: 'paragraph',
      content: [
        { type: 'text', text: 'Ask ' },
        {
          type: 'mention',
          attrs: { id: 'u1', label: 'Jane Smith', value: 'Jane Smith' },
        },
        { type: 'text', text: ' to **review** the draft by Friday' },
      ],
    },
  ],
};
```

### With Custom Node

```gts
import { UserMessageContent } from 'carbon-components-ember/ai-chat';
import { Tile } from 'carbon-components-ember/components';
import {
  customNodeContent,
  tileChip,
} from '../fixtures/user-message-content.ts';

<template>
  <div class="ai-chat-user-message-content-story__frame">
    <UserMessageContent @content={{customNodeContent}}>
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
</template>

// app/fixtures/user-message-content.ts
import type { JSONContent } from '@tiptap/core';

/** A host-owned `tileChip` block node, the second block of the document (path `1`). */
export const tileChip = {
  label: 'Summarize thread',
  description: 'Condense the current conversation into a short recap.',
};

export const customNodeContent: JSONContent = {
  type: 'doc',
  content: [
    {
      type: 'paragraph',
      content: [{ type: 'text', text: 'Run this action:' }],
    },
    { type: 'tileChip', attrs: { ...tileChip } },
  ],
};
```

### Type, Send, View

```gts
import { tracked } from '@glimmer/tracking';
import {
  InputSendControl,
  PromptLine,
  PromptLineAutocomplete,
  PromptLineShell,
  UserMessageContent,
} from 'carbon-components-ember/ai-chat';
import { buildCarbonExtensions } from 'carbon-components-ember/ai-chat/prompt-line';
import {
  COMMAND_ITEMS,
  MENTION_ITEMS,
  filterItems,
} from '../fixtures/prompt-line.ts';

import type { JSONContent } from '@tiptap/core';
import type { TriggerSuggestionConfig } from 'carbon-components-ember/ai-chat/prompt-line';
import type { PromptLineApi } from 'carbon-components-ember/components/ai-chat/prompt-line';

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

const conversation = new Conversation();

<template>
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
</template>

// app/fixtures/prompt-line.ts
import Book from 'carbon-components-ember/components/icons/book';
import ChartLine from 'carbon-components-ember/components/icons/chart-line';
import DataBase from 'carbon-components-ember/components/icons/data-base';
import Help from 'carbon-components-ember/components/icons/help';
import Language from 'carbon-components-ember/components/icons/language';
import Person from 'carbon-components-ember/components/icons/person';

import type { SuggestionItem } from 'carbon-components-ember/ai-chat/prompt-line';

export const MENTION_ITEMS: SuggestionItem[] = [
  {
    id: 'u1',
    label: 'Jane Smith',
    description: 'Design Lead',
    avatar: Person,
  },
  {
    id: 'u2',
    label: 'Bob Chen',
    description: 'Frontend Engineer',
    avatar: Book,
  },
  {
    id: 'u3',
    label: 'Alice Park',
    description: 'Product Manager',
    avatar: ChartLine,
  },
  {
    id: 'u4',
    label: 'Carlos Rivera',
    description: 'Backend Engineer',
    avatar: DataBase,
  },
  {
    id: 'u5',
    label: 'Dana Williams',
    description: 'QA Engineer',
    avatar: Help,
  },
];

export const COMMAND_ITEMS: SuggestionItem[] = [
  {
    id: 'summarize',
    label: 'summarize',
    description: 'Summarize the conversation',
    avatar: Book,
  },
  {
    id: 'translate',
    label: 'translate',
    description: 'Translate to another language',
    avatar: Language,
  },
  {
    id: 'clear',
    label: 'clear',
    description: 'Clear the conversation',
    avatar: DataBase,
  },
  {
    id: 'help',
    label: 'help',
    description: 'Show available commands',
    avatar: Help,
  },
];

export function filterItems(items: SuggestionItem[], query: string) {
  if (!query) {
    return items;
  }

  const lower = query.toLowerCase();

  return items.filter((item) => item.label.toLowerCase().includes(lower));
}
```
