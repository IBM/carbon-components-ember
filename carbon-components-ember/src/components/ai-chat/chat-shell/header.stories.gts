import { expect, fn as spy, within } from 'storybook/test';

import { PoweredByWatsonx } from '#storybook/fixtures/ai-chat.gts';
import preview from '#storybook/preview.ts';
import AILabel from '../../ai-label.gts';
import Button from '../../button.gts';
import ChevronLeft from '../../icons/chevron-left.ts';
import Close from '../../icons/close.ts';
import Menu from '../../icons/menu.ts';
import Restart from '../../icons/restart.ts';
import ChatHeader from '../chat-header.gts';
import ChatShell from '../chat-shell.gts';
import '#storybook/styles/ai-chat/chat-shell/header.css';

import type { ChatHeaderHandle, ChatHeaderSignature } from '../chat-header.gts';

// Mirrors `@carbon/ai-chat-components`' `Preview/Chat shell/Header` stories
// (chat-shell/__stories__/chat-header.stories.js).
//
// Parity gap: `fixedActions: 'content switcher'` waits for ContentSwitcher
// (#421).

type StoryArgs = ChatHeaderSignature['Args'] & {
  /** Story-only: renders the sample actions. */
  showActions?: boolean;
  /** Story-only: what the `fixedActions` block holds. */
  fixedActions?: 'custom button' | 'none';
  /** Story-only: renders an AI label in the `decorator` block. */
  aiLabel?: boolean;
  /** Story-only: called by the sample actions and menu items. */
  onAction?: (text: string) => void;
  /** Story-only: called with what `requestFocus()` returns. */
  onRequestFocus?: (focused: boolean) => void;
};

const sampleActions = (args: StoryArgs) =>
  args.showActions
    ? [
        {
          text: 'Restart conversation',
          icon: Restart,
          onClick: () => args.onAction?.('Restart conversation'),
        },
        {
          text: 'Close chat',
          icon: Close,
          onClick: () => args.onAction?.('Close chat'),
          fixed: true,
        },
      ]
    : [];

const overflowItems = (args: StoryArgs) =>
  ['Settings', 'Help', 'About'].map((text) => ({
    text,
    onClick: () => args.onAction?.(text),
  }));

const isCustomButton = (value: StoryArgs['fixedActions']) =>
  value === 'custom button';

const chatShell = (args: StoryArgs) => <template>
  <ChatShell class="ai-chat-chat-shell-header-story__shell">
    <:header>
      <ChatHeader
        @headerTitle={{args.headerTitle}}
        @headerName={{args.headerName}}
        @actions={{sampleActions args}}
        @overflow={{args.overflow}}
        @navigationType={{args.navigationType}}
        @navigationBackIcon={{ChevronLeft}}
        @navigationBackLabel={{args.navigationBackLabel}}
        @navigationBackOnClick={{args.navigationBackOnClick}}
        @navigationOverflowIcon={{Menu}}
        @navigationOverflowItems={{overflowItems args}}
        @navigationOverflowLabel={{args.navigationOverflowLabel}}
        @navigationOverflowAriaLabel={{args.navigationOverflowAriaLabel}}
      >
        <:decorator>
          {{~#if args.aiLabel~}}
            <AILabel @size="2xs" @align="bottom" as |label|>
              <label.Content><PoweredByWatsonx /></label.Content>
            </AILabel>
          {{~/if~}}
        </:decorator>
        <:fixedActions>
          {{~#if (isCustomButton args.fixedActions)~}}
            <Button @size="md">Custom</Button>
          {{~/if~}}
        </:fixedActions>
      </ChatHeader>
    </:header>
    <:messages>
      <div
        class="ai-chat-chat-shell-header-story__sample ai-chat-chat-shell-header-story__sample--messages"
      >Messages</div>
    </:messages>
    <:input>
      <div
        class="ai-chat-chat-shell-header-story__sample ai-chat-chat-shell-header-story__sample--input"
      >Input</div>
    </:input>
  </ChatShell>
</template>;

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'AI Chat/Chat shell/Header',
  component: ChatHeader,
  parameters: {
    docs: {
      description: {
        component: `Use \`ChatHeader\` for the header of a chat window, on top of \`Toolbar\`: navigation (a back button or an overflow menu), a title and name, actions that can overflow, and \`title\`, \`navigation\`, \`decorator\` and \`fixedActions\` blocks. \`@onReady\` hands over \`requestFocus()\`.

[Source code](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/chat-shell) | [Feedback](https://github.com/carbon-design-system/carbon-ai-chat/issues)`,
      },
    },
  },
  argTypes: {
    headerTitle: { control: 'text', description: 'Main title text' },
    headerName: { control: 'text', description: 'Subtitle/name text' },
    showActions: {
      control: 'boolean',
      description: 'Show or hide action buttons',
    },
    fixedActions: {
      control: 'select',
      options: ['custom button', 'none'],
      description: 'What the `fixedActions` block holds',
      table: { category: 'slot' },
    },
    aiLabel: {
      control: 'boolean',
      description: 'An AI label in the `decorator` block',
      table: { category: 'slot' },
    },
  },
  args: {
    headerTitle: 'title',
    headerName: 'name',
    showActions: true,
    fixedActions: 'none',
    aiLabel: false,
    onAction: spy(),
  },
  render: chatShell,
});

export const Default = meta.story({});

Default.test('runs an action', async ({ canvas, userEvent, args }) => {
  await userEvent.click(
    canvas.getByRole('button', { name: 'Restart conversation' }),
  );
  await expect(args.onAction).toHaveBeenCalledWith('Restart conversation');
});

export const WithOverflowNavigation = meta.story({
  args: {
    navigationType: 'overflow',
    navigationOverflowLabel: 'Menu',
    navigationOverflowAriaLabel: 'Open menu',
  },
  argTypes: {
    navigationOverflowLabel: {
      control: 'text',
      description: 'Label for overflow menu button',
    },
    navigationOverflowAriaLabel: {
      control: 'text',
      description: 'Aria label for overflow menu',
    },
  },
});

WithOverflowNavigation.test(
  'opens the navigation menu',
  async ({ canvas, userEvent, args }) => {
    await userEvent.click(canvas.getByRole('button', { name: 'Menu' }));
    const menu = await canvas.findByRole('menu', { name: 'Open menu' });

    await userEvent.click(within(menu).getByRole('menuitem', { name: 'Help' }));
    await expect(args.onAction).toHaveBeenCalledWith('Help');
  },
);

export const WithFocusManagement = meta.story({
  args: {
    navigationType: 'back',
    navigationBackLabel: 'Back',
    overflow: false,
    navigationBackOnClick: spy(),
    onRequestFocus: spy(),
  },
  parameters: {
    controls: {
      exclude: /^(aiLabel|fixedActions|navigation(Type|Overflow.*))$/,
    },
  },
  render: (args: StoryArgs) => {
    let header: ChatHeaderHandle | undefined;
    const ready = (value: ChatHeaderHandle) => (header = value);

    const focusHeader = () => {
      args.onRequestFocus?.(header?.requestFocus() ?? false);
    };

    return <template>
      <Button
        class="ai-chat-chat-shell-header-story__request-focus"
        {{on "click" focusHeader}}
      >Request Focus on Header</Button>
      <ChatShell class="ai-chat-chat-shell-header-story__shell">
        <:header>
          <ChatHeader
            @headerTitle={{args.headerTitle}}
            @headerName={{args.headerName}}
            @actions={{sampleActions args}}
            @overflow={{args.overflow}}
            @navigationType={{args.navigationType}}
            @navigationBackIcon={{ChevronLeft}}
            @navigationBackLabel={{args.navigationBackLabel}}
            @navigationBackOnClick={{args.navigationBackOnClick}}
            @onReady={{ready}}
          />
        </:header>
        <:messages>
          <div
            class="ai-chat-chat-shell-header-story__sample ai-chat-chat-shell-header-story__sample--messages"
          >Messages</div>
        </:messages>
        <:input>
          <div
            class="ai-chat-chat-shell-header-story__sample ai-chat-chat-shell-header-story__sample--input"
          >Input</div>
        </:input>
      </ChatShell>
    </template>;
  },
});

WithFocusManagement.test(
  'focuses the back button',
  async ({ canvas, userEvent, args }) => {
    await userEvent.click(
      canvas.getByRole('button', { name: 'Request Focus on Header' }),
    );
    await expect(args.onRequestFocus).toHaveBeenCalledWith(true);
    await expect(canvas.getByRole('button', { name: 'Back' })).toHaveFocus();
  },
);
