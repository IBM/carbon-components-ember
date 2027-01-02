# Chat history/Content

Scroll container for a `ChatHistoryPanel` (or a `ChatHistoryLoading`), showing an optional live-announced results count above the list.

```js
import { ChatHistoryContent } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@resultsLabel` | `string` | `'Results'` | Label prefixed to the results count, e.g. `"Results: 12"`. |
| `@resultsCount` | `string \| number` |  | The results count to display. Omit (or pass `undefined`/`''`) to hide the count line entirely. |

## Blocks

- default block

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { ChatHistoryContent } from 'carbon-components-ember/ai-chat';

<template>
  <div class="ai-chat-chat-history-content-story__container">
    <ChatHistoryContent @resultsCount={{3}}>
      <p class="ai-chat-chat-history-content-story__text">list content goes here</p>
    </ChatHistoryContent>
  </div>
</template>
```

### Without Results Count

```gts
import { ChatHistoryContent } from 'carbon-components-ember/ai-chat';

<template>
  <div class="ai-chat-chat-history-content-story__container">
    <ChatHistoryContent>
      <p class="ai-chat-chat-history-content-story__text">list content goes here</p>
    </ChatHistoryContent>
  </div>
</template>
```
