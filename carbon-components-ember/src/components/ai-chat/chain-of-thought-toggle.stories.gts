import { trackedObject } from '@ember/reactive/collections';
import { expect, fn } from 'storybook/test';

import preview from '#storybook/preview.ts';
import ChainOfThought from './chain-of-thought.gts';
import ChainOfThoughtToggle from './chain-of-thought-toggle.gts';
import Markdown from './markdown.gts';
import ToolCallData from './tool-call-data.gts';

import '#storybook/styles/ai-chat/chain-of-thought-toggle.css';

import type { ChainOfThoughtStepStatus } from './chain-of-thought.gts';
import type { ChainOfThoughtToggleSignature } from './chain-of-thought-toggle.gts';

// Mirrors `@carbon/ai-chat-components`' `Components/Chain of thought/Toggle`
// stories (chain-of-thought/__stories__/chain-of-thought-toggle.stories.js).

const json = (value: string) => `\`\`\`\n${value}\n\`\`\``;

type ToolStep = {
  title: string;
  description: string;
  toolName: string;
  input?: string;
  output?: string;
  status: ChainOfThoughtStepStatus;
};

const DEFAULT_STEPS: ToolStep[] = [
  {
    title: 'Collect customer context',
    toolName: 'context_collector',
    description:
      "Gathered the customer's prior interactions and relevant metadata for grounding.",
    input: json('{ "customerId": "58429", "channels": ["email", "chat"] }'),
    output: json('{ "recentIssues": 2, "priority": "standard" }'),
    status: 'success',
  },
  {
    title: 'Draft remediation plan',
    toolName: 'planner',
    description: 'Outlined steps to correct the reported connectivity issue.',
    input: json('{ "issue": "vpn_disconnects", "priority": "standard" }'),
    output: json(`- Validate user credentials
- Rotate access token
- Reconnect VPN gateway`),
    status: 'success',
  },
  {
    title: 'Send confirmation',
    toolName: 'messaging',
    description: 'Confirming steps were sent to the customer.',
    status: 'processing',
  },
];

const increment = (index: number) => index + 1;

const meta = preview.meta({
  title: 'AI Chat/Chain of thought/Toggle',
  component: ChainOfThoughtToggle,
  parameters: {
    docs: {
      description: {
        component: `A standalone disclosure button for a \`ChainOfThought\` panel. Upstream keeps
the two components DOM-decoupled (they only agree via \`@panelId\`/
\`aria-controls\`), so this port does too — wire \`@onToggle\` to whatever
should happen, typically setting a \`ChainOfThought\`'s own \`@open\`.`,
      },
    },
  },
  args: {
    openLabelText: 'Hide chain of thought',
    closedLabelText: 'Show chain of thought',
    panelId: 'chain-of-thought-toggle-demo',
    open: true,
    onToggle: fn(),
  },
  render: (args: ChainOfThoughtToggleSignature['Args']) => {
    const state = trackedObject({ open: args.open ?? false });

    const toggle = (open: boolean) => {
      state.open = open;
      args.onToggle?.(open);
    };

    return <template>
      <div class="ai-chat-chain-of-thought-toggle-story__stack">
        <ChainOfThoughtToggle
          @open={{state.open}}
          @panelId={{args.panelId}}
          @openLabelText={{args.openLabelText}}
          @closedLabelText={{args.closedLabelText}}
          @disabled={{args.disabled}}
          @onToggle={{toggle}}
        />
        <ChainOfThought
          @open={{state.open}}
          @panelId={{args.panelId}}
          as |CotStep|
        >
          {{#each DEFAULT_STEPS as |step index|}}
            <CotStep
              @title={{step.title}}
              @status={{step.status}}
              @stepNumber={{increment index}}
            >
              {{! A block given always shows its section. }}
              {{#if step.output}}
                <ToolCallData @toolName={{step.toolName}}>
                  <:description>
                    <Markdown @markdown={{step.description}} />
                  </:description>
                  <:input><Markdown @markdown={{step.input}} /></:input>
                  <:output><Markdown @markdown={{step.output}} /></:output>
                </ToolCallData>
              {{else}}
                <ToolCallData @toolName={{step.toolName}}>
                  <:description>
                    <Markdown @markdown={{step.description}} />
                  </:description>
                </ToolCallData>
              {{/if}}
            </CotStep>
          {{/each}}
        </ChainOfThought>
      </div>
    </template>;
  },
});

export const Default = meta.story();

Default.test(
  'toggles the linked panel',
  async ({ canvas, canvasElement, userEvent, args }) => {
    const panel = canvasElement.querySelector(`#${args.panelId}`);
    const toggle = canvas.getByRole('button', {
      name: 'Hide chain of thought',
    });

    await expect(toggle).toHaveAttribute('aria-controls', args.panelId);
    await expect(panel).toHaveAttribute('aria-hidden', 'false');

    await userEvent.click(toggle);
    await expect(args.onToggle).toHaveBeenCalledWith(false);
    await expect(toggle).toHaveAccessibleName('Show chain of thought');
    await expect(panel).toHaveAttribute('aria-hidden', 'true');
  },
);

export const Closed = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          "The docs-app demo: starts closed and opens the `ChainOfThought` it's linked to via `@panelId`.",
      },
    },
  },
  args: {
    open: false,
    panelId: 'cot-panel',
  },
});

export const Disabled = meta.story({
  args: {
    disabled: true,
  },
  parameters: {
    a11y: {
      config: {
        // WCAG 1.4.3 exempts inactive (disabled) controls from contrast
        // minimums.
        rules: [{ id: 'color-contrast', enabled: false }],
      },
    },
  },
});
