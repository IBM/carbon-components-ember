import { expect } from 'storybook/test';

import preview from '#storybook/preview.ts';
import {
  chipContent,
  customNodeContent,
  textContent,
  tileChip,
} from '#storybook/fixtures/user-message-content.ts';
import Tile from '../tile.gts';
import UserMessageContent from './user-message-content.gts';

import '#storybook/styles/ai-chat/user-message-content.css';

// Mirrors `@carbon/ai-chat-components`' `user-message-content.stories.js`
// (`Preview/Message item shell/User message content`: Default, WithChip,
// WithCustomNode). Upstream's `carbonTheme` arg isn't ported: the Storybook
// toolbar's theme switcher applies Carbon's theme classes instead.
//
// Parity gaps:
// - `TypeSendView` (type a message with a mention, send it, see the document
//   rendered) isn't ported: `PromptLine` reports plain text, not the
//   editor's document with its chips.
// - Upstream's `slotPrefix` arg isn't ported: the `node` block receives the
//   node's `path` instead of a named slot.

const meta = preview.meta({
  title: 'AI Chat/Message item shell/User message content',
  component: UserMessageContent,
  parameters: {
    docs: {
      description: {
        component:
          "`UserMessageContent` renders a sent user message, which may include text, chips and host-owned custom nodes. It fills the default block of a `MessageItemShell`. A document with only text renders through `Markdown`; one with chips or custom nodes renders each paragraph inline, so text and chips share one wrapping line. A `mention` or `command` node shows a chip, and any other node shows its `label` or `value` attribute, until the `node` block takes it over: it gets the node's `path`, `type` and `attrs`, and a `Default` component for its fallback. HTML in the text shows as escaped source.",
      },
    },
  },
  render: (args) => <template>
    <div class="ai-chat-user-message-content-story__frame">
      <UserMessageContent @content={{args.content}} />
    </div>
  </template>,
});

// Text and markdown only.
export const Default = meta.story({
  args: { content: textContent },
});

Default.test('renders the markdown', async ({ canvas }) => {
  await expect(canvas.getByText('review').tagName).toBe('STRONG');
});

// A mention node shows a chip until the `node` block takes it over.
export const WithChip = meta.story({
  args: { content: chipContent },
});

WithChip.test('shows the chip inline', async ({ canvasElement }) => {
  await expect(
    canvasElement.querySelector('p .cds-aichat--token'),
  ).toHaveTextContent('Jane Smith');
});

// Renders a Carbon tile for a custom block node. An inline node sits in a
// paragraph, so its content must be phrasing content.
export const WithCustomNode = meta.story({
  args: { content: customNodeContent },
  render: (args) => <template>
    <div class="ai-chat-user-message-content-story__frame">
      <UserMessageContent @content={{args.content}}>
        <:node as |node|>
          {{#if (eq node.path "1")}}
            <Tile class="ai-chat-user-message-content-story__tile">
              <strong>{{tileChip.label}}</strong>
              <span>{{tileChip.description}}</span>
            </Tile>
          {{else}}
            <node.Default />
          {{/if}}
        </:node>
      </UserMessageContent>
    </div>
  </template>,
});

WithCustomNode.test('renders the host content', async ({ canvas }) => {
  await expect(canvas.getByText(tileChip.label)).toBeVisible();
});
