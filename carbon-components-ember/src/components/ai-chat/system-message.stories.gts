import preview from '#storybook/preview.ts';
import Headset from '../icons/headset.ts';
import SystemMessage from './system-message.gts';

import type { SystemMessageSignature } from './system-message.gts';

// Mirrors `@carbon/ai-chat-components`' `system-message.stories.js`
// (`Preview/Message item shell/System message`: Default, Divider, WithIcon,
// ResponseStopped). Upstream's `carbonTheme` arg isn't ported: the Storybook
// toolbar's theme switcher applies Carbon's theme classes instead.

type StoryArgs = Omit<SystemMessageSignature['Args'], 'icon'> & {
  /** Story-only: the text in the default block. */
  text: string;
  /** Story-only: sets `@icon` to a Carbon icon shown before the text. */
  showIcon: boolean;
};

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'AI Chat/Message item shell/System message',
  component: SystemMessage,
  parameters: {
    docs: {
      description: {
        component:
          '`SystemMessage` is a status line between messages. It has `role="status"`, which already announces changes politely. `@inline` drops its outer spacing for use inside a message bubble, `@divider` draws a line above it, and `@responseStopped` styles it as the "response stopped" indicator. `@icon` is decorative, so the text must carry the meaning.',
      },
    },
  },
  argTypes: {
    text: { control: 'text' },
    inline: { control: 'boolean' },
    divider: { control: 'boolean' },
    responseStopped: { control: 'boolean' },
    showIcon: { control: 'boolean' },
  },
  args: {
    text: 'The agent joined the conversation',
    inline: false,
    divider: false,
    responseStopped: false,
    showIcon: false,
  },
  render: (args: StoryArgs) => <template>
    <SystemMessage
      @inline={{args.inline}}
      @divider={{args.divider}}
      @responseStopped={{args.responseStopped}}
      @icon={{if args.showIcon Headset}}
    >
      {{args.text}}
    </SystemMessage>
  </template>,
});

export const Default = meta.story();

export const Divider = meta.story({
  args: { divider: true },
});

export const WithIcon = meta.story({
  args: { showIcon: true },
});

export const ResponseStopped = meta.story({
  args: {
    text: 'Response generation stopped',
    responseStopped: true,
  },
});
