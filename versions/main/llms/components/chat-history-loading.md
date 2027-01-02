# Chat history/Loading

Loading placeholder rendered inside a `ChatHistoryContent` while chat history is being fetched: four short skeleton lines followed by four two-line skeleton paragraphs.

```js
import { ChatHistoryLoading } from 'carbon-components-ember/ai-chat';
```

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import {
  ChatHistoryContent,
  ChatHistoryLoading,
} from 'carbon-components-ember/ai-chat';

<template>
  <div class="ai-chat-chat-history-loading-story__container">
    <ChatHistoryContent>
      <ChatHistoryLoading />
    </ChatHistoryContent>
  </div>
</template>
```
