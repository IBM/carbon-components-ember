import { expect, fn as spy } from 'storybook/test';

import preview from '#storybook/preview.ts';
import InputSendControl from './input-send-control.gts';

import type { InputSendControlSignature } from './input-send-control.gts';

// `@carbon/ai-chat-components` has no stories of its own for
// `cds-aichat-input-send-control`: it's part of its `Preview/Prompt line`
// stories, as it is of ours.

type StoryArgs = InputSendControlSignature['Args'];

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'AI Chat/Prompt line/Input send control',
  component: InputSendControl,
  parameters: {
    layout: 'centered',
    docs: {
      description: {
        component:
          "`InputSendControl` is the prompt line's send button, for `PromptLineShell`'s `<:sendControl>`. Set `@hasValidInput` once there's something to send, and `@isStopStreamingButtonVisible` while a response streams, which turns it into a stop button. While the user moves through the suggestions of a `PromptLineAutocomplete` in the same shell, it doesn't send.\n\nEnter in the editor doesn't go through it: handle `PromptLine`'s `@onSendIntent` too.",
      },
    },
  },
  args: {
    hasValidInput: true,
    disabled: false,
    disableSend: false,
    isStopStreamingButtonVisible: false,
    isStopStreamingButtonDisabled: false,
    buttonLabel: 'Send',
    stopResponseLabel: 'Stop response',
    onSend: spy(),
    onStopStreaming: spy(),
  },
  render: (args: StoryArgs) => <template>
    <InputSendControl
      @hasValidInput={{args.hasValidInput}}
      @disabled={{args.disabled}}
      @disableSend={{args.disableSend}}
      @isStopStreamingButtonVisible={{args.isStopStreamingButtonVisible}}
      @isStopStreamingButtonDisabled={{args.isStopStreamingButtonDisabled}}
      @buttonLabel={{args.buttonLabel}}
      @stopResponseLabel={{args.stopResponseLabel}}
      @onSend={{args.onSend}}
      @onStopStreaming={{args.onStopStreaming}}
    />
  </template>,
});

export const Default = meta.story();

Default.test('it sends', async ({ canvas, userEvent, args }) => {
  await userEvent.click(canvas.getByRole('button', { name: 'Send' }));
  await expect(args.onSend).toHaveBeenCalled();
});

export const NothingToSend = meta.story({
  name: 'Nothing to send',
  args: { hasValidInput: false },
});

export const Streaming = meta.story({
  args: { isStopStreamingButtonVisible: true },
});

Streaming.test('it stops the response', async ({ canvas, userEvent, args }) => {
  await userEvent.click(canvas.getByRole('button', { name: 'Stop response' }));
  await expect(args.onStopStreaming).toHaveBeenCalled();
});
