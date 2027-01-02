# Reasoning steps

Displays a list of reasoning steps. Supports auto-open/close behavior or fully controlled state managed by the host.

`ReasoningSteps` and its yielded `ReasoningStep` render a collapsible list of model-reasoning steps for [Carbon AI Chat](https://github.com/carbon-design-system/carbon-ai-chat) — the same disclosure shape as `ChainOfThought`, but without step numbering or status icons. A step without body content renders a static (non-interactive) header.

Passing `@controlled={{true}}` to `ReasoningSteps` propagates `@controlled` to every yielded step: each step's own `@open` becomes the sole source of truth, and a click only calls `@onToggle`.

```js
import { ReasoningSteps } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@open` | `boolean` | `false` | Whether the panel that wraps this reasoning-steps list is open. |
| `@controlled` | `boolean` | `false` | When `true`, propagated to every yielded step as its own `@controlled`. |

## Blocks

- default block: Renders one `<ReasoningStep>` per step. Yields the step component pre-bound with `@controlled`, mirroring `Layer`'s `WithBoundArgs` pattern.
  - yields `ReasoningStep` (component)

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { Markdown, ReasoningSteps } from 'carbon-components-ember/ai-chat';

type Step = { id: string; title: string; body?: string; open?: boolean };

const defaultSteps: Step[] = [
  {
    id: 'understand',
    title: 'Understand the request',
    open: true,
    body: "Parsed the user's intent and restated it as a concise objective to make sure downstream steps share the same goal.",
  },
  {
    id: 'review',
    title: 'Review retrieved context',
    body: 'Checked the documents and conversation history to identify facts that are relevant to the objective and noted confidence levels.',
  },
  {
    id: 'draft',
    title: 'Draft an answer',
    body: 'Combined the prompt with trusted context and generated a structured response with bullet points summarizing each insight.',
  },
  {
    id: 'validate',
    title: 'Validate the response',
    body: 'Compared the answer with the original request, double-checked citations, and ensured tone guidelines were followed.',
  },
];

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

<template>
  <ReasoningSteps @open={{true}} @controlled={{false}} as |ReasoningStep|>
    {{#each defaultSteps as |step|}}
      <ReasoningStep
        @title={{step.title}}
        @open={{step.open}}
        @onToggle={{onToggle}}
      >
        <Markdown @markdown={{step.body}} />
      </ReasoningStep>
    {{/each}}
  </ReasoningSteps>
</template>
```

### With Static Steps

```gts
import { Markdown, ReasoningSteps } from 'carbon-components-ember/ai-chat';

type Step = { id: string; title: string; body?: string; open?: boolean };

const mixedSteps: Step[] = [
  {
    id: 'missing-data',
    title: 'Detect missing data',
    open: true,
    body: 'Noticed the prompt referenced an attachment that was not available, so I documented the gap before drafting an answer.',
  },
  { id: 'citations', title: 'Awaiting supporting citations' },
  {
    id: 'escalation',
    title: 'Ready for escalation',
    body: 'The final recommendation needs human approval. I summarized the findings and highlighted the open questions to review.',
  },
];

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

<template>
  <ReasoningSteps @open={{true}} @controlled={{false}} as |ReasoningStep|>
    {{#each mixedSteps as |step|}}
      {{#if step.body}}
        <ReasoningStep
          @title={{step.title}}
          @open={{step.open}}
          @onToggle={{onToggle}}
        >
          <Markdown @markdown={{step.body}} />
        </ReasoningStep>
      {{else}}
        <ReasoningStep @title={{step.title}} />
      {{/if}}
    {{/each}}
  </ReasoningSteps>
</template>
```

### Controlled

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Markdown, ReasoningSteps } from 'carbon-components-ember/ai-chat';
import { Button } from 'carbon-components-ember/components';

type Step = { id: string; title: string; body?: string; open?: boolean };

const controlledSteps: Step[] = [
  {
    id: 'gather-context',
    title: 'Gather relevant context',
    body: 'Pulled customer profile data, product catalog entries, and the latest troubleshooting articles that match the request.',
  },
  {
    id: 'draft-plan',
    title: 'Draft plan',
    body: "Proposed a three-step plan that addresses the user's main objective while calling out any assumptions.",
  },
  {
    id: 'risk-check',
    title: 'Run risk checks',
    body: '- Verified we are not leaking PII.\n- Ensured rate limits are respected.\n- Confirmed tone aligns with support guidelines.',
  },
  { id: 'handoff', title: 'Ready for human review' },
];

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

const state = trackedObject<{ openIds: string[]; wrapperOpen: boolean }>({
  openIds: ['gather-context'],
  wrapperOpen: true,
});
const isOpen = (id: string) => state.openIds.includes(id);

const toggleStep = (id: string, open: boolean) => {
  state.openIds = open
    ? [...state.openIds, id]
    : state.openIds.filter((openId) => openId !== id);
  onToggle(open);
};

const openAll = () => {
  state.openIds = controlledSteps
    .filter((step) => step.body)
    .map((step) => step.id);
};

const collapseAll = () => {
  state.openIds = [];
};

const toggleWrapper = () => {
  state.wrapperOpen = !state.wrapperOpen;
};

<template>
  <div class="ai-chat-reasoning-steps-story__actions">
    <Button @kind="tertiary" @size="sm" {{on "click" openAll}}>
      Open all
    </Button>
    <Button @kind="tertiary" @size="sm" {{on "click" collapseAll}}>
      Collapse all
    </Button>
    <Button @kind="tertiary" @size="sm" {{on "click" toggleWrapper}}>
      {{if state.wrapperOpen "Hide all" "Show all"}}
    </Button>
  </div>
  <ReasoningSteps
    @open={{state.wrapperOpen}}
    @controlled={{true}}
    as |ReasoningStep|
  >
    {{#each controlledSteps as |step|}}
      {{#if step.body}}
        <ReasoningStep
          @title={{step.title}}
          @open={{isOpen step.id}}
          @onToggle={{fn toggleStep step.id}}
          data-step-id={{step.id}}
        >
          <Markdown @markdown={{step.body}} />
        </ReasoningStep>
      {{else}}
        <ReasoningStep @title={{step.title}} data-step-id={{step.id}} />
      {{/if}}
    {{/each}}
  </ReasoningSteps>
</template>
```
