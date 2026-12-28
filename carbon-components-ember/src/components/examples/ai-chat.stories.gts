import { expect, fn as spy, waitFor } from 'storybook/test';

import AIChat from '#storybook/examples/ai-chat/ai-chat.gts';
import preview from '#storybook/preview.ts';

import '#storybook/styles/examples/ai-chat.css';

import type { AIChatSignature } from '#storybook/examples/ai-chat/ai-chat.gts';

// Our counterpart of Carbon AI Chat's demo
// (https://chat.carbondesignsystem.com/tag/latest/demo/index.html), which runs
// on its React app, `@carbon/ai-chat`. The code is in
// .storybook/examples/ai-chat/, not the package.
//
// Parity gaps (#1212):
// - Not here yet: cards, carousels, audio and video, file uploads, feedback,
//   the chat history and the workspace.
// - No AI Chat component for it: embedded pages (upstream's iframe), dates
//   and options to pick in an answer, and a human agent who takes over.
// - The sidebar's settings: this story's controls have some of them.

// Each visit has a conversation of its own, which a changed control keeps.
let visits = 0;

const meta = preview.type<{ args: AIChatSignature['Args'] }>().meta({
  title: 'Examples/AIChat',
  parameters: {
    docs: {
      description: {
        component:
          "A whole chat built from the AI Chat components, to try them together and to start your own from. It's example code to copy, not part of the package: it's in [`.storybook/examples/ai-chat/`](https://github.com/IBM/carbon-components-ember/tree/main/carbon-components-ember/.storybook/examples/ai-chat).\n\nPick a suggestion or type a question. The backend is a pretend one that knows a few answers: `reply()` in `backend.ts` streams each as text, reasoning steps, tool calls and sources. Yield the same parts from your own server's response, and the rest stays as it is. The `carbon.ai-chat-session` service keeps the conversation and stops a reply through its `AbortSignal`.",
      },
    },
  },
  argTypes: {
    instanceId: { control: false },
    delay: { control: { type: 'number', min: 0, step: 10 } },
  },
  args: { aiEnabled: true, delay: 40, onSend: spy() },
  // Its cleanup runs on leaving the story, not when a control changes.
  beforeEach: () => () => {
    visits++;
  },
});

export const Default = meta.story({
  render: (args: AIChatSignature['Args']) => {
    const instanceId = `storybook-example-${visits}`;

    return <template>
      <div class="examples-ai-chat-story__frame">
        <AIChat
          @instanceId={{instanceId}}
          @aiEnabled={{args.aiEnabled}}
          @delay={{args.delay}}
          @onSend={{args.onSend}}
        />
      </div>
    </template>;
  },
});

Default.test(
  'answers a suggestion with its steps and a table',
  { args: { delay: 2 } },
  async ({ canvas, userEvent, args }) => {
    const prompt = 'Which services had the most errors?';

    await userEvent.click(await canvas.findByRole('button', { name: prompt }));
    await expect(args.onSend).toHaveBeenCalledWith(prompt);
    await expect(
      canvas.getByRole('textbox', { name: 'Message' }),
    ).toHaveFocus();

    await canvas.findByText('The assistant answered.');
    await expect(canvas.getByRole('table')).toBeVisible();
  },
);

Default.test(
  'says when an answer fails',
  { args: { delay: 2 } },
  async ({ canvas, userEvent }) => {
    await userEvent.click(
      await canvas.findByRole('button', { name: /fails$/ }),
    );
    await canvas.findByText('The answer failed.');
    await expect(
      canvas.getByText(/^The assistant couldn't finish/),
    ).toBeVisible();
    await expect(
      canvas.queryByRole('button', { name: 'Stop response' }),
    ).toBeNull();
  },
);

Default.test(
  'stops an answer, and starts over',
  async ({ canvas, userEvent }) => {
    await userEvent.click(
      await canvas.findByRole('button', { name: /^Which services/ }),
    );
    await canvas.findByText('Query the error rates');
    await userEvent.click(
      await canvas.findByRole('button', { name: 'Stop response' }),
    );
    await expect(canvas.getByText('This answer was stopped.')).toBeVisible();
    await expect(canvas.queryByText('Query the error rates')).toBeNull();

    await userEvent.click(
      canvas.getByRole('button', { name: 'Restart conversation' }),
    );
    await waitFor(() =>
      expect(canvas.getByRole('heading', { name: /^Hello!/ })).toBeVisible(),
    );
  },
);
