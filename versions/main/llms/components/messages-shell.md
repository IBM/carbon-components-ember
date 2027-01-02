# Messages shell

`MessagesShell` is the layout container for the chat message list. It has blocks for the rows and the controls around them (`notifications`, `processing`, `scrollDown` and `error`), reports scroll position to `@onScroll`, and owns the autoscroll engine: a new request stays near the top of the list while its response fills the space below, until the user scrolls away.

Put the rows in the default block, each with an `id` and the `row` modifier it yields: `<:default as |row|>`. `row` takes `pinnable` for a request the list can pin near the top, `streaming` while its content streams in, `response` for a response, and `messageId` for the message it belongs to when a message has several rows.

`@onReady` hands over the scroll API (`doAutoScroll`, `scrollElementIntoView`, `doScrollToMessageElement`, `getContainerScrollBottom`, `isScrolledAwayFromBottom`, `getMessages` and `hasMessage`), which upstream has on the element. Without a label, a scroll handle or the scroll-to-bottom button is left out, so pass them translated for the app's locale.

```js
import { MessagesShell } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@topHandleLabel` | `string` |  | Visible and accessible label for the top scroll handle, translated for the app's locale. The handle is left out without one. |
| `@bottomHandleLabel` | `string` |  | Visible and accessible label for the bottom scroll handle, translated for the app's locale. The handle is left out without one. |
| `@scrollDownButtonLabel` | `string` |  | Accessible label for the built-in scroll-to-bottom button, which appears once the list is scrolled more than 60 pixels from the bottom, translated for the app's locale. The button is left out without one. |
| `@onScroll` | `(detail: MessagesShellScrollDetail) => void` |  | Called with each scroll of the message list, as upstream's `cds-aichat-messages-shell-scroll` event. |
| `@onReady` | `(api: MessagesShellApi) => void` |  | Called once, right after mount, with the shell's scroll API. Upstream has these as methods on the element. |

## Blocks

- default block: The message rows, inside the scroll container. Put `row` on each, with what the autoscroll engine needs to know about it, and give it an `id`.
  - yields `row` (`ModifierLike<{ Element: HTMLElement; Args: { Named: MessagesShellRowArgs; }; }>`)
- `<:notifications>`: Sticky notices above the scroller, such as human-agent banners.
- `<:processing>`: The typing or processing indicator, inside the scroll container.
- `<:scrollDown>`: Extra scroll-to-bottom content, sticky inside the scroller.
- `<:error>`: Footer errors anchored below the scroller.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { MessagesShell } from 'carbon-components-ember/ai-chat';

// Mirrors `@carbon/ai-chat-components`' `messages-shell.stories.js`
// (`Preview/Messages shell` -> `Default`, `NoContent`), under this addon's
// `AI Chat/` prefix.
// Twelve rows, so the list is long enough to scroll. Every third row is from
// the user, and is a pin target.
const MESSAGES = Array.from({ length: 12 }, (_, index) => {
  const type = index % 3 === 0 ? 'user' : 'assistant';
  const label = type === 'user' ? 'User message' : 'Assistant response';

  return { type, pinnable: type === 'user', text: `${label} ${index + 1}` };
});

const onScroll = (...values: unknown[]) => console.log('onScroll', ...values);

<template>
  <div class="ai-chat-messages-shell-story__container">
    <MessagesShell
      @topHandleLabel="Start of messages."
      @bottomHandleLabel="End of messages."
      @scrollDownButtonLabel="Scroll to bottom"
      @onScroll={{onScroll}}
    >
      <:notifications>
        <div class="ai-chat-messages-shell-story__notification">
          Notification slot — e.g. human-agent banner
        </div>
      </:notifications>
      <:default as |row|>
        {{#each MESSAGES as |message index|}}
          <div
            id="msg-{{index}}"
            class="ai-chat-messages-shell-story__message ai-chat-messages-shell-story__message--{{message.type}}"
            {{row pinnable=message.pinnable}}
          >{{message.text}}</div>
        {{/each}}
      </:default>
      <:processing>
        <div class="ai-chat-messages-shell-story__processing">
          Processing slot (typing indicator goes here)
        </div>
      </:processing>
      <:error>
        <div class="ai-chat-messages-shell-story__error">
          Error slot — e.g. send failure
        </div>
      </:error>
    </MessagesShell>
  </div>
</template>
```

### No content

```gts
import { MessagesShell } from 'carbon-components-ember/ai-chat';

<template>
  <div class="ai-chat-messages-shell-story__container">
    <MessagesShell
      @topHandleLabel="Start of messages."
      @bottomHandleLabel="End of messages."
    />
  </div>
</template>
```
