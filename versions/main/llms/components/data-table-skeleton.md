# DataTable/Skeleton

A loading placeholder for a table, as Carbon React's DataTableSkeleton. Pass it the headers you will give the table, and it shows a column for each. A `DataTable` has no loading state, as Carbon React's has none.

```js
import { DataTableSkeleton } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@columnCount` | `number` | `5` | How many columns to show. Without it, `@headers` gives one each. |
| `@headers` | `(Pick<DataTableHeader, "header"> \| null \| undefined)[]` |  | Column headings to show in place of placeholders: `DataTable`'s `@headers`, or anything with a `header`. |
| `@rowCount` | `number` | `5` | How many rows to draw. |
| `@showHeader` | `boolean` | `true` | Shows placeholders for the title and description. |
| `@showToolbar` | `boolean` | `true` | Shows a placeholder toolbar. |
| `@toolbarLabel` | `string` | `'data table toolbar'` | The toolbar's accessible name. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs" \| "xl"` | `'lg'` | Row height. |
| `@zebra` | `boolean` | `false` | `true` to stripe the rows. |

## Element

`...attributes` are applied to `HTMLTableElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Skeleton

```gts
import { DataTableSkeleton } from 'carbon-components-ember/components';
import { HEADERS } from '../fixtures/data-table.gts';

<template>
  <div class="data-table-skeleton-story__container">
    <DataTableSkeleton
      @headers={{HEADERS}}
      @rowCount={{5}}
      @showHeader={{true}}
      @showToolbar={{true}}
      @size="lg"
      @zebra={{false}}
      aria-label="sample table"
    />
  </div>
</template>

// app/fixtures/data-table.gts
import type { DataTableHeader } from 'carbon-components-ember/components/data-table';

export const HEADERS: DataTableHeader[] = [
  { key: 'name', header: 'Name' },
  { key: 'protocol', header: 'Protocol' },
  { key: 'port', header: 'Port' },
  { key: 'rule', header: 'Rule' },
  { key: 'attached_groups', header: 'Attached groups' },
  { key: 'status', header: 'Status' },
];
```
