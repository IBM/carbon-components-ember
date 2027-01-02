# Pagination

Pages through a list. `@totalItems`, `@page` and `@pageSize` are optional state: the component keeps the user's page and page size itself, follows `@page` and `@pageSize` whenever they change, and reports changes to `@onChange({ page, pageSize })`. A page size change goes back to page 1. Without `@pageSizes` there is no page size select. With `@pagesUnknown` the component shows "page N" and no totals; `@isLastPage` disables the forward button.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/pagination.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/pagination/usage) | [Accessibility](https://www.carbondesignsystem.com/components/pagination/accessibility)

```js
import { Pagination } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@backwardText` | `string` | `'Previous page'` | The description for the backward icon, also used as its tooltip. |
| `@backwardTextTooltipPosition` | `"top" \| "bottom" \| "left" \| "right"` | `'top'` | The tooltip position for the backward button. |
| `@disabled` | `boolean` | `false` | `true` if the backward/forward buttons, as well as the page select elements, should be disabled. |
| `@forwardText` | `string` | `'Next page'` | The description for the forward icon, also used as its tooltip. |
| `@forwardTextTooltipPosition` | `"top" \| "bottom" \| "left" \| "right"` | `'top'` | The tooltip position for the forward button. |
| `@id` | `string \| number` |  | The unique ID of this component instance. |
| `@isLastPage` | `boolean` | `false` | `true` if the current page should be the last page. |
| `@itemRangeText` | `(min: number, max: number, total: number) => string` |  | Shows where the current page is, in a manner of the range of items. Defaults to "1–10 of 100 items". |
| `@itemText` | `(min: number, max: number) => string` |  | A variant of `itemRangeText`, used if the total number of items is unknown. Defaults to "1–10 items". |
| `@itemsPerPageText` | `string` | `'Items per page:'` | The text indicating the number of items per page. |
| `@onChange` | `(data: PaginationChange) => void` |  | Called with the new `{ page, pageSize }` when the user changes either. |
| `@page` | `number` | `1` | The current page. Follows this argument whenever it changes, and the user's changes in between. |
| `@pageInputDisabled` | `boolean` |  | `true` if the select box to change the page should be disabled. |
| `@pageNumberText` | `string` |  | Accepted as in Carbon React, which doesn't use it. |
| `@pageRangeText` | `(current: number, total: number) => string` |  | The text after the page select. Defaults to "of 10 pages". |
| `@pageSelectLabelText` | `(total: number) => string` |  | The label for the page select. Defaults to "Page of 10 pages". |
| `@pageSize` | `number` |  | The number of items on a page. Follows this argument whenever it changes, and the user's changes in between. Defaults to the first of `@pageSizes`, or `10`. |
| `@pageSizeInputDisabled` | `boolean` |  | `true` if the select box to change the items per page should be disabled. |
| `@pageSizes` | `(number \| PaginationPageSize)[]` |  | The choices for `@pageSize`. Without them, there is no select for the page size. |
| `@pageText` | `(page: number, pagesUnknown?: boolean \| undefined) => string` |  | The text showing the current page when the total is unknown. Defaults to "page 1". |
| `@pagesUnknown` | `boolean` | `false` | `true` when the total number of pages is unknown. Hides the page select. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs"` | `'md'` | The height of the bar and its selects. |
| `@totalItems` | `number` |  | The total number of items. |

## Blocks

- `<:renderPageSelect>`: Replaces the page select, as Carbon React's `renderPageSelect`. It yields one hash, React's props. A block that renders nothing hides the select, and the range then names the page ("1 of 11 pages"). Its `onSetPage` takes the page to go to.
  - yields a hash:
    - `currentPage`: `number`
    - `totalPages`: `number`
    - `currentPageSize`: `number`
    - `pageSelectLabelText`: `string`
    - `onSetPage`: `(page: string \| number) => void`

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`@page`, `@pageSize` and `@totalItems` set the range shown, `@pageSizes` fills the page size select, and `@onChange` receives the new `page` and `pageSize`.

```gts
import { Pagination } from 'carbon-components-ember/components';

const pageSizes = [10, 20, 30, 40, 50];
const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="pagination-story__container">

    <Pagination
      @backwardText="Previous"
      @backwardTextTooltipPosition="top"
      @disabled={{false}}
      @forwardText="Next"
      @forwardTextTooltipPosition="top"
      @isLastPage={{false}}
      @itemsPerPageText="Items per page:"
      @page={{1}}
      @pageInputDisabled={{false}}
      @pageNumberText="Page Number"
      @pageSize={{10}}
      @pageSizeInputDisabled={{false}}
      @pageSizes={{pageSizes}}
      @pagesUnknown={{false}}
      @size="md"
      @totalItems={{103}}
      @onChange={{onChange}}
    />

  </div>
</template>
```

### Multiple Pagination components

Several `Pagination` components on one page, each with its own state.

```gts
import { Pagination } from 'carbon-components-ember/components';

const pageSizes = [10, 20, 30, 40, 50];
const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="pagination-story__container">

    <div>
      <Pagination
        @backwardText="Previous"
        @backwardTextTooltipPosition="top"
        @disabled={{false}}
        @forwardText="Next"
        @forwardTextTooltipPosition="top"
        @isLastPage={{false}}
        @itemsPerPageText="Items per page:"
        @page={{1}}
        @pageInputDisabled={{false}}
        @pageNumberText="Page Number"
        @pageSize={{10}}
        @pageSizeInputDisabled={{false}}
        @pageSizes={{pageSizes}}
        @pagesUnknown={{false}}
        @size="md"
        @totalItems={{103}}
        @onChange={{onChange}}
      />
      <Pagination
        @backwardText="Previous"
        @backwardTextTooltipPosition="top"
        @disabled={{false}}
        @forwardText="Next"
        @forwardTextTooltipPosition="top"
        @isLastPage={{false}}
        @itemsPerPageText="Items per page:"
        @page={{1}}
        @pageInputDisabled={{false}}
        @pageNumberText="Page Number"
        @pageSize={{10}}
        @pageSizeInputDisabled={{false}}
        @pageSizes={{pageSizes}}
        @pagesUnknown={{false}}
        @size="md"
        @totalItems={{103}}
        @onChange={{onChange}}
      />
    </div>

  </div>
</template>
```

### Pagination with custom page sizes label

`@pageSizes` takes objects with `text` and `value`, so the page size select shows a label of your own for each size.

```gts
import { Pagination } from 'carbon-components-ember/components';

const CUSTOM_PAGE_SIZES = [
  { text: 'Ten', value: 10 },
  { text: 'Twenty', value: 20 },
  { text: 'Thirty', value: 30 },
  { text: 'Forty', value: 40 },
  { text: 'Fifty', value: 50 },
];

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="pagination-story__container">

    <Pagination
      @backwardText="Previous"
      @backwardTextTooltipPosition="top"
      @disabled={{false}}
      @forwardText="Next"
      @forwardTextTooltipPosition="top"
      @isLastPage={{false}}
      @itemsPerPageText="Items per page:"
      @page={{1}}
      @pageInputDisabled={{false}}
      @pageNumberText="Page Number"
      @pageSize={{10}}
      @pageSizeInputDisabled={{false}}
      @pageSizes={{CUSTOM_PAGE_SIZES}}
      @pagesUnknown={{false}}
      @size="md"
      @totalItems={{103}}
      @onChange={{onChange}}
    />

  </div>
</template>
```

### Unknown pages and items

`@pagesUnknown` without `@totalItems` shows the page number and the range of items, with no totals.

```gts
import { Pagination } from 'carbon-components-ember/components';

const pageSizes = [10, 20, 30, 40, 50];
const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="pagination-story__container">

    <Pagination
      @backwardText="Previous"
      @backwardTextTooltipPosition="top"
      @disabled={{false}}
      @forwardText="Next"
      @forwardTextTooltipPosition="top"
      @isLastPage={{false}}
      @itemsPerPageText="Items per page:"
      @page={{1}}
      @pageNumberText="Page Number"
      @pageSize={{10}}
      @pageSizeInputDisabled={{false}}
      @pageSizes={{pageSizes}}
      @pagesUnknown={{true}}
      @size="md"
      @onChange={{onChange}}
    />

  </div>
</template>
```

### Without page sizes and render page select

```gts
import { Pagination } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="pagination-story__container">

    <Pagination
      @backwardText="Previous"
      @backwardTextTooltipPosition="top"
      @disabled={{false}}
      @forwardText="Next"
      @forwardTextTooltipPosition="top"
      @isLastPage={{false}}
      @itemsPerPageText="Items per page:"
      @page={{1}}
      @pageInputDisabled={{false}}
      @pageNumberText="Page Number"
      @pageSize={{10}}
      @pageSizeInputDisabled={{false}}
      @pagesUnknown={{false}}
      @size="md"
      @totalItems={{103}}
      @onChange={{onChange}}
    >
      <:renderPageSelect></:renderPageSelect>
    </Pagination>

  </div>
</template>
```

### Sizes

```gts
import { Pagination } from 'carbon-components-ember/components';

const pageSizes = [10, 20, 30, 40, 50];

<template>
  <div class="pagination-story__container">

    <Pagination @size="xs" @pageSizes={{pageSizes}} @totalItems={{103}} />
    <Pagination @size="sm" @pageSizes={{pageSizes}} @totalItems={{103}} />
    <Pagination @size="md" @pageSizes={{pageSizes}} @totalItems={{103}} />
    <Pagination @size="lg" @pageSizes={{pageSizes}} @totalItems={{103}} />

  </div>
</template>
```

### With custom page select (renderPageSelect)

Use the `renderPageSelect` block to replace the default page-select control. It yields one hash with `currentPage`, `totalPages`, `currentPageSize`, `pageSelectLabelText` and `onSetPage`.

```gts
import style from 'ember-style-modifier';
import { NumberInput, Pagination } from 'carbon-components-ember/components';

import type { NumberInputChange } from 'carbon-components-ember/components/number-input';

const pageInputSize = (page: number) => ({
  'inline-size': `calc(${String(page).length + 2}ch + 1rem)`,
});

const setPage = (
  onSetPage: (page: number | string) => void,
  _event: Event,
  { value }: NumberInputChange,
) => onSetPage(value);

const pageSizes = [10, 20, 30, 40, 50];
const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="pagination-story__container">

    <Pagination
      @backwardText="Previous"
      @backwardTextTooltipPosition="top"
      @disabled={{false}}
      @forwardText="Next"
      @forwardTextTooltipPosition="top"
      @isLastPage={{false}}
      @itemsPerPageText="Items per page:"
      @page={{1}}
      @pageInputDisabled={{false}}
      @pageNumberText="Page Number"
      @pageSize={{10}}
      @pageSizeInputDisabled={{false}}
      @pageSizes={{pageSizes}}
      @pagesUnknown={{false}}
      @size="md"
      @totalItems={{103}}
      @onChange={{onChange}}
    >
      <:renderPageSelect as |pageSelect|>
        <NumberInput
          @hideSteppers={{true}}
          @hideLabel={{true}}
          @label={{pageSelect.pageSelectLabelText}}
          @size="md"
          @disabled={{or false false}}
          @min={{1}}
          @max={{pageSelect.totalPages}}
          @value={{pageSelect.currentPage}}
          @onChange={{fn setPage pageSelect.onSetPage}}
          class="pagination-story__page-input"
          {{style (pageInputSize pageSelect.currentPage)}}
        />
      </:renderPageSelect>
    </Pagination>

  </div>
</template>
```
