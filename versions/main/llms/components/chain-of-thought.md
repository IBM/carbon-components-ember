# Chain of thought

`ChainOfThought` and its yielded `ChainOfThoughtStep` render a
collapsible list of tool-call-style steps for
[Carbon AI Chat](https://github.com/carbon-design-system/carbon-ai-chat).
The container's own `@open` toggles the whole panel; each step toggles
independently and shows a status icon (success/failure/processing).

```js
import { ChainOfThought } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@open` | `boolean` | `false` | Whether the panel that wraps this chain of thought's steps is open. |
| `@controlled` | `boolean` | `false` | When `true`, propagated to every yielded step as its own `@controlled`. |
| `@panelId` | `string` |  | ID applied to the content panel `<div>`. |
| `@onToggle` | `(open: boolean) => void` |  | Called with the new open state when `@open` changes after the first render. |

## Blocks

- default block: Renders one `<ChainOfThoughtStep>` per step. Yields the step component pre-bound with `@controlled`, mirroring `Layer`'s `WithBoundArgs` pattern for propagating a single arg down an arbitrary number of children.
  - yields `ChainOfThoughtStep` (component)

## Element

`...attributes` are applied to `HTMLDivElement`.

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

import type { TOC } from '@ember/component/template-only';
import type { ChainOfThoughtStepStatus } from 'carbon-components-ember/components/ai-chat/chain-of-thought';

// Mirrors `@carbon/ai-chat-components`' `Components/Chain of thought`
// stories (chain-of-thought/__stories__/chain-of-thought.stories.js). Its
// `Step` page is chain-of-thought/step.stories.gts, and the toggle has its
// own file (chain-of-thought-toggle.stories.gts).
type ToolStep = {
  title: string;
  description?: string;
  toolName: string;
  input: string;
  output?: string;
  status?: ChainOfThoughtStepStatus;
  open?: boolean;
};

const json = (value: string) => `\`\`\`\n${value}\n\`\`\``;

const SAMPLE_STEPS: ToolStep[] = [
  {
    title: 'Search Documentation',
    description: 'Searching the product documentation for relevant information',
    toolName: 'documentation_search',
    input: json(`{
  "query": "API authentication methods",
  "filters": {
    "section": "security",
    "version": "latest"
  }
}`),
    output: json(`{
  "results": [
    {
      "title": "OAuth 2.0 Authentication",
      "snippet": "The API supports OAuth 2.0 for secure authentication..."
    },
    {
      "title": "API Key Authentication",
      "snippet": "API keys can be used for server-to-server authentication..."
    }
  ],
  "count": 2
}`),
    status: 'success',
  },
  {
    title: 'Query Database',
    description: 'Fetching user-specific configuration data',
    toolName: 'database_query',
    input: json(`{
  "table": "user_settings",
  "where": {
    "user_id": "12345"
  }
}`),
    output: json(`{
  "auth_method": "oauth",
  "scopes": ["read", "write"],
  "token_expiry": 3600
}`),
    status: 'success',
  },
  {
    title: 'Generate Response',
    description: 'Synthesizing the information into a final answer',
    toolName: 'response_generator',
    input: json(`{
  "context": "authentication",
  "format": "markdown"
}`),
    output: json(`{
  "summary": "Based on the documentation and your settings, you're using OAuth 2.0 authentication with read and write scopes.",
  "token_expiry_hours": 1
}`),
    status: 'success',
  },
];

// A block given always shows its section, so pass only the parts a step has.
const StepToolCall: TOC<{ Args: { step: ToolStep } }> = <template>
  {{#if @step.description}}
    {{#if @step.output}}
      <ToolCallData @toolName={{@step.toolName}}>
        <:description><Markdown
            @markdown={{@step.description}}
          /></:description>
        <:input><Markdown @markdown={{@step.input}} /></:input>
        <:output><Markdown @markdown={{@step.output}} /></:output>
      </ToolCallData>
    {{else}}
      <ToolCallData @toolName={{@step.toolName}}>
        <:description><Markdown
            @markdown={{@step.description}}
          /></:description>
        <:input><Markdown @markdown={{@step.input}} /></:input>
      </ToolCallData>
    {{/if}}
  {{else if @step.output}}
    <ToolCallData @toolName={{@step.toolName}}>
      <:input><Markdown @markdown={{@step.input}} /></:input>
      <:output><Markdown @markdown={{@step.output}} /></:output>
    </ToolCallData>
  {{else}}
    <ToolCallData @toolName={{@step.toolName}}>
      <:input><Markdown @markdown={{@step.input}} /></:input>
    </ToolCallData>
  {{/if}}
</template>;

const increment = (index: number) => index + 1;

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

const state = trackedObject({ open: false });

const toggle = (open: boolean) => {
  state.open = open;
};

<template>
  <ChainOfThoughtToggle
    @open={{state.open}}
    @panelId="chain-of-thought-panel"
    @openLabelText="Hide chain of thought"
    @closedLabelText="Show chain of thought"
    @onToggle={{toggle}}
  />
  <ChainOfThought
    @open={{state.open}}
    @panelId="chain-of-thought-panel"
    @onToggle={{onToggle}}
    as |CotStep|
  >
    {{#each SAMPLE_STEPS as |step index|}}
      <CotStep
        @title={{step.title}}
        @status={{step.status}}
        @open={{step.open}}
        @stepNumber={{increment index}}
      >
        <StepToolCall @step={{step}} />
      </CotStep>
    {{/each}}
  </ChainOfThought>
</template>
```

### With Steps Open

```gts
// As in an example above: SAMPLE_STEPS, StepToolCall.

import { trackedObject } from '@ember/reactive/collections';
import {
  ChainOfThought,
  ChainOfThoughtToggle,
  Markdown,
  ToolCallData,
} from 'carbon-components-ember/ai-chat';

import type { TOC } from '@ember/component/template-only';
import type { ChainOfThoughtStepStatus } from 'carbon-components-ember/components/ai-chat/chain-of-thought';

// Mirrors `@carbon/ai-chat-components`' `Components/Chain of thought`
// stories (chain-of-thought/__stories__/chain-of-thought.stories.js). Its
// `Step` page is chain-of-thought/step.stories.gts, and the toggle has its
// own file (chain-of-thought-toggle.stories.gts).
type ToolStep = {
  title: string;
  description?: string;
  toolName: string;
  input: string;
  output?: string;
  status?: ChainOfThoughtStepStatus;
  open?: boolean;
};

const json = (value: string) => `\`\`\`\n${value}\n\`\`\``;

const increment = (index: number) => index + 1;

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);
const steps = [{ ...SAMPLE_STEPS[0]!, open: true }, ...SAMPLE_STEPS.slice(1)];

const state = trackedObject({ open: true });

const toggle = (open: boolean) => {
  state.open = open;
};

<template>
  <ChainOfThoughtToggle
    @open={{state.open}}
    @panelId="chain-of-thought-panel"
    @openLabelText="Hide chain of thought"
    @closedLabelText="Show chain of thought"
    @onToggle={{toggle}}
  />
  <ChainOfThought
    @open={{state.open}}
    @panelId="chain-of-thought-panel"
    @onToggle={{onToggle}}
    as |CotStep|
  >
    {{#each steps as |step index|}}
      <CotStep
        @title={{step.title}}
        @status={{step.status}}
        @open={{step.open}}
        @stepNumber={{increment index}}
      >
        <StepToolCall @step={{step}} />
      </CotStep>
    {{/each}}
  </ChainOfThought>
</template>
```

### With Different Statuses

```gts
// As in an example above: StepToolCall.

import { trackedObject } from '@ember/reactive/collections';
import {
  ChainOfThought,
  ChainOfThoughtToggle,
  Markdown,
  ToolCallData,
} from 'carbon-components-ember/ai-chat';

import type { TOC } from '@ember/component/template-only';
import type { ChainOfThoughtStepStatus } from 'carbon-components-ember/components/ai-chat/chain-of-thought';

// Mirrors `@carbon/ai-chat-components`' `Components/Chain of thought`
// stories (chain-of-thought/__stories__/chain-of-thought.stories.js). Its
// `Step` page is chain-of-thought/step.stories.gts, and the toggle has its
// own file (chain-of-thought-toggle.stories.gts).
type ToolStep = {
  title: string;
  description?: string;
  toolName: string;
  input: string;
  output?: string;
  status?: ChainOfThoughtStepStatus;
  open?: boolean;
};

const json = (value: string) => `\`\`\`\n${value}\n\`\`\``;

const STEPS_WITH_DIFFERENT_STATUSES: ToolStep[] = [
  {
    title: 'Validate Input',
    toolName: 'input_validator',
    input: json(`{
  "input": "test@example.com",
  "type": "email"
}`),
    output: json('{ "valid": true }'),
    status: 'success',
  },
  {
    title: 'Send Email',
    toolName: 'email_sender',
    input: json(`{
  "to": "test@example.com",
  "subject": "Test Email"
}`),
    output: json('{ "error": "SMTP connection timeout" }'),
    status: 'failure',
  },
  {
    title: 'Retry Send Email',
    toolName: 'email_sender',
    input: json(`{
  "to": "test@example.com",
  "subject": "Test Email",
  "retry": true
}`),
    status: 'processing',
  },
];

const increment = (index: number) => index + 1;

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

const state = trackedObject({ open: true });

const toggle = (open: boolean) => {
  state.open = open;
};

<template>
  <ChainOfThoughtToggle
    @open={{state.open}}
    @panelId="chain-of-thought-panel"
    @openLabelText="Hide chain of thought"
    @closedLabelText="Show chain of thought"
    @onToggle={{toggle}}
  />
  <ChainOfThought
    @open={{state.open}}
    @panelId="chain-of-thought-panel"
    @onToggle={{onToggle}}
    as |CotStep|
  >
    {{#each STEPS_WITH_DIFFERENT_STATUSES as |step index|}}
      <CotStep
        @title={{step.title}}
        @status={{step.status}}
        @open={{step.open}}
        @stepNumber={{increment index}}
      >
        <StepToolCall @step={{step}} />
      </CotStep>
    {{/each}}
  </ChainOfThought>
</template>
```

### With Complex Responses

```gts
// As in an example above: StepToolCall.

import { trackedObject } from '@ember/reactive/collections';
import {
  ChainOfThought,
  ChainOfThoughtToggle,
  Markdown,
  ToolCallData,
} from 'carbon-components-ember/ai-chat';

import type { TOC } from '@ember/component/template-only';
import type { ChainOfThoughtStepStatus } from 'carbon-components-ember/components/ai-chat/chain-of-thought';

// Mirrors `@carbon/ai-chat-components`' `Components/Chain of thought`
// stories (chain-of-thought/__stories__/chain-of-thought.stories.js). Its
// `Step` page is chain-of-thought/step.stories.gts, and the toggle has its
// own file (chain-of-thought-toggle.stories.gts).
type ToolStep = {
  title: string;
  description?: string;
  toolName: string;
  input: string;
  output?: string;
  status?: ChainOfThoughtStepStatus;
  open?: boolean;
};

const json = (value: string) => `\`\`\`\n${value}\n\`\`\``;

const STEPS_WITH_COMPLEX_RESPONSES: ToolStep[] = [
  {
    title: 'Analyze Data',
    description:
      'Running statistical analysis on the provided dataset to identify trends and patterns.',
    toolName: 'data_analyzer',
    input: json(`{
  "dataset_id": "sales_2024_q1",
  "metrics": ["revenue", "units_sold", "customer_count"],
  "groupBy": "month"
}`),
    output: json(`{
  "summary": "Q1 2024 sales show strong performance across revenue, units, and customer acquisition.",
  "revenue_growth_yoy": 0.23,
  "unit_sales": 15432,
  "new_customers": 2847,
  "monthly_breakdown": [
    { "month": "Jan", "revenue": "$127K", "units": 4832, "new_customers": 892 },
    { "month": "Feb", "revenue": "$143K", "units": 5123, "new_customers": 967 },
    { "month": "Mar", "revenue": "$156K", "units": 5477, "new_customers": 988 }
  ]
}`),
    status: 'success',
  },
];

const increment = (index: number) => index + 1;

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

const state = trackedObject({ open: true });

const toggle = (open: boolean) => {
  state.open = open;
};

<template>
  <ChainOfThoughtToggle
    @open={{state.open}}
    @panelId="chain-of-thought-panel"
    @openLabelText="Hide chain of thought"
    @closedLabelText="Show chain of thought"
    @onToggle={{toggle}}
  />
  <ChainOfThought
    @open={{state.open}}
    @panelId="chain-of-thought-panel"
    @onToggle={{onToggle}}
    as |CotStep|
  >
    {{#each STEPS_WITH_COMPLEX_RESPONSES as |step index|}}
      <CotStep
        @title={{step.title}}
        @status={{step.status}}
        @open={{step.open}}
        @stepNumber={{increment index}}
      >
        <StepToolCall @step={{step}} />
      </CotStep>
    {{/each}}
  </ChainOfThought>
</template>
```

### Statuses

Steps with a plain-text body, one per status (success, processing, failure).

```gts
import { ChainOfThought } from 'carbon-components-ember/ai-chat';

<template>
  <ChainOfThought @open={{true}} as |CotStep|>
    <CotStep @title="Searching the web" @stepNumber={{1}} @status="success">
      Found 3 relevant results.
    </CotStep>
    <CotStep
      @title="Reading documentation"
      @stepNumber={{2}}
      @status="processing"
    >
      Still working...
    </CotStep>
    <CotStep @title="Summarizing findings" @stepNumber={{3}} @status="failure">
      Ran out of context.
    </CotStep>
  </ChainOfThought>
</template>
```

### Controlled Steps

Passing `@controlled={{true}}` to `ChainOfThought` propagates `@controlled`
to every yielded step: each step's own `@open` becomes the sole source of
truth, and a click only calls `@onToggle` without changing anything itself.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { ChainOfThought } from 'carbon-components-ember/ai-chat';

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

const state = trackedObject({ open: false });

const toggle = (next: boolean) => {
  state.open = next;
  onToggle?.(next);
};

<template>
  <ChainOfThought @open={{true}} @controlled={{true}} as |CotStep|>
    <CotStep @title="Controlled step" @open={{state.open}} @onToggle={{toggle}}>
      This step's visibility is fully owned by the host application.
    </CotStep>
  </ChainOfThought>
</template>
```
