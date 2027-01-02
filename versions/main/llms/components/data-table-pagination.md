# DataTable/Pagination

`DataTable` doesn't page its rows. Filter them yourself, give the table the page's slice, and put a `Pagination` under it: its `@onChange` gets the `page` and `pageSize`, and its `@totalItems` is the number of rows to page through.

```gts
<DataTable @rows={{this.slice}} @headers={{this.headers}} as |table|>
  {{! the table }}
</DataTable>
<Pagination
  @page={{this.page}}
  @pageSize={{this.pageSize}}
  @pageSizes={{this.pageSizes}}
  @totalItems={{this.rows.length}}
  @onChange={{this.change}}
/>
```

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/data-table.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/data-table/usage) | [Accessibility](https://www.carbondesignsystem.com/components/data-table/accessibility)

```js
import { DataTable } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@rows` (required) | `R[]` |  | The rows: each an `id`, and a value for each header's `key`. |
| `@headers` (required) | `DataTableHeader[]` |  | The columns: each a `key` into the rows and a `header` to show. |
| `@experimentalAutoAlign` | `boolean` |  | **Experimental:** top-aligns the cells once a cell's or header's text wraps. Might have performance issues; intended for smaller tables. |
| `@filterRows` | `(options: { cellsById: Record<string, DataTableCell<unknown>>; getCellId: (rowId: string, header: string) => string; headers: DataTableHeader[]; inputValue: string; rowIds: string[]; }) => string[]` |  | Picks the rows a search shows, by returning their ids. A row's cell is `cellsById[getCellId(rowId, header.key)]`. Defaults to rows with a cell containing the search. |
| `@isSortable` | `boolean` |  | Lets users sort by every header, unless a header says otherwise. |
| `@locale` | `string` |  | The locale cells sort in. Defaults to the app's (`carbon.i18n`), else `en`. |
| `@overflowMenuOnHover` | `boolean` | `false` | Whether an overflow menu in a row shows only on hover. |
| `@radio` | `boolean` |  | Selects one row at a time, with radio buttons. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs" \| "xl"` | `'lg'` | The row height. |
| `@sortRow` | `(cellA: unknown, cellB: unknown, params: SortRowParams) => number` |  | Compares two cells' values to sort by them. |
| `@stickyHeader` | `boolean` |  | Makes the header stay put while the rows scroll. |
| `@translateWithId` | `(messageId: DataTableTranslationId) => string \| undefined` |  | Returns the text for each message, or `undefined` for the app's translation (`carbon.i18n`), else Carbon's English. |
| `@useStaticWidth` | `boolean` |  | Sets the table's width to `auto` rather than 100%. |
| `@useZebraStyles` | `boolean` |  | Stripes the rows. |

## Blocks

- default block: The table, built from the parts it yields. Without a block, it renders the headers and a row per row.
  - yields `table` (`DataTableRenderProps<DataTableCellValue<R>, R>`)

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  DataTable,
  Pagination,
  TableBody,
  TableHead,
  TableRow,
} from 'carbon-components-ember/components';
import { HEADERS, MANY_ROWS } from '../fixtures/data-table.gts';

import type { PaginationChange } from 'carbon-components-ember/components/pagination';

const PAGE_SIZES = [10, 20, 30, 40, 50];

const onAction = (...values: unknown[]) => console.log('onAction', ...values);
const onClick = (...values: unknown[]) => console.log('onClick', ...values);

const state = trackedObject({ search: '', page: 1, pageSize: 10 });

const filtered = () => {
  const search = state.search.trim().toLowerCase();

  return search === ''
    ? MANY_ROWS
    : MANY_ROWS.filter((row) =>
        Object.values(row).some((value) =>
          String(value).toLowerCase().includes(search),
        ),
      );
};

const page = () =>
  filtered().slice(
    (state.page - 1) * state.pageSize,
    state.page * state.pageSize,
  );
const length = () => filtered().length;
const paginationSize = () => ('lg' === 'xl' ? 'lg' : 'lg');

const search = (_event: unknown, value?: string) => {
  state.search = value ?? '';
  state.page = 1;
};

const change = (change: PaginationChange) => {
  state.page = change.page;
  state.pageSize = change.pageSize;
};

<template>
  <DataTable
    @rows={{(page)}}
    @headers={{HEADERS}}
    @isSortable={{false}}
    @locale="en"
    @size="lg"
    @stickyHeader={{false}}
    @useStaticWidth={{false}}
    @useZebraStyles={{false}}
    as |table|
  >
    <table.TableContainer
      @title="Load Balancers"
      @description="Paginated data table with persistent toolbar"
      as |Table|
    >
      <table.TableToolbar as |Content|>
        <Content as |Search Menu|>
          <Search @persistent={{true}} @onChange={{search}} />
          <Menu as |Action|>
            <Action {{on "click" (fn onAction "Action 1")}}>Action 1</Action>
            <Action {{on "click" (fn onAction "Action 2")}}>Action 2</Action>
            <Action {{on "click" (fn onAction "Action 3")}}>Action 3</Action>
          </Menu>
          <Button {{on "click" onClick}}>Primary Button</Button>
        </Content>
      </table.TableToolbar>
      <Table aria-label="paginated table">
        <TableHead>
          <TableRow>
            {{#each table.headers key="key" as |header|}}
              <table.TableHeader
                @header={{header}}
              >{{header.header}}</table.TableHeader>
            {{/each}}
          </TableRow>
        </TableHead>
        <TableBody>
          {{#each table.rows key="id" as |row|}}
            <table.TableRow @row={{row}}>
              {{#each row.cells key="id" as |cell|}}
                <table.TableCell @cell={{cell}}>{{cell.value}}</table.TableCell>
              {{/each}}
            </table.TableRow>
          {{/each}}
        </TableBody>
      </Table>
    </table.TableContainer>
  </DataTable>
  {{#if (length)}}
    <Pagination
      @page={{state.page}}
      @pageSize={{state.pageSize}}
      @pageSizes={{PAGE_SIZES}}
      @size={{(paginationSize)}}
      @totalItems={{(length)}}
      @onChange={{change}}
    />
  {{/if}}
</template>

// app/fixtures/data-table.gts
import type { DataTableHeader } from 'carbon-components-ember/components/data-table';

// Rows, headers and arguments the DataTable story pages share, as Carbon
// React's `stories/shared.js`.
export interface LoadBalancer {
  id: string;
  name: string;
  protocol: string;
  port: number;
  rule: string;
  attached_groups: string;
  status: string;
}

const PORTS = [3000, 443, 80];

const RULES = ['Round robin', 'DNS delegation'];

const STATUSES = ['Disabled', 'Starting', 'Active'];

export const MANY_ROWS: LoadBalancer[] = Array.from(
  { length: 100 },
  (_, i) => ({
    id: `load-balancer-${i + 1}`,
    name: `Load Balancer ${i + 1}`,
    protocol: 'HTTP',
    port: PORTS[i % 3]!,
    rule: RULES[i % 2]!,
    attached_groups: `Group ${(i % 5) + 1}`,
    status: STATUSES[i % 3]!,
  }),
);

export const HEADERS: DataTableHeader[] = [
  { key: 'name', header: 'Name' },
  { key: 'protocol', header: 'Protocol' },
  { key: 'port', header: 'Port' },
  { key: 'rule', header: 'Rule' },
  { key: 'attached_groups', header: 'Attached groups' },
  { key: 'status', header: 'Status' },
];
```
