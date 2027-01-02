# Chat history/Delete panel

Confirmation overlay for deleting a chat history item, typically absolutely positioned over a `ChatHistoryPanel`.

```js
import { ChatHistoryDeletePanel } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@cancelText` | `string` | `'Cancel'` | The cancel button's text. |
| `@deleteText` | `string` | `'Delete'` | The delete button's text. |
| `@itemId` | `string` |  | Id of the chat item being deleted, threaded through to `@onConfirm`. |
| `@onCancel` | `() => void` |  | Called when the cancel button is clicked. |
| `@onConfirm` | `(detail: { itemId?: string \| undefined; }) => void` |  | Called with `{ itemId }`, from `@itemId`, when the delete button is clicked. |

## Blocks

- `<:title>`: Defaults to `'Confirm Delete'`.
- `<:description>`: Defaults to `'This conversation will be permanently deleted.'`.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { trackedObject } from '@ember/reactive/collections';
import { ChatHistoryDeletePanel } from 'carbon-components-ember/ai-chat';

const onCancel = (...values: unknown[]) => console.log('onCancel', ...values);
const onConfirm = (...values: unknown[]) => console.log('onConfirm', ...values);

const state = trackedObject({ result: '(none yet)' });

const handleCancel = () => {
  state.result = 'canceled';
  onCancel?.();
};

const handleConfirm = (detail: { itemId?: string }) => {
  state.result = `deleted ${detail.itemId}`;
  onConfirm?.(detail);
};

<template>
  <div class="ai-chat-chat-history-delete-panel-story__frame-bordered">
    <ChatHistoryDeletePanel
      @itemId="chat-1"
      @onCancel={{handleCancel}}
      @onConfirm={{handleConfirm}}
    >
      <:title>{{'Delete "Trip planning"?'}}</:title>
      <:description>This chat will be permanently deleted.</:description>
    </ChatHistoryDeletePanel>
  </div>
  <p>result: <output>{{state.result}}</output></p>
</template>
```

### Default Text

Without `title`/`description` blocks the panel falls back to its default copy.

```gts
import { ChatHistoryDeletePanel } from 'carbon-components-ember/ai-chat';

const onCancel = (...values: unknown[]) => console.log('onCancel', ...values);
const onConfirm = (...values: unknown[]) => console.log('onConfirm', ...values);

<template>
  <div class="ai-chat-chat-history-delete-panel-story__frame">
    <ChatHistoryDeletePanel
      @itemId="chat-1"
      @onCancel={{onCancel}}
      @onConfirm={{onConfirm}}
    />
  </div>
</template>
```
