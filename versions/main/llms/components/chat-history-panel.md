# Chat history/Panel

A `cds--side-nav`-styled panel listing chat history items, yielding `ChatHistoryPanelItems` pre-bound with `@showActions`. Typically rendered inside a `ChatHistoryContent`, itself inside `ChatHistory`'s `content` block - see **AI Chat/Chat history** for a fuller, interactive example.

```js
import { ChatHistoryPanel } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@expanded` | `boolean` | `true` | Whether the panel is expanded. |
| `@showActions` | `boolean` | `false` | `true` to always show every descendant `ChatHistoryPanelItem`'s overflow-actions menu, instead of only on hover/focus/selection. Propagated down to every yielded item. |

## Blocks

- default block
  - yields `ChatHistoryPanelItems` (component)

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { ChatHistoryPanel } from 'carbon-components-ember/ai-chat';

<template>
  <div class="ai-chat-chat-history-panel-story__container">
    <ChatHistoryPanel aria-label="Chat history" as |Items|>
      <Items as |Item|>
        <Item @id="chat-1" @name="Trip planning" @selected={{true}} />
        <Item @id="chat-2" @name="Recipe ideas" />
      </Items>
    </ChatHistoryPanel>
  </div>
</template>
```

### Show Actions

```gts
import { ChatHistoryPanel } from 'carbon-components-ember/ai-chat';

<template>
  <div class="ai-chat-chat-history-panel-story__container">
    <ChatHistoryPanel
      @showActions={{true}}
      aria-label="Chat history"
      as |Items|
    >
      <Items as |Item|>
        <Item @id="chat-1" @name="Trip planning" @selected={{true}} />
        <Item @id="chat-2" @name="Recipe ideas" />
      </Items>
    </ChatHistoryPanel>
  </div>
</template>
```
