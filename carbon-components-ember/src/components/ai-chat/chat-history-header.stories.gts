import { trackedObject } from '@ember/reactive/collections';
import { expect, fn } from 'storybook/test';

import preview from '#storybook/preview.ts';
import ChatHistoryHeader from './chat-history-header.gts';

import '#storybook/styles/ai-chat/chat-history-header.css';

import type { ChatHistoryHeaderSignature } from './chat-history-header.gts';

// Upstream documents `cds-aichat-history-header` only inside its
// `Components/Chat history` stories (see chat-history.stories.gts); these
// stories carry the docs-app page for the component itself.

const meta = preview.meta({
  title: 'AI Chat/Chat history/Header',
  component: ChatHistoryHeader,
  parameters: {
    docs: {
      description: {
        component:
          "Title bar for a `ChatHistory`'s `header` block, with an optional close button.",
      },
    },
  },
  args: {
    headerTitle: 'Chats',
    showCloseAction: true,
    onClose: fn(),
  },
  render: (args: ChatHistoryHeaderSignature['Args']) => {
    const state = trackedObject({ closed: false });

    const handleClose = () => {
      state.closed = true;
      args.onClose?.();
    };

    return <template>
      <div class="ai-chat-chat-history-header-story__container">
        <ChatHistoryHeader
          @headerTitle={{args.headerTitle}}
          @closeButtonLabel={{args.closeButtonLabel}}
          @showCloseAction={{args.showCloseAction}}
          @onClose={{handleClose}}
        />
        <p>closed: <output>{{state.closed}}</output></p>
      </div>
    </template>;
  },
});

export const Default = meta.story({});

Default.test(
  'the close button calls @onClose',
  async ({ canvas, canvasElement, userEvent, args }) => {
    await userEvent.click(
      canvasElement.querySelector('.cds-aichat-history-header__close-button')!,
    );
    await expect(args.onClose).toHaveBeenCalledTimes(1);
    await expect(canvas.getByRole('status')).toHaveTextContent('true');
  },
);

export const WithoutCloseAction = meta.story({
  args: {
    showCloseAction: false,
  },
});
