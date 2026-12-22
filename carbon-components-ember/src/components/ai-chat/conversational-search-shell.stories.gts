import { trackedObject } from '@ember/reactive/collections';
import { modifier } from 'ember-modifier';
import { expect, fn, userEvent, waitFor } from 'storybook/test';

import preview from '#storybook/preview.ts';
import {
  citations,
  citedAnswer,
} from '#storybook/fixtures/conversational-search.ts';
import ConversationalSearchShell, {
  insertHighlightMarkdown,
} from './conversational-search-shell.gts';
import Markdown from './markdown.gts';

import '#storybook/styles/ai-chat/conversational-search-shell.css';

import type { ConversationalSearchShellSignature } from './conversational-search-shell.gts';

// Mirrors `@carbon/ai-chat-components`' `Preview/Conversational search/Shell`
// stories (conversational-search/__stories__/conversational-search-shell.stories.js),
// as `AI Chat/Conversational search/Shell`.
//
// Parity gaps:
// - Upstream's `markdown`, `citationText`, `sourceLabel` and carousel label
//   story controls are content the stories write in their `render`, not args.
// - `applyCitationSelection` isn't ported: the shell yields a `CitationCard`
//   and a `Carousel` bound to its selection, so it never queries the DOM.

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

const meta = preview.meta({
  title: 'AI Chat/Conversational search/Shell',
  component: ConversationalSearchShell,
  parameters: {
    docs: {
      description: {
        component: `\`ConversationalSearchShell\` lays out an answer, a citations toggle and host-supplied citations.
The host controls both states: set \`@citationsOpen\` from \`@onCitationsToggle\`, and \`@selectedCitationIndex\` from \`@onCitationsSelect\`.

- The default block is the answer, such as \`Markdown\`. \`:answerError\` goes after the toggle.
- \`:citations\` yields a \`CitationCard\` that marks itself selected from \`@selectedCitationIndex\` and requests its selection, and a \`Carousel\` that shows the selected citation and requests the one a slide change picks. Each direct child of the carousel is a slide.
- \`insertHighlightMarkdown\`, which marks a citation's ranges in the answer's Markdown, and \`sortCitations\` come from \`carbon-components-ember/components/ai-chat/conversational-search-shell\`.`,
      },
    },
  },
  args: {
    citationsOpen: false,
    showCitationsToggle: true,
    citationsLabel: 'Citations',
    toggleLabel: 'Toggle citations',
    onCitationsToggle: fn(),
    onCitationsSelect: fn(),
  },
  render: renderAnswer(ANSWER),
});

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

export const Default = meta.story();

Default.test('opens the citations', async ({ canvas, args }) => {
  const button = canvas.getByRole('button', { name: 'Toggle citations' });

  await expect(button).toHaveAttribute('aria-expanded', 'false');
  await userEvent.click(button);
  await expect(args.onCitationsToggle).toHaveBeenCalledWith({ open: true });
  await expect(button).toHaveAttribute('aria-expanded', 'true');
  // The region fades in.
  await waitFor(() =>
    expect(
      canvas.getByText('Source: Carbon Design System documentation.'),
    ).toBeVisible(),
  );
});

export const Open = meta.story({ args: { citationsOpen: true } });

export const WithoutToggle = meta.story({
  args: { showCitationsToggle: false },
});

export const Highlighted = meta.story({
  args: { citationsOpen: true },
  render: renderAnswer(
    'Carbon provides ==reusable components== and ==accessibility guidance== for your application.',
  ),
});

// Upstream's `StreamingAnswerDemo`: appends eight characters every 100ms.
export const Streaming = meta.story({
  // Streams on a timer, so a screenshot catches it at any point.
  parameters: { screenshot: { disable: true } },
  render: (args: StoryArgs) => {
    const state = trackedObject({
      open: args.citationsOpen ?? false,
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

    return <template>
      <div class="ai-chat-conversational-search-shell-story__frame" {{stream}}>
        <ConversationalSearchShell
          @citationsOpen={{state.open}}
          @showCitationsToggle={{args.showCitationsToggle}}
          @onCitationsToggle={{toggle state args.onCitationsToggle}}
        >
          <:default><Markdown
              @markdown={{slice ANSWER state.length}}
              @streaming={{isStreaming state.length}}
            /></:default>
          <:citations>Source: Carbon Design System documentation.</:citations>
        </ConversationalSearchShell>
      </div>
    </template>;
  },
});

function slice(text: string, length: number) {
  return text.slice(0, length);
}

// Streaming until the whole answer is in, as upstream's demo.
function isStreaming(length: number) {
  return length < ANSWER.length;
}

export const WithCitationCards = meta.story({
  args: { citationsOpen: true },
  render: (args: StoryArgs) => {
    const state = trackedObject({
      open: args.citationsOpen ?? false,
      selected: 0,
    });

    const select = (detail: { index: number }) => {
      state.selected = detail.index;
      args.onCitationsSelect?.(detail);
    };

    const answer = (open: boolean, selected: number) =>
      insertHighlightMarkdown(citedAnswer, open ? citations[selected] : null);

    return <template>
      <div class="ai-chat-conversational-search-shell-story__frame">
        <ConversationalSearchShell
          @citationsOpen={{state.open}}
          @showCitationsToggle={{args.showCitationsToggle}}
          @citationsLabel={{args.citationsLabel}}
          @toggleLabel={{args.toggleLabel}}
          @selectedCitationIndex={{state.selected}}
          @onCitationsToggle={{toggle state args.onCitationsToggle}}
          @onCitationsSelect={{select}}
        >
          <:default><Markdown
              @markdown={{answer state.open state.selected}}
            /></:default>
          <:citations as |CitationCard Carousel|>
            <Carousel
              @previousBtnText="Previous source"
              @nextBtnText="Next source"
            >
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
    </template>;
  },
});

WithCitationCards.test(
  'selects the citation a slide change picks',
  async ({ canvasElement, args }) => {
    // The carousel starts after a short delay.
    await waitFor(() =>
      expect(canvasElement.querySelector('.carousel__view')).not.toBeNull(),
    );
    await userEvent.click(
      canvasElement.querySelector('.cds-aichat-carousel__next-btn')!,
    );
    // The carousel reports a slide change once it finishes.
    await waitFor(() =>
      expect(args.onCitationsSelect).toHaveBeenCalledWith({ index: 1 }),
    );
    await waitFor(() =>
      expect(
        canvasElement.querySelector('.cds-aichat-citation-card--selected'),
      ).toHaveTextContent('Design tokens'),
    );
  },
);
