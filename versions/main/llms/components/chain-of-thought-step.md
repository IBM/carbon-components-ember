# Chain of thought/Step

One step of a `ChainOfThought`, the component it yields: a numbered title with a status icon, and a body that opens and closes. A step with no body has a static title. Supports controlled or uncontrolled open state. The arguments listed are `ChainOfThought`'s; the step's are the ones its stories pass.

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
import {
  ChainOfThought,
  Markdown,
  ToolCallData,
} from 'carbon-components-ember/ai-chat';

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

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

<template>
  <ChainOfThought @open={{true}} @controlled={{false}} as |CotStep|>
    <CotStep
      @title="Check recent incidents"
      @status="success"
      @open={{true}}
      @statusSucceededLabelText="Succeeded"
      @statusFailedLabelText="Failed"
      @statusProcessingLabelText="Processing"
      @stepNumber={{1}}
      @onToggle={{onToggle}}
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
</template>
```

### Static

A step with no body content renders a static, non-clickable header instead of a disclosure button.

```gts
import { ChainOfThought } from 'carbon-components-ember/ai-chat';

<template>
  <ChainOfThought @open={{true}} as |CotStep|>
    <CotStep @title="Plan remediation" @status="success" @stepNumber={{1}} />
  </ChainOfThought>
</template>
```
