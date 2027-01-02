import { expect, fn as spy, screen, waitFor } from 'storybook/test';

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
          "A whole chat built on `SessionShell`, with the other AI Chat components in its answers, to try them together and to start your own from. It's example code to copy, not part of the package: it's in [`.storybook/examples/ai-chat/`](https://github.com/IBM/carbon-components-ember/tree/main/carbon-components-ember/.storybook/examples/ai-chat).\n\nPick a suggestion or type a question. The backend is a pretend one that knows a few answers: `reply()` in `backend.ts` streams each as text, reasoning steps, tool calls, sources, cards to choose from, a recording, a report, or a plan the user approves before it runs. Yield the same parts from your own server's response, and the rest stays as it is. The `carbon.ai-chat-session` service keeps the conversation that shows and stops a reply through its `AbortSignal`.\n\nThe button beside the input adds files. `upload()` in `backend.ts` gets each one as soon as it's added: send it to your server there. A report opens in the workspace, beside the chat or, where there's no room for both, over it.\n\nThe history has a few past chats, and each new one from its first question on. `chats.ts` keeps them until the page reloads: load and save them on your server there. `@onFeedback` gets what the user thinks of an answer.",
      },
    },
  },
  argTypes: {
    instanceId: { control: false },
    delay: { control: { type: 'number', min: 0, step: 10 } },
  },
  args: { aiEnabled: true, delay: 40, onSend: spy(), onFeedback: spy() },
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
          @onFeedback={{args.onFeedback}}
        />
      </div>
    </template>;
  },
});

type TestContext = Parameters<Parameters<typeof Default.test>[2]>[0];

const ERROR = '.cds-aichat-error-message__text';

// Waits for a long answer. `findBy*` searches the whole page again for each word
// that arrives, which takes Firefox longer than the answer on a slow machine.
const answered = ({ canvasElement }: TestContext) =>
  waitFor(() =>
    expect(
      canvasElement.querySelector('.ai-chat-example__feedback'),
    ).not.toBeNull(),
  );

const openHistory = ({ canvas, userEvent }: TestContext) =>
  userEvent.click(canvas.getByRole('button', { name: 'Chat history' }));

// On a narrow page, selecting a chat closes the history.
const selectChat = async (context: TestContext, name: string) => {
  const { canvas, userEvent } = context;

  if (!canvas.queryByRole('button', { name })) {
    await openHistory(context);
  }

  await userEvent.click(await canvas.findByRole('button', { name }));
};

Default.test(
  'answers a suggestion with its steps and a table',
  { args: { delay: 2 } },
  async (context) => {
    const { canvas, userEvent, args } = context;
    const prompt = 'Which services had the most errors?';

    await userEvent.click(await canvas.findByRole('button', { name: prompt }));
    await expect(args.onSend).toHaveBeenCalledWith(prompt);
    await expect(canvas.getByPlaceholderText('Type a message…')).toHaveFocus();

    await answered(context);
    await canvas.findByText(/^Assistant said/);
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
    await expect(
      await canvas.findByText(/^The assistant couldn't finish/),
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
    await expect(canvas.getByText('Response stopped')).toBeVisible();
    await expect(canvas.queryByText('Query the error rates')).toBeNull();

    await userEvent.click(canvas.getByRole('button', { name: 'New chat' }));
    await waitFor(() =>
      expect(canvas.getByRole('heading', { name: /^Hello!/ })).toBeVisible(),
    );
  },
);

Default.test(
  'runs a plan once the user approves it',
  { args: { delay: 2 } },
  async ({ canvas, userEvent }) => {
    await userEvent.click(
      await canvas.findByRole('button', { name: 'Restart the search service' }),
    );
    await userEvent.click(
      await canvas.findByRole('button', { name: 'Approve' }),
    );
    await expect(
      canvas.getByRole('heading', { name: 'Restart search' }),
    ).toHaveFocus();
    await expect(
      await canvas.findByText(/^Search has restarted/),
    ).toBeVisible();
    await expect(canvas.getAllByText('Done')).toHaveLength(3);
    await expect(canvas.queryByRole('button', { name: 'Approve' })).toBeNull();
  },
);

Default.test(
  "doesn't run a plan the user cancels",
  { args: { delay: 2 } },
  async ({ canvas, userEvent }) => {
    await userEvent.click(
      await canvas.findByRole('button', { name: 'Restart the search service' }),
    );
    await userEvent.click(
      await canvas.findByRole('button', { name: 'Cancel' }),
    );
    await expect(
      canvas.getByRole('heading', { name: 'Restart search' }),
    ).toHaveFocus();
    await expect(canvas.getByText(/^Canceled/)).toBeVisible();
    await expect(canvas.getAllByText('Not started')).toHaveLength(3);
  },
);

Default.test(
  'takes feedback on an answer',
  { args: { delay: 2 } },
  async (context) => {
    const { canvas, userEvent, args } = context;

    await userEvent.click(
      await canvas.findByRole('button', { name: /^Why did checkout/ }),
    );
    await answered(context);

    const dislike = canvas.getByRole('button', { name: 'Bad response' });

    await userEvent.click(dislike);
    await userEvent.click(
      await canvas.findByRole('button', { name: 'Too long' }),
    );
    await userEvent.type(
      canvas.getByRole('textbox', { name: 'What went wrong?' }),
      'One line is enough.',
    );
    await userEvent.click(canvas.getByRole('button', { name: 'Submit' }));
    await expect(args.onFeedback).toHaveBeenCalledWith(
      expect.objectContaining({ role: 'assistant' }),
      {
        isPositive: false,
        selectedCategories: ['Too long'],
        text: 'One line is enough.',
      },
    );
    await expect(dislike).toHaveFocus();
    await expect(dislike).toHaveAttribute('aria-pressed', 'true');

    // It's still there after a look at another chat.
    await selectChat(context, 'Who owns the search service?');
    await canvas.findByText(/team does/);
    await selectChat(context, 'Why did checkout slow down on Tuesday?');
    await canvas.findByText(/^To release it again/);
    await userEvent.click(canvas.getByRole('button', { name: 'Bad response' }));
    await expect(
      canvas.getByRole('textbox', { name: 'What went wrong?' }),
    ).toHaveValue('One line is enough.');
  },
);

Default.test(
  'goes back to a chat in the history, with all it had',
  { args: { delay: 2 } },
  async (context) => {
    const { canvas, userEvent } = context;
    const prompt = 'Which services had the most errors?';

    await userEvent.click(await canvas.findByRole('button', { name: prompt }));
    await answered(context);
    await selectChat(context, 'Who owns the search service?');
    await expect(await canvas.findByText(/team does/)).toBeVisible();
    await expect(canvas.queryByRole('table')).toBeNull();

    await selectChat(context, prompt);
    await expect(await canvas.findByRole('table')).toBeVisible();
    await userEvent.click(
      canvas.getByRole('button', { name: /chain of thought/i }),
    );
    await expect(
      await canvas.findByText('Query the error rates'),
    ).toBeVisible();
  },
);

Default.test(
  'starts over when the chat that shows is deleted',
  { args: { delay: 2 } },
  async (context) => {
    const { canvas, userEvent } = context;

    await selectChat(context, 'Who owns the search service?');
    await canvas.findByText(/team does/);

    if (!canvas.queryByRole('button', { name: 'Options' })) {
      await openHistory(context);
    }

    // The selected chat is the one whose menu button shows.
    await userEvent.click(
      await canvas.findByRole('button', { name: 'Options' }),
    );
    await userEvent.click(
      await screen.findByRole('menuitem', { name: 'Delete' }),
    );
    await userEvent.click(
      await canvas.findByRole('button', { name: 'Delete' }),
    );
    await waitFor(() =>
      expect(
        canvas.queryByRole('button', { name: 'Who owns the search service?' }),
      ).toBeNull(),
    );
    await expect(canvas.queryByText(/team does/)).toBeNull();
  },
);

Default.test(
  'sends the card the user chooses from a carousel',
  { args: { delay: 2 } },
  async ({ canvas, userEvent, args }) => {
    await userEvent.click(
      await canvas.findByRole('button', { name: /^Which server size/ }),
    );
    await userEvent.click(
      await canvas.findByRole('button', { name: 'Next size' }),
    );
    await userEvent.click(
      await canvas.findByRole('button', { name: 'Choose Medium' }),
    );
    await expect(args.onSend).toHaveBeenLastCalledWith('Use the Medium size');
    await expect(
      await canvas.findByText(/^Search moves to the Medium size/),
    ).toBeVisible();
  },
);

Default.test(
  'opens a report in the workspace',
  { args: { delay: 2 } },
  async ({ canvas, userEvent }) => {
    await userEvent.click(
      await canvas.findByRole('button', { name: /^Write a report/ }),
    );
    await userEvent.click(
      await canvas.findByRole('button', { name: 'View details' }),
    );
    await userEvent.click(
      await canvas.findByRole('button', { name: 'Publish' }),
    );
    await expect(canvas.getByText('Published')).toBeVisible();

    await userEvent.click(canvas.getByRole('button', { name: 'Close report' }));
    await waitFor(() => expect(canvas.queryByText('Published')).toBeNull());
    await waitFor(() =>
      expect(
        canvas.getByRole('heading', { name: 'Checkout incident' }),
      ).toHaveFocus(),
    );
    await expect(
      canvas.getByRole('button', { name: 'View details' }),
    ).toBeEnabled();
  },
);

Default.test(
  'plays a recording, with what it says',
  { args: { delay: 2 } },
  async ({ canvas, canvasElement, userEvent }) => {
    await userEvent.click(
      await canvas.findByRole('button', { name: /^Play the handover/ }),
    );
    await userEvent.click(
      await canvas.findByRole('button', { name: /Transcript/ }),
    );
    await expect(await canvas.findByText(/^A quiet week/)).toBeVisible();
    await expect(canvasElement.querySelector('audio')).toBeVisible();
  },
);

Default.test(
  'sends files, without the one that fails',
  { args: { delay: 2 } },
  async ({ canvas, canvasElement, userEvent, args }) => {
    await canvas.findByRole('button', { name: 'Add files to upload' });
    await userEvent.upload(
      canvasElement.querySelector<HTMLInputElement>('input[type="file"]')!,
      [
        new File(['checkout'], 'checkout.log', { type: 'text/plain' }),
        new File([], 'empty.csv', { type: 'text/csv' }),
      ],
    );
    await expect(
      await canvas.findByText(/The file is empty/, { selector: ERROR }),
    ).toBeVisible();

    const send = canvas.getByRole('button', { name: 'Send' });

    await expect(send).toBeDisabled();
    await userEvent.click(
      canvas.getByRole('button', { name: 'Remove empty.csv' }),
    );
    await userEvent.click(send);
    await expect(args.onSend).toHaveBeenCalled();
    await expect(
      await canvas.findByText(/^This demo doesn't read it/),
    ).toBeVisible();
    await expect(canvas.queryByText('empty.csv')).toBeNull();
  },
);
