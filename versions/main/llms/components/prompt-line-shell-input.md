# Chat shell/Input

`ChatShell`'s `input` block holding a `PromptLineShell` with a `PromptLine`, as an app composes its input. **Expanded** gives the editor a row of its own, with message actions and the send control on the row beneath it.

```js
import { PromptLineShell } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@rounded` | `boolean` | `false` | Reflects to a class so consumer CSS can target the rounded variant. |
| `@expanded` | `boolean` | `false` | Expanded layout: the editor fills its own full-width row, with the message actions and send control on a second row beneath it, and after it in the Tab order. |
| `@hasError` | `boolean` | `false` | `true` to style the shell as having an error. |
| `@disabled` | `boolean` | `false` | `true` to style the shell as disabled. It doesn't disable what's inside it. |
| `@hasFileUploads` | `boolean` |  | Whether the `fileUploads` block has uploads to show. |

## Blocks

- `<:editor>`: A `PromptLine` (or equivalent) the caller owns directly; no fallback is rendered.
- `<:messageActions>`: Action icons beside the text area.
- `<:fileUploads>`: Visual list of files being uploaded.
- `<:autocompleteContent>`: Suggestion overlay above the input.
- `<:fieldMessaging>`: Inline error / status content beneath the autocomplete row.
- `<:sendControl>`: Send / stop-streaming button.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  ChatShell,
  InputSendControl,
  PromptLine,
  PromptLineShell,
} from 'carbon-components-ember/ai-chat';

const hasText = (draft: string) => draft.trim().length > 0;

const onSend = (...values: unknown[]) => console.log('onSend', ...values);

const state = trackedObject({ draft: '' });

const update = (value: string) => {
  state.draft = value;
};

const send = () => {
  onSend?.(state.draft);
  state.draft = '';
};

<template>
  <ChatShell
    class="ai-chat-chat-shell-input-story__shell"
    @showFrame={{true}}
    @cornerAll="round"
    @contentMaxWidth={{true}}
  >
    <:header>
      <div
        class="ai-chat-chat-shell-input-story__sample ai-chat-chat-shell-input-story__sample--header"
      >Header</div>
    </:header>
    <:messages>
      <div
        class="ai-chat-chat-shell-input-story__sample ai-chat-chat-shell-input-story__sample--messages"
      >Messages</div>
    </:messages>
    <:input>

      <PromptLineShell @rounded={{true}}>
        <:editor>
          <PromptLine
            @content={{state.draft}}
            @placeholder="Ask a question"
            @onChange={{update}}
            @onSendIntent={{send}}
          />
        </:editor>
        <:sendControl>
          <InputSendControl
            @hasValidInput={{hasText state.draft}}
            @onSend={{send}}
          />
        </:sendControl>
      </PromptLineShell>

    </:input>
  </ChatShell>
</template>
```

### Expanded

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  ChatShell,
  InputSendControl,
  PromptLine,
  PromptLineShell,
} from 'carbon-components-ember/ai-chat';
import { Button } from 'carbon-components-ember/components';
import Document from 'carbon-components-ember/components/icons/document';
import Idea from 'carbon-components-ember/components/icons/idea';
import Language from 'carbon-components-ember/components/icons/language';

const hasText = (draft: string) => draft.trim().length > 0;

const DUMMY_ACTIONS = [
  { text: 'Summarize conversation', icon: Document },
  { text: 'Translate last message', icon: Language },
  { text: 'Brainstorm ideas', icon: Idea },
];

const onSend = (...values: unknown[]) => console.log('onSend', ...values);

const state = trackedObject({ draft: '' });

const update = (value: string) => {
  state.draft = value;
};

const send = () => {
  onSend?.(state.draft);
  state.draft = '';
};

<template>
  <ChatShell
    class="ai-chat-chat-shell-input-story__shell"
    @showFrame={{true}}
    @cornerAll="round"
    @contentMaxWidth={{true}}
  >
    <:header>
      <div
        class="ai-chat-chat-shell-input-story__sample ai-chat-chat-shell-input-story__sample--header"
      >Header</div>
    </:header>
    <:messages>
      <div
        class="ai-chat-chat-shell-input-story__sample ai-chat-chat-shell-input-story__sample--messages"
      >Messages</div>
    </:messages>
    <:input>

      <PromptLineShell @rounded={{true}} @expanded={{true}}>
        <:editor>
          <PromptLine
            @content={{state.draft}}
            @placeholder="Ask a question"
            @onChange={{update}}
            @onSendIntent={{send}}
          />
        </:editor>
        <:messageActions>
          {{#each DUMMY_ACTIONS as |action|}}
            <Button
              @kind="ghost"
              @hasIconOnly={{true}}
              @tooltipAlignment="start"
              @size="sm"
              @iconDescription={{action.text}}
            >
              <action.icon @size="16" />
            </Button>
          {{/each}}
        </:messageActions>
        <:sendControl>
          <InputSendControl
            @hasValidInput={{hasText state.draft}}
            @onSend={{send}}
          />
        </:sendControl>
      </PromptLineShell>

    </:input>
  </ChatShell>
</template>
```
