import preview from '#storybook/preview.ts';
import InlineError from './inline-error.gts';
import Markdown from './markdown.gts';

import type { InlineErrorSignature } from './inline-error.gts';

// Mirrors `@carbon/ai-chat-components`' `inline-error.stories.js`
// (`Preview/Message item shell/Inline error`: Default, WithMarkdown).
// Upstream's `carbonTheme` arg isn't ported: the Storybook toolbar's theme
// switcher applies Carbon's theme classes instead.

type StoryArgs = InlineErrorSignature['Args'] & {
  /** Story-only: the text in the default block, as a `Markdown` with HTML removed. */
  text: string;
};

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'AI Chat/Message item shell/Inline error',
  component: InlineError,
  parameters: {
    docs: {
      description: {
        component:
          "`InlineError` is an error row: an error icon followed by error text. The default block holds the text, as plain text or as a `Markdown` when it needs markdown. `@iconLabel` names the icon in the host's language; without it the icon is hidden from assistive technology.",
      },
    },
  },
  argTypes: {
    text: { control: 'text' },
    iconLabel: { control: 'text' },
  },
  args: {
    text: 'There was an error displaying this content',
    iconLabel: 'Error',
  },
  render: (args: StoryArgs) => <template>
    <InlineError @iconLabel={{args.iconLabel}}>
      <Markdown @markdown={{args.text}} @removeHTML={{true}} />
    </InlineError>
  </template>,
});

export const Default = meta.story();

export const WithMarkdown = meta.story({
  args: {
    text: 'Something went wrong. [Try again](https://www.carbondesignsystem.com/) or contact **support**.',
  },
});
