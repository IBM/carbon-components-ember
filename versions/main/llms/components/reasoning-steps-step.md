# Reasoning steps/Step

Represents a single entry within the reasoning steps timeline. Supports controlled or uncontrolled open state when paired with `ReasoningSteps`, which yields it. The arguments listed are `ReasoningSteps`'; the step's are the ones its stories pass.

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

const body =
  'Validated supporting documents, captured relevant citations, and noted confidence levels before drafting a response.';

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

<template>
  <ReasoningSteps @open={{true}} @controlled={{false}} as |Step|>
    <Step
      @title="Review retrieved context"
      @open={{true}}
      @onToggle={{onToggle}}
    >
      <Markdown @markdown={{body}} />
    </Step>
    <Step @title="Awaiting attachments" />
  </ReasoningSteps>
</template>
```

### Static

```gts
import { ReasoningSteps } from 'carbon-components-ember/ai-chat';

<template>
  <ReasoningSteps @open={{true}} as |Step|>
    <Step @title="Context missing" />
  </ReasoningSteps>
</template>
```
