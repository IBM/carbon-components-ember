# Chat history/Search item

A single search-result row (name + date), typically rendered while a `ChatHistoryToolbar`'s search field has an active query.

```js
import { ChatHistorySearchItem } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@name` | `string` |  | The result's name, shown as its label. |
| `@date` | `string` |  | Displayed as a subtitle below `@name`. |
| `@id` | `string` |  | Id of this search result, threaded through to `@onSelect`. |
| `@disabled` | `boolean` |  | `true` to disable the item: clicking it does nothing. |
| `@onSelect` | `(detail: { itemId?: string \| undefined; itemName?: string \| undefined; }) => void` |  | Called with `{ itemId, itemName }` when the item is clicked. |

## Blocks

- default block: Overrides `@name` as the visible label - matches upstream's default (unnamed) slot.

## Element

`...attributes` are applied to `HTMLLIElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { trackedObject } from '@ember/reactive/collections';
import { ChatHistorySearchItem } from 'carbon-components-ember/ai-chat';

const onSelect = (...values: unknown[]) => console.log('onSelect', ...values);

const state = trackedObject({ selected: '(none yet)' });

const handleSelect = (detail: { itemId?: string; itemName?: string }) => {
  state.selected = detail.itemName ?? '';
  onSelect?.(detail);
};

<template>
  <ul class="ai-chat-chat-history-search-item-story__list">
    <ChatHistorySearchItem
      @id="chat-1"
      @name="Trip planning"
      @date="Sep 12"
      @onSelect={{handleSelect}}
    />
    <ChatHistorySearchItem
      @id="chat-2"
      @name="Recipe ideas"
      @date="Sep 10"
      @onSelect={{handleSelect}}
    />
  </ul>
  <p>selected: <output>{{state.selected}}</output></p>
</template>
```

### Disabled

A disabled row with block content, as upstream uses for "No available chats".

```gts
import { ChatHistorySearchItem } from 'carbon-components-ember/ai-chat';

<template>
  <ul class="ai-chat-chat-history-search-item-story__list">
    <ChatHistorySearchItem @disabled={{true}}>
      No available chats
    </ChatHistorySearchItem>
  </ul>
</template>
```
