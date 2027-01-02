# Chat history/Panel item

A single chat history entry: a selectable row with a name and an overflow-actions menu, or (when `@rename` is set) swapped for a `ChatHistoryPanelItemInput`. Usually obtained via `ChatHistoryPanelItems`'s or `ChatHistoryPanelMenu`'s yielded block param rather than imported directly - see **AI Chat/Chat history** for a fuller, interactive example wiring rename/delete together.

```js
import { ChatHistoryPanelItem } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@selected` | `boolean` | `false` | `true` if this item is the currently-selected chat. |
| `@id` | `string` |  | Id of this chat history item, threaded through to every callback. |
| `@name` | `string` |  | The chat's name, shown as the item's label. |
| `@rename` | `boolean` | `false` | `true` shows a text field to rename the item. Saving or cancelling closes it at once, without waiting for this to change: set it back to `false` in `@onRenameSave` and `@onRenameCancel`. |
| `@actions` | `ChatHistoryItemAction[]` |  | The options in the item's overflow menu. Choosing one calls `@onMenuAction` with its `text`. |
| `@overflowMenuLabel` | `string` | `'Options'` | The label of the button that opens the item's overflow menu. |
| `@showActions` | `boolean` | `false` | `true` to always show the overflow-actions menu (usually bound from `ChatHistoryPanel`/`ChatHistoryPanelItems`). |
| `@renameInvalid` | `boolean` | `false` | `true` to mark the rename field invalid, showing `@renameInvalidMessage`. |
| `@renameInvalidMessage` | `string` |  | The text shown under the rename field while `@renameInvalid` is `true`. |
| `@parentMenuExpanded` | `boolean` | `true` | `true` if this item's parent `ChatHistoryPanelMenu` group is expanded (or if it has no parent group). Controls whether the overflow menu is even reachable while collapsed - bound down from `ChatHistoryPanelMenu`. |
| `@onSelect` | `(detail: { itemId?: string \| undefined; itemName?: string \| undefined; }) => void` |  | Called with `{ itemId, itemName }` when the item is clicked. |
| `@onRenameChange` | `(value: string) => void` |  | Called with the new value on every edit in the rename field. |
| `@onRenameCancel` | `() => void` |  | Called when renaming is cancelled. |
| `@onRenameSave` | `(newName: string) => void` |  | Called with the new name when renaming is saved. |
| `@onMenuAction` | `(detail: { action?: string \| undefined; itemId?: string \| undefined; itemName?: string \| undefined; }) => void` |  | Called when an action is chosen from the item's menu, with the action's text and the item's id and name. |

## Blocks

- `<:actions>`: Replaces the overflow menu, and is always shown.

## Element

`...attributes` are applied to `HTMLLIElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { trackedObject } from '@ember/reactive/collections';
import { ChatHistoryPanelItem } from 'carbon-components-ember/ai-chat';
import Edit from 'carbon-components-ember/components/icons/edit';
import TrashCan from 'carbon-components-ember/components/icons/trash-can';

import type { ChatHistoryItemAction } from 'carbon-components-ember/components/ai-chat/chat-history-panel-item';

const ACTIONS: ChatHistoryItemAction[] = [
  { text: 'Rename', icon: Edit },
  { text: 'Delete', icon: TrashCan, delete: true, divider: true },
];

const onMenuAction = (...values: unknown[]) =>
  console.log('onMenuAction', ...values);
const onRenameSave = (...values: unknown[]) =>
  console.log('onRenameSave', ...values);
const onRenameCancel = (...values: unknown[]) =>
  console.log('onRenameCancel', ...values);
const onSelect = (...values: unknown[]) => console.log('onSelect', ...values);

const state = trackedObject({ selected: '(none yet)' });

const handleSelect = (detail: { itemId?: string; itemName?: string }) => {
  state.selected = detail.itemName ?? '';
  onSelect?.(detail);
};

<template>
  <ul class="ai-chat-chat-history-panel-item-story__list">
    <ChatHistoryPanelItem
      @id="chat-1"
      @name="Trip planning"
      @selected={{true}}
      @showActions={{true}}
      @actions={{ACTIONS}}
      @onSelect={{handleSelect}}
      @onMenuAction={{onMenuAction}}
      @onRenameSave={{onRenameSave}}
      @onRenameCancel={{onRenameCancel}}
    />
  </ul>
  <p>selected: <output>{{state.selected}}</output></p>
</template>
```

### Rename

```gts
import { trackedObject } from '@ember/reactive/collections';
import { ChatHistoryPanelItem } from 'carbon-components-ember/ai-chat';
import Edit from 'carbon-components-ember/components/icons/edit';
import TrashCan from 'carbon-components-ember/components/icons/trash-can';

import type { ChatHistoryItemAction } from 'carbon-components-ember/components/ai-chat/chat-history-panel-item';

const ACTIONS: ChatHistoryItemAction[] = [
  { text: 'Rename', icon: Edit },
  { text: 'Delete', icon: TrashCan, delete: true, divider: true },
];

const onMenuAction = (...values: unknown[]) =>
  console.log('onMenuAction', ...values);
const onRenameSave = (...values: unknown[]) =>
  console.log('onRenameSave', ...values);
const onRenameCancel = (...values: unknown[]) =>
  console.log('onRenameCancel', ...values);
const onSelect = (...values: unknown[]) => console.log('onSelect', ...values);

const state = trackedObject({ selected: '(none yet)' });

const handleSelect = (detail: { itemId?: string; itemName?: string }) => {
  state.selected = detail.itemName ?? '';
  onSelect?.(detail);
};

<template>
  <ul class="ai-chat-chat-history-panel-item-story__list">
    <ChatHistoryPanelItem
      @id="chat-1"
      @name="Trip planning"
      @selected={{true}}
      @rename={{true}}
      @showActions={{true}}
      @actions={{ACTIONS}}
      @onSelect={{handleSelect}}
      @onMenuAction={{onMenuAction}}
      @onRenameSave={{onRenameSave}}
      @onRenameCancel={{onRenameCancel}}
    />
  </ul>
  <p>selected: <output>{{state.selected}}</output></p>
</template>
```

### Rename Invalid

```gts
import { trackedObject } from '@ember/reactive/collections';
import { ChatHistoryPanelItem } from 'carbon-components-ember/ai-chat';
import Edit from 'carbon-components-ember/components/icons/edit';
import TrashCan from 'carbon-components-ember/components/icons/trash-can';

import type { ChatHistoryItemAction } from 'carbon-components-ember/components/ai-chat/chat-history-panel-item';

const ACTIONS: ChatHistoryItemAction[] = [
  { text: 'Rename', icon: Edit },
  { text: 'Delete', icon: TrashCan, delete: true, divider: true },
];

const onMenuAction = (...values: unknown[]) =>
  console.log('onMenuAction', ...values);
const onRenameSave = (...values: unknown[]) =>
  console.log('onRenameSave', ...values);
const onRenameCancel = (...values: unknown[]) =>
  console.log('onRenameCancel', ...values);
const onSelect = (...values: unknown[]) => console.log('onSelect', ...values);

const state = trackedObject({ selected: '(none yet)' });

const handleSelect = (detail: { itemId?: string; itemName?: string }) => {
  state.selected = detail.itemName ?? '';
  onSelect?.(detail);
};

<template>
  <ul class="ai-chat-chat-history-panel-item-story__list">
    <ChatHistoryPanelItem
      @id="chat-1"
      @name="Trip planning"
      @selected={{true}}
      @rename={{true}}
      @renameInvalid={{true}}
      @renameInvalidMessage="Title cannot exceed 75 characters."
      @showActions={{true}}
      @actions={{ACTIONS}}
      @onSelect={{handleSelect}}
      @onMenuAction={{onMenuAction}}
      @onRenameSave={{onRenameSave}}
      @onRenameCancel={{onRenameCancel}}
    />
  </ul>
  <p>selected: <output>{{state.selected}}</output></p>
</template>
```

### Custom Actions

The `actions` block replaces the overflow menu, and is always shown.

```gts
import { ChatHistoryPanelItem } from 'carbon-components-ember/ai-chat';
import { IconButton } from 'carbon-components-ember/components';
import Edit from 'carbon-components-ember/components/icons/edit';

const onSelect = (...values: unknown[]) => console.log('onSelect', ...values);
const onMenuAction = (...values: unknown[]) =>
  console.log('onMenuAction', ...values);

const rename = () =>
  onMenuAction?.({
    action: 'Rename',
    itemId: 'chat-1',
    itemName: 'Trip planning',
  });

<template>
  <ul class="ai-chat-chat-history-panel-item-story__list">
    <ChatHistoryPanelItem
      @id="chat-1"
      @name="Trip planning"
      @selected={{true}}
      @onSelect={{onSelect}}
    >
      <:actions>
        <IconButton
          @kind="ghost"
          @size="sm"
          @label="Rename"
          @align="left"
          {{on "click" rename}}
        >
          <Edit />
        </IconButton>
      </:actions>
    </ChatHistoryPanelItem>
  </ul>
</template>
```
