import { expect } from 'storybook/test';

import preview from '#storybook/preview.ts';
import ErrorMessage from './error-message.gts';

import type { ErrorMessageSignature } from './error-message.gts';

// `@carbon/ai-chat-components` has no stories of its own for
// `cds-aichat-error-message`: it's part of its `Preview/Prompt line` stories
// (`hasError`), as it is of ours.

const meta = preview.type<{ args: ErrorMessageSignature['Args'] }>().meta({
  title: 'AI Chat/Prompt line/Error message',
  component: ErrorMessage,
  parameters: {
    docs: {
      description: {
        component:
          "`ErrorMessage` is an error above the prompt line, for `PromptLineShell`'s `<:fieldMessaging>`. Set the shell's `@hasError` with it. `@collapsible` hides the description until a button shows it, and `@fullscreen` puts the icon after the text.\n\nIt isn't announced, as upstream's isn't. Pass `role=\"alert\"` where nothing else in the chat says it, unless it's `@collapsible`: the alert would include its button's label.",
      },
    },
  },
  args: {
    title: 'Something went wrong.',
    description:
      "Your message wasn't sent. Check your connection and try again.",
    collapsible: false,
    fullscreen: false,
  },
  render: (args) => <template>
    <ErrorMessage
      @title={{args.title}}
      @description={{args.description}}
      @collapsible={{args.collapsible}}
      @fullscreen={{args.fullscreen}}
    />
  </template>,
});

export const Default = meta.story();

export const Collapsible = meta.story({
  args: { collapsible: true },
});

Collapsible.test(
  'the button shows and hides the description',
  async ({ canvas, userEvent }) => {
    await expect(canvas.queryByText(/Check your connection/)).toBe(null);

    await userEvent.click(
      canvas.getByRole('button', { name: 'Expand error message' }),
    );
    await expect(canvas.getByText(/Check your connection/)).toBeVisible();

    await userEvent.click(
      canvas.getByRole('button', { name: 'Collapse error message' }),
    );
    await expect(canvas.queryByText(/Check your connection/)).toBe(null);
  },
);

export const Fullscreen = meta.story({
  args: { fullscreen: true },
});
