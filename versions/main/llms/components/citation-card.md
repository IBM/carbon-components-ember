# Conversational search/Citation card

`CitationCard` shows one source for a conversational search answer.
Take it from the `citations` block of `ConversationalSearchShell`, which marks the selected card and hears its selection.

The card picks its variant from what you give it:

- With `@url`, it is a link that opens in a new tab. Focusing or clicking it calls `@onSelect`.
- With `@expandable`, or when its text doesn't fit in five lines, it is a button. Clicking it calls `@onExpand`, then `@onSelect`.
- Otherwise it is static and not focusable.

A card with a `@url` is never expandable. Pass only URLs you've validated. Use block elements in both blocks, because the card can't measure inline ones, and keep links and buttons out of `body`, because the card's click target covers it.

```js
import { CitationCard } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@index` | `number` | `0` | The card's position in the host's list of citations. Callbacks report it. |
| `@url` | `string` |  | The source URL. With it, the card opens the URL in a new tab. Pass only URLs you've validated. |
| `@expandable` | `boolean` | `false` | Makes the card a button even when its text fits. Set it when the host has more of the source to show. |
| `@sourceLabel` | `string` |  | Footer text. A link card defaults to the URL's hostname. An expandable card shows no text without it. |
| `@selected` | `boolean` | `false` | Whether this is the selected citation. Set by the shell's `selectedCitationIndex` unless you pass it. |
| `@onSelect` | `(detail: CitationCardEventDetail) => void` |  | Called when the link or button gets focus or is clicked. |
| `@onExpand` | `(detail: CitationCardEventDetail) => void` |  | Called when an expandable card is clicked, before `@onSelect`. |
| `@shell` | `CitationCardHost` |  | The shell that yielded the card; it marks the selected card and hears its selection. |

## Blocks

- `<:title>`: The source title. Use a block element, such as a `div`.
- `<:body>`: The cited text, clamped to five lines. Use a block element, such as a `div`. Keep links and buttons out of it, because the card's click target covers it.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { CitationCard } from 'carbon-components-ember/ai-chat';
import { citations } from '../fixtures/conversational-search.ts';

const [linked, long, short] = citations as [
  (typeof citations)[0],
  (typeof citations)[0],
  (typeof citations)[0],
];

const url = linked.url;
const onSelect = (...values: unknown[]) => console.log('onSelect', ...values);
const onExpand = (...values: unknown[]) => console.log('onExpand', ...values);

<template>
  <div class="ai-chat-citation-card-story__frame">
    <CitationCard
      @index={{0}}
      @url={{url}}
      @expandable={{false}}
      @selected={{false}}
      @onSelect={{onSelect}}
      @onExpand={{onExpand}}
    >
      <:title><div>{{linked.title}}</div></:title>
      <:body><div>{{linked.text}}</div></:body>
    </CitationCard>
  </div>
</template>

// app/fixtures/conversational-search.ts
import type { CitationWithRanges } from 'carbon-components-ember/components/ai-chat/conversational-search-shell';

export interface StoryCitation extends CitationWithRanges {
  title: string;
  text: string;
  url?: string;
}

// Ranges index into `citedAnswer`.
export const citations: StoryCitation[] = [
  {
    title: 'Carbon components',
    text: 'Carbon offers a library of reusable components built to the design system.',
    url: 'https://carbondesignsystem.com/components/overview/components/',
    ranges: [{ start: 16, end: 35 }],
  },
  {
    title: 'Design tokens',
    text: 'Tokens store the color, type, and spacing values that every Carbon component uses. Change a token, and every component that reads it follows. Themes swap token values so the same components render in light and dark modes without code changes. Use tokens instead of hard-coded values to keep your product in step with Carbon.',
    ranges: [{ start: 37, end: 50 }],
  },
  {
    title: 'Accessibility',
    text: 'Carbon components meet WCAG 2.1 AA.',
    ranges: [{ start: 56, end: 78 }],
  },
];
```

### Expandable

```gts
// As in an example above: app/fixtures/conversational-search.ts.

import { CitationCard } from 'carbon-components-ember/ai-chat';
import { citations } from '../fixtures/conversational-search.ts';

const [linked, long, short] = citations as [
  (typeof citations)[0],
  (typeof citations)[0],
  (typeof citations)[0],
];

const onSelect = (...values: unknown[]) => console.log('onSelect', ...values);
const onExpand = (...values: unknown[]) => console.log('onExpand', ...values);

<template>
  <div class="ai-chat-citation-card-story__frame">
    <CitationCard
      @index={{0}}
      @expandable={{true}}
      @sourceLabel="View source"
      @onSelect={{onSelect}}
      @onExpand={{onExpand}}
    >
      <:title><div>{{short.title}}</div></:title>
      <:body><div>{{short.text}}</div></:body>
    </CitationCard>
  </div>
</template>
```

### Plain

```gts
// As in an example above: app/fixtures/conversational-search.ts.

import { CitationCard } from 'carbon-components-ember/ai-chat';
import { citations } from '../fixtures/conversational-search.ts';

const [linked, long, short] = citations as [
  (typeof citations)[0],
  (typeof citations)[0],
  (typeof citations)[0],
];

const onSelect = (...values: unknown[]) => console.log('onSelect', ...values);
const onExpand = (...values: unknown[]) => console.log('onExpand', ...values);

<template>
  <div class="ai-chat-citation-card-story__frame">
    <CitationCard
      @index={{0}}
      @expandable={{false}}
      @sourceLabel="View source"
      @onSelect={{onSelect}}
      @onExpand={{onExpand}}
    >
      <:title><div>{{short.title}}</div></:title>
      <:body><div>{{short.text}}</div></:body>
    </CitationCard>
  </div>
</template>
```

### Overflowing

```gts
// As in an example above: app/fixtures/conversational-search.ts.

import { CitationCard } from 'carbon-components-ember/ai-chat';
import { citations } from '../fixtures/conversational-search.ts';

const [linked, long, short] = citations as [
  (typeof citations)[0],
  (typeof citations)[0],
  (typeof citations)[0],
];

const onSelect = (...values: unknown[]) => console.log('onSelect', ...values);
const onExpand = (...values: unknown[]) => console.log('onExpand', ...values);

<template>
  <div class="ai-chat-citation-card-story__frame">
    <CitationCard
      @index={{0}}
      @sourceLabel="View source"
      @onSelect={{onSelect}}
      @onExpand={{onExpand}}
    >
      <:title><div>{{long.title}}</div></:title>
      <:body><div>{{long.text}}</div></:body>
    </CitationCard>
  </div>
</template>
```

### Markdown Body

```gts
// As in an example above: citations.

import { CitationCard, Markdown } from 'carbon-components-ember/ai-chat';
import { citations, markdownBody } from '../fixtures/conversational-search.ts';

const [linked, long, short] = citations as [
  (typeof citations)[0],
  (typeof citations)[0],
  (typeof citations)[0],
];

const onSelect = (...values: unknown[]) => console.log('onSelect', ...values);
const onExpand = (...values: unknown[]) => console.log('onExpand', ...values);

<template>
  <div class="ai-chat-citation-card-story__frame">
    <CitationCard
      @index={{0}}
      @expandable={{true}}
      @sourceLabel="View source"
      @onSelect={{onSelect}}
      @onExpand={{onExpand}}
    >
      <:title><div>{{long.title}}</div></:title>
      <:body><Markdown @markdown={{markdownBody}} /></:body>
    </CitationCard>
  </div>
</template>

// app/fixtures/conversational-search.ts
import type { CitationWithRanges } from 'carbon-components-ember/components/ai-chat/conversational-search-shell';

export interface StoryCitation extends CitationWithRanges {
  title: string;
  text: string;
  url?: string;
}

export const markdownBody =
  'Tokens store **color**, **type**, and **spacing** values.\n\n- Themes swap token values.\n- Components read tokens.';
```
