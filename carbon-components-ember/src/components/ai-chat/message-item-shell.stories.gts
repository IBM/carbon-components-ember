import preview from '#storybook/preview.ts';
import { profileImage } from '#storybook/fixtures/user-avatar.ts';
import MessageItemShell from './message-item-shell.gts';
import UserAvatar from './user-avatar.gts';

import '#storybook/styles/ai-chat/message-item-shell.css';

import type { MessageItemShellSignature } from './message-item-shell.gts';

// Mirrors `@carbon/ai-chat-components`' `message-item-shell.stories.js`
// (`Preview/Message item shell`: Default, Response, FullWidth,
// HiddenAvatar). Upstream's `carbonTheme` arg isn't ported: the Storybook
// toolbar's theme switcher applies Carbon's theme classes instead.

const meta = preview.type<{ args: MessageItemShellSignature['Args'] }>().meta({
  title: 'AI Chat/Message item shell',
  component: MessageItemShell,
  parameters: {
    docs: {
      description: {
        component:
          '`MessageItemShell` is the frame for one message row, with named blocks for the byline, the content (the default block), attachments and the footer. It knows nothing about message data or response types: request and response rows use the same shell, and `@rowType` controls the layout. The `byline` block yields a `MessageByline` that follows `@hideAvatar`.',
      },
    },
  },
  argTypes: {
    rowType: { control: 'select', options: ['request', 'response'] },
    fullWidth: { control: 'boolean' },
    hideAvatar: { control: 'boolean' },
  },
  args: {
    rowType: 'request',
    fullWidth: false,
    hideAvatar: false,
  },
  render: (args: MessageItemShellSignature['Args']) => <template>
    <div class="ai-chat-message-item-shell-story__container">
      <MessageItemShell
        class="ai-chat-message-item-shell-story__{{args.rowType}}"
        @rowType={{args.rowType}}
        @fullWidth={{args.fullWidth}}
        @hideAvatar={{args.hideAvatar}}
      >
        <:byline as |Byline|>
          {{#if (eq args.rowType "response")}}
            <Byline @label="Assistant" @timestamp="10:42 AM">
              <:avatar>
                <UserAvatar
                  @image={{profileImage}}
                  @width="28px"
                  @height="28px"
                />
              </:avatar>
            </Byline>
          {{else}}
            <Byline @label="You" @timestamp="10:42 AM" />
          {{/if}}
        </:byline>
        <:default>
          <div class="ai-chat-message-item-shell-story__content">
            {{if
              (eq args.rowType "request")
              "How do I reset my password?"
              "Open Settings, choose Security, and select Reset password."
            }}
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
  </template>,
});

export const Default = meta.story();

export const Response = meta.story({
  args: { rowType: 'response' },
});

export const FullWidth = meta.story({
  args: { rowType: 'response', fullWidth: true },
});

export const HiddenAvatar = meta.story({
  args: { rowType: 'response', hideAvatar: true },
});
