# Chat history/Panel item input

Rename input swapped in for a `ChatHistoryPanelItem` while `@rename` is set: a text field plus cancel/save icon buttons, auto-focused and selected on mount. Saves/cancels on Enter/Escape, and on blur.

```js
import { ChatHistoryPanelItemInput } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@value` | `string` |  | The name the field starts with. |
| `@placeholder` | `string` |  | The field's placeholder text. |
| `@labelText` | `string` | `'Chat name'` | Text read by a screen reader when visiting the input. |
| `@cancelLabel` | `string` | `'Cancel'` | The cancel button's label. |
| `@saveLabel` | `string` | `'Save'` | The save button's label. |
| `@tooltipAlignment` | `"top-left" \| "top-right" \| "bottom-left" \| "bottom-right" \| "left-bottom" \| "left-top" \| "right-bottom" \| "right-top" \| "top" \| "top-start" \| "top-end" \| "bottom" \| "bottom-start" \| "bottom-end" \| "left" \| "left-start" \| "left-end" \| "right" \| "right-start" \| "right-end"` | `'top'` | How the cancel and save buttons' tooltips line up with them. |
| `@invalid` | `boolean` | `false` | `true` to mark the field invalid, showing `@invalidMessage`. |
| `@invalidMessage` | `string` |  | The text shown under the field while `@invalid` is `true`. |
| `@itemId` | `string` |  | Id of the parent `ChatHistoryPanelItem`, threaded through to every callback. |
| `@onChange` | `(value: string) => void` |  | Called with the new value on every edit. |
| `@onCancel` | `() => void` |  | Called when renaming is cancelled, by the cancel button, Escape, or Enter or focus leaving the field with nothing to save. |
| `@onSave` | `(newName: string) => void` |  | Called with the new name when it's saved, by the save button, Enter or focus leaving the field, once the name has changed and `@invalid` isn't set. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { trackedObject } from '@ember/reactive/collections';
import { ChatHistoryPanelItemInput } from 'carbon-components-ember/ai-chat';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onSave = (...values: unknown[]) => console.log('onSave', ...values);
const onCancel = (...values: unknown[]) => console.log('onCancel', ...values);

const state = trackedObject({ result: '(none yet)' });

const handleSave = (value: string) => {
  state.result = `saved "${value}"`;
  onSave?.(value);
};

const handleCancel = () => {
  state.result = 'canceled';
  onCancel?.();
};

<template>
  <div class="ai-chat-chat-history-panel-item-input-story__container">
    <ChatHistoryPanelItemInput
      @value="Trip planning"
      @labelText="Chat name"
      @tooltipAlignment="top"
      @onChange={{onChange}}
      @onSave={{handleSave}}
      @onCancel={{handleCancel}}
    />
  </div>
  <p>result: <output>{{state.result}}</output></p>
</template>
```

### Invalid

```gts
import { trackedObject } from '@ember/reactive/collections';
import { ChatHistoryPanelItemInput } from 'carbon-components-ember/ai-chat';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onSave = (...values: unknown[]) => console.log('onSave', ...values);
const onCancel = (...values: unknown[]) => console.log('onCancel', ...values);

const state = trackedObject({ result: '(none yet)' });

const handleSave = (value: string) => {
  state.result = `saved "${value}"`;
  onSave?.(value);
};

const handleCancel = () => {
  state.result = 'canceled';
  onCancel?.();
};

<template>
  <div class="ai-chat-chat-history-panel-item-input-story__container">
    <ChatHistoryPanelItemInput
      @value="Trip planning"
      @labelText="Chat name"
      @invalid={{true}}
      @invalidMessage="Title cannot exceed 75 characters."
      @tooltipAlignment="top"
      @onChange={{onChange}}
      @onSave={{handleSave}}
      @onCancel={{handleCancel}}
    />
  </div>
  <p>result: <output>{{state.result}}</output></p>
</template>
```
