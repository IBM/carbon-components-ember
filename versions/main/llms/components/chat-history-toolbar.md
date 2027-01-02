# Chat history/Toolbar

Toolbar for a `ChatHistory`'s `toolbar` block: an optional search field, plus a "new chat" icon button.

```js
import { ChatHistoryToolbar } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@autofocus` | `boolean` |  | `true` to focus the search field once it renders. |
| `@newChatLabel` | `string` | `'New chat'` | The label of the button that starts a chat. |
| `@searchOff` | `boolean` |  | `true` to remove the search field from the toolbar. |
| `@searchAttributes` | `SearchAttributes` |  | Sets the search field's `labelText`, `placeholder`, `value`, `disabled` and `closeButtonLabelText`. |
| `@onNewChat` | `() => void` |  | Called when the new chat button is clicked. |
| `@onSearch` | `(value: string) => void` |  | Called with the field's value on every input. |
| `@onSearchClear` | `() => void` |  | Called once the search field is cleared, with its clear button or Escape. |

## Blocks

- `<:actionsStart>`: Upstream slot `actions-start`.
- `<:actionsEnd>`: Upstream slot `actions-end`.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { trackedObject } from '@ember/reactive/collections';
import { ChatHistoryToolbar } from 'carbon-components-ember/ai-chat';

const onSearch = (...values: unknown[]) => console.log('onSearch', ...values);
const onNewChat = (...values: unknown[]) => console.log('onNewChat', ...values);

const state = trackedObject({ search: '', newChats: 0 });

const handleSearch = (value: string) => {
  state.search = value;
  onSearch?.(value);
};

const handleNewChat = () => {
  state.newChats = state.newChats + 1;
  onNewChat?.();
};

<template>
  <div class="ai-chat-chat-history-toolbar-story__container">
    <ChatHistoryToolbar
      @searchOff={{false}}
      @autofocus={{false}}
      @onSearch={{handleSearch}}
      @onNewChat={{handleNewChat}}
    />
    <p>search: "{{state.search}}", new chats clicked:
      {{state.newChats}}</p>
  </div>
</template>
```

### Search Off

```gts
import { trackedObject } from '@ember/reactive/collections';
import { ChatHistoryToolbar } from 'carbon-components-ember/ai-chat';

const onSearch = (...values: unknown[]) => console.log('onSearch', ...values);
const onNewChat = (...values: unknown[]) => console.log('onNewChat', ...values);

const state = trackedObject({ search: '', newChats: 0 });

const handleSearch = (value: string) => {
  state.search = value;
  onSearch?.(value);
};

const handleNewChat = () => {
  state.newChats = state.newChats + 1;
  onNewChat?.();
};

<template>
  <div class="ai-chat-chat-history-toolbar-story__container">
    <ChatHistoryToolbar
      @searchOff={{true}}
      @autofocus={{false}}
      @onSearch={{handleSearch}}
      @onNewChat={{handleNewChat}}
    />
    <p>search: "{{state.search}}", new chats clicked:
      {{state.newChats}}</p>
  </div>
</template>
```
