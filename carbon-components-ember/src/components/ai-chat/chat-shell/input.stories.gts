import { trackedObject } from '@ember/reactive/collections';
import { RenderStory } from 'ember-storybook';
import { expect, fn as spy } from 'storybook/test';

import preview from '#storybook/preview.ts';
import Button from '../../button.gts';
import Document from '../../icons/document.ts';
import Idea from '../../icons/idea.ts';
import Language from '../../icons/language.ts';
import Send from '../../icons/send.ts';
import ChatShell from '../chat-shell.gts';
import PromptLine from '../prompt-line.gts';
import PromptLineShell from '../prompt-line-shell.gts';
import '#storybook/styles/ai-chat/chat-shell/input.css';

// Mirrors `@carbon/ai-chat-components`' `Preview/Chat shell/Input` stories
// (chat-shell/__stories__/input.stories.js).
//
// Parity gaps:
// - Upstream's `cds-aichat-input-send-control` isn't ported; a `Button` in
//   PromptLineShell's `sendControl` block stands in for it.

interface StoryArgs {
  /** Story-only: called when a message is sent from the input. */
  onSend?: (message: string) => void;
}

const DUMMY_ACTIONS = [
  { text: 'Summarize conversation', icon: Document },
  { text: 'Translate last message', icon: Language },
  { text: 'Brainstorm ideas', icon: Idea },
];

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'AI Chat/Chat shell/Input',
  component: PromptLineShell,
  parameters: {
    controls: { disable: true },
    docs: {
      description: {
        component:
          "`ChatShell`'s `input` block holding a `PromptLineShell` with a `PromptLine`, as an app composes its input. **Expanded** gives the editor a row of its own, with message actions and the send control on the row beneath it.",
      },
    },
  },
  args: { onSend: spy() },
  decorators: [
    (Story, context) => <template>
      <ChatShell
        class="ai-chat-chat-shell-input-story__shell"
        @showFrame={{true}}
        @cornerAll="round"
        @contentMaxWidth={{true}}
      >
        <:header>
          <div
            class="ai-chat-chat-shell-input-story__sample ai-chat-chat-shell-input-story__sample--header"
          >Header</div>
        </:header>
        <:messages>
          <div
            class="ai-chat-chat-shell-input-story__sample ai-chat-chat-shell-input-story__sample--messages"
          >Messages</div>
        </:messages>
        <:input>
          <RenderStory @story={{Story}} @args={{context.args}} />
        </:input>
      </ChatShell>
    </template>,
  ],
});

export const Default = meta.story({
  render: (args: StoryArgs) => {
    const state = trackedObject({ draft: '' });

    const update = (value: string) => {
      state.draft = value;
    };

    const send = () => {
      args.onSend?.(state.draft);
      state.draft = '';
    };

    return <template>
      <PromptLineShell @rounded={{true}}>
        <:editor>
          <PromptLine
            @content={{state.draft}}
            @placeholder="Ask a question"
            @onChange={{update}}
            @onSendIntent={{send}}
          />
        </:editor>
        <:sendControl>
          <Button
            @kind="ghost"
            @hasIconOnly={{true}}
            @autoAlign={{true}}
            @size="sm"
            @iconDescription="Send"
            {{on "click" send}}
          >
            <Send @size="16" />
          </Button>
        </:sendControl>
      </PromptLineShell>
    </template>;
  },
});

Default.test('sends the draft', async ({ canvas, userEvent, args }) => {
  await userEvent.type(canvas.getByRole('textbox'), 'Hi there{Enter}');
  await expect(args.onSend).toHaveBeenCalledWith('Hi there');
});

export const Expanded = meta.story({
  render: (args: StoryArgs) => {
    const state = trackedObject({ draft: '' });

    const update = (value: string) => {
      state.draft = value;
    };

    const send = () => {
      args.onSend?.(state.draft);
      state.draft = '';
    };

    return <template>
      <PromptLineShell @rounded={{true}} @expanded={{true}}>
        <:editor>
          <PromptLine
            @content={{state.draft}}
            @placeholder="Ask a question"
            @onChange={{update}}
            @onSendIntent={{send}}
          />
        </:editor>
        <:messageActions>
          {{#each DUMMY_ACTIONS as |action|}}
            <Button
              @kind="ghost"
              @hasIconOnly={{true}}
              @tooltipAlignment="start"
              @size="sm"
              @iconDescription={{action.text}}
            >
              <action.icon @size="16" />
            </Button>
          {{/each}}
        </:messageActions>
        <:sendControl>
          <Button
            @kind="ghost"
            @hasIconOnly={{true}}
            @autoAlign={{true}}
            @size="sm"
            @iconDescription="Send"
            {{on "click" send}}
          >
            <Send @size="16" />
          </Button>
        </:sendControl>
      </PromptLineShell>
    </template>;
  },
});
