# Chat history/Panel items

Plain list wrapper (`role='list'`) for a `ChatHistoryPanel`'s items - yields both `ChatHistoryPanelItem` and `ChatHistoryPanelMenu` pre-bound with `@showActions`, so top-level items and collapsible groups can be mixed directly in the default block. Usually obtained via `ChatHistoryPanel`'s yielded block param rather than imported directly.

```js
import { ChatHistoryPanelItems } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@showActions` | `boolean` |  | Propagated down to every yielded `ChatHistoryPanelItem`/`ChatHistoryPanelMenu`. |

## Blocks

- default block
  - yields `ChatHistoryPanelItem` (component)
  - yields `ChatHistoryPanelMenu` (component)

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { ChatHistoryPanelItems } from 'carbon-components-ember/ai-chat';

<template>
  <div class="ai-chat-chat-history-panel-items-story__container">
    <ChatHistoryPanelItems as |Item Menu|>
      <Item @id="chat-1" @name="Trip planning" @selected={{true}} />
      <Menu @title="Yesterday" as |NestedItem|>
        <NestedItem @id="chat-2" @name="Recipe ideas" />
      </Menu>
    </ChatHistoryPanelItems>
  </div>
</template>
```
