import { expect, fn, userEvent } from 'storybook/test';

import preview from '#storybook/preview.ts';
import {
  citations,
  markdownBody,
} from '#storybook/fixtures/conversational-search.ts';
import CitationCard from './citation-card.gts';
import Markdown from './markdown.gts';

import '#storybook/styles/ai-chat/citation-card.css';

import type { CitationCardSignature } from './citation-card.gts';

// Mirrors `@carbon/ai-chat-components`' `Preview/Conversational search/Citation
// card` stories (conversational-search/__stories__/citation-card.stories.js),
// as `AI Chat/Conversational search/Citation card`.
//
// Parity gaps:
// - Upstream's `title` and `body` story controls are the text of the slots;
//   here they're the `title` and `body` blocks, written in each story's
//   `render`.

type StoryArgs = CitationCardSignature['Args'];

const [linked, long, short] = citations as [
  (typeof citations)[0],
  (typeof citations)[0],
  (typeof citations)[0],
];

const meta = preview.meta({
  title: 'AI Chat/Conversational search/Citation card',
  component: CitationCard,
  parameters: {
    docs: {
      description: {
        component: `\`CitationCard\` shows one source for a conversational search answer.
Take it from the \`citations\` block of \`ConversationalSearchShell\`, which marks the selected card and hears its selection.

The card picks its variant from what you give it:

- With \`@url\`, it is a link that opens in a new tab. Focusing or clicking it calls \`@onSelect\`.
- With \`@expandable\`, or when its text doesn't fit in five lines, it is a button. Clicking it calls \`@onExpand\`, then \`@onSelect\`.
- Otherwise it is static and not focusable.

A card with a \`@url\` is never expandable. Pass only URLs you've validated. Use block elements in both blocks, because the card can't measure inline ones, and keep links and buttons out of \`body\`, because the card's click target covers it.`,
      },
    },
  },
  args: {
    index: 0,
    url: linked.url,
    expandable: false,
    selected: false,
    onSelect: fn(),
    onExpand: fn(),
  },
  render: (args: StoryArgs) => <template>
    <div class="ai-chat-citation-card-story__frame">
      <CitationCard
        @index={{args.index}}
        @url={{args.url}}
        @expandable={{args.expandable}}
        @sourceLabel={{args.sourceLabel}}
        @selected={{args.selected}}
        @onSelect={{args.onSelect}}
        @onExpand={{args.onExpand}}
      >
        <:title><div>{{linked.title}}</div></:title>
        <:body><div>{{linked.text}}</div></:body>
      </CitationCard>
    </div>
  </template>,
});

export const Default = meta.story();

Default.test('is a link that opens in a new tab', async ({ canvas }) => {
  const link = canvas.getByRole('link', { name: linked.title });

  await expect(link).toHaveAttribute('target', '_blank');
  await expect(canvas.getByText('carbondesignsystem.com')).toBeVisible();
});

export const Expandable = meta.story({
  args: { url: undefined, expandable: true, sourceLabel: 'View source' },
  render: (args: StoryArgs) => <template>
    <div class="ai-chat-citation-card-story__frame">
      <CitationCard
        @index={{args.index}}
        @expandable={{args.expandable}}
        @sourceLabel={{args.sourceLabel}}
        @onSelect={{args.onSelect}}
        @onExpand={{args.onExpand}}
      >
        <:title><div>{{short.title}}</div></:title>
        <:body><div>{{short.text}}</div></:body>
      </CitationCard>
    </div>
  </template>,
});

Expandable.test('expands, then selects', async ({ canvas, args }) => {
  await userEvent.click(canvas.getByRole('button', { name: short.title }));
  await expect(args.onExpand).toHaveBeenCalledWith({ index: 0 });
  await expect(args.onSelect).toHaveBeenCalledWith({ index: 0 });
});

export const Plain = meta.story({
  args: { url: undefined, sourceLabel: 'View source' },
  render: Expandable.input.render,
});

Plain.test('stays static', async ({ canvas }) => {
  await expect(canvas.queryByRole('button')).toBeNull();
  await expect(canvas.queryByRole('link')).toBeNull();
});

export const Overflowing = meta.story({
  args: { url: undefined, sourceLabel: 'View source' },
  render: (args: StoryArgs) => <template>
    <div class="ai-chat-citation-card-story__frame">
      <CitationCard
        @index={{args.index}}
        @sourceLabel={{args.sourceLabel}}
        @onSelect={{args.onSelect}}
        @onExpand={{args.onExpand}}
      >
        <:title><div>{{long.title}}</div></:title>
        <:body><div>{{long.text}}</div></:body>
      </CitationCard>
    </div>
  </template>,
});

Overflowing.test(
  'text that does not fit makes it a button',
  async ({ canvas }) => {
    await expect(
      await canvas.findByRole('button', { name: long.title }),
    ).toBeVisible();
  },
);

export const MarkdownBody = meta.story({
  args: { url: undefined, expandable: true, sourceLabel: 'View source' },
  render: (args: StoryArgs) => <template>
    <div class="ai-chat-citation-card-story__frame">
      <CitationCard
        @index={{args.index}}
        @expandable={{args.expandable}}
        @sourceLabel={{args.sourceLabel}}
        @onSelect={{args.onSelect}}
        @onExpand={{args.onExpand}}
      >
        <:title><div>{{long.title}}</div></:title>
        <:body><Markdown @markdown={{markdownBody}} /></:body>
      </CitationCard>
    </div>
  </template>,
});
