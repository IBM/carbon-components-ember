# Prompt line shell

Layout-only composer chrome for the chat input: `PromptLineShell` defines six named blocks (`<:editor>`, `<:messageActions>`, `<:fileUploads>`, `<:autocompleteContent>`, `<:fieldMessaging>`, `<:sendControl>`) and the spacing/border treatment around them. It carries no chat-domain logic and forwards no editor methods — compose a `PromptLine` (or your own editing surface) into `<:editor>`.

See **AI Chat/Prompt line** for compositions with message actions, file uploads and the autocomplete popup.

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
import { tracked } from '@glimmer/tracking';
import {
  InputSendControl,
  PromptLine,
  PromptLineShell,
} from 'carbon-components-ember/ai-chat';

import type { PromptLineShellSignature } from 'carbon-components-ember/components/ai-chat/prompt-line-shell';

// `@carbon/ai-chat-components` has no stories of its own for
// `cds-aichat-prompt-line-shell`: the shell's variants (`rounded`,
// `expanded`, `hasError`, `disabled`) are args of its `Preview/Prompt line`
// stories (see `prompt-line.stories.gts`, which mirrors those, including
// the file-uploads and autocomplete compositions). These stories follow the
// docs-app page instead (its one demo is `Default`) and show each variant
// the shell itself expresses.
type StoryArgs = PromptLineShellSignature['Args'] & {
  /** Story-only: the message shown in `<:fieldMessaging>` when `hasError` is set. */
  errorTitle?: string;
  /** Story-only: the host sent a message. */
  onSend: (text: string) => void;
};

class Conversation {
  @tracked content = '';
  @tracked messages: string[] = [];
  args: StoryArgs;

  constructor(args: StoryArgs) {
    this.args = args;
  }

  get hasValidInput() {
    return this.content.trim().length > 0;
  }

  onChange = (value: string) => {
    this.content = value;
  };

  send = () => {
    if (!this.hasValidInput) {
      return;
    }

    const text = this.content.trim();

    this.messages = [...this.messages, text];
    this.content = '';
    this.args.onSend(text);
  };
}

const args: StoryArgs = {
  rounded: true,
  expanded: false,
  hasError: false,
  disabled: false,
  errorTitle: 'Something went wrong.',
  onSend: (...values: unknown[]) => console.log('onSend', ...values),
};

const state = new Conversation(args);

<template>
  <ul
    aria-label="Sent messages"
    class="ai-chat-prompt-line-shell-story__messages"
  >
    {{#each state.messages as |message|}}
      <li>{{message}}</li>
    {{/each}}
  </ul>
  <PromptLineShell
    @rounded={{true}}
    @expanded={{false}}
    @hasError={{false}}
    @disabled={{false}}
  >
    <:fieldMessaging>
    </:fieldMessaging>
    <:editor>
      <PromptLine
        @content={{state.content}}
        @placeholder="Type a message..."
        @disabled={{false}}
        @onChange={{state.onChange}}
        @onSendIntent={{state.send}}
      />
    </:editor>
    <:sendControl>
      <InputSendControl
        @hasValidInput={{state.hasValidInput}}
        @disabled={{false}}
        @onSend={{state.send}}
      />
    </:sendControl>
  </PromptLineShell>
</template>
```

### Expanded

```gts
// As in an example above: Conversation.

import { tracked } from '@glimmer/tracking';
import {
  InputSendControl,
  PromptLine,
  PromptLineShell,
} from 'carbon-components-ember/ai-chat';

import type { PromptLineShellSignature } from 'carbon-components-ember/components/ai-chat/prompt-line-shell';

// `@carbon/ai-chat-components` has no stories of its own for
// `cds-aichat-prompt-line-shell`: the shell's variants (`rounded`,
// `expanded`, `hasError`, `disabled`) are args of its `Preview/Prompt line`
// stories (see `prompt-line.stories.gts`, which mirrors those, including
// the file-uploads and autocomplete compositions). These stories follow the
// docs-app page instead (its one demo is `Default`) and show each variant
// the shell itself expresses.
type StoryArgs = PromptLineShellSignature['Args'] & {
  /** Story-only: the message shown in `<:fieldMessaging>` when `hasError` is set. */
  errorTitle?: string;
  /** Story-only: the host sent a message. */
  onSend: (text: string) => void;
};

const args: StoryArgs = {
  rounded: true,
  expanded: true,
  hasError: false,
  disabled: false,
  errorTitle: 'Something went wrong.',
  onSend: (...values: unknown[]) => console.log('onSend', ...values),
};

const state = new Conversation(args);

<template>
  <ul
    aria-label="Sent messages"
    class="ai-chat-prompt-line-shell-story__messages"
  >
    {{#each state.messages as |message|}}
      <li>{{message}}</li>
    {{/each}}
  </ul>
  <PromptLineShell
    @rounded={{true}}
    @expanded={{true}}
    @hasError={{false}}
    @disabled={{false}}
  >
    <:fieldMessaging>
    </:fieldMessaging>
    <:editor>
      <PromptLine
        @content={{state.content}}
        @placeholder="Type a message..."
        @disabled={{false}}
        @onChange={{state.onChange}}
        @onSendIntent={{state.send}}
      />
    </:editor>
    <:sendControl>
      <InputSendControl
        @hasValidInput={{state.hasValidInput}}
        @disabled={{false}}
        @onSend={{state.send}}
      />
    </:sendControl>
  </PromptLineShell>
</template>
```

### Square

```gts
// As in an example above: Conversation.

import { tracked } from '@glimmer/tracking';
import {
  InputSendControl,
  PromptLine,
  PromptLineShell,
} from 'carbon-components-ember/ai-chat';

import type { PromptLineShellSignature } from 'carbon-components-ember/components/ai-chat/prompt-line-shell';

// `@carbon/ai-chat-components` has no stories of its own for
// `cds-aichat-prompt-line-shell`: the shell's variants (`rounded`,
// `expanded`, `hasError`, `disabled`) are args of its `Preview/Prompt line`
// stories (see `prompt-line.stories.gts`, which mirrors those, including
// the file-uploads and autocomplete compositions). These stories follow the
// docs-app page instead (its one demo is `Default`) and show each variant
// the shell itself expresses.
type StoryArgs = PromptLineShellSignature['Args'] & {
  /** Story-only: the message shown in `<:fieldMessaging>` when `hasError` is set. */
  errorTitle?: string;
  /** Story-only: the host sent a message. */
  onSend: (text: string) => void;
};

const args: StoryArgs = {
  rounded: false,
  expanded: false,
  hasError: false,
  disabled: false,
  errorTitle: 'Something went wrong.',
  onSend: (...values: unknown[]) => console.log('onSend', ...values),
};

const state = new Conversation(args);

<template>
  <ul
    aria-label="Sent messages"
    class="ai-chat-prompt-line-shell-story__messages"
  >
    {{#each state.messages as |message|}}
      <li>{{message}}</li>
    {{/each}}
  </ul>
  <PromptLineShell
    @rounded={{false}}
    @expanded={{false}}
    @hasError={{false}}
    @disabled={{false}}
  >
    <:fieldMessaging>
    </:fieldMessaging>
    <:editor>
      <PromptLine
        @content={{state.content}}
        @placeholder="Type a message..."
        @disabled={{false}}
        @onChange={{state.onChange}}
        @onSendIntent={{state.send}}
      />
    </:editor>
    <:sendControl>
      <InputSendControl
        @hasValidInput={{state.hasValidInput}}
        @disabled={{false}}
        @onSend={{state.send}}
      />
    </:sendControl>
  </PromptLineShell>
</template>
```

### With Error

```gts
// As in an example above: Conversation.

import { tracked } from '@glimmer/tracking';
import {
  ErrorMessage,
  InputSendControl,
  PromptLine,
  PromptLineShell,
} from 'carbon-components-ember/ai-chat';

import type { PromptLineShellSignature } from 'carbon-components-ember/components/ai-chat/prompt-line-shell';

// `@carbon/ai-chat-components` has no stories of its own for
// `cds-aichat-prompt-line-shell`: the shell's variants (`rounded`,
// `expanded`, `hasError`, `disabled`) are args of its `Preview/Prompt line`
// stories (see `prompt-line.stories.gts`, which mirrors those, including
// the file-uploads and autocomplete compositions). These stories follow the
// docs-app page instead (its one demo is `Default`) and show each variant
// the shell itself expresses.
type StoryArgs = PromptLineShellSignature['Args'] & {
  /** Story-only: the message shown in `<:fieldMessaging>` when `hasError` is set. */
  errorTitle?: string;
  /** Story-only: the host sent a message. */
  onSend: (text: string) => void;
};

const args: StoryArgs = {
  rounded: true,
  expanded: false,
  hasError: true,
  disabled: false,
  errorTitle: 'Something went wrong.',
  onSend: (...values: unknown[]) => console.log('onSend', ...values),
};

const state = new Conversation(args);

<template>
  <ul
    aria-label="Sent messages"
    class="ai-chat-prompt-line-shell-story__messages"
  >
    {{#each state.messages as |message|}}
      <li>{{message}}</li>
    {{/each}}
  </ul>
  <PromptLineShell
    @rounded={{true}}
    @expanded={{false}}
    @hasError={{true}}
    @disabled={{false}}
  >
    <:fieldMessaging>
      <ErrorMessage
        role="alert"
        @title="Something went wrong."
        @fullscreen={{true}}
      />
    </:fieldMessaging>
    <:editor>
      <PromptLine
        @content={{state.content}}
        @placeholder="Type a message..."
        @disabled={{false}}
        @onChange={{state.onChange}}
        @onSendIntent={{state.send}}
      />
    </:editor>
    <:sendControl>
      <InputSendControl
        @hasValidInput={{state.hasValidInput}}
        @disabled={{false}}
        @onSend={{state.send}}
      />
    </:sendControl>
  </PromptLineShell>
</template>
```

### Disabled

```gts
// As in an example above: Conversation.

import { tracked } from '@glimmer/tracking';
import {
  InputSendControl,
  PromptLine,
  PromptLineShell,
} from 'carbon-components-ember/ai-chat';

import type { PromptLineShellSignature } from 'carbon-components-ember/components/ai-chat/prompt-line-shell';

// `@carbon/ai-chat-components` has no stories of its own for
// `cds-aichat-prompt-line-shell`: the shell's variants (`rounded`,
// `expanded`, `hasError`, `disabled`) are args of its `Preview/Prompt line`
// stories (see `prompt-line.stories.gts`, which mirrors those, including
// the file-uploads and autocomplete compositions). These stories follow the
// docs-app page instead (its one demo is `Default`) and show each variant
// the shell itself expresses.
type StoryArgs = PromptLineShellSignature['Args'] & {
  /** Story-only: the message shown in `<:fieldMessaging>` when `hasError` is set. */
  errorTitle?: string;
  /** Story-only: the host sent a message. */
  onSend: (text: string) => void;
};

const args: StoryArgs = {
  rounded: true,
  expanded: false,
  hasError: false,
  disabled: true,
  errorTitle: 'Something went wrong.',
  onSend: (...values: unknown[]) => console.log('onSend', ...values),
};

const state = new Conversation(args);

<template>
  <ul
    aria-label="Sent messages"
    class="ai-chat-prompt-line-shell-story__messages"
  >
    {{#each state.messages as |message|}}
      <li>{{message}}</li>
    {{/each}}
  </ul>
  <PromptLineShell
    @rounded={{true}}
    @expanded={{false}}
    @hasError={{false}}
    @disabled={{true}}
  >
    <:fieldMessaging>
    </:fieldMessaging>
    <:editor>
      <PromptLine
        @content={{state.content}}
        @placeholder="Type a message..."
        @disabled={{true}}
        @onChange={{state.onChange}}
        @onSendIntent={{state.send}}
      />
    </:editor>
    <:sendControl>
      <InputSendControl
        @hasValidInput={{state.hasValidInput}}
        @disabled={{true}}
        @onSend={{state.send}}
      />
    </:sendControl>
  </PromptLineShell>
</template>
```
