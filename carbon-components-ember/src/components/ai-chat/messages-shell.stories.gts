import { expect, fn, waitFor } from 'storybook/test';

import preview from '#storybook/preview.ts';
import MessagesShell from './messages-shell.gts';
import '#storybook/styles/ai-chat/messages-shell.css';

import type { MessagesShellSignature } from './messages-shell.gts';

// Mirrors `@carbon/ai-chat-components`' `messages-shell.stories.js`
// (`Preview/Messages shell` -> `Default`, `NoContent`), under this addon's
// `AI Chat/` prefix.
//
// Parity gaps:
// - Upstream's `@cds-aichat-messages-shell-scroll` event is the `@onScroll`
//   callback here, a spy that the Actions panel logs.
// - Rows tell the shell about themselves through the `row` modifier it
//   yields, where upstream reads `data-message-id` and `data-aichat-*`
//   attributes off them.
// - Neither upstream story fills the `scrollDown` block, so neither does this.

// Twelve rows, so the list is long enough to scroll. Every third row is from
// the user, and is a pin target.
const MESSAGES = Array.from({ length: 12 }, (_, index) => {
  const type = index % 3 === 0 ? 'user' : 'assistant';
  const label = type === 'user' ? 'User message' : 'Assistant response';

  return { type, pinnable: type === 'user', text: `${label} ${index + 1}` };
});

const meta = preview
  .type<{
    args: MessagesShellSignature['Args'];
  }>()
  .meta({
    title: 'AI Chat/Messages shell',
    component: MessagesShell,
    parameters: {
      docs: {
        description: {
          component: [
            '`MessagesShell` is the layout container for the chat message list. It has blocks for the rows and the controls around them (`notifications`, `processing`, `scrollDown` and `error`), reports scroll position to `@onScroll`, and owns the autoscroll engine: a new request stays near the top of the list while its response fills the space below, until the user scrolls away.',
            '',
            'Put the rows in the default block, each with an `id` and the `row` modifier it yields: `<:default as |row|>`. `row` takes `pinnable` for a request the list can pin near the top, `streaming` while its content streams in, `response` for a response, and `messageId` for the message it belongs to when a message has several rows.',
            '',
            "`@onReady` hands over the scroll API (`doAutoScroll`, `scrollElementIntoView`, `doScrollToMessageElement`, `getContainerScrollBottom`, `isScrolledAwayFromBottom`, `getMessages` and `hasMessage`), which upstream has on the element. Without a label, a scroll handle or the scroll-to-bottom button is left out, so pass them translated for the app's locale.",
          ].join('\n'),
        },
      },
    },
    argTypes: {
      topHandleLabel: { control: 'text' },
      bottomHandleLabel: { control: 'text' },
      scrollDownButtonLabel: { control: 'text' },
    },
    args: {
      topHandleLabel: 'Start of messages.',
      bottomHandleLabel: 'End of messages.',
      scrollDownButtonLabel: 'Scroll to bottom',
      onScroll: fn(),
    },
  });

export const Default = meta.story({
  // axe's scrollable-region-focusable: nothing in the list is focusable. The
  // handles reach it from the keyboard from outside it, as upstream's do, and
  // the rows are the app's, which here aren't focusable.
  parameters: { a11y: { test: 'todo' } },
  render: (args) => <template>
    <div class="ai-chat-messages-shell-story__container">
      <MessagesShell
        @topHandleLabel={{args.topHandleLabel}}
        @bottomHandleLabel={{args.bottomHandleLabel}}
        @scrollDownButtonLabel={{args.scrollDownButtonLabel}}
        @onScroll={{args.onScroll}}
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
  </template>,
});

Default.test(
  'shows the scroll-down button once scrolled away from the bottom',
  async ({ canvas, args }) => {
    const button = canvas.getByText('Scroll to bottom');
    const scroller = button.closest<HTMLElement>(
      '.cds-aichat-messages-shell__scroller',
    )!;

    scroller.scrollTop = scroller.scrollHeight;
    await waitFor(() => expect(args.onScroll).toHaveBeenCalled());
    await waitFor(() => expect(button).toHaveAttribute('hidden'));

    scroller.scrollTop = 0;
    await waitFor(() => expect(button).not.toHaveAttribute('hidden'));
  },
);

export const NoContent = meta.story({
  name: 'No content',
  render: (args) => <template>
    <div class="ai-chat-messages-shell-story__container">
      <MessagesShell
        @topHandleLabel={{args.topHandleLabel}}
        @bottomHandleLabel={{args.bottomHandleLabel}}
      />
    </div>
  </template>,
});
