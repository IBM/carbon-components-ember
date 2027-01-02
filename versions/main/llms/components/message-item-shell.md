# Message item shell

`MessageItemShell` is the frame for one message row, with named blocks for the byline, the content (the default block), attachments and the footer. It knows nothing about message data or response types: request and response rows use the same shell, and `@rowType` controls the layout. The `byline` block yields a `MessageByline` that follows `@hideAvatar`.

```js
import { MessageItemShell } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@rowType` | `"request" \| "response"` |  | Whether the row is a request (outbound) or a response (inbound). Controls the layout direction. |
| `@fullWidth` | `boolean` | `false` | Breaks the content out of the inset column. |
| `@hideAvatar` | `boolean` | `false` | Hides the avatar in the byline. The label and timestamp remain visible. Applies to both row types. |

## Blocks

- `<:byline>`: The byline area, yielding a `MessageByline` that follows `@hideAvatar`.
  - yields `MessageByline` (component)
- default block: The message content.
- `<:attachment>`: File upload chips or other attachments. The shell adds no announcements; the content decides what screen readers hear.
- `<:footer>`: Footer content from the host.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { MessageItemShell } from 'carbon-components-ember/ai-chat';

<template>
  <div class="ai-chat-message-item-shell-story__container">
    <MessageItemShell
      class="ai-chat-message-item-shell-story__request"
      @rowType="request"
      @fullWidth={{false}}
      @hideAvatar={{false}}
    >
      <:byline as |Byline|>
        <Byline @label="You" @timestamp="10:42 AM" />
      </:byline>
      <:default>
        <div class="ai-chat-message-item-shell-story__content">
          How do I reset my password?
        </div>
      </:default>
      <:attachment>
        <div class="ai-chat-message-item-shell-story__attachment">
          Attachment block
        </div>
      </:attachment>
      <:footer>
        <div class="ai-chat-message-item-shell-story__footer">
          Footer block
        </div>
      </:footer>
    </MessageItemShell>
  </div>
</template>
```

### Response

```gts
import { MessageItemShell, UserAvatar } from 'carbon-components-ember/ai-chat';

<template>
  <div class="ai-chat-message-item-shell-story__container">
    <MessageItemShell
      class="ai-chat-message-item-shell-story__response"
      @rowType="response"
      @fullWidth={{false}}
      @hideAvatar={{false}}
    >
      <:byline as |Byline|>
        <Byline @label="Assistant" @timestamp="10:42 AM">
          <:avatar>
            <UserAvatar @width="28px" @height="28px" />
          </:avatar>
        </Byline>
      </:byline>
      <:default>
        <div class="ai-chat-message-item-shell-story__content">
          Open Settings, choose Security, and select Reset password.
        </div>
      </:default>
      <:attachment>
        <div class="ai-chat-message-item-shell-story__attachment">
          Attachment block
        </div>
      </:attachment>
      <:footer>
        <div class="ai-chat-message-item-shell-story__footer">
          Footer block
        </div>
      </:footer>
    </MessageItemShell>
  </div>
</template>
```

### Full Width

```gts
import { MessageItemShell, UserAvatar } from 'carbon-components-ember/ai-chat';

<template>
  <div class="ai-chat-message-item-shell-story__container">
    <MessageItemShell
      class="ai-chat-message-item-shell-story__response"
      @rowType="response"
      @fullWidth={{true}}
      @hideAvatar={{false}}
    >
      <:byline as |Byline|>
        <Byline @label="Assistant" @timestamp="10:42 AM">
          <:avatar>
            <UserAvatar @width="28px" @height="28px" />
          </:avatar>
        </Byline>
      </:byline>
      <:default>
        <div class="ai-chat-message-item-shell-story__content">
          Open Settings, choose Security, and select Reset password.
        </div>
      </:default>
      <:attachment>
        <div class="ai-chat-message-item-shell-story__attachment">
          Attachment block
        </div>
      </:attachment>
      <:footer>
        <div class="ai-chat-message-item-shell-story__footer">
          Footer block
        </div>
      </:footer>
    </MessageItemShell>
  </div>
</template>
```

### Hidden Avatar

```gts
import { MessageItemShell, UserAvatar } from 'carbon-components-ember/ai-chat';

<template>
  <div class="ai-chat-message-item-shell-story__container">
    <MessageItemShell
      class="ai-chat-message-item-shell-story__response"
      @rowType="response"
      @fullWidth={{false}}
      @hideAvatar={{true}}
    >
      <:byline as |Byline|>
        <Byline @label="Assistant" @timestamp="10:42 AM">
          <:avatar>
            <UserAvatar @width="28px" @height="28px" />
          </:avatar>
        </Byline>
      </:byline>
      <:default>
        <div class="ai-chat-message-item-shell-story__content">
          Open Settings, choose Security, and select Reset password.
        </div>
      </:default>
      <:attachment>
        <div class="ai-chat-message-item-shell-story__attachment">
          Attachment block
        </div>
      </:attachment>
      <:footer>
        <div class="ai-chat-message-item-shell-story__footer">
          Footer block
        </div>
      </:footer>
    </MessageItemShell>
  </div>
</template>
```
