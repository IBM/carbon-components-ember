# Prompt line/Autocomplete

The suggestion overlay for `PromptLine`'s mention (`@`), command (`/`), autocomplete, and starter-prompt Tiptap extensions, which `buildCarbonExtensions` from `carbon-components-ember/ai-chat/prompt-line` builds (see **AI Chat/Prompt line**). Pair one `PromptLineAutocomplete` with exactly one `PromptLine` via the imperative handle from its `@onReady` — typically composed inside a `PromptLineShell`'s `<:autocompleteContent>` block.

Mention and command items always insert into the editor as a chip (a `data-token-type="mention"`/`"command"` node — `disableDirectSend` is forced `true` for these two regardless of config). Autocomplete and starter items default to **sending directly**: clicking one fires `@onItemSend` with its `value ?? label` and never touches the editor at all — the host owns actually sending it (this component carries no chat-domain logic, matching `PromptLineShell`). Set `disableDirectSend: true` on an autocomplete/starters config to switch that trigger's items to the "insert into the editor" path instead, firing `@onItemSelected` (and, for starters specifically, `@onStarterSelected` with the editor's full text) rather than `@onItemSend`.

Use the arrow keys, Tab, Home/End and Escape from the editor; disabled items are skipped. Enter picks the active item only after the user has navigated (arrow keys, Tab or Home/End); before that it sends what is typed.

```js
import { PromptLineAutocomplete } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@promptLine` | `PromptLineApi` |  | The `PromptLineApi` handle from the paired `PromptLine`'s `@onReady`. Read only inside event handlers (click, keydown, outside-click) — never during render/modifier setup — so there is no ordering requirement against when the paired `PromptLine`'s `@onReady` actually fires. |
| `@mention` | `TriggerSuggestionConfig` |  | `@`-style mention trigger config. |
| `@command` | `TriggerSuggestionConfig` |  | `/`-style command trigger config. |
| `@autocomplete` | `BaseSuggestionConfig` |  | Live-typeahead autocomplete config (no trigger character). |
| `@starters` | `StartersConfig` |  | Starter prompts shown while the editor is empty and focused. |
| `@isSendDisabled` | `boolean` | `false` | When `true`, the "send directly" click path (see `BaseSuggestionConfig.disableDirectSend`) becomes a no-op instead of firing `@onItemSend`. |
| `@i18n` | `Partial<AutocompleteI18n>` |  | Overrides the suggestions' announcements and labels. Each entry left out keeps its default: the app's translation (`carbon.i18n`), else English. |
| `@headerConfig` | `HeaderConfig` |  | Shows a header above the suggestions: `showHeader` turns it on and `title` is its text. |
| `@attached` | `boolean` | `true` | Whether the list is attached to another element, such as the editor below it. When `true`, the default, its bottom corners aren't rounded. |
| `@onStarterSelected` | `(text: string) => void` |  | Fires after a starter is inserted into the editor (the `disableDirectSend: true` path only) with the editor's full raw text, so the host can trigger send. Skipped when `@isSendDisabled`. |
| `@onItemSelected` | `(item: SuggestionItem) => void` |  | Fires after any item is inserted into the editor (the `disableDirectSend: true` path, all trigger types). |
| `@onItemSend` | `(text: string) => void` |  | Fires when an item is activated on the default "send directly" path (`disableDirectSend` unset/false) with the item's `value ?? label` — this component never touches the editor for this path, the host owns actually sending. Skipped (and the popup stays open) when `@isSendDisabled`. |
| `@target` | `HTMLElement` |  | Ancestor element to listen on for the bubbling `cds-aichat-trigger-change` DOM event, editor keydown forwarding, and outside-click/focusout detection. Defaults to the closest `.cds-aichat-prompt-line-shell` ancestor, or this component's own parent element if there isn't one — override for standalone use (a `PromptLine` not inside a `PromptLineShell`), same spirit as `Menu`'s `@target`/`DatePicker`'s `@appendTo`. |

## Blocks

- `<:renderCustomList>`: Replaces the list of suggestions, as upstream's `renderCustomList`, while there are any. `<Default />` renders the list as it would without the block, to wrap it or leave some lists as they are, and takes its own `@headerConfig` and `@attached`.
  - yields `list` (`PromptLineCustomListArgs`)
  - yields `Default` (component)

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { tracked } from '@glimmer/tracking';
import {
  PromptLine,
  PromptLineAutocomplete,
  PromptLineShell,
} from 'carbon-components-ember/ai-chat';
import { buildCarbonExtensions } from 'carbon-components-ember/ai-chat/prompt-line';

import type {
  AutocompleteConfig,
  SuggestionItem,
} from 'carbon-components-ember/ai-chat/prompt-line';
import type { PromptLineApi } from 'carbon-components-ember/components/ai-chat/prompt-line';

const FLAT_SUGGESTIONS: SuggestionItem[] = [
  { id: 'suggestion-1', label: 'When is the best time to eat?' },
  { id: 'suggestion-2', label: 'When is the sun rising today?' },
  { id: 'suggestion-3', label: 'When is the sun setting today?' },
  { id: 'suggestion-4', label: 'When is the start of Spring?' },
  { id: 'suggestion-5', label: 'When is the next full moon?' },
  { id: 'suggestion-6', label: 'When is the next lunar eclipse?' },
];

class Host {
  @tracked content = '';
  @tracked api: PromptLineApi | undefined;
  @tracked messages: string[] = [];

  onChange = (value: string) => {
    this.content = value;
  };

  onReady = (api: PromptLineApi) => {
    this.api = api;
  };

  send = () => {
    const text = this.content.trim();

    if (!text) {
      return;
    }

    this.messages = [...this.messages, text];
    this.content = '';
  };

  get hasValidInput() {
    return this.content.trim().length > 0;
  }
}

const onItemSelected = (...values: unknown[]) =>
  console.log('onItemSelected', ...values);
const onItemSend = (...values: unknown[]) =>
  console.log('onItemSend', ...values);

const host = new Host();
const autocomplete: AutocompleteConfig = {
  items: FLAT_SUGGESTIONS,
  disableDirectSend: false,
};
const extensions = buildCarbonExtensions({ autocomplete });

<template>
  <p
    class="ai-chat-prompt-line-autocomplete-story__spaced"
  >{{'Type "when" or "sun" to see suggestions.'}}</p>
  <div class="ai-chat-prompt-line-autocomplete-story__shell">
    <PromptLineShell @rounded={{true}}>
      <:autocompleteContent>
        <PromptLineAutocomplete
          @promptLine={{host.api}}
          @autocomplete={{autocomplete}}
          @isSendDisabled={{false}}
          @onItemSelected={{onItemSelected}}
          @onItemSend={{onItemSend}}
        />
      </:autocompleteContent>
      <:editor>
        <PromptLine
          @content={{host.content}}
          @placeholder="Type something..."
          @rich={{true}}
          @extensions={{extensions}}
          @onChange={{host.onChange}}
          @onReady={{host.onReady}}
        />
      </:editor>
    </PromptLineShell>
  </div>
</template>
```

### With Header

```gts
// As in an example above: FLAT_SUGGESTIONS, Host.

import { tracked } from '@glimmer/tracking';
import {
  PromptLine,
  PromptLineAutocomplete,
  PromptLineShell,
} from 'carbon-components-ember/ai-chat';
import { buildCarbonExtensions } from 'carbon-components-ember/ai-chat/prompt-line';

import type {
  AutocompleteConfig,
  SuggestionItem,
} from 'carbon-components-ember/ai-chat/prompt-line';
import type { PromptLineApi } from 'carbon-components-ember/components/ai-chat/prompt-line';

const headerConfig = { showHeader: true, title: 'Prompt suggestions' };
const onItemSelected = (...values: unknown[]) =>
  console.log('onItemSelected', ...values);
const onItemSend = (...values: unknown[]) =>
  console.log('onItemSend', ...values);

const host = new Host();
const autocomplete: AutocompleteConfig = {
  items: FLAT_SUGGESTIONS,
  disableDirectSend: false,
};
const extensions = buildCarbonExtensions({ autocomplete });

<template>
  <p
    class="ai-chat-prompt-line-autocomplete-story__spaced"
  >{{'Type "when" or "sun" to see suggestions.'}}</p>
  <div class="ai-chat-prompt-line-autocomplete-story__shell">
    <PromptLineShell @rounded={{true}}>
      <:autocompleteContent>
        <PromptLineAutocomplete
          @promptLine={{host.api}}
          @autocomplete={{autocomplete}}
          @headerConfig={{headerConfig}}
          @isSendDisabled={{false}}
          @onItemSelected={{onItemSelected}}
          @onItemSend={{onItemSend}}
        />
      </:autocompleteContent>
      <:editor>
        <PromptLine
          @content={{host.content}}
          @placeholder="Type something..."
          @rich={{true}}
          @extensions={{extensions}}
          @onChange={{host.onChange}}
          @onReady={{host.onReady}}
        />
      </:editor>
    </PromptLineShell>
  </div>
</template>
```

### With Categories

```gts
// As in an example above: Host.

import { tracked } from '@glimmer/tracking';
import {
  PromptLine,
  PromptLineAutocomplete,
  PromptLineShell,
} from 'carbon-components-ember/ai-chat';
import { buildCarbonExtensions } from 'carbon-components-ember/ai-chat/prompt-line';
import Book from 'carbon-components-ember/components/icons/book';
import ChartLine from 'carbon-components-ember/components/icons/chart-line';
import DataBase from 'carbon-components-ember/components/icons/data-base';
import Help from 'carbon-components-ember/components/icons/help';

import type {
  AutocompleteConfig,
  SuggestionItem,
} from 'carbon-components-ember/ai-chat/prompt-line';
import type { PromptLineApi } from 'carbon-components-ember/components/ai-chat/prompt-line';

const GROUPED_SUGGESTIONS: SuggestionItem[] = [
  {
    id: 'suggestion-1',
    label: 'Summarize',
    description: 'Describe selected data',
    avatar: Book,
    groupId: 'group-1',
    groupTitle: 'Domain A',
  },
  {
    id: 'suggestion-2',
    label: 'Visualization',
    description: 'Generate quick chart',
    avatar: ChartLine,
    groupId: 'group-1',
    groupTitle: 'Domain A',
  },
  {
    id: 'suggestion-3',
    label: 'Train',
    description: 'Use dataset to train model',
    avatar: DataBase,
    groupId: 'group-2',
    groupTitle: 'Domain B',
  },
  {
    id: 'suggestion-4',
    label: 'Summarize',
    description: 'Describe selected data',
    avatar: Book,
    groupId: 'group-2',
    groupTitle: 'Domain B',
  },
  {
    id: 'suggestion-5',
    label: 'Validate',
    description: 'Check quality of data',
    avatar: DataBase,
    groupId: 'group-3',
    groupTitle: 'Domain C',
  },
  {
    id: 'suggestion-6',
    label: 'Document',
    description: 'Show available commands',
    avatar: Help,
    groupId: 'group-3',
    groupTitle: 'Domain C',
  },
];

const onItemSelected = (...values: unknown[]) =>
  console.log('onItemSelected', ...values);
const onItemSend = (...values: unknown[]) =>
  console.log('onItemSend', ...values);

const host = new Host();
const autocomplete: AutocompleteConfig = {
  items: GROUPED_SUGGESTIONS,
  disableDirectSend: false,
};
const extensions = buildCarbonExtensions({ autocomplete });

<template>
  <p
    class="ai-chat-prompt-line-autocomplete-story__spaced"
  >{{'Type "summ", "data" or "t" to see grouped suggestions.'}}</p>
  <div class="ai-chat-prompt-line-autocomplete-story__shell">
    <PromptLineShell @rounded={{true}}>
      <:autocompleteContent>
        <PromptLineAutocomplete
          @promptLine={{host.api}}
          @autocomplete={{autocomplete}}
          @isSendDisabled={{false}}
          @onItemSelected={{onItemSelected}}
          @onItemSend={{onItemSend}}
        />
      </:autocompleteContent>
      <:editor>
        <PromptLine
          @content={{host.content}}
          @placeholder="Type something..."
          @rich={{true}}
          @extensions={{extensions}}
          @onChange={{host.onChange}}
          @onReady={{host.onReady}}
        />
      </:editor>
    </PromptLineShell>
  </div>
</template>
```

### With Disabled Items

```gts
// As in an example above: Host.

import { tracked } from '@glimmer/tracking';
import {
  PromptLine,
  PromptLineAutocomplete,
  PromptLineShell,
} from 'carbon-components-ember/ai-chat';
import { buildCarbonExtensions } from 'carbon-components-ember/ai-chat/prompt-line';

import type {
  AutocompleteConfig,
  SuggestionItem,
} from 'carbon-components-ember/ai-chat/prompt-line';
import type { PromptLineApi } from 'carbon-components-ember/components/ai-chat/prompt-line';

const MIXED_SUGGESTIONS: SuggestionItem[] = [
  { id: 'suggestion-1', label: 'When is the best time to eat?' },
  {
    id: 'suggestion-2',
    label: 'When is the sun rising today?',
    disabled: true,
  },
  { id: 'suggestion-3', label: 'When is the sun setting today?' },
  {
    id: 'suggestion-4',
    label: 'When is the start of Spring?',
    disabled: true,
  },
  { id: 'suggestion-5', label: 'When is the next full moon?' },
];

const onItemSelected = (...values: unknown[]) =>
  console.log('onItemSelected', ...values);
const onItemSend = (...values: unknown[]) =>
  console.log('onItemSend', ...values);

const host = new Host();
const autocomplete: AutocompleteConfig = {
  items: MIXED_SUGGESTIONS,
  disableDirectSend: false,
};
const extensions = buildCarbonExtensions({ autocomplete });

<template>
  <p
    class="ai-chat-prompt-line-autocomplete-story__spaced"
  >{{'Type "when" or "sun" to see suggestions.'}}</p>
  <div class="ai-chat-prompt-line-autocomplete-story__shell">
    <PromptLineShell @rounded={{true}}>
      <:autocompleteContent>
        <PromptLineAutocomplete
          @promptLine={{host.api}}
          @autocomplete={{autocomplete}}
          @isSendDisabled={{false}}
          @onItemSelected={{onItemSelected}}
          @onItemSend={{onItemSend}}
        />
      </:autocompleteContent>
      <:editor>
        <PromptLine
          @content={{host.content}}
          @placeholder="Type something..."
          @rich={{true}}
          @extensions={{extensions}}
          @onChange={{host.onChange}}
          @onReady={{host.onReady}}
        />
      </:editor>
    </PromptLineShell>
  </div>
</template>
```

### Detached

With `@attached={{false}}` the list rounds its bottom corners, for a list that stands apart from the editor. Here it sits above the `PromptLineShell` and pairs with the editor through their shared parent.

```gts
// As in an example above: FLAT_SUGGESTIONS, Host.

import { tracked } from '@glimmer/tracking';
import {
  PromptLine,
  PromptLineAutocomplete,
  PromptLineShell,
} from 'carbon-components-ember/ai-chat';
import { buildCarbonExtensions } from 'carbon-components-ember/ai-chat/prompt-line';

import type {
  AutocompleteConfig,
  SuggestionItem,
} from 'carbon-components-ember/ai-chat/prompt-line';
import type { PromptLineApi } from 'carbon-components-ember/components/ai-chat/prompt-line';

const onItemSelected = (...values: unknown[]) =>
  console.log('onItemSelected', ...values);
const onItemSend = (...values: unknown[]) =>
  console.log('onItemSend', ...values);

const host = new Host();
const autocomplete: AutocompleteConfig = {
  items: FLAT_SUGGESTIONS,
  disableDirectSend: false,
};
const extensions = buildCarbonExtensions({ autocomplete });

<template>
  <p
    class="ai-chat-prompt-line-autocomplete-story__spaced"
  >{{'Type "when" or "sun" to see suggestions.'}}</p>
  <div
    class="ai-chat-prompt-line-autocomplete-story__shell ai-chat-prompt-line-autocomplete-story__detached"
  >
    <PromptLineAutocomplete
      @promptLine={{host.api}}
      @autocomplete={{autocomplete}}
      @attached={{false}}
      @isSendDisabled={{false}}
      @onItemSelected={{onItemSelected}}
      @onItemSend={{onItemSend}}
    />
    <PromptLineShell @rounded={{true}}>
      <:editor>
        <PromptLine
          @content={{host.content}}
          @placeholder="Type something..."
          @rich={{true}}
          @extensions={{extensions}}
          @onChange={{host.onChange}}
          @onReady={{host.onReady}}
        />
      </:editor>
    </PromptLineShell>
  </div>
</template>
```

### Custom list

`<:renderCustomList>` replaces the list. It yields the suggestions, the `query`, the `activeItem` the arrow keys are on, and `onSelect`, `onSend` and `onDismiss`. The keys work as in the default list, which it yields too, as `<Default />`. Type `@`.

```gts
// As in an example above: Host.

import { tracked } from '@glimmer/tracking';
import {
  PromptLine,
  PromptLineAutocomplete,
  PromptLineShell,
} from 'carbon-components-ember/ai-chat';
import { buildCarbonExtensions } from 'carbon-components-ember/ai-chat/prompt-line';

import type {
  SuggestionItem,
  TriggerSuggestionConfig,
} from 'carbon-components-ember/ai-chat/prompt-line';
import type { PromptLineApi } from 'carbon-components-ember/components/ai-chat/prompt-line';

const PEOPLE: SuggestionItem[] = [
  { id: '1', label: 'Alice', description: 'Design' },
  { id: '2', label: 'Bob', description: 'Engineering' },
  { id: '3', label: 'Priya', description: 'Engineering' },
];

const onItemSelected = (...values: unknown[]) =>
  console.log('onItemSelected', ...values);

const host = new Host();
const mention: TriggerSuggestionConfig = { trigger: '@', items: PEOPLE };
const extensions = buildCarbonExtensions({ mention });

<template>
  <div class="ai-chat-prompt-line-autocomplete-story__shell">
    <PromptLineShell @rounded={{true}}>
      <:autocompleteContent>
        <PromptLineAutocomplete
          @promptLine={{host.api}}
          @mention={{mention}}
          @onItemSelected={{onItemSelected}}
        >
          <:renderCustomList as |list|>
            <ul
              class="ai-chat-prompt-line-autocomplete-story__people"
              role="listbox"
              aria-label="People"
            >
              {{#each list.items key="id" as |person|}}
                <li
                  class="ai-chat-prompt-line-autocomplete-story__person"
                  role="option"
                  aria-selected={{if
                    (eq person list.activeItem)
                    "true"
                    "false"
                  }}
                  {{on "click" (fn list.onSelect person)}}
                >
                  {{person.label}}
                  <span
                    class="ai-chat-prompt-line-autocomplete-story__role"
                  >{{person.description}}</span>
                </li>
              {{/each}}
            </ul>
          </:renderCustomList>
        </PromptLineAutocomplete>
      </:autocompleteContent>
      <:editor>
        <PromptLine
          @content={{host.content}}
          @placeholder="Type @ ..."
          @rich={{true}}
          @extensions={{extensions}}
          @onChange={{host.onChange}}
          @onReady={{host.onReady}}
        />
      </:editor>
    </PromptLineShell>
  </div>
</template>
```

### In a shell

Composed inside a `PromptLineShell`’s `<:autocompleteContent>` block, with mention (`@`), command (`/`) and starter triggers on one editor. Focus the empty field for the starters.

```gts
// As in an example above: Host.

import { tracked } from '@glimmer/tracking';
import {
  InputSendControl,
  PromptLine,
  PromptLineAutocomplete,
  PromptLineShell,
} from 'carbon-components-ember/ai-chat';
import { buildCarbonExtensions } from 'carbon-components-ember/ai-chat/prompt-line';

import type {
  StartersConfig,
  SuggestionItem,
  TriggerSuggestionConfig,
} from 'carbon-components-ember/ai-chat/prompt-line';
import type { PromptLineApi } from 'carbon-components-ember/components/ai-chat/prompt-line';

const PEOPLE: SuggestionItem[] = [
  { id: '1', label: 'Alice', description: 'Design' },
  { id: '2', label: 'Bob', description: 'Engineering' },
  { id: '3', label: 'Priya', description: 'Engineering' },
];

const COMMANDS: SuggestionItem[] = [
  { id: 'c1', label: 'summarize' },
  { id: 'c2', label: 'translate' },
];

const STARTERS: SuggestionItem[] = [
  { id: 's1', label: 'Summarize this thread' },
  { id: 's2', label: 'Draft a reply' },
];

const onItemSelected = (...values: unknown[]) =>
  console.log('onItemSelected', ...values);
const onItemSend = (...values: unknown[]) =>
  console.log('onItemSend', ...values);

const host = new Host();
const mention: TriggerSuggestionConfig = { trigger: '@', items: PEOPLE };
const command: TriggerSuggestionConfig = { trigger: '/', items: COMMANDS };
const starters: StartersConfig = { items: STARTERS };
const extensions = buildCarbonExtensions({ mention, command, starters });

<template>
  <ul
    aria-label="Sent messages"
    class="ai-chat-prompt-line-autocomplete-story__spaced"
  >
    {{#each host.messages as |message|}}
      <li>{{message}}</li>
    {{/each}}
  </ul>
  <PromptLineShell @rounded={{true}}>
    <:autocompleteContent>
      <PromptLineAutocomplete
        @promptLine={{host.api}}
        @mention={{mention}}
        @command={{command}}
        @starters={{starters}}
        @onItemSelected={{onItemSelected}}
        @onItemSend={{onItemSend}}
      />
    </:autocompleteContent>
    <:editor>
      <PromptLine
        @content={{host.content}}
        @placeholder="Type @ to mention someone, / for a command, or focus while empty for starters..."
        @rich={{true}}
        @extensions={{extensions}}
        @onChange={{host.onChange}}
        @onReady={{host.onReady}}
        @onSendIntent={{host.send}}
      />
    </:editor>
    <:sendControl>
      <InputSendControl
        @hasValidInput={{host.hasValidInput}}
        @onSend={{host.send}}
      />
    </:sendControl>
  </PromptLineShell>
</template>
```

### Groups and avatars

`SuggestionItem.groupId`/`groupTitle` render items under group headings (ungrouped items first, groups in first-occurrence order); `avatar` takes a plain image URL string or an icon component, typed `IconComponent` like every icon argument. Type `@`.

```gts
// As in an example above: Host.

import { tracked } from '@glimmer/tracking';
import {
  PromptLine,
  PromptLineAutocomplete,
} from 'carbon-components-ember/ai-chat';
import { buildCarbonExtensions } from 'carbon-components-ember/ai-chat/prompt-line';
import Tools from 'carbon-components-ember/components/icons/tools';
import UserAvatar from 'carbon-components-ember/components/icons/user-avatar';

import type {
  SuggestionItem,
  TriggerSuggestionConfig,
} from 'carbon-components-ember/ai-chat/prompt-line';
import type { PromptLineApi } from 'carbon-components-ember/components/ai-chat/prompt-line';

const GROUPED_PEOPLE: SuggestionItem[] = [
  {
    id: '1',
    label: 'Alice',
    avatar: UserAvatar,
    groupId: 'people',
    groupTitle: 'People',
  },
  {
    id: '2',
    label: 'Bob',
    avatar: UserAvatar,
    groupId: 'people',
    groupTitle: 'People',
  },
  {
    id: 't1',
    label: 'deploy-bot',
    avatar: Tools,
    groupId: 'tools',
    groupTitle: 'Tools',
  },
];

const onItemSelected = (...values: unknown[]) =>
  console.log('onItemSelected', ...values);

const host = new Host();
const mention: TriggerSuggestionConfig = {
  trigger: '@',
  items: GROUPED_PEOPLE,
};
const extensions = buildCarbonExtensions({ mention });

<template>
  <div>
    <PromptLine
      @content={{host.content}}
      @placeholder="Type @ ..."
      @rich={{true}}
      @extensions={{extensions}}
      @onChange={{host.onChange}}
      @onReady={{host.onReady}}
    />
    <PromptLineAutocomplete
      @promptLine={{host.api}}
      @mention={{mention}}
      @onItemSelected={{onItemSelected}}
    />
  </div>
</template>
```
