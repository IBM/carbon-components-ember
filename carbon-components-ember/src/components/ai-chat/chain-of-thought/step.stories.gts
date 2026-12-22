import { expect, fn as spy } from 'storybook/test';

import preview from '#storybook/preview.ts';
import ChainOfThought from '../chain-of-thought.gts';
import Markdown from '../markdown.gts';
import ToolCallData from '../tool-call-data.gts';

import type {
  ChainOfThoughtSignature,
  ChainOfThoughtStepStatus,
} from '../chain-of-thought.gts';

// Mirrors `@carbon/ai-chat-components`' `Components/Chain of thought/Step`
// stories (chain-of-thought/__stories__/chain-of-thought-step.stories.js).
// The step is the component `ChainOfThought` yields, so each story renders
// it in one.

const description =
  'Look up recent outages affecting the EU region before escalating.';

const request = `\`\`\`json
{ "query": "recent outages in eu-west", "limit": 3 }
\`\`\``;

const response = `\`\`\`json
{
  "incidents": [
    { "id": "OUT-483", "status": "resolved" },
    { "id": "OUT-479", "status": "monitoring" }
  ]
}
\`\`\``;

// The step's args, on the container's, which the docs table lists too.
type StoryArgs = ChainOfThoughtSignature['Args'] & {
  title: string;
  status: ChainOfThoughtStepStatus;
  open: boolean;
  controlled: boolean;
  statusSucceededLabelText: string;
  statusFailedLabelText: string;
  statusProcessingLabelText: string;
  onToggle: (open: boolean) => void;
};

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'AI Chat/Chain of thought/Step',
  component: ChainOfThought,
  parameters: {
    docs: {
      description: {
        component:
          "One step of a `ChainOfThought`, the component it yields: a numbered title with a status icon, and a body that opens and closes. A step with no body has a static title. Supports controlled or uncontrolled open state. The arguments listed are `ChainOfThought`'s; the step's are the ones its stories pass.",
      },
    },
  },
  // The docgen reads `ChainOfThought`'s args; describe the step's instead.
  argTypes: {
    title: { description: 'Label displayed in the step header.' },
    status: {
      control: 'select',
      options: ['success', 'failure', 'processing'],
      description: 'Status indicator for the step.',
    },
    open: {
      description:
        'Whether the step is expanded. Unless `controlled` is set, whether it starts expanded.',
    },
    controlled: {
      description:
        'When true, the host application must update the open state in response to toggle events.',
    },
    statusSucceededLabelText: {
      description: 'Assistive text when a step has succeeded.',
    },
    statusFailedLabelText: {
      description: 'Assistive text when a step failed.',
    },
    statusProcessingLabelText: {
      description: 'Assistive text when a step is processing.',
    },
    onToggle: {
      description:
        "Called with the step's new open state when a click or Escape toggles it.",
    },
    panelId: { table: { disable: true } },
  },
  args: {
    title: 'Check recent incidents',
    status: 'success',
    open: true,
    controlled: false,
    statusSucceededLabelText: 'Succeeded',
    statusFailedLabelText: 'Failed',
    statusProcessingLabelText: 'Processing',
    onToggle: spy(),
  },
});

export const Default = meta.story({
  render: (args: StoryArgs) => <template>
    <ChainOfThought @open={{true}} @controlled={{args.controlled}} as |CotStep|>
      <CotStep
        @title={{args.title}}
        @status={{args.status}}
        @open={{args.open}}
        @statusSucceededLabelText={{args.statusSucceededLabelText}}
        @statusFailedLabelText={{args.statusFailedLabelText}}
        @statusProcessingLabelText={{args.statusProcessingLabelText}}
        @stepNumber={{1}}
        @onToggle={{args.onToggle}}
      >
        <ToolCallData @toolName="incident_lookup">
          <:description><Markdown @markdown={{description}} /></:description>
          <:input><Markdown @markdown={{request}} /></:input>
          <:output><Markdown @markdown={{response}} /></:output>
        </ToolCallData>
      </CotStep>
      <CotStep
        @title="Awaiting confirmation"
        @status="processing"
        @stepNumber={{2}}
      />
    </ChainOfThought>
  </template>,
});

Default.test(
  'starts open and toggles itself',
  async ({ canvas, userEvent, args }) => {
    const header = canvas.getByRole('button', {
      name: /Check recent incidents/,
    });

    await expect(header).toHaveAttribute('aria-expanded', 'true');
    await userEvent.click(header);
    await expect(header).toHaveAttribute('aria-expanded', 'false');
    await expect(args.onToggle).toHaveBeenCalledWith(false);
  },
);

export const Static = meta.story({
  parameters: {
    controls: { disable: true },
    docs: {
      description: {
        story:
          'A step with no body content renders a static, non-clickable header instead of a disclosure button.',
      },
    },
  },
  render: () => <template>
    <ChainOfThought @open={{true}} as |CotStep|>
      <CotStep @title="Plan remediation" @status="success" @stepNumber={{1}} />
    </ChainOfThought>
  </template>,
});

Static.test('renders no disclosure button', async ({ canvas }) => {
  await expect(canvas.queryByRole('button')).toBeNull();
  await expect(canvas.getByText(/Plan remediation/)).toBeVisible();
});
