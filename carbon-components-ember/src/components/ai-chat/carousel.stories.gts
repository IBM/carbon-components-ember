import { trackedObject } from '@ember/reactive/collections';
import { expect, fn, waitFor } from 'storybook/test';

import preview from '#storybook/preview.ts';
import Button from '../button.gts';
import Card from './card.gts';
import Carousel from './carousel.gts';

import '#storybook/styles/ai-chat/carousel.css';

import type { CarouselResponse } from '@carbon/utilities/carousel';
import type { CarouselSignature } from './carousel.gts';

// Mirrors `@carbon/ai-chat-components`' `Components/Carousel` stories
// (carousel/__stories__/carousel.stories.js): eight `Card`s as views.
// Upstream slots them through one wrapper `<div>`; here every card is a
// direct child of the default block, which is what makes each a view.

const CARDS = Array.from({ length: 8 }, (_, index) => `Card ${index + 1}`);

const meta = preview.meta({
  title: 'AI Chat/Carousel',
  component: Carousel,
  parameters: {
    docs: {
      description: {
        component: `\`Carousel\` is a view-stack carousel for
[Carbon AI Chat](https://github.com/carbon-design-system/carbon-ai-chat).
Each direct child passed to its default block becomes one view, also when it's
added, removed or moved later. Unlike the
rest of this addon's AI Chat components, navigation, the change event and the
\`N / M\` index readout aren't reimplemented here — they delegate directly to
\`@carbon/utilities\`'s \`initCarousel\`, the same view-stack engine upstream
itself uses.`,
      },
    },
  },
  args: {
    nextBtnText: 'Next',
    previousBtnText: 'Previous',
    onChange: fn(),
  },
  render: (args: CarouselSignature['Args']) => <template>
    <Carousel
      @nextBtnText={{args.nextBtnText}}
      @previousBtnText={{args.previousBtnText}}
      @onChange={{args.onChange}}
    >
      {{#each CARDS as |card|}}
        <Card>
          <:body><div
              class="ai-chat-carousel-story__padded"
            >{{card}}</div></:body>
        </Card>
      {{/each}}
    </Carousel>
  </template>,
});

export const Default = meta.story();

Default.test(
  'moves to the next view',
  async ({ canvasElement, userEvent, args }) => {
    await waitFor(() => expect(args.onChange).toHaveBeenCalled());
    // The buttons have no accessible name (see the a11y todo).
    await userEvent.click(
      canvasElement.querySelector('.cds-aichat-carousel__next-btn')!,
    );
    await waitFor(() =>
      expect(args.onChange).toHaveBeenLastCalledWith(
        expect.objectContaining({ currentIndex: 1, totalViews: 8 }),
      ),
    );
  },
);

export const ReactingToViewChanges = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          "`@onChange` is called with `initCarousel`'s response object whenever the active view finishes transitioning, and once for the first view when the carousel starts (when it shows, if it mounts hidden).",
      },
    },
  },
  render: (args: CarouselSignature['Args']) => {
    const state = trackedObject({ lastChange: 'none yet' });

    const onChange = (data: CarouselResponse) => {
      state.lastChange = `view ${data.currentIndex + 1} of ${data.totalViews}`;
      args.onChange?.(data);
    };

    return <template>
      <p>Last change: {{state.lastChange}}</p>
      <Carousel
        @previousBtnText={{args.previousBtnText}}
        @nextBtnText={{args.nextBtnText}}
        @onChange={{onChange}}
      >
        <div>View 1</div>
        <div>View 2</div>
      </Carousel>
    </template>;
  },
});

ReactingToViewChanges.test(
  'reports the active view',
  async ({ canvas, canvasElement, userEvent }) => {
    await expect(
      await canvas.findByText('Last change: view 1 of 2'),
    ).toBeVisible();
    await userEvent.click(
      canvasElement.querySelector('.cds-aichat-carousel__next-btn')!,
    );
    await expect(
      await canvas.findByText('Last change: view 2 of 2'),
    ).toBeVisible();
  },
);

export const ViewsArrivingLater = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'Views can be added, removed and moved after the carousel starts, as when sources stream in. The view shown stays shown.',
      },
    },
  },
  render: (args: CarouselSignature['Args']) => {
    const views = trackedObject({ list: ['View 1', 'View 2'] });

    const addView = () => {
      views.list = [...views.list, `View ${views.list.length + 1}`];
    };

    return <template>
      <Button
        @kind="tertiary"
        @size="sm"
        class="ai-chat-carousel-story__add"
        {{on "click" addView}}
      >
        Add a view
      </Button>
      <Carousel
        @previousBtnText={{args.previousBtnText}}
        @nextBtnText={{args.nextBtnText}}
        @onChange={{args.onChange}}
      >
        {{#each views.list as |label|}}
          <div class="ai-chat-carousel-story__padded">{{label}}</div>
        {{/each}}
      </Carousel>
    </template>;
  },
});

ViewsArrivingLater.test(
  'counts a view added after it starts',
  async ({ canvas, canvasElement, userEvent, args }) => {
    await waitFor(() => expect(args.onChange).toHaveBeenCalled());
    await userEvent.click(canvas.getByRole('button', { name: 'Add a view' }));
    await waitFor(() =>
      expect(
        canvasElement.querySelector('.cds-aichat-carousel__indicator'),
      ).toHaveTextContent('1 / 3'),
    );
  },
);
