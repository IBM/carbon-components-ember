# Prompt line

`PromptLine` is the editing surface of the chat input stack, typically composed inside a `PromptLineShell`'s `<:editor>` block. It renders a plain `<textarea>` by default and never statically imports `@tiptap/*` — setting `@rich` (or calling `ensureEditor()` off the handle `@onReady` provides) dynamically loads a small Tiptap runtime chunk and upgrades the surface in place, carrying the text, caret, and focus over losslessly. Both modes share the same `@content`/`@onChange`/`@onSendIntent` contract.

`@content` is always-controlled: typing only fires `@onChange`, so the host keeps the text and hands it back. `@onChange`'s second argument is the document the text is in, a Tiptap `JSONContent` with its mentions and commands: `@content` takes it too, and `UserMessageContent` renders it once it's sent. Press Enter to send (Shift+Enter inserts a newline instead).

`@extensions` accepts plain Tiptap `Extension`s appended to the base Carbon bundle (schema, undo/redo, placeholder, plain-text paste, the Enter/Mod-Enter keymap) — memoize the array you pass, since a fresh one every render rebuilds the live editor (content, selection, and focus survive; undo history doesn't).

### Mention, command, autocomplete, and starter triggers

`buildCarbonExtensions` (and the individual `carbonMention`/`carbonCommand`/`carbonAutocomplete`/`carbonStarterTrigger` factories it wraps, from `carbon-components-ember/ai-chat/prompt-line`) build Tiptap extensions you pass through `@extensions` like any other — `PromptLine` itself has no dedicated mention/command/autocomplete/starter args, matching upstream's own `<cds-aichat-prompt-line>`. The extensions only dispatch a bubbling `cds-aichat-trigger-change` DOM event with `{ type, query, triggerOffset }`; **the actual popup is `PromptLineAutocomplete`** — pair it with a `PromptLine` via the imperative handle from `@onReady`.

A command chip (`/summarize`) is prefixed with its trigger character by default; a mention chip (`Jane Smith`) isn't — either default can be overridden per-config or per-item via `showTriggerInChip`.

Mention, command, autocomplete, and starter extensions each react to the *same* document changes and dispatch `cds-aichat-trigger-change` independently — combined on one editor, typing `@` after focusing an empty field can dispatch the starter list's own exit event (`null`) *after* the mention trigger's own opening event. A naive "last event wins" listener can momentarily see a stale `null` and hide its popup even though a trigger is genuinely open. `PromptLineAutocomplete` reconciles this (batches same-tick events by microtask, resolves to the last non-null one) — see the **All triggers** story.

```js
import { PromptLine } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@content` | `string \| JSONContent` |  | The current value: text, or the document `@onChange` reports, which keeps its mentions and commands as chips. Keep it in step from `@onChange`, as typing doesn't change it. As in Carbon AI Chat, setting the value it already has leaves what was typed; `clearContent()` on the `@onReady` handle empties the field. |
| `@disabled` | `boolean` | `false` | `true` to disable the field. |
| `@placeholder` | `string` |  | The text shown while the field is empty. |
| `@ariaLabel` | `string` | `'Message'` | The field's accessible name. |
| `@testId` | `string` |  | Set as the editor's `data-testid`. |
| `@autofocus` | `boolean` | `false` | `true` to focus the field when it mounts. |
| `@onChange` | `(value: string, document: JSONContent) => void` |  | Fires on every input, in either mode, with the new text and the document it's in, which `UserMessageContent` renders with its chips. `getRawText` and `textToDoc` turn a document to text and back. |
| `@onSendIntent` | `() => void` |  | Fires on plain Enter (non-empty field) or Mod-Enter (any field), mirroring upstream's Enter-to-send keymap. Identical in both modes. |
| `@onTyping` | `(isTyping: boolean) => void` |  | Fires with `true` as the user starts typing, and with `false` once they have paused for five seconds. What the app writes doesn't count. |
| `@rich` | `boolean` | `false` | Selects the rich Tiptap editor. Defaults to the textarea. The element lazy-loads Tiptap (a dynamic `import()`, so a chat that never sets this never ships it) and upgrades the textarea to it in place — text, caret, and focus all carry over, so the swap is a same-frame handoff, not a visible reset. The upgrade is **sticky**: once rich, later setting this back to `false` does not downgrade. |
| `@extensions` | `Extension<any, any>[]` |  | Host-supplied Tiptap `Extension`s, appended to the base Carbon bundle (schema, undo/redo, placeholder, plain-text paste, the Enter/Mod-Enter keymap) when the rich editor (re)builds. Ignored in textarea mode — setting these alone does not trigger the upgrade. Compared by reference: a fresh array every render rebuilds the live editor (preserving content/selection/focus but resetting undo history), so memoize it rather than passing an inline literal. |
| `@onReady` | `(api: PromptLineApi) => void` |  | Called once, right after mount, with an imperative handle to the surface. |

## Blocks

- `<:renderCustomToken>`: Content for each mention and command chip in the rich editor, as upstream's `renderCustomToken`. It yields the chip's item, without the fields only a list shows (`avatar`, `description`, `disabled` and `showTriggerInChip`), and what kind it is. `<Default />` renders the chip's text, for the ones to leave as they are. A chip sits in a line of text, so it takes phrasing content (a `span`, not a `div`).
  - yields `item` (`SuggestionItem`)
  - yields `Default` (component)
  - yields `type` (`"command" \| "mention"`)

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { tracked } from '@glimmer/tracking';
import {
  InputSendControl,
  PromptLine,
  PromptLineShell,
} from 'carbon-components-ember/ai-chat';

import type { TOC } from '@ember/component/template-only';
import type { JSONContent } from '@tiptap/core';
import type { SuggestionItem } from 'carbon-components-ember/ai-chat/prompt-line';
import type { FileRemoveEventDetail } from 'carbon-components-ember/components/ai-chat/file-uploads';
import type {
  PromptLineApi,
  PromptLineSignature,
} from 'carbon-components-ember/components/ai-chat/prompt-line';

type StoryArgs = PromptLineSignature['Args'] & {
  /** Shell: rounded corners. */
  rounded?: boolean;
  /** Shell: full-width editor row with the inline actions beneath it. */
  expanded?: boolean;
  /** Shell: error state. */
  hasError?: boolean;
  /** Error title shown in `<:fieldMessaging>` (requires `hasError`). */
  errorTitle?: string;
  /** Optional longer description shown below the error title. */
  errorDescription?: string;
  /** Hides the error's description until its button is clicked. */
  errorCollapsible?: boolean;
  /** Uses the error's fullscreen layout. */
  errorFullscreen?: boolean;
  /** Swaps the send button for the stop button. */
  isStopStreamingButtonVisible?: boolean;
  /** Disables only the send button. */
  disableSend?: boolean;
  /** Disables the stop button. */
  isStopStreamingButtonDisabled?: boolean;
  /** Tooltip/accessible label of the send button. */
  buttonLabel?: string;
  /** Tooltip/accessible label of the stop button. */
  stopResponseLabel?: string;
  /** Autocomplete/starter items insert into the editor instead of sending directly. */
  disableDirectSend?: boolean;
  /** Whether the suggestions are attached to the editor, without rounded bottom corners. */
  attached?: boolean;
  /** The host sent a message (send button, or Enter via `onSendIntent`). */
  onSend: (text: string) => void;
  /** The stop button was clicked. */
  onStopStreaming: () => void;
  /** An inline message action was clicked. */
  onAction: (text: string) => void;
  /** A suggestion was inserted into the editor (`PromptLineAutocomplete`'s `@onItemSelected`). */
  onItemSelected: (item: SuggestionItem) => void;
  /** A suggestion was sent directly (`PromptLineAutocomplete`'s `@onItemSend`). */
  onItemSend: (text: string) => void;
  /** A mention/command chip was removed by a user edit (the trigger config's `onRemove`). */
  onTokenRemove: (item: SuggestionItem) => void;
  /** A file chip was removed (`FileUploads`' `@onRemove`). */
  onFileRemove: (detail: FileRemoveEventDetail) => void;
};

/**
 * Story-local host state. `PromptLine` is always-controlled: the host keeps
 * the text, clears it on send and hands it back through `@content`.
 */
class Composer {
  @tracked content = '';
  @tracked api: PromptLineApi | undefined;
  @tracked sent: string[] = [];
  args: StoryArgs;

  constructor(args: StoryArgs) {
    this.args = args;
  }

  get hasValidInput() {
    return this.content.trim().length > 0;
  }

  get canSend() {
    return this.hasValidInput && !this.args.disabled && !this.args.disableSend;
  }

  get lastSent() {
    return this.sent[this.sent.length - 1] ?? 'none yet';
  }

  onChange = (value: string, document: JSONContent) => {
    this.content = value;
    this.args.onChange?.(value, document);
  };

  onReady = (api: PromptLineApi) => {
    this.api = api;
    this.args.onReady?.(api);
  };

  onSendIntent = () => {
    this.args.onSendIntent?.();
    this.send();
  };

  send = () => {
    if (!this.canSend) {
      return;
    }

    const text = this.content.trim();

    this.sent = [...this.sent, text];
    this.content = '';
    this.args.onSend(text);
  };
}

const SentMessages: TOC<{ Args: { messages: string[] } }> = <template>
  <ul aria-label="Sent messages" class="ai-chat-prompt-line-story__spaced">
    {{#each @messages as |message|}}
      <li>{{message}}</li>
    {{/each}}
  </ul>
</template>;

const args: StoryArgs = {
  placeholder: 'Type something...',
  disabled: false,
  rounded: true,
  expanded: false,
  hasError: false,
  errorTitle: 'Something went wrong.',
  errorDescription: '',
  errorCollapsible: false,
  errorFullscreen: true,
  isStopStreamingButtonVisible: false,
  disableSend: false,
  isStopStreamingButtonDisabled: false,
  buttonLabel: 'Send',
  stopResponseLabel: 'Stop response',
  disableDirectSend: false,
  attached: false,
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
  onSendIntent: (...values: unknown[]) =>
    console.log('onSendIntent', ...values),
  onSend: (...values: unknown[]) => console.log('onSend', ...values),
  onStopStreaming: (...values: unknown[]) =>
    console.log('onStopStreaming', ...values),
  onAction: (...values: unknown[]) => console.log('onAction', ...values),
  onItemSelected: (...values: unknown[]) =>
    console.log('onItemSelected', ...values),
  onItemSend: (...values: unknown[]) => console.log('onItemSend', ...values),
  onTokenRemove: (...values: unknown[]) =>
    console.log('onTokenRemove', ...values),
  onFileRemove: (...values: unknown[]) =>
    console.log('onFileRemove', ...values),
};
const onStopStreaming = (...values: unknown[]) =>
  console.log('onStopStreaming', ...values);

const state = new Composer(args);

<template>
  <div class="ai-chat-prompt-line-story__wrapper">
    <SentMessages @messages={{state.sent}} />
    <PromptLineShell
      @rounded={{true}}
      @disabled={{false}}
      @hasError={{false}}
      @expanded={{false}}
    >
      <:fieldMessaging>
      </:fieldMessaging>
      <:editor>
        <PromptLine
          @content={{state.content}}
          @placeholder="Type something..."
          @disabled={{false}}
          @onChange={{state.onChange}}
          @onSendIntent={{state.onSendIntent}}
          @onReady={{state.onReady}}
        />
      </:editor>
      <:messageActions>
      </:messageActions>
      <:sendControl>
        <InputSendControl
          @hasValidInput={{state.hasValidInput}}
          @disabled={{false}}
          @disableSend={{false}}
          @isStopStreamingButtonVisible={{false}}
          @isStopStreamingButtonDisabled={{false}}
          @buttonLabel="Send"
          @stopResponseLabel="Stop response"
          @onSend={{state.send}}
          @onStopStreaming={{onStopStreaming}}
        />
      </:sendControl>
    </PromptLineShell>
  </div>
</template>
```

### Expanded

```gts
// As in an example above: StoryArgs, Composer.

import { tracked } from '@glimmer/tracking';
import {
  InputSendControl,
  PromptLine,
  PromptLineShell,
} from 'carbon-components-ember/ai-chat';
import { Button } from 'carbon-components-ember/components';
import Chat from 'carbon-components-ember/components/icons/chat';
import Code from 'carbon-components-ember/components/icons/code';
import Document from 'carbon-components-ember/components/icons/document';
import Edit from 'carbon-components-ember/components/icons/edit';
import Idea from 'carbon-components-ember/components/icons/idea';
import Image from 'carbon-components-ember/components/icons/image';
import Language from 'carbon-components-ember/components/icons/language';
import MagicWand from 'carbon-components-ember/components/icons/magic-wand';
import Microphone from 'carbon-components-ember/components/icons/microphone';
import Search from 'carbon-components-ember/components/icons/search';

import type { TOC } from '@ember/component/template-only';
import type { JSONContent } from '@tiptap/core';
import type { SuggestionItem } from 'carbon-components-ember/ai-chat/prompt-line';
import type { FileRemoveEventDetail } from 'carbon-components-ember/components/ai-chat/file-uploads';
import type {
  PromptLineApi,
  PromptLineSignature,
} from 'carbon-components-ember/components/ai-chat/prompt-line';
import type { IconComponent } from 'carbon-components-ember/components/icon';

const ACTIONS: { text: string; icon: IconComponent }[] = [
  { text: 'Summarize conversation', icon: Document },
  { text: 'Translate last message', icon: Language },
  { text: 'Brainstorm ideas', icon: Idea },
  { text: 'Refine my writing', icon: Edit },
  { text: 'Suggest a follow-up', icon: MagicWand },
  { text: 'Explain this code', icon: Code },
  { text: 'Describe an image', icon: Image },
  { text: 'Search the web', icon: Search },
  { text: 'Dictate a message', icon: Microphone },
  { text: 'Start a new chat', icon: Chat },
];

// A click handler that calls `onAction` with the action's text alone.
const act = (onAction: (text: string) => void, text: string) => () =>
  onAction(text);

const InlineActions: TOC<{
  Args: {
    actions: { text: string; icon: IconComponent }[];
    disabled?: boolean;
    onAction: (text: string) => void;
  };
}> = <template>
  <div class="ai-chat-prompt-line-story__actions">
    {{#each @actions as |action|}}
      <Button
        @kind="ghost"
        @hasIconOnly={{true}}
        @autoAlign={{true}}
        @size="sm"
        @disabled={{@disabled}}
        @iconDescription={{action.text}}
        {{on "click" (act @onAction action.text)}}
      >
        <action.icon @size={{16}} />
      </Button>
    {{/each}}
  </div>
</template>;

const SentMessages: TOC<{ Args: { messages: string[] } }> = <template>
  <ul aria-label="Sent messages" class="ai-chat-prompt-line-story__spaced">
    {{#each @messages as |message|}}
      <li>{{message}}</li>
    {{/each}}
  </ul>
</template>;

const args: StoryArgs = {
  placeholder: 'Type something...',
  disabled: false,
  rounded: true,
  expanded: true,
  hasError: false,
  errorTitle: 'Something went wrong.',
  errorDescription: '',
  errorCollapsible: false,
  errorFullscreen: true,
  isStopStreamingButtonVisible: false,
  disableSend: false,
  isStopStreamingButtonDisabled: false,
  buttonLabel: 'Send',
  stopResponseLabel: 'Stop response',
  disableDirectSend: false,
  attached: false,
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
  onSendIntent: (...values: unknown[]) =>
    console.log('onSendIntent', ...values),
  onSend: (...values: unknown[]) => console.log('onSend', ...values),
  onStopStreaming: (...values: unknown[]) =>
    console.log('onStopStreaming', ...values),
  onAction: (...values: unknown[]) => console.log('onAction', ...values),
  onItemSelected: (...values: unknown[]) =>
    console.log('onItemSelected', ...values),
  onItemSend: (...values: unknown[]) => console.log('onItemSend', ...values),
  onTokenRemove: (...values: unknown[]) =>
    console.log('onTokenRemove', ...values),
  onFileRemove: (...values: unknown[]) =>
    console.log('onFileRemove', ...values),
};
const onAction = (...values: unknown[]) => console.log('onAction', ...values);
const onStopStreaming = (...values: unknown[]) =>
  console.log('onStopStreaming', ...values);

const state = new Composer(args);

<template>
  <div class="ai-chat-prompt-line-story__wrapper">
    <SentMessages @messages={{state.sent}} />
    <PromptLineShell
      @rounded={{true}}
      @disabled={{false}}
      @hasError={{false}}
      @expanded={{true}}
    >
      <:fieldMessaging>
      </:fieldMessaging>
      <:editor>
        <PromptLine
          @content={{state.content}}
          @placeholder="Type something..."
          @disabled={{false}}
          @onChange={{state.onChange}}
          @onSendIntent={{state.onSendIntent}}
          @onReady={{state.onReady}}
        />
      </:editor>
      <:messageActions>
        <InlineActions
          @actions={{ACTIONS}}
          @disabled={{false}}
          @onAction={{onAction}}
        />
      </:messageActions>
      <:sendControl>
        <InputSendControl
          @hasValidInput={{state.hasValidInput}}
          @disabled={{false}}
          @disableSend={{false}}
          @isStopStreamingButtonVisible={{false}}
          @isStopStreamingButtonDisabled={{false}}
          @buttonLabel="Send"
          @stopResponseLabel="Stop response"
          @onSend={{state.send}}
          @onStopStreaming={{onStopStreaming}}
        />
      </:sendControl>
    </PromptLineShell>
  </div>
</template>
```

### Commands and mentions

```gts
// As in an example above: StoryArgs, ACTIONS, Composer, InlineActions.

import { tracked } from '@glimmer/tracking';
import {
  InputSendControl,
  PromptLine,
  PromptLineAutocomplete,
  PromptLineShell,
} from 'carbon-components-ember/ai-chat';
import { buildCarbonExtensions } from 'carbon-components-ember/ai-chat/prompt-line';
import { Button } from 'carbon-components-ember/components';
import Chat from 'carbon-components-ember/components/icons/chat';
import Code from 'carbon-components-ember/components/icons/code';
import Document from 'carbon-components-ember/components/icons/document';
import Edit from 'carbon-components-ember/components/icons/edit';
import Idea from 'carbon-components-ember/components/icons/idea';
import Image from 'carbon-components-ember/components/icons/image';
import Language from 'carbon-components-ember/components/icons/language';
import MagicWand from 'carbon-components-ember/components/icons/magic-wand';
import Microphone from 'carbon-components-ember/components/icons/microphone';
import Search from 'carbon-components-ember/components/icons/search';
import {
  COMMAND_ITEMS,
  MENTION_ITEMS,
  filterItems,
} from '../fixtures/prompt-line.ts';

import type { TOC } from '@ember/component/template-only';
import type { JSONContent } from '@tiptap/core';
import type {
  SuggestionItem,
  TriggerSuggestionConfig,
} from 'carbon-components-ember/ai-chat/prompt-line';
import type { FileRemoveEventDetail } from 'carbon-components-ember/components/ai-chat/file-uploads';
import type {
  PromptLineApi,
  PromptLineSignature,
} from 'carbon-components-ember/components/ai-chat/prompt-line';
import type { IconComponent } from 'carbon-components-ember/components/icon';

function mentionConfig(args: StoryArgs): TriggerSuggestionConfig {
  return {
    trigger: '@',
    items: (query: string) => filterItems(MENTION_ITEMS, query),
    onRemove: args.onTokenRemove,
  };
}

function commandConfig(args: StoryArgs): TriggerSuggestionConfig {
  return {
    trigger: '/',
    triggerPosition: 'start',
    items: COMMAND_ITEMS,
    onRemove: args.onTokenRemove,
  };
}

// A click handler that calls `onAction` with the action's text alone.
const act = (onAction: (text: string) => void, text: string) => () =>
  onAction(text);

const SentMessages: TOC<{ Args: { messages: string[] } }> = <template>
  <ul aria-label="Sent messages" class="ai-chat-prompt-line-story__spaced">
    {{#each @messages as |message|}}
      <li>{{message}}</li>
    {{/each}}
  </ul>
</template>;

const args: StoryArgs = {
  placeholder: 'Type something...',
  disabled: false,
  rounded: true,
  expanded: false,
  hasError: false,
  errorTitle: 'Something went wrong.',
  errorDescription: '',
  errorCollapsible: false,
  errorFullscreen: true,
  isStopStreamingButtonVisible: false,
  disableSend: false,
  isStopStreamingButtonDisabled: false,
  buttonLabel: 'Send',
  stopResponseLabel: 'Stop response',
  disableDirectSend: false,
  attached: false,
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
  onSendIntent: (...values: unknown[]) =>
    console.log('onSendIntent', ...values),
  onSend: (...values: unknown[]) => console.log('onSend', ...values),
  onStopStreaming: (...values: unknown[]) =>
    console.log('onStopStreaming', ...values),
  onAction: (...values: unknown[]) => console.log('onAction', ...values),
  onItemSelected: (...values: unknown[]) =>
    console.log('onItemSelected', ...values),
  onItemSend: (...values: unknown[]) => console.log('onItemSend', ...values),
  onTokenRemove: (...values: unknown[]) =>
    console.log('onTokenRemove', ...values),
  onFileRemove: (...values: unknown[]) =>
    console.log('onFileRemove', ...values),
};
const onItemSelected = (...values: unknown[]) =>
  console.log('onItemSelected', ...values);
const onAction = (...values: unknown[]) => console.log('onAction', ...values);
const onStopStreaming = (...values: unknown[]) =>
  console.log('onStopStreaming', ...values);

const state = new Composer(args);
const mention = mentionConfig(args);
const command = commandConfig(args);
const extensions = buildCarbonExtensions({ mention, command });

<template>
  <p class="ai-chat-prompt-line-story__hint">
    Type
    <code>@</code>
    anywhere to mention a team member. Type
    <code>/</code>
    at the start of the line to run a command.
  </p>
  <div
    class="ai-chat-prompt-line-story__wrapper ai-chat-prompt-line-story__wrapper--autocomplete"
  >
    <SentMessages @messages={{state.sent}} />
    <PromptLineShell
      @rounded={{true}}
      @disabled={{false}}
      @hasError={{false}}
      @expanded={{true}}
    >
      <:fieldMessaging>
      </:fieldMessaging>
      <:autocompleteContent>
        <PromptLineAutocomplete
          @promptLine={{state.api}}
          @mention={{mention}}
          @command={{command}}
          @attached={{false}}
          @onItemSelected={{onItemSelected}}
        />
      </:autocompleteContent>
      <:editor>
        <PromptLine
          @content={{state.content}}
          @placeholder="Type something..."
          @disabled={{false}}
          @rich={{true}}
          @extensions={{extensions}}
          @onChange={{state.onChange}}
          @onSendIntent={{state.onSendIntent}}
          @onReady={{state.onReady}}
        />
      </:editor>
      <:messageActions>
        <InlineActions
          @actions={{ACTIONS}}
          @disabled={{false}}
          @onAction={{onAction}}
        />
      </:messageActions>
      <:sendControl>
        <InputSendControl
          @hasValidInput={{state.hasValidInput}}
          @disabled={{false}}
          @disableSend={{false}}
          @isStopStreamingButtonVisible={{false}}
          @isStopStreamingButtonDisabled={{false}}
          @buttonLabel="Send"
          @stopResponseLabel="Stop response"
          @onSend={{state.send}}
          @onStopStreaming={{onStopStreaming}}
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

### Conversation starters

```gts
// As in an example above: StoryArgs, Composer.

import { tracked } from '@glimmer/tracking';
import {
  InputSendControl,
  PromptLine,
  PromptLineAutocomplete,
  PromptLineShell,
} from 'carbon-components-ember/ai-chat';
import { buildCarbonExtensions } from 'carbon-components-ember/ai-chat/prompt-line';
import { Button } from 'carbon-components-ember/components';
import Chat from 'carbon-components-ember/components/icons/chat';
import ChatOff from 'carbon-components-ember/components/icons/chat-off';

import type { TOC } from '@ember/component/template-only';
import type { Extension, JSONContent } from '@tiptap/core';
import type {
  StartersConfig,
  SuggestionItem,
} from 'carbon-components-ember/ai-chat/prompt-line';
import type { FileRemoveEventDetail } from 'carbon-components-ember/components/ai-chat/file-uploads';
import type {
  PromptLineApi,
  PromptLineSignature,
} from 'carbon-components-ember/components/ai-chat/prompt-line';

const STARTER_ITEMS: SuggestionItem[] = [
  { id: 'starter-1', label: 'Generate a chart for key metrics' },
  { id: 'starter-2', label: 'Convert my question into an SQL query' },
  { id: 'starter-3', label: 'Summarize recent High and Critical incidents' },
  { id: 'starter-4', label: 'Generate test data with similar schema' },
];

/** Host state for the Conversation starters story: a toggle that turns the starter list on/off. */
class StartersComposer extends Composer {
  @tracked startersOn = true;
  @tracked starters: StartersConfig;
  @tracked extensions: Extension[];

  constructor(args: StoryArgs) {
    super(args);
    this.starters = this.buildStarters();
    this.extensions = buildCarbonExtensions({ starters: this.starters });
  }

  buildStarters(): StartersConfig {
    return {
      items: STARTER_ITEMS,
      isOn: this.startersOn,
      disableDirectSend: this.args.disableDirectSend,
    };
  }

  get toggleLabel() {
    return this.startersOn
      ? 'Hide conversation starters'
      : 'Show conversation starters';
  }

  get toggleDisabled() {
    return Boolean(this.args.disabled) || this.content.length > 0;
  }

  // Extensions are compared by reference, so they're rebuilt (and memoized)
  // only when the toggle actually flips.
  toggleStarters = () => {
    this.startersOn = !this.startersOn;
    this.starters = this.buildStarters();
    this.extensions = buildCarbonExtensions({ starters: this.starters });
  };
}

const SentMessages: TOC<{ Args: { messages: string[] } }> = <template>
  <ul aria-label="Sent messages" class="ai-chat-prompt-line-story__spaced">
    {{#each @messages as |message|}}
      <li>{{message}}</li>
    {{/each}}
  </ul>
</template>;

const args: StoryArgs = {
  placeholder: 'Type something...',
  disabled: false,
  rounded: true,
  expanded: false,
  hasError: false,
  errorTitle: 'Something went wrong.',
  errorDescription: '',
  errorCollapsible: false,
  errorFullscreen: true,
  isStopStreamingButtonVisible: false,
  disableSend: false,
  isStopStreamingButtonDisabled: false,
  buttonLabel: 'Send',
  stopResponseLabel: 'Stop response',
  disableDirectSend: false,
  attached: false,
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
  onSendIntent: (...values: unknown[]) =>
    console.log('onSendIntent', ...values),
  onSend: (...values: unknown[]) => console.log('onSend', ...values),
  onStopStreaming: (...values: unknown[]) =>
    console.log('onStopStreaming', ...values),
  onAction: (...values: unknown[]) => console.log('onAction', ...values),
  onItemSelected: (...values: unknown[]) =>
    console.log('onItemSelected', ...values),
  onItemSend: (...values: unknown[]) => console.log('onItemSend', ...values),
  onTokenRemove: (...values: unknown[]) =>
    console.log('onTokenRemove', ...values),
  onFileRemove: (...values: unknown[]) =>
    console.log('onFileRemove', ...values),
};
const onItemSelected = (...values: unknown[]) =>
  console.log('onItemSelected', ...values);
const onItemSend = (...values: unknown[]) =>
  console.log('onItemSend', ...values);
const onStopStreaming = (...values: unknown[]) =>
  console.log('onStopStreaming', ...values);

const state = new StartersComposer(args);
const header = { showHeader: true, title: 'Prompt suggestions' };

<template>
  <div
    class="ai-chat-prompt-line-story__wrapper ai-chat-prompt-line-story__wrapper--autocomplete"
  >
    <SentMessages @messages={{state.sent}} />
    <PromptLineShell
      @rounded={{true}}
      @disabled={{false}}
      @hasError={{false}}
      @expanded={{true}}
    >
      <:fieldMessaging>
      </:fieldMessaging>
      <:autocompleteContent>
        <PromptLineAutocomplete
          @promptLine={{state.api}}
          @starters={{state.starters}}
          @onItemSelected={{onItemSelected}}
          @onItemSend={{onItemSend}}
        >
          <:renderCustomList as |_list Default|>
            <Default @headerConfig={{header}} @attached={{false}} />
          </:renderCustomList>
        </PromptLineAutocomplete>
      </:autocompleteContent>
      <:editor>
        <PromptLine
          @content={{state.content}}
          @placeholder="Type something..."
          @disabled={{false}}
          @rich={{true}}
          @extensions={{state.extensions}}
          @onChange={{state.onChange}}
          @onSendIntent={{state.onSendIntent}}
          @onReady={{state.onReady}}
        />
      </:editor>
      <:messageActions>
        <Button
          @kind="ghost"
          @hasIconOnly={{true}}
          @autoAlign={{true}}
          @size="sm"
          @disabled={{state.toggleDisabled}}
          @iconDescription={{state.toggleLabel}}
          {{on "click" state.toggleStarters}}
        >
          {{#if state.startersOn}}
            <ChatOff @size="16" />
          {{else}}
            <Chat @size="16" />
          {{/if}}
        </Button>
      </:messageActions>
      <:sendControl>
        <InputSendControl
          @hasValidInput={{state.hasValidInput}}
          @disabled={{false}}
          @disableSend={{false}}
          @isStopStreamingButtonVisible={{false}}
          @isStopStreamingButtonDisabled={{false}}
          @buttonLabel="Send"
          @stopResponseLabel="Stop response"
          @onSend={{state.send}}
          @onStopStreaming={{onStopStreaming}}
        />
      </:sendControl>
    </PromptLineShell>
  </div>
</template>
```

### File uploads

```gts
// As in an example above: StoryArgs, Composer.

import { tracked } from '@glimmer/tracking';
import {
  FileStatusValue,
  FileUploads as FileUploadsList,
  InputSendControl,
  PromptLine,
  PromptLineShell,
} from 'carbon-components-ember/ai-chat';
import { Button } from 'carbon-components-ember/components';
import AddLarge from 'carbon-components-ember/components/icons/add-large';

import type { TOC } from '@ember/component/template-only';
import type { JSONContent } from '@tiptap/core';
import type { SuggestionItem } from 'carbon-components-ember/ai-chat/prompt-line';
import type {
  FileRemoveEventDetail,
  FileUpload,
} from 'carbon-components-ember/components/ai-chat/file-uploads';
import type {
  PromptLineApi,
  PromptLineSignature,
} from 'carbon-components-ember/components/ai-chat/prompt-line';

/** Host state for the File uploads story. */
class UploadsComposer extends Composer {
  @tracked uploads: FileUpload[] = [];
  private nextId = 0;

  get hasUploads() {
    return this.uploads.length > 0;
  }

  override get hasValidInput() {
    return super.hasValidInput || this.uploads.some((u) => !u.isError);
  }

  attach = (event: MouseEvent) => {
    const button = event.currentTarget as HTMLElement;

    button
      .closest('.ai-chat-prompt-line-story__attach')
      ?.querySelector<HTMLInputElement>('input[type="file"]')
      ?.click();
  };

  filesSelected = (event: Event) => {
    const input = event.target as HTMLInputElement;
    const files = Array.from(input.files ?? []);

    // Reset early so re-selecting the same file fires `change` again.
    input.value = '';
    this.uploads = [
      ...this.uploads,
      ...files.map((file) => ({
        id: `file-${this.nextId++}`,
        file,
        status: FileStatusValue.EDIT,
      })),
    ];
  };

  removeFile = (detail: FileRemoveEventDetail) => {
    this.uploads = this.uploads.filter((u) => u.id !== detail.fileId);
    this.args.onFileRemove(detail);
  };
}

const SentMessages: TOC<{ Args: { messages: string[] } }> = <template>
  <ul aria-label="Sent messages" class="ai-chat-prompt-line-story__spaced">
    {{#each @messages as |message|}}
      <li>{{message}}</li>
    {{/each}}
  </ul>
</template>;

const args: StoryArgs = {
  placeholder: 'Type something...',
  disabled: false,
  rounded: true,
  expanded: false,
  hasError: false,
  errorTitle: 'Something went wrong.',
  errorDescription: '',
  errorCollapsible: false,
  errorFullscreen: true,
  isStopStreamingButtonVisible: false,
  disableSend: false,
  isStopStreamingButtonDisabled: false,
  buttonLabel: 'Send',
  stopResponseLabel: 'Stop response',
  disableDirectSend: false,
  attached: false,
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
  onSendIntent: (...values: unknown[]) =>
    console.log('onSendIntent', ...values),
  onSend: (...values: unknown[]) => console.log('onSend', ...values),
  onStopStreaming: (...values: unknown[]) =>
    console.log('onStopStreaming', ...values),
  onAction: (...values: unknown[]) => console.log('onAction', ...values),
  onItemSelected: (...values: unknown[]) =>
    console.log('onItemSelected', ...values),
  onItemSend: (...values: unknown[]) => console.log('onItemSend', ...values),
  onTokenRemove: (...values: unknown[]) =>
    console.log('onTokenRemove', ...values),
  onFileRemove: (...values: unknown[]) =>
    console.log('onFileRemove', ...values),
};
const onStopStreaming = (...values: unknown[]) =>
  console.log('onStopStreaming', ...values);

const state = new UploadsComposer(args);

<template>
  <div class="ai-chat-prompt-line-story__wrapper">
    <SentMessages @messages={{state.sent}} />
    <PromptLineShell
      @rounded={{true}}
      @disabled={{false}}
      @hasError={{false}}
      @expanded={{true}}
      @hasFileUploads={{state.hasUploads}}
    >
      <:fieldMessaging>
      </:fieldMessaging>
      <:fileUploads>
        {{! Always mounted so its live regions persist after the last file is removed. }}
        <FileUploadsList
          @uploads={{state.uploads}}
          @onRemove={{state.removeFile}}
        />
      </:fileUploads>
      <:editor>
        <PromptLine
          @content={{state.content}}
          @placeholder="Type something..."
          @disabled={{false}}
          @onChange={{state.onChange}}
          @onSendIntent={{state.onSendIntent}}
          @onReady={{state.onReady}}
        />
      </:editor>
      <:messageActions>
        <div class="ai-chat-prompt-line-story__attach">
          <input
            type="file"
            multiple
            tabindex="-1"
            hidden
            aria-label="Attach file"
            {{on "change" state.filesSelected}}
          />
          <Button
            @kind="ghost"
            @hasIconOnly={{true}}
            @autoAlign={{true}}
            @size="sm"
            @disabled={{false}}
            @iconDescription="Attach file"
            {{on "click" state.attach}}
          >
            <AddLarge @size="16" />
          </Button>
        </div>
      </:messageActions>
      <:sendControl>
        <InputSendControl
          @hasValidInput={{state.hasValidInput}}
          @disabled={{false}}
          @disableSend={{false}}
          @isStopStreamingButtonVisible={{false}}
          @isStopStreamingButtonDisabled={{false}}
          @buttonLabel="Send"
          @stopResponseLabel="Stop response"
          @onSend={{state.send}}
          @onStopStreaming={{onStopStreaming}}
        />
      </:sendControl>
    </PromptLineShell>
  </div>
</template>
```

### Typeahead

```gts
// As in an example above: StoryArgs, ACTIONS, Composer, InlineActions.

import { tracked } from '@glimmer/tracking';
import {
  InputSendControl,
  PromptLine,
  PromptLineAutocomplete,
  PromptLineShell,
} from 'carbon-components-ember/ai-chat';
import { buildCarbonExtensions } from 'carbon-components-ember/ai-chat/prompt-line';
import { Button } from 'carbon-components-ember/components';
import Chat from 'carbon-components-ember/components/icons/chat';
import Code from 'carbon-components-ember/components/icons/code';
import Document from 'carbon-components-ember/components/icons/document';
import Edit from 'carbon-components-ember/components/icons/edit';
import Idea from 'carbon-components-ember/components/icons/idea';
import Image from 'carbon-components-ember/components/icons/image';
import Language from 'carbon-components-ember/components/icons/language';
import MagicWand from 'carbon-components-ember/components/icons/magic-wand';
import Microphone from 'carbon-components-ember/components/icons/microphone';
import Search from 'carbon-components-ember/components/icons/search';
import { filterItems } from '../fixtures/prompt-line.ts';

import type { TOC } from '@ember/component/template-only';
import type { JSONContent } from '@tiptap/core';
import type {
  AutocompleteConfig,
  SuggestionItem,
} from 'carbon-components-ember/ai-chat/prompt-line';
import type { FileRemoveEventDetail } from 'carbon-components-ember/components/ai-chat/file-uploads';
import type {
  PromptLineApi,
  PromptLineSignature,
} from 'carbon-components-ember/components/ai-chat/prompt-line';
import type { IconComponent } from 'carbon-components-ember/components/icon';

const TYPEAHEAD_ITEMS: SuggestionItem[] = [
  { id: 'ta-1', label: 'When is the best time to eat?' },
  { id: 'ta-2', label: 'When is the sun rising today?' },
  { id: 'ta-3', label: 'When is the sun setting today?' },
  { id: 'ta-4', label: 'When is the start of Spring?' },
  { id: 'ta-5', label: 'When is the next full moon?' },
  { id: 'ta-6', label: 'When is the next lunar eclipse?' },
  { id: 'ta-7', label: 'When is the next solar eclipse?' },
];

const FEW_ACTIONS = ACTIONS.slice(0, 3);

// A click handler that calls `onAction` with the action's text alone.
const act = (onAction: (text: string) => void, text: string) => () =>
  onAction(text);

const SentMessages: TOC<{ Args: { messages: string[] } }> = <template>
  <ul aria-label="Sent messages" class="ai-chat-prompt-line-story__spaced">
    {{#each @messages as |message|}}
      <li>{{message}}</li>
    {{/each}}
  </ul>
</template>;

const args: StoryArgs = {
  placeholder: 'Type something...',
  disabled: false,
  rounded: true,
  expanded: false,
  hasError: false,
  errorTitle: 'Something went wrong.',
  errorDescription: '',
  errorCollapsible: false,
  errorFullscreen: true,
  isStopStreamingButtonVisible: false,
  disableSend: false,
  isStopStreamingButtonDisabled: false,
  buttonLabel: 'Send',
  stopResponseLabel: 'Stop response',
  disableDirectSend: false,
  attached: false,
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
  onSendIntent: (...values: unknown[]) =>
    console.log('onSendIntent', ...values),
  onSend: (...values: unknown[]) => console.log('onSend', ...values),
  onStopStreaming: (...values: unknown[]) =>
    console.log('onStopStreaming', ...values),
  onAction: (...values: unknown[]) => console.log('onAction', ...values),
  onItemSelected: (...values: unknown[]) =>
    console.log('onItemSelected', ...values),
  onItemSend: (...values: unknown[]) => console.log('onItemSend', ...values),
  onTokenRemove: (...values: unknown[]) =>
    console.log('onTokenRemove', ...values),
  onFileRemove: (...values: unknown[]) =>
    console.log('onFileRemove', ...values),
};
const onItemSelected = (...values: unknown[]) =>
  console.log('onItemSelected', ...values);
const onItemSend = (...values: unknown[]) =>
  console.log('onItemSend', ...values);
const onAction = (...values: unknown[]) => console.log('onAction', ...values);
const onStopStreaming = (...values: unknown[]) =>
  console.log('onStopStreaming', ...values);

const state = new Composer(args);
const autocomplete: AutocompleteConfig = {
  items: (query: string) => filterItems(TYPEAHEAD_ITEMS, query),
  disableDirectSend: false,
};
const extensions = buildCarbonExtensions({ autocomplete });

<template>
  <div
    class="ai-chat-prompt-line-story__wrapper ai-chat-prompt-line-story__wrapper--autocomplete"
  >
    <SentMessages @messages={{state.sent}} />
    <PromptLineShell
      @rounded={{true}}
      @disabled={{false}}
      @hasError={{false}}
      @expanded={{true}}
    >
      <:fieldMessaging>
      </:fieldMessaging>
      <:autocompleteContent>
        <PromptLineAutocomplete
          @promptLine={{state.api}}
          @autocomplete={{autocomplete}}
          @attached={{false}}
          @onItemSelected={{onItemSelected}}
          @onItemSend={{onItemSend}}
        />
      </:autocompleteContent>
      <:editor>
        <PromptLine
          @content={{state.content}}
          @placeholder="Type something..."
          @disabled={{false}}
          @rich={{true}}
          @extensions={{extensions}}
          @onChange={{state.onChange}}
          @onSendIntent={{state.onSendIntent}}
          @onReady={{state.onReady}}
        />
      </:editor>
      <:messageActions>
        <InlineActions
          @actions={{FEW_ACTIONS}}
          @disabled={{false}}
          @onAction={{onAction}}
        />
      </:messageActions>
      <:sendControl>
        <InputSendControl
          @hasValidInput={{state.hasValidInput}}
          @disabled={{false}}
          @disableSend={{false}}
          @isStopStreamingButtonVisible={{false}}
          @isStopStreamingButtonDisabled={{false}}
          @buttonLabel="Send"
          @stopResponseLabel="Stop response"
          @onSend={{state.send}}
          @onStopStreaming={{onStopStreaming}}
        />
      </:sendControl>
    </PromptLineShell>
  </div>
</template>

// app/fixtures/prompt-line.ts
import type { SuggestionItem } from 'carbon-components-ember/ai-chat/prompt-line';

export function filterItems(items: SuggestionItem[], query: string) {
  if (!query) {
    return items;
  }

  const lower = query.toLowerCase();

  return items.filter((item) => item.label.toLowerCase().includes(lower));
}
```

### Typeahead (insert into editor)

With `disableDirectSend: true` on the autocomplete config, picking a suggestion inserts it into the editor (`@onItemSelected`) instead of sending it (`@onItemSend`). It replaces the text after the last mention or command chip, so the chips stay.

```gts
// As in an example above: StoryArgs, TYPEAHEAD_ITEMS, ACTIONS, Composer, InlineActions.

import { tracked } from '@glimmer/tracking';
import {
  InputSendControl,
  PromptLine,
  PromptLineAutocomplete,
  PromptLineShell,
} from 'carbon-components-ember/ai-chat';
import { buildCarbonExtensions } from 'carbon-components-ember/ai-chat/prompt-line';
import { Button } from 'carbon-components-ember/components';
import Chat from 'carbon-components-ember/components/icons/chat';
import Code from 'carbon-components-ember/components/icons/code';
import Document from 'carbon-components-ember/components/icons/document';
import Edit from 'carbon-components-ember/components/icons/edit';
import Idea from 'carbon-components-ember/components/icons/idea';
import Image from 'carbon-components-ember/components/icons/image';
import Language from 'carbon-components-ember/components/icons/language';
import MagicWand from 'carbon-components-ember/components/icons/magic-wand';
import Microphone from 'carbon-components-ember/components/icons/microphone';
import Search from 'carbon-components-ember/components/icons/search';
import { filterItems } from '../fixtures/prompt-line.ts';

import type { TOC } from '@ember/component/template-only';
import type { JSONContent } from '@tiptap/core';
import type {
  AutocompleteConfig,
  SuggestionItem,
} from 'carbon-components-ember/ai-chat/prompt-line';
import type { FileRemoveEventDetail } from 'carbon-components-ember/components/ai-chat/file-uploads';
import type {
  PromptLineApi,
  PromptLineSignature,
} from 'carbon-components-ember/components/ai-chat/prompt-line';
import type { IconComponent } from 'carbon-components-ember/components/icon';

const FEW_ACTIONS = ACTIONS.slice(0, 3);

// A click handler that calls `onAction` with the action's text alone.
const act = (onAction: (text: string) => void, text: string) => () =>
  onAction(text);

const SentMessages: TOC<{ Args: { messages: string[] } }> = <template>
  <ul aria-label="Sent messages" class="ai-chat-prompt-line-story__spaced">
    {{#each @messages as |message|}}
      <li>{{message}}</li>
    {{/each}}
  </ul>
</template>;

const args: StoryArgs = {
  placeholder: 'Type something...',
  disabled: false,
  rounded: true,
  expanded: false,
  hasError: false,
  errorTitle: 'Something went wrong.',
  errorDescription: '',
  errorCollapsible: false,
  errorFullscreen: true,
  isStopStreamingButtonVisible: false,
  disableSend: false,
  isStopStreamingButtonDisabled: false,
  buttonLabel: 'Send',
  stopResponseLabel: 'Stop response',
  disableDirectSend: true,
  attached: false,
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
  onSendIntent: (...values: unknown[]) =>
    console.log('onSendIntent', ...values),
  onSend: (...values: unknown[]) => console.log('onSend', ...values),
  onStopStreaming: (...values: unknown[]) =>
    console.log('onStopStreaming', ...values),
  onAction: (...values: unknown[]) => console.log('onAction', ...values),
  onItemSelected: (...values: unknown[]) =>
    console.log('onItemSelected', ...values),
  onItemSend: (...values: unknown[]) => console.log('onItemSend', ...values),
  onTokenRemove: (...values: unknown[]) =>
    console.log('onTokenRemove', ...values),
  onFileRemove: (...values: unknown[]) =>
    console.log('onFileRemove', ...values),
};
const onItemSelected = (...values: unknown[]) =>
  console.log('onItemSelected', ...values);
const onItemSend = (...values: unknown[]) =>
  console.log('onItemSend', ...values);
const onAction = (...values: unknown[]) => console.log('onAction', ...values);
const onStopStreaming = (...values: unknown[]) =>
  console.log('onStopStreaming', ...values);

const state = new Composer(args);
const autocomplete: AutocompleteConfig = {
  items: (query: string) => filterItems(TYPEAHEAD_ITEMS, query),
  disableDirectSend: true,
};
const extensions = buildCarbonExtensions({ autocomplete });

<template>
  <div
    class="ai-chat-prompt-line-story__wrapper ai-chat-prompt-line-story__wrapper--autocomplete"
  >
    <SentMessages @messages={{state.sent}} />
    <PromptLineShell
      @rounded={{true}}
      @disabled={{false}}
      @hasError={{false}}
      @expanded={{true}}
    >
      <:fieldMessaging>
      </:fieldMessaging>
      <:autocompleteContent>
        <PromptLineAutocomplete
          @promptLine={{state.api}}
          @autocomplete={{autocomplete}}
          @attached={{false}}
          @onItemSelected={{onItemSelected}}
          @onItemSend={{onItemSend}}
        />
      </:autocompleteContent>
      <:editor>
        <PromptLine
          @content={{state.content}}
          @placeholder="Type something..."
          @disabled={{false}}
          @rich={{true}}
          @extensions={{extensions}}
          @onChange={{state.onChange}}
          @onSendIntent={{state.onSendIntent}}
          @onReady={{state.onReady}}
        />
      </:editor>
      <:messageActions>
        <InlineActions
          @actions={{FEW_ACTIONS}}
          @disabled={{false}}
          @onAction={{onAction}}
        />
      </:messageActions>
      <:sendControl>
        <InputSendControl
          @hasValidInput={{state.hasValidInput}}
          @disabled={{false}}
          @disableSend={{false}}
          @isStopStreamingButtonVisible={{false}}
          @isStopStreamingButtonDisabled={{false}}
          @buttonLabel="Send"
          @stopResponseLabel="Stop response"
          @onSend={{state.send}}
          @onStopStreaming={{onStopStreaming}}
        />
      </:sendControl>
    </PromptLineShell>
  </div>
</template>

// app/fixtures/prompt-line.ts
import type { SuggestionItem } from 'carbon-components-ember/ai-chat/prompt-line';

export function filterItems(items: SuggestionItem[], query: string) {
  if (!query) {
    return items;
  }

  const lower = query.toLowerCase();

  return items.filter((item) => item.label.toLowerCase().includes(lower));
}
```

### Custom tokens

`<:renderCustomToken>` draws the mention and command chips in the editor. It yields the chip's item and its kind, and `<Default />` for the chips to leave as they are. `UserMessageContent`'s `<:node>` does the same for the sent message.

```gts
// As in an example above: StoryArgs, Composer, MENTION_ITEMS, COMMAND_ITEMS.

import { tracked } from '@glimmer/tracking';
import {
  InputSendControl,
  PromptLine,
  PromptLineAutocomplete,
  PromptLineShell,
} from 'carbon-components-ember/ai-chat';
import { buildCarbonExtensions } from 'carbon-components-ember/ai-chat/prompt-line';
import Person from 'carbon-components-ember/components/icons/person';
import {
  COMMAND_ITEMS,
  MENTION_ITEMS,
  filterItems,
} from '../fixtures/prompt-line.ts';

import type { JSONContent } from '@tiptap/core';
import type {
  SuggestionItem,
  TriggerSuggestionConfig,
} from 'carbon-components-ember/ai-chat/prompt-line';
import type { FileRemoveEventDetail } from 'carbon-components-ember/components/ai-chat/file-uploads';
import type {
  PromptLineApi,
  PromptLineSignature,
} from 'carbon-components-ember/components/ai-chat/prompt-line';

function mentionConfig(args: StoryArgs): TriggerSuggestionConfig {
  return {
    trigger: '@',
    items: (query: string) => filterItems(MENTION_ITEMS, query),
    onRemove: args.onTokenRemove,
  };
}

function commandConfig(args: StoryArgs): TriggerSuggestionConfig {
  return {
    trigger: '/',
    triggerPosition: 'start',
    items: COMMAND_ITEMS,
    onRemove: args.onTokenRemove,
  };
}

const CUSTOM_TOKENS_DOC: JSONContent = {
  type: 'doc',
  content: [
    {
      type: 'paragraph',
      content: [
        {
          type: 'command',
          attrs: { id: 'c1', label: 'summarize', trigger: '/' },
        },
        { type: 'text', text: ' the feedback from ' },
        { type: 'mention', attrs: { id: 'u1', label: 'Jane Smith' } },
        { type: 'text', text: ' ' },
      ],
    },
  ],
};

const args: StoryArgs = {
  placeholder: 'Type something...',
  disabled: false,
  rounded: true,
  expanded: false,
  hasError: false,
  errorTitle: 'Something went wrong.',
  errorDescription: '',
  errorCollapsible: false,
  errorFullscreen: true,
  isStopStreamingButtonVisible: false,
  disableSend: false,
  isStopStreamingButtonDisabled: false,
  buttonLabel: 'Send',
  stopResponseLabel: 'Stop response',
  disableDirectSend: false,
  attached: false,
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
  onSendIntent: (...values: unknown[]) =>
    console.log('onSendIntent', ...values),
  onSend: (...values: unknown[]) => console.log('onSend', ...values),
  onStopStreaming: (...values: unknown[]) =>
    console.log('onStopStreaming', ...values),
  onAction: (...values: unknown[]) => console.log('onAction', ...values),
  onItemSelected: (...values: unknown[]) =>
    console.log('onItemSelected', ...values),
  onItemSend: (...values: unknown[]) => console.log('onItemSend', ...values),
  onTokenRemove: (...values: unknown[]) =>
    console.log('onTokenRemove', ...values),
  onFileRemove: (...values: unknown[]) =>
    console.log('onFileRemove', ...values),
};
const onItemSelected = (...values: unknown[]) =>
  console.log('onItemSelected', ...values);

const state = new Composer(args);
const mention = mentionConfig(args);
const command = commandConfig(args);
const extensions = buildCarbonExtensions({ mention, command });

const onReady = (api: PromptLineApi) => {
  state.onReady(api);
  void api
    .ensureEditor()
    .then((editor) =>
      editor.commands.setContent(CUSTOM_TOKENS_DOC, { emitUpdate: true }),
    );
};

<template>
  <div
    class="ai-chat-prompt-line-story__wrapper ai-chat-prompt-line-story__wrapper--autocomplete"
  >
    <PromptLineShell @rounded={{true}} @disabled={{false}}>
      <:autocompleteContent>
        <PromptLineAutocomplete
          @promptLine={{state.api}}
          @mention={{mention}}
          @command={{command}}
          @attached={{false}}
          @onItemSelected={{onItemSelected}}
        />
      </:autocompleteContent>
      <:editor>
        <PromptLine
          @content={{state.content}}
          @placeholder="Type something..."
          @disabled={{false}}
          @rich={{true}}
          @extensions={{extensions}}
          @onChange={{state.onChange}}
          @onSendIntent={{state.onSendIntent}}
          @onReady={{onReady}}
        >
          <:renderCustomToken as |item Default type|>
            {{~#if (eq type "mention")~}}
              <span class="ai-chat-prompt-line-story__person">
                {{~! no whitespace around the name ~}}
                <Person />{{item.label~}}
              </span>
            {{~else~}}
              <Default />
            {{~/if~}}
          </:renderCustomToken>
        </PromptLine>
      </:editor>
      <:sendControl>
        <InputSendControl
          @hasValidInput={{state.hasValidInput}}
          @disabled={{false}}
          @onSend={{state.send}}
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

export function filterItems(items: SuggestionItem[], query: string) {
  if (!query) {
    return items;
  }

  const lower = query.toLowerCase();

  return items.filter((item) => item.label.toLowerCase().includes(lower));
}
```

### Standalone

A bare `PromptLine`, outside any shell. Press Enter to send (Shift+Enter inserts a newline instead).

```gts
// As in an example above: StoryArgs, Composer.

import { tracked } from '@glimmer/tracking';
import { PromptLine } from 'carbon-components-ember/ai-chat';

import type { JSONContent } from '@tiptap/core';
import type { SuggestionItem } from 'carbon-components-ember/ai-chat/prompt-line';
import type { FileRemoveEventDetail } from 'carbon-components-ember/components/ai-chat/file-uploads';
import type {
  PromptLineApi,
  PromptLineSignature,
} from 'carbon-components-ember/components/ai-chat/prompt-line';

const args: StoryArgs = {
  placeholder: 'Type something...',
  disabled: false,
  rounded: true,
  expanded: false,
  hasError: false,
  errorTitle: 'Something went wrong.',
  errorDescription: '',
  errorCollapsible: false,
  errorFullscreen: true,
  isStopStreamingButtonVisible: false,
  disableSend: false,
  isStopStreamingButtonDisabled: false,
  buttonLabel: 'Send',
  stopResponseLabel: 'Stop response',
  disableDirectSend: false,
  attached: false,
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
  onSendIntent: (...values: unknown[]) =>
    console.log('onSendIntent', ...values),
  onSend: (...values: unknown[]) => console.log('onSend', ...values),
  onStopStreaming: (...values: unknown[]) =>
    console.log('onStopStreaming', ...values),
  onAction: (...values: unknown[]) => console.log('onAction', ...values),
  onItemSelected: (...values: unknown[]) =>
    console.log('onItemSelected', ...values),
  onItemSend: (...values: unknown[]) => console.log('onItemSend', ...values),
  onTokenRemove: (...values: unknown[]) =>
    console.log('onTokenRemove', ...values),
  onFileRemove: (...values: unknown[]) =>
    console.log('onFileRemove', ...values),
};

const state = new Composer(args);

<template>
  <p class="ai-chat-prompt-line-story__spaced">Last sent:
    {{state.lastSent}}</p>
  <PromptLine
    @content={{state.content}}
    @placeholder="Type something..."
    @disabled={{false}}
    @onChange={{state.onChange}}
    @onSendIntent={{state.onSendIntent}}
  />
</template>
```

### Rich mode

Setting `@rich={{true}}` upgrades the textarea to a Tiptap-backed contenteditable surface — useful when a host wants to compose its own `@extensions` (e.g. formatting marks) on top of the same Enter-to-send keymap. The upgrade is sticky and lossless (text, caret and focus carry over). `@onReady` hands back an imperative API (`getEditor`, `ensureEditor`, `undo`/`redo`, `insertContent`, …) that works the same in either mode.

```gts
// As in an example above: StoryArgs, Composer.

import { tracked } from '@glimmer/tracking';
import { PromptLine } from 'carbon-components-ember/ai-chat';
import { Button } from 'carbon-components-ember/components';

import type { JSONContent } from '@tiptap/core';
import type { SuggestionItem } from 'carbon-components-ember/ai-chat/prompt-line';
import type { FileRemoveEventDetail } from 'carbon-components-ember/components/ai-chat/file-uploads';
import type {
  PromptLineApi,
  PromptLineSignature,
} from 'carbon-components-ember/components/ai-chat/prompt-line';

/** Host state for the Rich mode story. */
class RichComposer extends Composer {
  @tracked rich = false;

  enableRich = () => {
    this.rich = true;
  };

  undo = () => {
    this.api?.undo();
  };
}

const args: StoryArgs = {
  placeholder: 'Type something...',
  disabled: false,
  rounded: true,
  expanded: false,
  hasError: false,
  errorTitle: 'Something went wrong.',
  errorDescription: '',
  errorCollapsible: false,
  errorFullscreen: true,
  isStopStreamingButtonVisible: false,
  disableSend: false,
  isStopStreamingButtonDisabled: false,
  buttonLabel: 'Send',
  stopResponseLabel: 'Stop response',
  disableDirectSend: false,
  attached: false,
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
  onSendIntent: (...values: unknown[]) =>
    console.log('onSendIntent', ...values),
  onSend: (...values: unknown[]) => console.log('onSend', ...values),
  onStopStreaming: (...values: unknown[]) =>
    console.log('onStopStreaming', ...values),
  onAction: (...values: unknown[]) => console.log('onAction', ...values),
  onItemSelected: (...values: unknown[]) =>
    console.log('onItemSelected', ...values),
  onItemSend: (...values: unknown[]) => console.log('onItemSend', ...values),
  onTokenRemove: (...values: unknown[]) =>
    console.log('onTokenRemove', ...values),
  onFileRemove: (...values: unknown[]) =>
    console.log('onFileRemove', ...values),
};

const state = new RichComposer(args);

<template>
  <div class="ai-chat-prompt-line-story__controls">
    <Button
      @kind="secondary"
      @size="sm"
      @disabled={{state.rich}}
      {{on "click" state.enableRich}}
    >
      Switch to rich editing
    </Button>
    <Button @kind="secondary" @size="sm" {{on "click" state.undo}}>
      Undo
    </Button>
  </div>
  <PromptLine
    @content={{state.content}}
    @placeholder="Type something..."
    @disabled={{false}}
    @rich={{state.rich}}
    @onChange={{state.onChange}}
    @onSendIntent={{state.onSendIntent}}
    @onReady={{state.onReady}}
  />
</template>
```

### All triggers

Mention, command and starter extensions on one editor. Focus the field while empty to see the starter prompts, then start typing `@`/`/` to switch to mention/command — the live proof that `PromptLineAutocomplete` reconciles the extensions’ concurrent trigger events.

```gts
// As in an example above: StoryArgs, STARTER_ITEMS, Composer, MENTION_ITEMS, COMMAND_ITEMS.

import { tracked } from '@glimmer/tracking';
import {
  PromptLine,
  PromptLineAutocomplete,
} from 'carbon-components-ember/ai-chat';
import { buildCarbonExtensions } from 'carbon-components-ember/ai-chat/prompt-line';
import {
  COMMAND_ITEMS,
  MENTION_ITEMS,
  filterItems,
} from '../fixtures/prompt-line.ts';

import type { JSONContent } from '@tiptap/core';
import type {
  StartersConfig,
  SuggestionItem,
  TriggerSuggestionConfig,
} from 'carbon-components-ember/ai-chat/prompt-line';
import type { FileRemoveEventDetail } from 'carbon-components-ember/components/ai-chat/file-uploads';
import type {
  PromptLineApi,
  PromptLineSignature,
} from 'carbon-components-ember/components/ai-chat/prompt-line';

function mentionConfig(args: StoryArgs): TriggerSuggestionConfig {
  return {
    trigger: '@',
    items: (query: string) => filterItems(MENTION_ITEMS, query),
    onRemove: args.onTokenRemove,
  };
}

function commandConfig(args: StoryArgs): TriggerSuggestionConfig {
  return {
    trigger: '/',
    triggerPosition: 'start',
    items: COMMAND_ITEMS,
    onRemove: args.onTokenRemove,
  };
}

const args: StoryArgs = {
  placeholder: 'Type something...',
  disabled: false,
  rounded: true,
  expanded: false,
  hasError: false,
  errorTitle: 'Something went wrong.',
  errorDescription: '',
  errorCollapsible: false,
  errorFullscreen: true,
  isStopStreamingButtonVisible: false,
  disableSend: false,
  isStopStreamingButtonDisabled: false,
  buttonLabel: 'Send',
  stopResponseLabel: 'Stop response',
  disableDirectSend: false,
  attached: false,
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
  onSendIntent: (...values: unknown[]) =>
    console.log('onSendIntent', ...values),
  onSend: (...values: unknown[]) => console.log('onSend', ...values),
  onStopStreaming: (...values: unknown[]) =>
    console.log('onStopStreaming', ...values),
  onAction: (...values: unknown[]) => console.log('onAction', ...values),
  onItemSelected: (...values: unknown[]) =>
    console.log('onItemSelected', ...values),
  onItemSend: (...values: unknown[]) => console.log('onItemSend', ...values),
  onTokenRemove: (...values: unknown[]) =>
    console.log('onTokenRemove', ...values),
  onFileRemove: (...values: unknown[]) =>
    console.log('onFileRemove', ...values),
};
const onItemSelected = (...values: unknown[]) =>
  console.log('onItemSelected', ...values);
const onItemSend = (...values: unknown[]) =>
  console.log('onItemSend', ...values);

const state = new Composer(args);
const mention = mentionConfig(args);
const command = commandConfig(args);
const starters: StartersConfig = { items: STARTER_ITEMS };
const extensions = buildCarbonExtensions({ mention, command, starters });

<template>
  <div>
    <PromptLine
      @content={{state.content}}
      @placeholder="Type @ to mention someone, / for a command, or focus while empty for starters..."
      @disabled={{false}}
      @rich={{true}}
      @extensions={{extensions}}
      @onChange={{state.onChange}}
      @onSendIntent={{state.onSendIntent}}
      @onReady={{state.onReady}}
    />
    <PromptLineAutocomplete
      @promptLine={{state.api}}
      @mention={{mention}}
      @command={{command}}
      @starters={{starters}}
      @onItemSelected={{onItemSelected}}
      @onItemSend={{onItemSend}}
    />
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

export function filterItems(items: SuggestionItem[], query: string) {
  if (!query) {
    return items;
  }

  const lower = query.toLowerCase();

  return items.filter((item) => item.label.toLowerCase().includes(lower));
}
```
