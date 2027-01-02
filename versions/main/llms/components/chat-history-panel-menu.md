# Chat history/Panel menu

A collapsible group of `ChatHistoryPanelItem`s (e.g. "Today", "Yesterday"), rendered inside a `ChatHistoryPanelItems`. Uncontrolled by default (starts expanded, toggles itself on click); pass `@expanded` + `@onToggle` together for a fully controlled group.

```js
import { ChatHistoryPanelMenu } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@title` | `string` |  | The group's heading, shown in its header. |
| `@expanded` | `boolean` | `true` | Whether the group's items are shown. With `@onToggle`, change it there, or the group stays as it is; without, the group opens and closes on its own. |
| `@onToggle` | `(expanded: boolean) => void` |  | Called with the new expanded state whenever the header is clicked. |
| `@showActions` | `boolean` |  | Propagated down to every yielded `ChatHistoryPanelItem`. |

## Blocks

- default block
  - yields `ChatHistoryPanelItem` (component)
- `<:titleIcon>`: An icon before the title.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { ChatHistoryPanelMenu } from 'carbon-components-ember/ai-chat';
import Time from 'carbon-components-ember/components/icons/time';

<template>
  <div class="ai-chat-chat-history-panel-menu-story__container" role="list">
    <ChatHistoryPanelMenu @title="Yesterday">
      <:titleIcon><Time /></:titleIcon>
      <:default as |Item|>
        <Item @id="chat-1" @name="Trip planning" />
        <Item @id="chat-2" @name="Recipe ideas" />
      </:default>
    </ChatHistoryPanelMenu>
  </div>
</template>
```

### Controlled

With `@expanded` and `@onToggle` the host owns the expanded state.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { ChatHistoryPanelMenu } from 'carbon-components-ember/ai-chat';

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

const state = trackedObject({ expanded: false });

const toggle = (expanded: boolean) => {
  state.expanded = expanded;
  onToggle?.(expanded);
};

<template>
  <div class="ai-chat-chat-history-panel-menu-story__container" role="list">
    <ChatHistoryPanelMenu
      @title="Yesterday"
      @expanded={{state.expanded}}
      @onToggle={{toggle}}
      as |Item|
    >
      <Item @id="chat-1" @name="Trip planning" />
      <Item @id="chat-2" @name="Recipe ideas" />
    </ChatHistoryPanelMenu>
  </div>
</template>
```
