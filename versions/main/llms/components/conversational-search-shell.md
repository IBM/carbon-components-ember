# Conversational search/Shell

`ConversationalSearchShell` lays out an answer, a citations toggle and host-supplied citations.
The host controls both states: set `@citationsOpen` from `@onCitationsToggle`, and `@selectedCitationIndex` from `@onCitationsSelect`.

- The default block is the answer, such as `Markdown`. `:answerError` goes after the toggle.
- `:citations` yields a `CitationCard` that marks itself selected from `@selectedCitationIndex` and requests its selection, and a `Carousel` that shows the selected citation and requests the one a slide change picks. Each direct child of the carousel is a slide.
- `insertHighlightMarkdown`, which marks a citation's ranges in the answer's Markdown, and `sortCitations` come from `carbon-components-ember/components/ai-chat/conversational-search-shell`.

```js
import { ConversationalSearchShell } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@citationsOpen` | `boolean` | `false` | Host-controlled visibility of the citations region. |
| `@showCitationsToggle` | `boolean` | `false` | Show the citation toggle when citations are available. |
| `@citationsLabel` | `string` | `'Citations'` | Visible text on the citation toggle. |
| `@toggleLabel` | `string` | `'Toggle citations'` | Accessible name of the citation toggle. |
| `@selectedCitationIndex` | `number` |  | Host-controlled index of the selected citation. The `CitationCard` with this `@index` is marked selected, and the yielded `Carousel` shows its slide. Leave it unset to leave cards and the carousel alone. |
| `@onCitationsToggle` | `(detail: CitationToggleEventDetail) => void` |  | Requests a citation state change; set `@citationsOpen` from `open`. |
| `@onCitationsSelect` | `(detail: CitationsSelectEventDetail) => void` |  | Requests a new selected citation when a card is focused or clicked, or the carousel changes slides; set `@selectedCitationIndex` from `index`. |

## Blocks

- default block: The answer content, such as Markdown.
- `<:answerError>`: An optional answer error, after the toggle.
- `<:citations>`: Citation content, including loading or error states. Yields a `CitationCard` that reads the selection from the shell and reports its own, and a `Carousel` that shows the selected citation and requests a selection when the slide changes. Each direct child of the carousel is a slide.
  - yields `CitationCard` (component)
  - yields `Carousel` (component)

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  ConversationalSearchShell,
  Markdown,
} from 'carbon-components-ember/ai-chat';

import type { ConversationalSearchShellSignature } from 'carbon-components-ember/components/ai-chat/conversational-search-shell';

// Mirrors `@carbon/ai-chat-components`' `Preview/Conversational search/Shell`
// stories (conversational-search/__stories__/conversational-search-shell.stories.js),
// as `AI Chat/Conversational search/Shell`.
type StoryArgs = ConversationalSearchShellSignature['Args'];

const ANSWER =
  'Carbon provides reusable components and accessibility guidance for your application.';

// Renders `answer` as the host's Markdown, following the toggle.
function renderAnswer(answer: string) {
  return (args: StoryArgs) => {
    const state = trackedObject({ open: args.citationsOpen ?? false });

    return <template>
      <div class="ai-chat-conversational-search-shell-story__frame">
        <ConversationalSearchShell
          @citationsOpen={{state.open}}
          @showCitationsToggle={{args.showCitationsToggle}}
          @citationsLabel={{args.citationsLabel}}
          @toggleLabel={{args.toggleLabel}}
          @onCitationsToggle={{toggle state args.onCitationsToggle}}
        >
          <:default><Markdown @markdown={{answer}} /></:default>
          <:citations>Source: Carbon Design System documentation.</:citations>
        </ConversationalSearchShell>
      </div>
    </template>;
  };
}

// Follows the host's state, and reports the request.
function toggle(
  state: { open: boolean },
  report: StoryArgs['onCitationsToggle'],
): NonNullable<StoryArgs['onCitationsToggle']> {
  return (detail) => {
    state.open = detail.open;
    report?.(detail);
  };
}

const args = {
  citationsOpen: false,
  showCitationsToggle: true,
  citationsLabel: 'Citations',
  toggleLabel: 'Toggle citations',
  onCitationsToggle: (...values: unknown[]) =>
    console.log('onCitationsToggle', ...values),
  onCitationsSelect: (...values: unknown[]) =>
    console.log('onCitationsSelect', ...values),
};

const Story = renderAnswer(ANSWER)(args);

<template><Story /></template>
```

### Open

```gts
// As in an example above: renderAnswer.

import { trackedObject } from '@ember/reactive/collections';
import {
  ConversationalSearchShell,
  Markdown,
} from 'carbon-components-ember/ai-chat';

import type { ConversationalSearchShellSignature } from 'carbon-components-ember/components/ai-chat/conversational-search-shell';

// Mirrors `@carbon/ai-chat-components`' `Preview/Conversational search/Shell`
// stories (conversational-search/__stories__/conversational-search-shell.stories.js),
// as `AI Chat/Conversational search/Shell`.
type StoryArgs = ConversationalSearchShellSignature['Args'];

const ANSWER =
  'Carbon provides reusable components and accessibility guidance for your application.';

// Follows the host's state, and reports the request.
function toggle(
  state: { open: boolean },
  report: StoryArgs['onCitationsToggle'],
): NonNullable<StoryArgs['onCitationsToggle']> {
  return (detail) => {
    state.open = detail.open;
    report?.(detail);
  };
}

const args = {
  citationsOpen: true,
  showCitationsToggle: true,
  citationsLabel: 'Citations',
  toggleLabel: 'Toggle citations',
  onCitationsToggle: (...values: unknown[]) =>
    console.log('onCitationsToggle', ...values),
  onCitationsSelect: (...values: unknown[]) =>
    console.log('onCitationsSelect', ...values),
};

const Story = renderAnswer(ANSWER)(args);

<template><Story /></template>
```

### Without Toggle

```gts
// As in an example above: renderAnswer.

import { trackedObject } from '@ember/reactive/collections';
import {
  ConversationalSearchShell,
  Markdown,
} from 'carbon-components-ember/ai-chat';

import type { ConversationalSearchShellSignature } from 'carbon-components-ember/components/ai-chat/conversational-search-shell';

// Mirrors `@carbon/ai-chat-components`' `Preview/Conversational search/Shell`
// stories (conversational-search/__stories__/conversational-search-shell.stories.js),
// as `AI Chat/Conversational search/Shell`.
type StoryArgs = ConversationalSearchShellSignature['Args'];

const ANSWER =
  'Carbon provides reusable components and accessibility guidance for your application.';

// Follows the host's state, and reports the request.
function toggle(
  state: { open: boolean },
  report: StoryArgs['onCitationsToggle'],
): NonNullable<StoryArgs['onCitationsToggle']> {
  return (detail) => {
    state.open = detail.open;
    report?.(detail);
  };
}

const args = {
  citationsOpen: false,
  showCitationsToggle: false,
  citationsLabel: 'Citations',
  toggleLabel: 'Toggle citations',
  onCitationsToggle: (...values: unknown[]) =>
    console.log('onCitationsToggle', ...values),
  onCitationsSelect: (...values: unknown[]) =>
    console.log('onCitationsSelect', ...values),
};

const Story = renderAnswer(ANSWER)(args);

<template><Story /></template>
```

### Highlighted

```gts
// As in an example above: renderAnswer.

import { trackedObject } from '@ember/reactive/collections';
import {
  ConversationalSearchShell,
  Markdown,
} from 'carbon-components-ember/ai-chat';

import type { ConversationalSearchShellSignature } from 'carbon-components-ember/components/ai-chat/conversational-search-shell';

// Mirrors `@carbon/ai-chat-components`' `Preview/Conversational search/Shell`
// stories (conversational-search/__stories__/conversational-search-shell.stories.js),
// as `AI Chat/Conversational search/Shell`.
type StoryArgs = ConversationalSearchShellSignature['Args'];

// Follows the host's state, and reports the request.
function toggle(
  state: { open: boolean },
  report: StoryArgs['onCitationsToggle'],
): NonNullable<StoryArgs['onCitationsToggle']> {
  return (detail) => {
    state.open = detail.open;
    report?.(detail);
  };
}

const args = {
  citationsOpen: true,
  showCitationsToggle: true,
  citationsLabel: 'Citations',
  toggleLabel: 'Toggle citations',
  onCitationsToggle: (...values: unknown[]) =>
    console.log('onCitationsToggle', ...values),
  onCitationsSelect: (...values: unknown[]) =>
    console.log('onCitationsSelect', ...values),
};

const Story = renderAnswer(
  'Carbon provides ==reusable components== and ==accessibility guidance== for your application.',
)(args);

<template><Story /></template>
```

### Streaming

```gts
import { trackedObject } from '@ember/reactive/collections';
import { modifier } from 'ember-modifier';
import {
  ConversationalSearchShell,
  Markdown,
} from 'carbon-components-ember/ai-chat';

import type { ConversationalSearchShellSignature } from 'carbon-components-ember/components/ai-chat/conversational-search-shell';

// Mirrors `@carbon/ai-chat-components`' `Preview/Conversational search/Shell`
// stories (conversational-search/__stories__/conversational-search-shell.stories.js),
// as `AI Chat/Conversational search/Shell`.
type StoryArgs = ConversationalSearchShellSignature['Args'];

const ANSWER =
  'Carbon provides reusable components and accessibility guidance for your application.';

// Follows the host's state, and reports the request.
function toggle(
  state: { open: boolean },
  report: StoryArgs['onCitationsToggle'],
): NonNullable<StoryArgs['onCitationsToggle']> {
  return (detail) => {
    state.open = detail.open;
    report?.(detail);
  };
}

function slice(text: string, length: number) {
  return text.slice(0, length);
}

function isStreaming(length: number) {
  return length < ANSWER.length;
}

const onCitationsToggle = (...values: unknown[]) =>
  console.log('onCitationsToggle', ...values);

const state = trackedObject({
  open: false,
  length: 0,
});

const stream = modifier(() => {
  const interval = setInterval(() => {
    state.length = Math.min(state.length + 8, ANSWER.length);

    if (state.length === ANSWER.length) {
      clearInterval(interval);
    }
  }, 100);

  return () => clearInterval(interval);
});

<template>
  <div class="ai-chat-conversational-search-shell-story__frame" {{stream}}>
    <ConversationalSearchShell
      @citationsOpen={{state.open}}
      @showCitationsToggle={{true}}
      @onCitationsToggle={{toggle state onCitationsToggle}}
    >
      <:default><Markdown
          @markdown={{slice ANSWER state.length}}
          @streaming={{isStreaming state.length}}
        /></:default>
      <:citations>Source: Carbon Design System documentation.</:citations>
    </ConversationalSearchShell>
  </div>
</template>
```

### With Citation Cards

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  ConversationalSearchShell,
  Markdown,
  insertHighlightMarkdown,
} from 'carbon-components-ember/ai-chat';
import { citations, citedAnswer } from '../fixtures/conversational-search.ts';

import type { ConversationalSearchShellSignature } from 'carbon-components-ember/components/ai-chat/conversational-search-shell';

// Mirrors `@carbon/ai-chat-components`' `Preview/Conversational search/Shell`
// stories (conversational-search/__stories__/conversational-search-shell.stories.js),
// as `AI Chat/Conversational search/Shell`.
type StoryArgs = ConversationalSearchShellSignature['Args'];

// Follows the host's state, and reports the request.
function toggle(
  state: { open: boolean },
  report: StoryArgs['onCitationsToggle'],
): NonNullable<StoryArgs['onCitationsToggle']> {
  return (detail) => {
    state.open = detail.open;
    report?.(detail);
  };
}

const onCitationsToggle = (...values: unknown[]) =>
  console.log('onCitationsToggle', ...values);
const onCitationsSelect = (...values: unknown[]) =>
  console.log('onCitationsSelect', ...values);

const state = trackedObject({
  open: true,
  selected: 0,
});

const select = (detail: { index: number }) => {
  state.selected = detail.index;
  onCitationsSelect?.(detail);
};

const answer = (open: boolean, selected: number) =>
  insertHighlightMarkdown(citedAnswer, open ? citations[selected] : null);

<template>
  <div class="ai-chat-conversational-search-shell-story__frame">
    <ConversationalSearchShell
      @citationsOpen={{state.open}}
      @showCitationsToggle={{true}}
      @citationsLabel="Citations"
      @toggleLabel="Toggle citations"
      @selectedCitationIndex={{state.selected}}
      @onCitationsToggle={{toggle state onCitationsToggle}}
      @onCitationsSelect={{select}}
    >
      <:default><Markdown
          @markdown={{answer state.open state.selected}}
        /></:default>
      <:citations as |CitationCard Carousel|>
        <Carousel @previousBtnText="Previous source" @nextBtnText="Next source">
          {{#each citations as |citation index|}}
            <CitationCard
              @index={{index}}
              @url={{citation.url}}
              @sourceLabel={{if citation.url undefined "View source"}}
            >
              <:title><div>{{citation.title}}</div></:title>
              <:body><div>{{citation.text}}</div></:body>
            </CitationCard>
          {{/each}}
        </Carousel>
      </:citations>
    </ConversationalSearchShell>
  </div>
</template>

// app/fixtures/conversational-search.ts
import type { CitationWithRanges } from 'carbon-components-ember/components/ai-chat/conversational-search-shell';

export const citedAnswer =
  'Carbon provides reusable components, design tokens, and accessibility guidance for building consistent products.';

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
