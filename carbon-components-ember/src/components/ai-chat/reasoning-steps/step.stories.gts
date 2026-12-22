import { expect, fn as spy } from 'storybook/test';

import preview from '#storybook/preview.ts';
import Markdown from '../markdown.gts';
import ReasoningSteps from '../reasoning-steps.gts';

// Mirrors `@carbon/ai-chat-components`' `Components/Reasoning steps/Step`
// stories (reasoning-steps/__stories__/reasoning-step.stories.js). The step
// is the component `ReasoningSteps` yields, so each story renders it in one.

interface StoryArgs {
  title: string;
  open: boolean;
  controlled: boolean;
  onToggle: (open: boolean) => void;
}

const body =
  'Validated supporting documents, captured relevant citations, and noted confidence levels before drafting a response.';

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'AI Chat/Reasoning steps/Step',
  component: ReasoningSteps,
  parameters: {
    docs: {
      description: {
        component:
          "Represents a single entry within the reasoning steps timeline. Supports controlled or uncontrolled open state when paired with `ReasoningSteps`, which yields it. The arguments listed are `ReasoningSteps`'; the step's are the ones its stories pass.",
      },
    },
  },
  // The docgen reads `ReasoningSteps`' args; describe the step's instead.
  argTypes: {
    title: { description: 'Label displayed in the step header.' },
    open: {
      description:
        'Whether the step is expanded. Unless `controlled` is set, whether it starts expanded.',
    },
    controlled: {
      description:
        'When true, the host application must update the open state in response to toggle events.',
    },
    onToggle: {
      description:
        "Called with the step's new open state when a click or Escape toggles it.",
    },
  },
  args: {
    title: 'Review retrieved context',
    open: true,
    controlled: false,
    onToggle: spy(),
  },
});

export const Default = meta.story({
  render: (args: StoryArgs) => <template>
    <ReasoningSteps @open={{true}} @controlled={{args.controlled}} as |Step|>
      <Step
        @title={{args.title}}
        @open={{args.open}}
        @onToggle={{args.onToggle}}
      >
        <Markdown @markdown={{body}} />
      </Step>
      <Step @title="Awaiting attachments" />
    </ReasoningSteps>
  </template>,
});

Default.test(
  'starts open and toggles itself',
  async ({ canvas, userEvent, args }) => {
    const trigger = canvas.getByRole('button', {
      name: /Review retrieved context/,
    });

    await expect(trigger).toHaveAttribute('aria-expanded', 'true');
    await userEvent.click(trigger);
    await expect(trigger).toHaveAttribute('aria-expanded', 'false');
    await expect(args.onToggle).toHaveBeenCalledWith(false);
  },
);

export const Static = meta.story({
  parameters: { controls: { disable: true } },
  render: () => <template>
    <ReasoningSteps @open={{true}} as |Step|>
      <Step @title="Context missing" />
    </ReasoningSteps>
  </template>,
});
