# Prompt line/Input send control

`InputSendControl` is the prompt line's send button, for `PromptLineShell`'s `<:sendControl>`. Set `@hasValidInput` once there's something to send, and `@isStopStreamingButtonVisible` while a response streams, which turns it into a stop button. While the user moves through the suggestions of a `PromptLineAutocomplete` in the same shell, it doesn't send.

Enter in the editor doesn't go through it: handle `PromptLine`'s `@onSendIntent` too.

```js
import { InputSendControl } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@hasValidInput` | `boolean` | `false` | Whether the input has something to send. Without it, the send button is disabled. |
| `@disabled` | `boolean` | `false` | Whether the whole input is disabled, and the send button with it. |
| `@disableSend` | `boolean` | `false` | Disables only the send button. |
| `@isStopStreamingButtonVisible` | `boolean` | `false` | Shows the stop button in place of the send button, while a response streams. |
| `@isStopStreamingButtonDisabled` | `boolean` | `false` | Disables the stop button. |
| `@buttonLabel` | `string` | `'Send'` | Names the send button, in its tooltip. |
| `@stopResponseLabel` | `string` | `'Stop response'` | Names the stop button, in its tooltip. |
| `@testId` | `string` |  | The send button's `data-testid`. |
| `@onSend` | `() => void` |  | Called when the send button is clicked. |
| `@onStopStreaming` | `() => void` |  | Called when the stop button is clicked. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { InputSendControl } from 'carbon-components-ember/ai-chat';

const onSend = (...values: unknown[]) => console.log('onSend', ...values);
const onStopStreaming = (...values: unknown[]) =>
  console.log('onStopStreaming', ...values);

<template>
  <InputSendControl
    @hasValidInput={{true}}
    @disabled={{false}}
    @disableSend={{false}}
    @isStopStreamingButtonVisible={{false}}
    @isStopStreamingButtonDisabled={{false}}
    @buttonLabel="Send"
    @stopResponseLabel="Stop response"
    @onSend={{onSend}}
    @onStopStreaming={{onStopStreaming}}
  />
</template>
```

### Nothing to send

```gts
import { InputSendControl } from 'carbon-components-ember/ai-chat';

const onSend = (...values: unknown[]) => console.log('onSend', ...values);
const onStopStreaming = (...values: unknown[]) =>
  console.log('onStopStreaming', ...values);

<template>
  <InputSendControl
    @hasValidInput={{false}}
    @disabled={{false}}
    @disableSend={{false}}
    @isStopStreamingButtonVisible={{false}}
    @isStopStreamingButtonDisabled={{false}}
    @buttonLabel="Send"
    @stopResponseLabel="Stop response"
    @onSend={{onSend}}
    @onStopStreaming={{onStopStreaming}}
  />
</template>
```

### Streaming

```gts
import { InputSendControl } from 'carbon-components-ember/ai-chat';

const onSend = (...values: unknown[]) => console.log('onSend', ...values);
const onStopStreaming = (...values: unknown[]) =>
  console.log('onStopStreaming', ...values);

<template>
  <InputSendControl
    @hasValidInput={{true}}
    @disabled={{false}}
    @disableSend={{false}}
    @isStopStreamingButtonVisible={{true}}
    @isStopStreamingButtonDisabled={{false}}
    @buttonLabel="Send"
    @stopResponseLabel="Stop response"
    @onSend={{onSend}}
    @onStopStreaming={{onStopStreaming}}
  />
</template>
```
