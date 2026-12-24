import { trackedObject } from '@ember/reactive/collections';
import { expect, fn, waitFor } from 'storybook/test';

import preview from '#storybook/preview.ts';
import ChatHistoryPanelItemInput from './chat-history-panel-item-input.gts';

import '#storybook/styles/ai-chat/chat-history-panel-item-input.css';

import type { ChatHistoryPanelItemInputSignature } from './chat-history-panel-item-input.gts';

// Upstream documents `cds-aichat-history-panel-item-input` only through the
// rename flow of its `Components/Chat history` stories (see
// chat-history.stories.gts); these stories carry the docs-app page for the
// component itself.

const meta = preview.meta({
  title: 'AI Chat/Chat history/Panel item input',
  component: ChatHistoryPanelItemInput,
  parameters: {
    docs: {
      description: {
        component:
          'Rename input swapped in for a `ChatHistoryPanelItem` while `@rename` is set: a text field plus cancel/save icon buttons, auto-focused and selected on mount. Saves/cancels on Enter/Escape, and on blur.',
      },
    },
  },
  args: {
    value: 'Trip planning',
    labelText: 'Chat name',
    tooltipAlignment: 'top',
    onChange: fn(),
    onSave: fn(),
    onCancel: fn(),
  },
  render: (args: ChatHistoryPanelItemInputSignature['Args']) => {
    const state = trackedObject({ result: '(none yet)' });

    const handleSave = (value: string) => {
      state.result = `saved "${value}"`;
      args.onSave?.(value);
    };

    const handleCancel = () => {
      state.result = 'canceled';
      args.onCancel?.();
    };

    return <template>
      <div class="ai-chat-chat-history-panel-item-input-story__container">
        <ChatHistoryPanelItemInput
          @value={{args.value}}
          @labelText={{args.labelText}}
          @placeholder={{args.placeholder}}
          @invalid={{args.invalid}}
          @invalidMessage={{args.invalidMessage}}
          @tooltipAlignment={{args.tooltipAlignment}}
          @onChange={{args.onChange}}
          @onSave={{handleSave}}
          @onCancel={{handleCancel}}
        />
      </div>
      <p>result: <output>{{state.result}}</output></p>
    </template>;
  },
});

export const Default = meta.story();

Default.test(
  'saves on Enter and cancels on Escape',
  async ({ canvas, userEvent, args }) => {
    const input = canvas.getByRole('textbox', { name: 'Chat name' });

    // The input focuses and selects itself on the next animation frame.
    await waitFor(() => expect(input).toHaveFocus());
    await userEvent.clear(input);
    await userEvent.type(input, 'Road trip{Enter}');
    await expect(args.onSave).toHaveBeenCalledWith('Road trip');
    await expect(canvas.getByRole('status')).toHaveTextContent(
      'saved "Road trip"',
    );

    await userEvent.type(input, '{Escape}');
    await expect(args.onCancel).toHaveBeenCalled();
  },
);

export const Invalid = meta.story({
  args: {
    invalid: true,
    invalidMessage: 'Title cannot exceed 75 characters.',
  },
});
