# Chain of thought/Tool call data

A tool call's details, for the body of a `ChainOfThought` step: what it's for (`<:description>`), the tool's name, and what it was called with (`<:input>`) and returned (`<:output>`). Renders nothing inside when it has none of them.

```js
import { ToolCallData } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@toolName` | `string` |  | Plain text name of the tool. |
| `@inputLabelText` | `string` | `'Input'` | Labels the step's input. |
| `@outputLabelText` | `string` | `'Output'` | Labels the step's output. |
| `@toolLabelText` | `string` | `'Tool'` | Labels the tool's name. |

## Blocks

- `<:description>`: What the tool call is for.
- `<:input>`: What the tool was called with.
- `<:output>`: What the tool returned.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { Markdown, ToolCallData } from 'carbon-components-ember/ai-chat';

// Mirrors `@carbon/ai-chat-components`' `Components/Chain of thought/Tool
// call data` stories (chain-of-thought/__stories__/tool-call-data.stories.js).
const description = 'Searching knowledge base for password reset guidance.';

const request = `\`\`\`bash
curl -X POST https://api.internal/v1/search \\
  -H "Authorization: Bearer ****" \\
  -d '{ "query": "reset password policy", "limit": 5 }'
\`\`\``;

const response = `\`\`\`json
{
  "results": [
    { "title": "Password reset policy", "id": "DOC-101" },
    { "title": "SAML reset flow", "id": "DOC-103" }
  ]
}
\`\`\``;

<template>
  <ToolCallData
    @toolName="kb_search"
    @inputLabelText="Input"
    @outputLabelText="Output"
    @toolLabelText="Tool"
  >
    <:description><Markdown @markdown={{description}} /></:description>
    <:input><Markdown @markdown={{request}} /></:input>
    <:output><Markdown @markdown={{response}} /></:output>
  </ToolCallData>
</template>
```
