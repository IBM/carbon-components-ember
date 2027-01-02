# Chain of thought/Toggle

A standalone disclosure button for a `ChainOfThought` panel. Upstream keeps
the two components DOM-decoupled (they only agree via `@panelId`/
`aria-controls`), so this port does too — wire `@onToggle` to whatever
should happen, typically setting a `ChainOfThought`'s own `@open`.

```js
import { ChainOfThoughtToggle } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@open` | `boolean` | `false` | Whether the panel this toggle controls is open. |
| `@openLabelText` | `string` | `'Hide chain of thought'` | The toggle's text while the panel is open. |
| `@closedLabelText` | `string` | `'Show chain of thought'` | The toggle's text while the panel is closed. |
| `@panelId` | `string` |  | `aria-controls` target — typically a `ChainOfThought`'s `@panelId`. |
| `@disabled` | `boolean` | `false` | `true` to disable the toggle: clicking it does nothing. |
| `@onToggle` | `(open: boolean) => void` |  | Called with the new open state whenever the button is clicked. |

## Element

`...attributes` are applied to `HTMLButtonElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  ChainOfThought,
  ChainOfThoughtToggle,
  Markdown,
  ToolCallData,
} from 'carbon-components-ember/ai-chat';

import type { ChainOfThoughtStepStatus } from 'carbon-components-ember/components/ai-chat/chain-of-thought';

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

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

const state = trackedObject({ open: true });

const toggle = (open: boolean) => {
  state.open = open;
  onToggle?.(open);
};

<template>
  <div class="ai-chat-chain-of-thought-toggle-story__stack">
    <ChainOfThoughtToggle
      @open={{state.open}}
      @panelId="chain-of-thought-toggle-demo"
      @openLabelText="Hide chain of thought"
      @closedLabelText="Show chain of thought"
      @onToggle={{toggle}}
    />
    <ChainOfThought
      @open={{state.open}}
      @panelId="chain-of-thought-toggle-demo"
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
</template>
```

### Closed

The docs-app demo: starts closed and opens the `ChainOfThought` it's linked to via `@panelId`.

```gts
// As in an example above: DEFAULT_STEPS.

import { trackedObject } from '@ember/reactive/collections';
import {
  ChainOfThought,
  ChainOfThoughtToggle,
  Markdown,
  ToolCallData,
} from 'carbon-components-ember/ai-chat';

import type { ChainOfThoughtStepStatus } from 'carbon-components-ember/components/ai-chat/chain-of-thought';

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

const increment = (index: number) => index + 1;

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

const state = trackedObject({ open: false });

const toggle = (open: boolean) => {
  state.open = open;
  onToggle?.(open);
};

<template>
  <div class="ai-chat-chain-of-thought-toggle-story__stack">
    <ChainOfThoughtToggle
      @open={{state.open}}
      @panelId="cot-panel"
      @openLabelText="Hide chain of thought"
      @closedLabelText="Show chain of thought"
      @onToggle={{toggle}}
    />
    <ChainOfThought @open={{state.open}} @panelId="cot-panel" as |CotStep|>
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
</template>
```

### Disabled

```gts
// As in an example above: DEFAULT_STEPS.

import { trackedObject } from '@ember/reactive/collections';
import {
  ChainOfThought,
  ChainOfThoughtToggle,
  Markdown,
  ToolCallData,
} from 'carbon-components-ember/ai-chat';

import type { ChainOfThoughtStepStatus } from 'carbon-components-ember/components/ai-chat/chain-of-thought';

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

const increment = (index: number) => index + 1;

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

const state = trackedObject({ open: true });

const toggle = (open: boolean) => {
  state.open = open;
  onToggle?.(open);
};

<template>
  <div class="ai-chat-chain-of-thought-toggle-story__stack">
    <ChainOfThoughtToggle
      @open={{state.open}}
      @panelId="chain-of-thought-toggle-demo"
      @openLabelText="Hide chain of thought"
      @closedLabelText="Show chain of thought"
      @disabled={{true}}
      @onToggle={{toggle}}
    />
    <ChainOfThought
      @open={{state.open}}
      @panelId="chain-of-thought-toggle-demo"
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
</template>
```
