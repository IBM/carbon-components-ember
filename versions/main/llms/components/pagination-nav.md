# PaginationNav

Page links with previous and next buttons, and a select for the pages between them. `@page` is the index of the current page, starting at 0, and `@onChange` gets the index of the page the user goes to. `@itemsShown` is how many links show (at least 4), and `@disableOverflow` leaves the hidden pages out of the select, for a large `@totalItems`. `@translateWithId` translates the strings, with Carbon React's message ids.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/pagination-nav.gts)

```js
import { PaginationNav } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@disableOverflow` | `boolean` |  | If true, the '...' pagination overflow will not render page links between the first and last rendered buttons. Set this to true if you are having performance problems with large data sets. |
| `@itemsShown` | `number` | `10` | The number of items to be shown (minimum of 4 unless `@totalItems` < 4). |
| `@loop` | `boolean` | `false` | Whether the user can loop through the items when reaching the first or last. |
| `@onChange` | `(page: number) => void` |  | Called with the index of the page the user moves to, as Carbon React's `onChange`. |
| `@page` | `number` | `0` | The index of the current page. The nav follows the user from there, and goes to the new index whenever this changes. |
| `@size` | `"sm" \| "md" \| "lg"` | `'lg'` | The size of the PaginationNav. |
| `@tooltipAlignment` | `"start" \| "end" \| "center"` | `'center'` | The alignment of the tooltip for the icon-only previous and next buttons. |
| `@tooltipPosition` | `"top" \| "bottom" \| "left" \| "right"` | `'bottom'` | The position of the tooltip for the icon-only previous and next buttons. |
| `@totalItems` | `number` |  | The total number of items. |
| `@translateWithId` | `(id: PaginationNavTranslationId) => string \| undefined` |  | Translates the component's strings: it gets Carbon React's message ids, and `undefined` falls back to the app's translations (`carbon.i18n`), else its English defaults. |

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`@page` is the index of the current page, starting at 0, and `@totalItems` is how many pages there are. `@onChange` receives the index of the page the user goes to.

```gts
import { PaginationNav } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="pagination-nav-story__frame">
    <PaginationNav
      @disableOverflow={{false}}
      @itemsShown={{10}}
      @loop={{false}}
      @onChange={{onChange}}
      @page={{0}}
      @size="lg"
      @totalItems={{25}}
      aria-label="Pagination"
    />
  </div>
</template>
```
