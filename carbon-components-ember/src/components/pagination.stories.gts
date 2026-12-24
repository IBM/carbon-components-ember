import { RenderStory } from 'ember-storybook';
import style from 'ember-style-modifier';
import { expect, fn as spy, userEvent, waitFor } from 'storybook/test';

import preview from '#storybook/preview.ts';
import NumberInput from './number-input.gts';
import Pagination from './pagination.gts';

import '#storybook/styles/pagination.css';

import type { NumberInputChange } from './number-input.gts';
import type { PaginationSignature } from './pagination.gts';

// Parity gaps with Carbon React's Pagination stories:
// - `onChange`'s `ref` (the other navigation button, to focus) isn't passed:
//   the component moves focus itself.

// As wide as the page number, as Carbon React's story sizes it.
const pageInputSize = (page: number) => ({
  'inline-size': `calc(${String(page).length + 2}ch + 1rem)`,
});

const setPage = (
  onSetPage: (page: number | string) => void,
  _event: Event,
  { value }: NumberInputChange,
) => onSetPage(value);

const meta = preview.type<{ args: PaginationSignature['Args'] }>().meta({
  title: 'Components/Pagination',
  component: Pagination,
  decorators: [
    (Story, context) => <template>
      <div class="pagination-story__container">
        <RenderStory @story={{Story}} @args={{context.args}} />
      </div>
    </template>,
  ],
  parameters: {
    docs: {
      description: {
        component:
          'Pages through a list. `@totalItems`, `@page` and `@pageSize` are optional state: the component keeps the user\'s page and page size itself, follows `@page` and `@pageSize` whenever they change, and reports changes to `@onChange({ page, pageSize })`. A page size change goes back to page 1. Without `@pageSizes` there is no page size select. With `@pagesUnknown` the component shows "page N" and no totals; `@isLastPage` disables the forward button.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/pagination.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/pagination/usage) | [Accessibility](https://www.carbondesignsystem.com/components/pagination/accessibility)',
      },
    },
  },
  args: {
    backwardText: 'Previous',
    backwardTextTooltipPosition: 'top',
    disabled: false,
    forwardText: 'Next',
    forwardTextTooltipPosition: 'top',
    isLastPage: false,
    itemsPerPageText: 'Items per page:',
    page: 1,
    pageInputDisabled: false,
    pageNumberText: 'Page Number',
    pageSize: 10,
    pageSizeInputDisabled: false,
    pageSizes: [10, 20, 30, 40, 50],
    pagesUnknown: false,
    size: 'md',
    totalItems: 103,
    onChange: spy(),
  },
  argTypes: {
    size: { control: 'select', options: ['xs', 'sm', 'md', 'lg'] },
    backwardTextTooltipPosition: {
      control: 'select',
      options: ['top', 'right', 'bottom', 'left'],
    },
    forwardTextTooltipPosition: {
      control: 'select',
      options: ['top', 'right', 'bottom', 'left'],
    },
  },
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`@page`, `@pageSize` and `@totalItems` set the range shown, `@pageSizes` fills the page size select, and `@onChange` receives the new `page` and `pageSize`.',
      },
    },
  },
  render: (args: PaginationSignature['Args']) => <template>
    <Pagination
      @backwardText={{args.backwardText}}
      @backwardTextTooltipPosition={{args.backwardTextTooltipPosition}}
      @disabled={{args.disabled}}
      @forwardText={{args.forwardText}}
      @forwardTextTooltipPosition={{args.forwardTextTooltipPosition}}
      @isLastPage={{args.isLastPage}}
      @itemsPerPageText={{args.itemsPerPageText}}
      @page={{args.page}}
      @pageInputDisabled={{args.pageInputDisabled}}
      @pageNumberText={{args.pageNumberText}}
      @pageSize={{args.pageSize}}
      @pageSizeInputDisabled={{args.pageSizeInputDisabled}}
      @pageSizes={{args.pageSizes}}
      @pagesUnknown={{args.pagesUnknown}}
      @size={{args.size}}
      @totalItems={{args.totalItems}}
      @onChange={{args.onChange}}
    />
  </template>,
});

Default.test(
  'moves to the next page',
  async ({ canvas, canvasElement, userEvent, args }) => {
    const forward = canvas.getByRole('button', { name: 'Next' });

    await userEvent.hover(forward);
    await userEvent.click(forward);
    await waitFor(() =>
      expect(args.onChange).toHaveBeenLastCalledWith({
        page: 2,
        pageSize: 10,
      }),
    );
    await expect(
      canvasElement.querySelector('.cds--pagination__items-count'),
    ).toHaveTextContent('11–20 of 103 items');
  },
);

// Hidden, for screenshots, as in Carbon React: hovers the forward button, and
// waits for its tooltip so the screenshot always has it.
export const TooltipHover = Default.extend({
  tags: ['!dev', '!autodocs'],
  play: async ({ canvasElement }: { canvasElement: HTMLElement }) => {
    const forward = canvasElement.querySelector<HTMLElement>(
      '.cds--pagination__button--forward',
    )!;

    await userEvent.hover(forward);
    await waitFor(() =>
      expect(
        forward
          .closest('.cds--popover-container')
          ?.querySelector('.cds--popover-content'),
      ).toBeVisible(),
    );
  },
});

export const MultiplePaginationComponents = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'Several `Pagination` components on one page, each with its own state.',
      },
    },
  },
  name: 'Multiple Pagination components',
  render: (args: PaginationSignature['Args']) => <template>
    <div>
      <Pagination
        @backwardText={{args.backwardText}}
        @backwardTextTooltipPosition={{args.backwardTextTooltipPosition}}
        @disabled={{args.disabled}}
        @forwardText={{args.forwardText}}
        @forwardTextTooltipPosition={{args.forwardTextTooltipPosition}}
        @isLastPage={{args.isLastPage}}
        @itemsPerPageText={{args.itemsPerPageText}}
        @page={{args.page}}
        @pageInputDisabled={{args.pageInputDisabled}}
        @pageNumberText={{args.pageNumberText}}
        @pageSize={{args.pageSize}}
        @pageSizeInputDisabled={{args.pageSizeInputDisabled}}
        @pageSizes={{args.pageSizes}}
        @pagesUnknown={{args.pagesUnknown}}
        @size={{args.size}}
        @totalItems={{args.totalItems}}
        @onChange={{args.onChange}}
      />
      <Pagination
        @backwardText={{args.backwardText}}
        @backwardTextTooltipPosition={{args.backwardTextTooltipPosition}}
        @disabled={{args.disabled}}
        @forwardText={{args.forwardText}}
        @forwardTextTooltipPosition={{args.forwardTextTooltipPosition}}
        @isLastPage={{args.isLastPage}}
        @itemsPerPageText={{args.itemsPerPageText}}
        @page={{args.page}}
        @pageInputDisabled={{args.pageInputDisabled}}
        @pageNumberText={{args.pageNumberText}}
        @pageSize={{args.pageSize}}
        @pageSizeInputDisabled={{args.pageSizeInputDisabled}}
        @pageSizes={{args.pageSizes}}
        @pagesUnknown={{args.pagesUnknown}}
        @size={{args.size}}
        @totalItems={{args.totalItems}}
        @onChange={{args.onChange}}
      />
    </div>
  </template>,
});

const CUSTOM_PAGE_SIZES = [
  { text: 'Ten', value: 10 },
  { text: 'Twenty', value: 20 },
  { text: 'Thirty', value: 30 },
  { text: 'Forty', value: 40 },
  { text: 'Fifty', value: 50 },
];

export const PaginationWithCustomPageSizesLabel = meta.story({
  name: 'Pagination with custom page sizes label',
  parameters: {
    docs: {
      description: {
        story:
          '`@pageSizes` takes objects with `text` and `value`, so the page size select shows a label of your own for each size.',
      },
    },
    controls: { exclude: ['pageSizes'] },
  },
  render: (args: PaginationSignature['Args']) => <template>
    <Pagination
      @backwardText={{args.backwardText}}
      @backwardTextTooltipPosition={{args.backwardTextTooltipPosition}}
      @disabled={{args.disabled}}
      @forwardText={{args.forwardText}}
      @forwardTextTooltipPosition={{args.forwardTextTooltipPosition}}
      @isLastPage={{args.isLastPage}}
      @itemsPerPageText={{args.itemsPerPageText}}
      @page={{args.page}}
      @pageInputDisabled={{args.pageInputDisabled}}
      @pageNumberText={{args.pageNumberText}}
      @pageSize={{args.pageSize}}
      @pageSizeInputDisabled={{args.pageSizeInputDisabled}}
      @pageSizes={{CUSTOM_PAGE_SIZES}}
      @pagesUnknown={{args.pagesUnknown}}
      @size={{args.size}}
      @totalItems={{args.totalItems}}
      @onChange={{args.onChange}}
    />
  </template>,
});

export const PaginationUnknownPages = meta.story({
  name: 'Unknown pages and items',
  parameters: {
    docs: {
      description: {
        story:
          '`@pagesUnknown` without `@totalItems` shows the page number and the range of items, with no totals.',
      },
    },
    controls: { exclude: ['pageInputDisabled', 'pagesUnknown', 'totalItems'] },
  },
  render: (args: PaginationSignature['Args']) => <template>
    <Pagination
      @backwardText={{args.backwardText}}
      @backwardTextTooltipPosition={{args.backwardTextTooltipPosition}}
      @disabled={{args.disabled}}
      @forwardText={{args.forwardText}}
      @forwardTextTooltipPosition={{args.forwardTextTooltipPosition}}
      @isLastPage={{args.isLastPage}}
      @itemsPerPageText={{args.itemsPerPageText}}
      @page={{args.page}}
      @pageInputDisabled={{undefined}}
      @pageNumberText={{args.pageNumberText}}
      @pageSize={{args.pageSize}}
      @pageSizeInputDisabled={{args.pageSizeInputDisabled}}
      @pageSizes={{args.pageSizes}}
      @pagesUnknown={{true}}
      @size={{args.size}}
      @totalItems={{undefined}}
      @onChange={{args.onChange}}
    />
  </template>,
});

PaginationUnknownPages.test(
  'shows the page without totals',
  async ({ canvas, canvasElement, userEvent }) => {
    await expect(
      canvasElement.querySelector('.cds--pagination__items-count'),
    ).toHaveTextContent('1–10 items');
    await expect(canvas.getByText('page 1')).toBeVisible();
    await userEvent.click(canvas.getByRole('button', { name: 'Next' }));
    await waitFor(() => expect(canvas.getByText('page 2')).toBeVisible());
  },
);

export const WithoutPageSizes = meta.story({
  name: 'Without page sizes and render page select',
  parameters: {
    controls: {
      exclude: ['pageSizes', 'itemsPerPageText', 'pageSizeInputDisabled'],
    },
  },
  render: (args: PaginationSignature['Args']) => <template>
    <Pagination
      @backwardText={{args.backwardText}}
      @backwardTextTooltipPosition={{args.backwardTextTooltipPosition}}
      @disabled={{args.disabled}}
      @forwardText={{args.forwardText}}
      @forwardTextTooltipPosition={{args.forwardTextTooltipPosition}}
      @isLastPage={{args.isLastPage}}
      @itemsPerPageText={{args.itemsPerPageText}}
      @page={{args.page}}
      @pageInputDisabled={{args.pageInputDisabled}}
      @pageNumberText={{args.pageNumberText}}
      @pageSize={{args.pageSize}}
      @pageSizeInputDisabled={{args.pageSizeInputDisabled}}
      @pageSizes={{undefined}}
      @pagesUnknown={{args.pagesUnknown}}
      @size={{args.size}}
      @totalItems={{args.totalItems}}
      @onChange={{args.onChange}}
    >
      <:renderPageSelect></:renderPageSelect>
    </Pagination>
  </template>,
});

export const Sizes = meta.story({
  render: (args: PaginationSignature['Args']) => <template>
    <Pagination
      @size="xs"
      @pageSizes={{args.pageSizes}}
      @totalItems={{args.totalItems}}
    />
    <Pagination
      @size="sm"
      @pageSizes={{args.pageSizes}}
      @totalItems={{args.totalItems}}
    />
    <Pagination
      @size="md"
      @pageSizes={{args.pageSizes}}
      @totalItems={{args.totalItems}}
    />
    <Pagination
      @size="lg"
      @pageSizes={{args.pageSizes}}
      @totalItems={{args.totalItems}}
    />
  </template>,
});

export const WithRenderPageSelect = meta.story({
  name: 'With custom page select (renderPageSelect)',
  parameters: {
    docs: {
      description: {
        story:
          'Use the `renderPageSelect` block to replace the default page-select control. It yields one hash with `currentPage`, `totalPages`, `currentPageSize`, `pageSelectLabelText` and `onSetPage`.',
      },
    },
  },
  render: (args: PaginationSignature['Args']) => <template>
    <Pagination
      @backwardText={{args.backwardText}}
      @backwardTextTooltipPosition={{args.backwardTextTooltipPosition}}
      @disabled={{args.disabled}}
      @forwardText={{args.forwardText}}
      @forwardTextTooltipPosition={{args.forwardTextTooltipPosition}}
      @isLastPage={{args.isLastPage}}
      @itemsPerPageText={{args.itemsPerPageText}}
      @page={{args.page}}
      @pageInputDisabled={{args.pageInputDisabled}}
      @pageNumberText={{args.pageNumberText}}
      @pageSize={{args.pageSize}}
      @pageSizeInputDisabled={{args.pageSizeInputDisabled}}
      @pageSizes={{args.pageSizes}}
      @pagesUnknown={{args.pagesUnknown}}
      @size={{args.size}}
      @totalItems={{args.totalItems}}
      @onChange={{args.onChange}}
    >
      <:renderPageSelect as |pageSelect|>
        <NumberInput
          @hideSteppers={{true}}
          @hideLabel={{true}}
          @label={{pageSelect.pageSelectLabelText}}
          @size={{args.size}}
          @disabled={{or args.disabled args.pageInputDisabled}}
          @min={{1}}
          @max={{pageSelect.totalPages}}
          @value={{pageSelect.currentPage}}
          @onChange={{fn setPage pageSelect.onSetPage}}
          class="pagination-story__page-input"
          {{style (pageInputSize pageSelect.currentPage)}}
        />
      </:renderPageSelect>
    </Pagination>
  </template>,
});
