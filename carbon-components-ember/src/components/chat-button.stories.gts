import { expect, fn as spy } from 'storybook/test';

import preview from '#storybook/preview.ts';
import ChatButton from './chat-button.gts';
import ChatButtonSkeleton from './chat-button-skeleton.gts';
import Add from './icons/add.ts';

import type { ChatButtonSignature } from './chat-button.gts';

// Carbon React parity gaps (Preview/preview__ChatButton): none.

const ICONS = { Add, None: undefined } as const;

type StoryArgs = Omit<ChatButtonSignature['Args'], 'renderIcon'> & {
  /** Story-only: the button's label. */
  label?: string;
  /** Story-only: called on click, through `{{on "click"}}`. */
  onClick: () => void;
  /** Story-only: the icon `@renderIcon` gets, by name. */
  renderIcon?: keyof typeof ICONS;
};

const iconFor = (name: StoryArgs['renderIcon']) => ICONS[name ?? 'None'];

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Preview/preview__ChatButton',
  component: ChatButton,
  subcomponents: { ChatButtonSkeleton },
  parameters: {
    docs: {
      description: {
        component:
          'Chat buttons start or steer a conversation with an AI assistant. Pick the emphasis with `@kind` and the size with `@size` (`sm`, `md` or `lg`). `@isQuickAction` makes it a small ghost button for a suggested reply, whatever `@kind` and `@size` say, and `@isSelected` marks the quick action picked. Handle clicks with `{{on "click"}}`. AI Chat\'s own button is the `ChatButton` from `carbon-components-ember/ai-chat`.',
      },
    },
  },
  argTypes: {
    kind: {
      control: 'select',
      options: ['primary', 'secondary', 'tertiary', 'ghost', 'danger'],
      if: { arg: 'isQuickAction', truthy: false },
    },
    renderIcon: { control: 'select', options: Object.keys(ICONS) },
    size: {
      control: 'select',
      options: ['sm', 'md', 'lg'],
      if: { arg: 'isQuickAction', truthy: false },
    },
  },
  args: {
    label: 'Ask AI',
    disabled: false,
    isQuickAction: false,
    isSelected: false,
    kind: 'primary',
    renderIcon: 'Add',
    size: 'lg',
    onClick: spy(),
  },
  render: (args) => <template>
    <ChatButton
      @disabled={{args.disabled}}
      @isQuickAction={{args.isQuickAction}}
      @isSelected={{args.isSelected}}
      @kind={{args.kind}}
      @renderIcon={{iconFor args.renderIcon}}
      @size={{args.size}}
      {{on "click" args.onClick}}
    >{{args.label}}</ChatButton>
  </template>,
});

export const Default = meta.story({});

Default.test('calls onClick', async ({ canvas, userEvent, args }) => {
  await userEvent.click(canvas.getByRole('button', { name: 'Ask AI' }));
  await expect(args.onClick).toHaveBeenCalledOnce();
});

export const Skeleton = meta.story({
  parameters: {
    controls: { include: ['size'] },
  },
  render: (args) => <template>
    <ChatButtonSkeleton @size={{args.size}} />
  </template>,
});
