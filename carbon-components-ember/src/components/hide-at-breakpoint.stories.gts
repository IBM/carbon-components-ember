import { expect } from 'storybook/test';

import preview from '#storybook/preview.ts';
import { minWidth } from '../utils/media-query.ts';
import '#storybook/styles/hide-at-breakpoint.scss';

import type { BreakpointName } from '@carbon/layout';

const BREAKPOINTS: BreakpointName[] = ['sm', 'md', 'lg', 'xlg', 'max'];

const meta = preview.meta({
  title: 'Helpers/HideAtBreakpoint',
  parameters: {
    docs: {
      description: {
        component:
          "Carbon's `hide-at-*` Sass mixins hide an element at one breakpoint: `hide-at-md` hides it from the md breakpoint until lg, and `hide-at-max` from max up. There's no component: `@use '@carbon/styles/scss/utilities/hide-at-breakpoint' as *;` in your app's Sass and include one, as this page's stylesheet does. Resize the preview to see each box hide at its breakpoint.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/hide-at-breakpoint.stories.gts)",
      },
    },
  },
});

export const HideAtBreakpoint = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'Each box includes the `hide-at-*` mixin for one breakpoint, so it disappears at that breakpoint and shows at the others. Resize the preview to see them change.',
      },
    },
  },
  render: () => <template>
    <div class="hide-at-breakpoint-story__sm">
      <code>@include hide-at-sm</code>
      <br />
      <br />
      Only hidden on sm breakpoint
    </div>
    <div class="hide-at-breakpoint-story__md">
      <code>@include hide-at-md</code>
      <br />
      <br />
      Only hidden on md breakpoint
    </div>
    <div class="hide-at-breakpoint-story__lg">
      <code>@include hide-at-lg</code>
      <br />
      <br />
      Only hidden on lg breakpoint
    </div>
    <div class="hide-at-breakpoint-story__xlg">
      <code>@include hide-at-xlg</code>
      <br />
      <br />
      Only hidden on xlg breakpoint
    </div>
    <div class="hide-at-breakpoint-story__max">
      <code>@include hide-at-max</code>
      <br />
      <br />
      Only hidden on max breakpoint
    </div>
  </template>,
});

HideAtBreakpoint.test(
  "hides only the box for the page's breakpoint",
  async ({ canvasElement }) => {
    // Each box hides from its breakpoint until the next one.
    const current = BREAKPOINTS.filter(
      (breakpoint) => window.matchMedia(minWidth(breakpoint)).matches,
    ).at(-1);
    const hidden = [
      ...canvasElement.querySelectorAll(
        '[class^="hide-at-breakpoint-story__"]',
      ),
    ]
      .filter((box) => getComputedStyle(box).display === 'none')
      .map((box) => box.className);

    await expect(hidden).toEqual(
      current ? [`hide-at-breakpoint-story__${current}`] : [],
    );
  },
);
