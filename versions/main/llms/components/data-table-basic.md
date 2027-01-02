# DataTable/Basic

Data tables organize and display data efficiently. `DataTable` takes `@rows` (each an `id` and a value for each header's `key`) and `@headers` (each a `key` and the `header` to show), keeps their sorting, filtering, selection and expansion, and yields them as Carbon React's render props: `rows`, `headers`, `sortBy`, `selectRow` and the rest. It also yields the table parts already bound to that state, in place of React's `getHeaderProps`, `getRowProps` and `getCellProps`: `TableContainer`, `Table`, `TableHeader`, `TableRow`, `TableExpandRow`, `TableExpandedRow`, `TableExpandHeader`, `TableSelectAll`, `TableSelectRow`, `TableCell`, `TableToolbar` and `TableBatchActions`. The parts that need no state (`TableHead`, `TableBody`, `TableToolbarSearch`, ...) are imported from `table/`. Every `<td>` is linked to its column's `<th>` through `headers`.

```gts
<DataTable @rows={{this.rows}} @headers={{this.headers}} as |table|>
  <table.Table aria-label="sample table">
    <TableHead>
      <TableRow>
        {{#each table.headers key="key" as |header|}}
          <table.TableHeader @header={{header}}>{{header.header}}</table.TableHeader>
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
  </table.Table>
</DataTable>
```

Without a block, `<DataTable @rows={{this.rows}} @headers={{this.headers}} />` renders that table.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/data-table.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/data-table/usage) | [Accessibility](https://www.carbondesignsystem.com/components/data-table/accessibility)

```js
import { DataTable } from 'carbon-components-ember/components';
```

## Render function

Like Carbon React's render function, the block gets everything it needs in one object, `table`.

### State

| Name | What it is |
| --- | --- |
| `table.rows` | The rows to show, sorted and filtered, each with its `cells`, and the object from `@rows` as `data` |
| `table.headers` | The columns |
| `table.selectedRows` | The selected rows, those a search hides included, leaving out disabled ones |
| `table.batchActionProps` | Whether the batch actions show, and the number of selected and of all rows |

### Actions

| Name | What it does |
| --- | --- |
| `table.sortBy` | Sorts by a header's key: ascending, then descending, then not at all |
| `table.selectRow` | Selects or unselects a row, by its id; with `@radio`, only selects it |
| `table.selectAll` | Selects every row the filter shows except disabled ones, or unselects them when any row is selected |
| `table.expandRow` | Expands or collapses a row, by its id |
| `table.expandAll` | Expands or collapses every row |
| `table.onInputChange` | Filters the rows: give it to `TableToolbarSearch` as `@onChange` |

### Prop getters

There are none to spread. The parts that need the table's state come connected to it instead, such as `table.TableHeader` for `getHeaderProps` and `table.TableRow` for `getRowProps`: give each one its `@header`, `@row` or `@cell`.

### Cells with components

Loop over `row.cells` when every cell shows its value. When a column needs a component, [write the row's cells by hand](#custom-cells) instead: read the values from `row.data`, your own object, and give each `table.TableCell` the key of its column as `@header`. `row.data` can have values that no column shows, and `table.selectedRows` have it too, for what the batch actions do.

The cells no longer follow `@headers` then, so change the two together.

## Accessible Name

Name the table for screen reader users: give `table.Table` an `aria-label`, or `aria-labelledby` with the id of its title.

## Text Wrapping Alignment

Cells are centered vertically in their row. With `@experimentalAutoAlign={{true}}`, they all line up at the top as soon as the text of one cell or header wraps. It measures the cells, so keep it to small tables.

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

A basic `DataTable`: `@rows` and `@headers` give the data, and the yielded `table.Table`, `table.TableHeader`, `table.TableRow` and `table.TableCell` are bound to its state. `@isSortable` makes the headers sort the rows.

```gts
import {
  DataTable,
  TableBody,
  TableHead,
  TableRow,
} from 'carbon-components-ember/components';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

<template>
  <DataTable
    @rows={{ROWS}}
    @headers={{HEADERS}}
    @isSortable={{false}}
    @locale="en"
    @size="lg"
    @stickyHeader={{false}}
    @useStaticWidth={{false}}
    @useZebraStyles={{false}}
    as |table|
  >
    <table.Table aria-label="sample table">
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
    </table.Table>
  </DataTable>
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

export const ROWS: LoadBalancer[] = [
  {
    id: 'a',
    name: 'Load Balancer 3',
    protocol: 'HTTP',
    port: 3000,
    rule: 'Round robin',
    attached_groups: 'Kevin’s VM Groups',
    status: 'Disabled',
  },
  {
    id: 'b',
    name: 'Load Balancer 1',
    protocol: 'HTTP',
    port: 443,
    rule: 'Round robin',
    attached_groups: 'Maureen’s VM Groups',
    status: 'Starting',
  },
  {
    id: 'c',
    name: 'Load Balancer 2',
    protocol: 'HTTP',
    port: 80,
    rule: 'DNS delegation',
    attached_groups: 'Andrew’s VM Groups',
    status: 'Active',
  },
  {
    id: 'd',
    name: 'Load Balancer 6',
    protocol: 'HTTP',
    port: 3000,
    rule: 'Round robin',
    attached_groups: 'Marc’s VM Groups',
    status: 'Disabled',
  },
  {
    id: 'e',
    name: 'Load Balancer 4',
    protocol: 'HTTP',
    port: 443,
    rule: 'Round robin',
    attached_groups: 'Mel’s VM Groups',
    status: 'Starting',
  },
  {
    id: 'f',
    name: 'Load Balancer 5',
    protocol: 'HTTP',
    port: 80,
    rule: 'DNS delegation',
    attached_groups: 'Ronja’s VM Groups',
    status: 'Active',
  },
];

export const HEADERS: DataTableHeader[] = [
  { key: 'name', header: 'Name' },
  { key: 'protocol', header: 'Protocol' },
  { key: 'port', header: 'Port' },
  { key: 'rule', header: 'Rule' },
  { key: 'attached_groups', header: 'Attached groups' },
  { key: 'status', header: 'Status' },
];
```

### XL With Two Lines

```gts
// As in an example above: app/fixtures/data-table.gts.

import {
  DataTable,
  TableBody,
  TableHead,
  TableRow,
} from 'carbon-components-ember/components';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

<template>
  <DataTable
    @rows={{ROWS}}
    @headers={{HEADERS}}
    @isSortable={{false}}
    @locale="en"
    @size="xl"
    @stickyHeader={{false}}
    @useStaticWidth={{false}}
    @useZebraStyles={{false}}
    as |table|
  >
    <table.Table aria-label="sample table">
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
              <table.TableCell @cell={{cell}}>
                {{#if (eq cell.info.header "name")}}
                  <div>{{cell.value}}</div>
                  <div class="cds--label">Austin, Tx</div>
                {{else}}
                  {{cell.value}}
                {{/if}}
              </table.TableCell>
            {{/each}}
          </table.TableRow>
        {{/each}}
      </TableBody>
    </table.Table>
  </DataTable>
</template>
```

### Custom Cells

Write a row's cells by hand to put components in them: `row.data` is the row's own object from `@rows`, with its type, and `@header` on `table.TableCell` is the key of the column the cell is in.

```gts
// As in an example above: app/fixtures/data-table.gts.

import {
  DataTable,
  Link,
  TableBody,
  TableHead,
  TableRow,
  Tag,
} from 'carbon-components-ember/components';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

import type { LoadBalancer } from '../fixtures/data-table.gts';

const statusType = (status: LoadBalancer['status']) =>
  status === 'Active' ? 'green' : status === 'Starting' ? 'blue' : 'gray';

<template>
  <DataTable
    @rows={{ROWS}}
    @headers={{HEADERS}}
    @isSortable={{false}}
    @locale="en"
    @size="lg"
    @stickyHeader={{false}}
    @useStaticWidth={{false}}
    @useZebraStyles={{false}}
    as |table|
  >
    <table.Table aria-label="sample table">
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
            <table.TableCell @header="name"><Link
                href="#{{row.id}}"
              >{{row.data.name}}</Link></table.TableCell>
            <table.TableCell
              @header="protocol"
            >{{row.data.protocol}}</table.TableCell>
            <table.TableCell @header="port">{{row.data.port}}</table.TableCell>
            <table.TableCell @header="rule">{{row.data.rule}}</table.TableCell>
            <table.TableCell
              @header="attached_groups"
            >{{row.data.attached_groups}}</table.TableCell>
            <table.TableCell @header="status"><Tag
                @type={{statusType row.data.status}}
              >{{row.data.status}}</Tag></table.TableCell>
          </table.TableRow>
        {{/each}}
      </TableBody>
    </table.Table>
  </DataTable>
</template>
```

### Extra Small

```gts
// As in an example above: app/fixtures/data-table.gts.

import {
  DataTable,
  TableBody,
  TableHead,
  TableRow,
} from 'carbon-components-ember/components';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

<template>
  <DataTable
    @rows={{ROWS}}
    @headers={{HEADERS}}
    @isSortable={{false}}
    @locale="en"
    @size="xs"
    @stickyHeader={{false}}
    @useStaticWidth={{false}}
    @useZebraStyles={{false}}
    as |table|
  >
    <table.TableContainer
      @title="DataTable"
      @description="Extra-small rows"
      as |Table|
    >
      <Table>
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
</template>
```

### Without Block

Without a block, `DataTable` renders a table of its rows: a header and a row per `@rows`, sorted when `@isSortable` is set.

```gts
// As in an example above: app/fixtures/data-table.gts.

import { DataTable } from 'carbon-components-ember/components';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

<template>
  <DataTable
    @rows={{ROWS}}
    @headers={{HEADERS}}
    @isSortable={{false}}
    @locale="en"
    @size="lg"
    @stickyHeader={{false}}
    @useStaticWidth={{false}}
    @useZebraStyles={{false}}
  />
</template>
```
