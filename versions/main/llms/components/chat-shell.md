# Chat shell

`ChatShell` is the layout shell for a
[Carbon AI Chat](https://github.com/carbon-design-system/carbon-ai-chat)
window: header, messages, input, and an optional history and workspace.
Content is supplied entirely through named blocks; `ChatShell` itself owns no
conversation state.

`@showHistory` and `@showWorkspace` are always controlled, as upstream's
are. What shows also depends on the shell's own width: the history hides while
it doesn't fit beside the messages, and the workspace opens in a panel over
them instead. The `--cds-aichat-messages-min-width`,
`--cds-aichat-history-width` and `--cds-aichat-workspace-min-width` custom
properties say how much room each takes.

The `input` block is entirely caller-supplied too: `ChatShell` doesn't own a
text field or send button. The **With prompt line** story composes
`PromptLineShell` + `PromptLine` (upstream's own separate `prompt-line`
component) into it.

```js
import { ChatShell } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@aiEnabled` | `boolean` | `false` | Enables AI-specific theming for the chat shell. |
| `@showFrame` | `boolean` | `false` | Shows a frame border around the chat shell. |
| `@cornerAll` | `"round" \| "square"` | `'square'` | Sets the corner style for all corners. Individual `@cornerStartStart` / `@cornerStartEnd` / `@cornerEndStart` / `@cornerEndEnd` args override this value. Without a frame, corners are square. |
| `@cornerStartStart` | `"round" \| "square"` |  | Controls the start-start corner (top-left in LTR). Overrides `@cornerAll` if set. |
| `@cornerStartEnd` | `"round" \| "square"` |  | Controls the start-end corner (top-right in LTR). Overrides `@cornerAll` if set. |
| `@cornerEndStart` | `"round" \| "square"` |  | Controls the end-start corner (bottom-left in LTR). Overrides `@cornerAll` if set. |
| `@cornerEndEnd` | `"round" \| "square"` |  | Controls the end-end corner (bottom-right in LTR). Overrides `@cornerAll` if set. |
| `@showHistory` | `boolean` | `false` | Shows the history beside the messages, while there's room for both. |
| `@showWorkspace` | `boolean` | `false` | Shows the workspace: beside the messages while there's room for both, in a panel over them otherwise. |
| `@workspaceLocation` | `"start" \| "end"` | `'start'` | Location of the workspace panel. |
| `@historyLocation` | `"start" \| "end"` | `'start'` | Location of the history panel. |
| `@workspaceAriaLabel` | `string` | `'Workspace panel'` | Aria label for the workspace region. |
| `@historyAriaLabel` | `string` | `'Conversation history'` | Aria label for the history region. |
| `@messagesAriaLabel` | `string` | `'Chat messages'` | Aria label for the messages region. |
| `@panelOpenedAnnouncement` | `string` | `'Panel opened'` | Announced when a `ChatPanel` in the `panels` block has opened. Defaults to "Panel opened". |
| `@panelClosedAnnouncement` | `string` | `'Panel closed'` | Announced when a panel has closed. |
| `@onPanelFocusFallback` | `() => void` |  | Called when the active panel closed with focus in it, its trigger can't take focus back and no panel is left: focus a fallback, such as the input. |
| `@workspaceOpenedAnnouncement` | `string` | `'Workspace opened'` | Announced when the workspace opens. |
| `@workspaceClosedAnnouncement` | `string` | `'Workspace closed, returned to chat'` | Announced when the workspace closes. |
| `@historyShownAnnouncement` | `string` | `'Conversation history is now visible'` | Announced when the shell gets wide enough for the history again. |
| `@historyHiddenAnnouncement` | `string` | `'Conversation history is now hidden'` | Announced when the shell gets too narrow for the history. |
| `@contentMaxWidth` | `boolean` | `false` | Limits the blocks around the input to `--cds-aichat-messages-max-width`. Otherwise they take the whole width. |

## Blocks

- `<:header>`: Upstream `header` slot.
- `<:headerAfter>`: Upstream `header-after` slot.
- `<:footer>`: Upstream `footer` slot.
- `<:inputBefore>`: Upstream `input-before` slot.
- `<:input>`: Upstream `input` slot.
- `<:inputAfter>`: Upstream `input-after` slot.
- `<:messages>`: Upstream `messages` slot — the conversation itself.
- `<:history>`: Upstream `history` slot. Only rendered when `@showHistory` is true and it fits.
- `<:workspace>`: Upstream `workspace` slot. Only rendered when `@showWorkspace` is true. It stays the same element as it moves between the shell and the panel, and keeps its focus and scroll position where the browser has `moveBefore`.
- `<:panels>`: Upstream `panels` slot: `ChatPanel`s, or overlays of the app's own.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { trackedObject } from '@ember/reactive/collections';
import style from 'ember-style-modifier';
import { ChatShell } from 'carbon-components-ember/ai-chat';

import type { ChatShellSignature } from 'carbon-components-ember/components/ai-chat/chat-shell';

// Mirrors `@carbon/ai-chat-components`' `Preview/Chat shell` stories
// (chat-shell/__stories__/shell.stories.js). Its `Preview/Chat shell/Input`,
// `Header` and `Panels` stories are in chat-shell/.
const SLOTS = [
  { name: 'header', label: 'Header' },
  {
    name: 'headerAfter',
    label: 'Header after',
  },
  { name: 'messages', label: 'Messages' },
  { name: 'inputBefore', label: 'Input before' },
  { name: 'input', label: 'Input' },
  { name: 'inputAfter', label: 'Input after' },
  { name: 'footer', label: 'Footer' },
] as const;

type SlotName = (typeof SLOTS)[number]['name'];

type StoryArgs = ChatShellSignature['Args'] & {
  /** Story-only: `--cds-aichat-messages-max-width`. */
  messagesMaxWidth?: string;
  /** Story-only: `--cds-aichat-messages-min-width`. */
  messagesMinWidth?: string;
  /** Story-only: `--cds-aichat-workspace-min-width`. */
  workspaceMinWidth?: string;
  /** Story-only: `--cds-aichat-history-width`. */
  historyWidth?: string;
  /** Story-only: called when a message is sent from the input. */
  onSend?: (message: string) => void;
};

// The custom properties whose args are set.
const shellVars = (args: StoryArgs) =>
  Object.fromEntries(
    Object.entries({
      '--cds-aichat-messages-max-width': args.messagesMaxWidth,
      '--cds-aichat-messages-min-width': args.messagesMinWidth,
      '--cds-aichat-workspace-min-width': args.workspaceMinWidth,
      '--cds-aichat-history-width': args.historyWidth,
    }).filter(([, value]) => value),
  ) as Record<`--${string}`, string>;

const args: StoryArgs = {
  aiEnabled: false,
  showFrame: true,
  cornerAll: 'round',
  showHistory: false,
  showWorkspace: false,
  workspaceLocation: 'start',
  historyLocation: 'start',
  contentMaxWidth: true,
  messagesMaxWidth: '672px',
  messagesMinWidth: '320px',
  workspaceMinWidth: '640px',
  historyWidth: '320px',
};

const visible = trackedObject<Record<SlotName, boolean>>(
  Object.fromEntries(SLOTS.map((slot) => [slot.name, true])) as Record<
    SlotName,
    boolean
  >,
);

const toggle = (name: SlotName) => {
  visible[name] = !visible[name];
};

const isVisible = (name: SlotName) => visible[name];

<template>
  <fieldset class="ai-chat-chat-shell-story__fieldset">
    <legend class="ai-chat-chat-shell-story__legend">Slot Visibility</legend>
    {{#each SLOTS as |slot|}}
      <label class="ai-chat-chat-shell-story__label">
        <input
          type="checkbox"
          checked={{isVisible slot.name}}
          {{on "change" (fn toggle slot.name)}}
        />
        {{slot.label}}
      </label>
    {{/each}}
  </fieldset>
  <ChatShell
    class="ai-chat-chat-shell-story__shell"
    {{style (shellVars args)}}
    @aiEnabled={{false}}
    @showFrame={{true}}
    @cornerAll="round"
    @showHistory={{false}}
    @showWorkspace={{false}}
    @workspaceLocation="start"
    @historyLocation="start"
    @contentMaxWidth={{true}}
  >
    <:header>
      {{#if visible.header}}
        <div
          class="ai-chat-chat-shell-story__sample ai-chat-chat-shell-story__sample--yellow"
        >Header</div>
      {{/if}}
    </:header>
    <:headerAfter>
      {{#if visible.headerAfter}}
        <div
          class="ai-chat-chat-shell-story__sample ai-chat-chat-shell-story__sample--yellow"
        >Header after</div>
      {{/if}}
    </:headerAfter>
    <:messages>
      {{#if visible.messages}}
        <div
          class="ai-chat-chat-shell-story__sample ai-chat-chat-shell-story__sample--red ai-chat-chat-shell-story__sample--fill"
        >Messages</div>
      {{/if}}
    </:messages>
    <:inputBefore>
      {{#if visible.inputBefore}}
        <div
          class="ai-chat-chat-shell-story__sample ai-chat-chat-shell-story__sample--green"
        >Input before</div>
      {{/if}}
    </:inputBefore>
    <:input>
      {{#if visible.input}}
        <div
          class="ai-chat-chat-shell-story__sample ai-chat-chat-shell-story__sample--green"
        >Input</div>
      {{/if}}
    </:input>
    <:inputAfter>
      {{#if visible.inputAfter}}
        <div
          class="ai-chat-chat-shell-story__sample ai-chat-chat-shell-story__sample--green"
        >Input after</div>
      {{/if}}
    </:inputAfter>
    <:footer>
      {{#if visible.footer}}
        <div
          class="ai-chat-chat-shell-story__sample ai-chat-chat-shell-story__sample--yellow"
        >Footer</div>
      {{/if}}
    </:footer>
    <:history>
      <div
        class="ai-chat-chat-shell-story__sample ai-chat-chat-shell-story__sample--peach ai-chat-chat-shell-story__sample--fill"
      >History</div>
    </:history>
    <:workspace>
      <div
        class="ai-chat-chat-shell-story__sample ai-chat-chat-shell-story__sample--blue ai-chat-chat-shell-story__sample--fill"
      >Workspace</div>
    </:workspace>
  </ChatShell>
</template>
```

### Sidebar Workspace

The app widens the shell as it opens the workspace. `ChatShell` waits for the width to settle before it shows the workspace, beside the messages if they both fit by then. It's the same as it closes.

```gts
import { concat } from '@ember/helper';
import { trackedObject } from '@ember/reactive/collections';
import { ChatShell } from 'carbon-components-ember/ai-chat';
import { Button } from 'carbon-components-ember/components';

const state = trackedObject({ open: false });

const toggle = () => {
  state.open = !state.open;
};

<template>
  <ChatShell
    class={{concat
      "ai-chat-chat-shell-story__shell ai-chat-chat-shell-story__shell--sidebar"
      (if state.open " ai-chat-chat-shell-story__shell--expanded")
    }}
    @aiEnabled={{false}}
    @showFrame={{true}}
    @cornerAll="round"
    @contentMaxWidth={{true}}
    @workspaceLocation="start"
    @showWorkspace={{state.open}}
    @workspaceAriaLabel="Workspace"
  >
    <:header>
      <div
        class="ai-chat-chat-shell-story__sample ai-chat-chat-shell-story__sample--yellow"
      >Chat Header</div>
    </:header>
    <:messages>
      <div
        class="ai-chat-chat-shell-story__sample ai-chat-chat-shell-story__sample--red ai-chat-chat-shell-story__sample--fill ai-chat-chat-shell-story__sample--center"
      >
        <p>Messages area</p>
        <Button @size="sm" {{on "click" toggle}}>Open workspace</Button>
      </div>
    </:messages>
    <:workspace>
      <div
        class="ai-chat-chat-shell-story__sample ai-chat-chat-shell-story__sample--blue ai-chat-chat-shell-story__sample--fill"
      >
        <h3>Workspace</h3>
        <Button @size="sm" {{on "click" toggle}}>Close</Button>
        <p>Workspace content goes here</p>
        <p>This area can contain any additional tools or information.</p>
      </div>
    </:workspace>
    <:input>
      <div
        class="ai-chat-chat-shell-story__sample ai-chat-chat-shell-story__sample--green"
      >Input area</div>
    </:input>
  </ChatShell>
</template>
```

### With Prompt Line

The docs-app demo: history/workspace panels toggled from outside, a message list and a `PromptLineShell` + `PromptLine` input that appends sent messages. `ChatShell` itself owns none of this state.

```gts
import { trackedArray, trackedObject } from '@ember/reactive/collections';
import {
  ChatShell,
  InputSendControl,
  PromptLine,
  PromptLineShell,
} from 'carbon-components-ember/ai-chat';
import { Button } from 'carbon-components-ember/components';

const hasText = (draft: string) => draft.trim().length > 0;

const onSend = (...values: unknown[]) => console.log('onSend', ...values);

const state = trackedObject({
  showHistory: false,
  showWorkspace: false,
  draft: '',
});
const messages = trackedArray(['Hello! How can I help?']);

const toggleHistory = () => {
  state.showHistory = !state.showHistory;
};

const toggleWorkspace = () => {
  state.showWorkspace = !state.showWorkspace;
};

const updateDraft = (value: string) => {
  state.draft = value;
};

const send = () => {
  if (!state.draft.trim()) {
    return;
  }

  messages.push(state.draft);
  onSend?.(state.draft);
  state.draft = '';
};

<template>
  <Button @size="sm" {{on "click" toggleHistory}}>Toggle history</Button>
  <Button @size="sm" {{on "click" toggleWorkspace}}>Toggle workspace</Button>
  <div class="ai-chat-chat-shell-story__frame">
    <ChatShell
      @showFrame={{true}}
      @showHistory={{state.showHistory}}
      @showWorkspace={{state.showWorkspace}}
      @messagesAriaLabel="Chat messages"
      @historyAriaLabel="Conversation history"
      @workspaceAriaLabel="Workspace panel"
    >
      <:header><strong
          class="ai-chat-chat-shell-story__header-title"
        >Assistant</strong></:header>
      <:history>
        <p class="ai-chat-chat-shell-story__padded">Conversation history goes
          here.</p>
      </:history>
      <:workspace>
        <p class="ai-chat-chat-shell-story__padded">Workspace content goes here.</p>
      </:workspace>
      <:messages>
        {{#each messages as |message|}}
          <p class="ai-chat-chat-shell-story__message">{{message}}</p>
        {{/each}}
      </:messages>
      <:input>
        <div class="ai-chat-chat-shell-story__padded">
          <PromptLineShell @rounded={{true}}>
            <:editor>
              <PromptLine
                @content={{state.draft}}
                @placeholder="Type a message…"
                @onChange={{updateDraft}}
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
        </div>
      </:input>
    </ChatShell>
  </div>
</template>
```

### Rounded And Framing

`@cornerAll` (and the individual `@cornerStartStart`/`@cornerStartEnd`/
`@cornerEndStart`/`@cornerEndEnd` overrides) control the shell's corner
style, and `@showFrame={{false}}` drops the outer border/shadow entirely —
useful when the shell is embedded inside a page that already provides its
own frame.

```gts
import { ChatShell } from 'carbon-components-ember/ai-chat';

<template>
  <div class="ai-chat-chat-shell-story__row">
    <div class="ai-chat-chat-shell-story__shell-frame">
      <ChatShell
        @showFrame={{true}}
        @cornerAll="round"
        @aiEnabled={{true}}
        @messagesAriaLabel="Rounded chat messages"
      >
        <:header><strong class="ai-chat-chat-shell-story__header-title">Rounded,
            AI-themed</strong></:header>
        <:messages>
          <p class="ai-chat-chat-shell-story__message">Content</p>
        </:messages>
      </ChatShell>
    </div>
    <div class="ai-chat-chat-shell-story__shell-frame">
      <ChatShell
        @showFrame={{false}}
        @messagesAriaLabel="Frameless chat messages"
      >
        <:header><strong
            class="ai-chat-chat-shell-story__header-title"
          >Frameless</strong></:header>
        <:messages>
          <p class="ai-chat-chat-shell-story__message">Content</p>
        </:messages>
      </ChatShell>
    </div>
  </div>
</template>
```
