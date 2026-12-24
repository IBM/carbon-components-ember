import { expect, fn as spy } from 'storybook/test';

import preview from '#storybook/preview.ts';
import StopStreamingButton from './stop-streaming-button.gts';

import type { StopStreamingButtonSignature } from './stop-streaming-button.gts';

// `@carbon/ai-chat-components` has no stories of its own for
// `cds-aichat-stop-streaming-button`: its `Preview/Prompt line` stories show
// it through the send control.

type StoryArgs = StopStreamingButtonSignature['Args'] & {
  /** Story-only: the button was clicked. */
  onStop: () => void;
};

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'AI Chat/Prompt line/Stop streaming button',
  component: StopStreamingButton,
  parameters: {
    layout: 'centered',
    docs: {
      description: {
        component:
          '`StopStreamingButton` stops a response while it streams. `InputSendControl` renders it in place of its send button, so reach for that one first; use this one to put a stop button somewhere else. Listen for clicks with `{{on "click"}}`.',
      },
    },
  },
  args: {
    label: 'Stop response',
    disabled: false,
    onStop: spy(),
  },
  render: (args: StoryArgs) => <template>
    <StopStreamingButton
      @label={{args.label}}
      @tooltipAlignment={{args.tooltipAlignment}}
      @disabled={{args.disabled}}
      {{on "click" args.onStop}}
    />
  </template>,
});

export const Default = meta.story();

Default.test('it reports a click', async ({ canvas, userEvent, args }) => {
  await userEvent.click(canvas.getByRole('button', { name: 'Stop response' }));
  await expect(args.onStop).toHaveBeenCalled();
});

export const Disabled = meta.story({
  args: { disabled: true },
});
