# Message item shell/Message byline

`MessageByline` is the top section of a message: an optional avatar in a fixed square box, the sender label, a timestamp and optional reasoning controls. It knows nothing about message data; the host supplies every value. The `avatar` block holds the avatar, and the `reasoning` block holds a `ReasoningStepsToggle`, after a separator. The host renders the panel the toggle controls outside the byline.

```js
import { MessageByline } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@label` | `string` |  | The sender name to display. |
| `@timestamp` | `string` |  | The formatted time string for the message. The host formats it. |
| `@hideAvatar` | `boolean` |  | Renders no avatar box, whatever the `avatar` block holds. `MessageItemShell` sets it from its own `@hideAvatar`. |

## Blocks

- `<:avatar>`: Optional avatar, centered in a fixed square box. Passing the block renders the box, even when the block renders nothing, so leave it out (or set `@hideAvatar`) when there's no avatar to show.
- `<:reasoning>`: Optional reasoning steps control, such as a `ReasoningStepsToggle`, after a separator. The group hides itself when the block renders no element.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { MessageByline, UserAvatar } from 'carbon-components-ember/ai-chat';
import { profileImage } from '../fixtures/user-avatar.ts';

<template>
  <MessageByline @label="Assistant" @timestamp="10:42 AM" @hideAvatar={{false}}>
    <:avatar>
      <UserAvatar
        @name="Assistant"
        @image={{profileImage}}
        @width="28px"
        @height="28px"
      />
    </:avatar>
  </MessageByline>
</template>

// app/fixtures/user-avatar.ts
// A small SVG portrait, inlined so the stories need no network access.
export const profileImage = `data:image/svg+xml;utf8,${encodeURIComponent(
  '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">' +
    '<rect width="64" height="64" fill="#0f62fe"/>' +
    '<circle cx="32" cy="24" r="12" fill="#ffffff"/>' +
    '<path d="M10 64c0-14 10-24 22-24s22 10 22 24z" fill="#ffffff"/>' +
    '</svg>',
)}`;
```

### Without Avatar

```gts
// As in an example above: app/fixtures/user-avatar.ts.

import { MessageByline, UserAvatar } from 'carbon-components-ember/ai-chat';
import { profileImage } from '../fixtures/user-avatar.ts';

<template>
  <MessageByline @label="You" @timestamp="10:42 AM" @hideAvatar={{true}}>
    <:avatar>
      <UserAvatar
        @name=""
        @image={{profileImage}}
        @width="28px"
        @height="28px"
      />
    </:avatar>
  </MessageByline>
</template>
```

### With Reasoning Steps

```gts
// As in an example above: app/fixtures/user-avatar.ts.

import { trackedObject } from '@ember/reactive/collections';
import {
  Markdown,
  MessageItemShell,
  ReasoningSteps,
  ReasoningStepsToggle,
  UserAvatar,
} from 'carbon-components-ember/ai-chat';
import { profileImage } from '../fixtures/user-avatar.ts';

const steps = [
  {
    title: 'Understand the request',
    open: true,
    body: 'Parsed the intent and restated it as a concise objective.',
  },
  {
    title: 'Review retrieved context',
    body: 'Checked the documents and conversation history for relevant facts.',
  },
  {
    title: 'Draft an answer',
    body: 'Combined the prompt with trusted context into a structured reply.',
  },
];

const state = trackedObject({ open: true });

const toggle = (open: boolean) => {
  state.open = open;
};

<template>
  <MessageItemShell @rowType="response">
    <:byline as |Byline|>
      <Byline @label="Assistant" @timestamp="10:42 AM" @hideAvatar={{false}}>
        <:avatar>
          <UserAvatar
            @name="Assistant"
            @image={{profileImage}}
            @width="28px"
            @height="28px"
          />
        </:avatar>
        <:reasoning>
          <ReasoningStepsToggle
            @open={{state.open}}
            @panelId="message-byline-reasoning-steps"
            @onToggle={{toggle}}
          />
        </:reasoning>
      </Byline>
    </:byline>
    <:default>
      <ReasoningSteps
        @open={{state.open}}
        id="message-byline-reasoning-steps"
        as |Step|
      >
        {{#each steps as |step|}}
          <Step @title={{step.title}} @open={{step.open}}>
            <Markdown @markdown={{step.body}} />
          </Step>
        {{/each}}
      </ReasoningSteps>
    </:default>
  </MessageItemShell>
</template>
```
