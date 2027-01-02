# Reasoning steps/Toggle

A dedicated toggle button for expanding or collapsing reasoning steps. Compose it with `ReasoningSteps` when you want to manage the open state externally.

The toggle is DOM-decoupled from the panel (same as `ChainOfThoughtToggle`/`ChainOfThought`): point `@panelId` at the `ReasoningSteps`' own `id` for `aria-controls`. With `@onToggle`, `@open` is controlled; without it, a click changes the state too.

```js
import { ReasoningStepsToggle } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@open` | `boolean` | `false` | Whether the panel this toggle controls is open. |
| `@openLabelText` | `string` | `'Hide reasoning steps'` | The toggle's text while the panel is open. |
| `@closedLabelText` | `string` | `'Show reasoning steps'` | The toggle's text while the panel is closed. |
| `@panelId` | `string` |  | `aria-controls` target — typically a `ReasoningSteps`' own id. |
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
  Markdown,
  ReasoningSteps,
  ReasoningStepsToggle,
} from 'carbon-components-ember/ai-chat';

const steps = [
  {
    title: 'Gather context',
    body: 'Collected relevant conversation turns and system guidance.',
  },
  {
    title: 'Plan response',
    body: 'Outlined the answer structure before generating the final reply.',
  },
  {
    title: 'Validate output',
    body: 'Checked tone, safety, and citation coverage before sending.',
  },
];

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

const state = trackedObject({ open: true });

const toggle = (open: boolean) => {
  state.open = open;
  onToggle(open);
};

<template>
  <div class="ai-chat-reasoning-steps-toggle-story__stack">
    <ReasoningStepsToggle
      @open={{state.open}}
      @panelId="reasoning-steps-toggle-demo"
      @openLabelText="Hide reasoning steps"
      @closedLabelText="Show reasoning steps"
      @onToggle={{toggle}}
    />
    {{#if state.open}}
      <ReasoningSteps
        @open={{state.open}}
        id="reasoning-steps-toggle-demo"
        as |Step|
      >
        {{#each steps as |step|}}
          <Step @title={{step.title}}>
            <Markdown @markdown={{step.body}} />
          </Step>
        {{/each}}
      </ReasoningSteps>
    {{/if}}
  </div>
</template>
```

### Collapsed

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  ReasoningSteps,
  ReasoningStepsToggle,
} from 'carbon-components-ember/ai-chat';

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

const state = trackedObject({ open: false });

const toggle = (open: boolean) => {
  state.open = open;
  onToggle(open);
};

<template>
  <ReasoningStepsToggle
    @open={{state.open}}
    @panelId="rs-panel"
    @openLabelText="Hide reasoning steps"
    @closedLabelText="Show reasoning steps"
    @onToggle={{toggle}}
  />
  <ReasoningSteps @open={{state.open}} id="rs-panel" as |Step|>
    <Step @title="Considering the question">
      Breaking the request down into smaller parts.
    </Step>
  </ReasoningSteps>
</template>
```

### Disabled

```gts
// As in an example above: steps.

import { trackedObject } from '@ember/reactive/collections';
import {
  Markdown,
  ReasoningSteps,
  ReasoningStepsToggle,
} from 'carbon-components-ember/ai-chat';

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

const state = trackedObject({ open: true });

const toggle = (open: boolean) => {
  state.open = open;
  onToggle(open);
};

<template>
  <div class="ai-chat-reasoning-steps-toggle-story__stack">
    <ReasoningStepsToggle
      @open={{state.open}}
      @panelId="reasoning-steps-toggle-demo"
      @openLabelText="Hide reasoning steps"
      @closedLabelText="Show reasoning steps"
      @disabled={{true}}
      @onToggle={{toggle}}
    />
    {{#if state.open}}
      <ReasoningSteps
        @open={{state.open}}
        id="reasoning-steps-toggle-demo"
        as |Step|
      >
        {{#each steps as |step|}}
          <Step @title={{step.title}}>
            <Markdown @markdown={{step.body}} />
          </Step>
        {{/each}}
      </ReasoningSteps>
    {{/if}}
  </div>
</template>
```
