import { expect, fn as spy } from 'storybook/test';

import preview from '#storybook/preview.ts';
import PaginationNav from './pagination-nav.gts';

import '#storybook/styles/pagination-nav.css';

import type { PaginationNavSignature } from './pagination-nav.gts';

// Mirrors Carbon React's PaginationNav story.

const meta = preview.type<{ args: PaginationNavSignature['Args'] }>().meta({
  title: 'Components/PaginationNav',
  component: PaginationNav,
  parameters: {
    docs: {
      description: {
        component:
          "Page links with previous and next buttons, and a select for the pages between them. `@page` is the index of the current page, starting at 0, and `@onChange` gets the index of the page the user goes to. `@itemsShown` is how many links show (at least 4), and `@disableOverflow` leaves the hidden pages out of the select, for a large `@totalItems`. `@translateWithId` translates the strings, with Carbon React's message ids.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/pagination-nav.gts)",
      },
    },
  },
  args: {
    size: 'lg',
    loop: false,
    itemsShown: 10,
    page: 0,
    totalItems: 25,
    disableOverflow: false,
    onChange: spy(),
  },
  argTypes: {
    size: { control: 'select', options: ['sm', 'md', 'lg'] },
    loop: { control: 'boolean' },
    itemsShown: { control: 'number' },
    page: { control: 'number' },
    totalItems: { control: 'number' },
    disableOverflow: { control: 'boolean' },
    tooltipAlignment: {
      control: 'select',
      options: ['start', 'center', 'end'],
    },
    tooltipPosition: {
      control: 'select',
      options: ['top', 'right', 'bottom', 'left'],
    },
    translateWithId: { control: false },
  },
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`@page` is the index of the current page, starting at 0, and `@totalItems` is how many pages there are. `@onChange` receives the index of the page the user goes to.',
      },
    },
  },
  render: (args: PaginationNavSignature['Args']) => <template>
    <div class="pagination-nav-story__frame">
      <PaginationNav
        @disableOverflow={{args.disableOverflow}}
        @itemsShown={{args.itemsShown}}
        @loop={{args.loop}}
        @onChange={{args.onChange}}
        @page={{args.page}}
        @size={{args.size}}
        @tooltipAlignment={{args.tooltipAlignment}}
        @tooltipPosition={{args.tooltipPosition}}
        @totalItems={{args.totalItems}}
        aria-label="Pagination"
      />
    </div>
  </template>,
});

Default.test(
  'goes to the page that is clicked',
  async ({ canvas, userEvent, args }) => {
    await userEvent.click(canvas.getByText('4'));
    await expect(args.onChange).toHaveBeenCalledWith(3);
    await expect(canvas.getByText('4').closest('button')).toHaveAttribute(
      'aria-current',
      'page',
    );
  },
);
