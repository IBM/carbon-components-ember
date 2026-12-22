import { trackedObject } from '@ember/reactive/collections';

import preview from '#storybook/preview.ts';
import { profileImage } from '#storybook/fixtures/user-avatar.ts';
import Markdown from './markdown.gts';
import MessageByline from './message-byline.gts';
import MessageItemShell from './message-item-shell.gts';
import ReasoningSteps from './reasoning-steps.gts';
import ReasoningStepsToggle from './reasoning-steps-toggle.gts';
import UserAvatar from './user-avatar.gts';

import type { MessageBylineSignature } from './message-byline.gts';

// Mirrors `@carbon/ai-chat-components`' `message-byline.stories.js`
// (`Preview/Message item shell/Message byline`: Default, WithoutAvatar,
// WithReasoningSteps). Upstream's `carbonTheme` arg isn't ported: the
// Storybook toolbar's theme switcher applies Carbon's theme classes instead.
//
// Parity gap: an uncontrolled `ReasoningStep` starts collapsed here, so
// upstream's `open` on its first step isn't reproduced.

type StoryArgs = MessageBylineSignature['Args'] & {
  /** Story-only: the name for the user avatar in the `avatar` block. Empty hides the avatar box with `@hideAvatar`. */
  avatarName: string;
};

const steps = [
  {
    title: 'Understand the request',
    body: 'Parsed the intent and restated it as a concise objective.',
  },
  {
    title: 'Review retrieved context',
    body: 'Checked the documents and conversation history for relevant facts.',
  },
  {
    title: 'Draft an answer',
    body: 'Combined the prompt with trusted context into a structured reply.',
  },
];

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'AI Chat/Message item shell/Message byline',
  component: MessageByline,
  parameters: {
    docs: {
      description: {
        component:
          '`MessageByline` is the top section of a message: an optional avatar in a fixed square box, the sender label, a timestamp and optional reasoning controls. It knows nothing about message data; the host supplies every value. The `avatar` block holds the avatar, and the `reasoning` block holds a `ReasoningStepsToggle`, after a separator. The host renders the panel the toggle controls outside the byline.',
      },
    },
  },
  argTypes: {
    label: { control: 'text' },
    timestamp: { control: 'text' },
    avatarName: { control: 'text' },
  },
  args: {
    label: 'Assistant',
    timestamp: '10:42 AM',
    avatarName: 'Assistant',
  },
  render: (args: StoryArgs) => <template>
    <MessageByline
      @label={{args.label}}
      @timestamp={{args.timestamp}}
      @hideAvatar={{not args.avatarName}}
    >
      <:avatar>
        <UserAvatar
          @name={{args.avatarName}}
          @image={{profileImage}}
          @width="28px"
          @height="28px"
        />
      </:avatar>
    </MessageByline>
  </template>,
});

export const Default = meta.story();

export const WithoutAvatar = meta.story({
  args: { label: 'You', avatarName: '' },
});

// The toggle sits in the byline's `reasoning` block; the steps render at the
// top of the message content, inside the message item shell.
export const WithReasoningSteps = meta.story({
  render: (args: StoryArgs) => {
    const state = trackedObject({ open: true });

    const toggle = (open: boolean) => {
      state.open = open;
    };

    return <template>
      <MessageItemShell @rowType="response">
        <:byline as |Byline|>
          <Byline
            @label={{args.label}}
            @timestamp={{args.timestamp}}
            @hideAvatar={{not args.avatarName}}
          >
            <:avatar>
              <UserAvatar
                @name={{args.avatarName}}
                @image={{profileImage}}
                @width="28px"
                @height="28px"
              />
            </:avatar>
            <:reasoning>
              <ReasoningStepsToggle
                @open={{state.open}}
                @panelId="message-byline-reasoning-steps"
                @onToggle={{toggle}}
              />
            </:reasoning>
          </Byline>
        </:byline>
        <:default>
          <ReasoningSteps
            @open={{state.open}}
            id="message-byline-reasoning-steps"
            as |Step|
          >
            {{#each steps as |step|}}
              <Step @title={{step.title}}>
                <Markdown @markdown={{step.body}} />
              </Step>
            {{/each}}
          </ReasoningSteps>
        </:default>
      </MessageItemShell>
    </template>;
  },
});
