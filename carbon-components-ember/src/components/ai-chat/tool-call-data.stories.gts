import { expect } from 'storybook/test';

import preview from '#storybook/preview.ts';
import Markdown from './markdown.gts';
import ToolCallData from './tool-call-data.gts';

import type { ToolCallDataSignature } from './tool-call-data.gts';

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

const meta = preview.meta({
  title: 'AI Chat/Chain of thought/Tool call data',
  component: ToolCallData,
  parameters: {
    docs: {
      description: {
        component:
          "A tool call's details, for the body of a `ChainOfThought` step: what it's for (`<:description>`), the tool's name, and what it was called with (`<:input>`) and returned (`<:output>`). Renders nothing inside when it has none of them.",
      },
    },
  },
  args: {
    toolName: 'kb_search',
    inputLabelText: 'Input',
    outputLabelText: 'Output',
    toolLabelText: 'Tool',
  },
});

export const Default = meta.story({
  render: (args: ToolCallDataSignature['Args']) => <template>
    <ToolCallData
      @toolName={{args.toolName}}
      @inputLabelText={{args.inputLabelText}}
      @outputLabelText={{args.outputLabelText}}
      @toolLabelText={{args.toolLabelText}}
    >
      <:description><Markdown @markdown={{description}} /></:description>
      <:input><Markdown @markdown={{request}} /></:input>
      <:output><Markdown @markdown={{response}} /></:output>
    </ToolCallData>
  </template>,
});

Default.test(
  'labels the tool, its input and its output',
  async ({ canvas }) => {
    await expect(canvas.getByText('Tool')).toBeVisible();
    await expect(canvas.getByText('kb_search')).toBeVisible();
    await expect(canvas.getByText('Input')).toBeVisible();
    await expect(canvas.getByText('Output')).toBeVisible();
    await expect(
      await canvas.findByText(
        'Searching knowledge base for password reset guidance.',
      ),
    ).toBeVisible();
  },
);
