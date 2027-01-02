# Chat history/Header

Title bar for a `ChatHistory`'s `header` block, with an optional close button.

```js
import { ChatHistoryHeader } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@headerTitle` | `string` | `'Chats'` | The title. |
| `@closeButtonLabel` | `string` | `'Close chat history'` | The close button's label. |
| `@showCloseAction` | `boolean` | `false` | Renders the close button. |
| `@onClose` | `() => void` |  | Called when the close button is clicked. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { trackedObject } from '@ember/reactive/collections';
import { ChatHistoryHeader } from 'carbon-components-ember/ai-chat';

const onClose = (...values: unknown[]) => console.log('onClose', ...values);

const state = trackedObject({ closed: false });

const handleClose = () => {
  state.closed = true;
  onClose?.();
};

<template>
  <div class="ai-chat-chat-history-header-story__container">
    <ChatHistoryHeader
      @headerTitle="Chats"
      @showCloseAction={{true}}
      @onClose={{handleClose}}
    />
    <p>closed: <output>{{state.closed}}</output></p>
  </div>
</template>
```

### Without Close Action

```gts
import { trackedObject } from '@ember/reactive/collections';
import { ChatHistoryHeader } from 'carbon-components-ember/ai-chat';

const onClose = (...values: unknown[]) => console.log('onClose', ...values);

const state = trackedObject({ closed: false });

const handleClose = () => {
  state.closed = true;
  onClose?.();
};

<template>
  <div class="ai-chat-chat-history-header-story__container">
    <ChatHistoryHeader
      @headerTitle="Chats"
      @showCloseAction={{false}}
      @onClose={{handleClose}}
    />
    <p>closed: <output>{{state.closed}}</output></p>
  </div>
</template>
```
