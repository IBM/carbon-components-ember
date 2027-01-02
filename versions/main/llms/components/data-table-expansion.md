# DataTable/Expansion

A `table.TableExpandRow @row={{row}}` toggles its row, and the table keeps which rows are expanded. Follow it with a `table.TableExpandedRow @row={{row}} @colSpan={{n}}` for the details, where `n` is the columns plus one. `table.TableExpandHeader` heads the expand column, and expands every row at once with `@enableToggle`.

```gts
<table.TableExpandHeader @enableToggle={{true}} />
{{#each table.rows key="id" as |row|}}
  <table.TableExpandRow @row={{row}}>
    {{! the row's cells }}
  </table.TableExpandRow>
  <table.TableExpandedRow @row={{row}} @colSpan={{7}}>Details</table.TableExpandedRow>
{{/each}}
```

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/data-table.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/data-table/usage) | [Accessibility](https://www.carbondesignsystem.com/components/data-table/accessibility)

```js
import { DataTable } from 'carbon-components-ember/components';
```

## Programmatic expansion

To expand or collapse rows from a control of your own, call the yielded `table.expandRow` with a row's id, or `table.expandAll`. A row with `isExpanded: true` in `@rows` starts expanded.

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

`table.TableExpandHeader`, `table.TableExpandRow` and `table.TableExpandedRow` add row-level expansion: a row's chevron shows its expanded row and calls `@onExpand`.

```gts
import {
  DataTable,
  TableBody,
  TableHead,
  TableRow,
} from 'carbon-components-ember/components';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

const onExpand = (...values: unknown[]) => console.log('onExpand', ...values);
const onClick = (...values: unknown[]) => console.log('onClick', ...values);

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
    <table.TableContainer
      @title="DataTable"
      @description="With expansion"
      as |Table|
    >
      <Table>
        <TableHead>
          <TableRow>
            <table.TableExpandHeader><span class="cds--visually-hidden">Expand
                row</span></table.TableExpandHeader>
            {{#each table.headers key="key" as |header|}}
              <table.TableHeader
                @header={{header}}
              >{{header.header}}</table.TableHeader>
            {{/each}}
          </TableRow>
        </TableHead>
        <TableBody>
          {{#each table.rows key="id" as |row|}}
            <table.TableExpandRow
              @row={{row}}
              @onExpand={{onExpand}}
              {{on "click" onClick}}
            >
              {{#each row.cells key="id" as |cell|}}
                <table.TableCell @cell={{cell}}>{{cell.value}}</table.TableCell>
              {{/each}}
            </table.TableExpandRow>
            <table.TableExpandedRow @row={{row}} @colSpan={{7}}>
              {{! React uses an h6; h3 keeps the heading order valid below the table title's h2. }}
              <h3>Expandable row content</h3>
              <div>Description here</div>
            </table.TableExpandedRow>
          {{/each}}
        </TableBody>
      </Table>
    </table.TableContainer>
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

### Sticky Header

```gts
// As in an example above: app/fixtures/data-table.gts.

import {
  DataTable,
  TableBody,
  TableHead,
  TableRow,
} from 'carbon-components-ember/components';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

const onExpand = (...values: unknown[]) => console.log('onExpand', ...values);
const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <DataTable
    @rows={{ROWS}}
    @headers={{HEADERS}}
    @isSortable={{false}}
    @locale="en"
    @size="lg"
    @stickyHeader={{true}}
    @useStaticWidth={{false}}
    @useZebraStyles={{false}}
    as |table|
  >
    <table.TableContainer
      @title="DataTable"
      @description="With expansion"
      as |Table|
    >
      <Table>
        <TableHead>
          <TableRow>
            <table.TableExpandHeader><span class="cds--visually-hidden">Expand
                row</span></table.TableExpandHeader>
            {{#each table.headers key="key" as |header|}}
              <table.TableHeader
                @header={{header}}
              >{{header.header}}</table.TableHeader>
            {{/each}}
          </TableRow>
        </TableHead>
        <TableBody>
          {{#each table.rows key="id" as |row|}}
            <table.TableExpandRow
              @row={{row}}
              @onExpand={{onExpand}}
              {{on "click" onClick}}
            >
              {{#each row.cells key="id" as |cell|}}
                <table.TableCell @cell={{cell}}>{{cell.value}}</table.TableCell>
              {{/each}}
            </table.TableExpandRow>
            <table.TableExpandedRow @row={{row}} @colSpan={{7}}>
              {{! React uses an h6; h3 keeps the heading order valid below the table title's h2. }}
              <h3>Expandable row content</h3>
              <div>Description here</div>
            </table.TableExpandedRow>
          {{/each}}
        </TableBody>
      </Table>
    </table.TableContainer>
  </DataTable>
</template>
```

### Batch Expansion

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
    @size="lg"
    @stickyHeader={{false}}
    @useStaticWidth={{false}}
    @useZebraStyles={{false}}
    as |table|
  >
    <table.TableContainer
      @title="DataTable"
      @description="With batch expansion"
      as |Table|
    >
      <Table>
        <TableHead>
          <TableRow>
            <table.TableExpandHeader @enableToggle={{true}} />
            {{#each table.headers key="key" as |header|}}
              <table.TableHeader
                @header={{header}}
              >{{header.header}}</table.TableHeader>
            {{/each}}
          </TableRow>
        </TableHead>
        <TableBody>
          {{#each table.rows key="id" as |row|}}
            <table.TableExpandRow @row={{row}}>
              {{#each row.cells key="id" as |cell|}}
                <table.TableCell @cell={{cell}}>{{cell.value}}</table.TableCell>
              {{/each}}
            </table.TableExpandRow>
            <table.TableExpandedRow @row={{row}} @colSpan={{7}}>
              <h3>Expandable row content</h3>
              <div>Description here</div>
            </table.TableExpandedRow>
          {{/each}}
        </TableBody>
      </Table>
    </table.TableContainer>
  </DataTable>
</template>
```

### Batch Expansion Multiple Tables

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
  {{#each (array 1 2)}}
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
      <table.TableContainer
        @title="DataTable"
        @description="With batch expansion"
        as |Table|
      >
        <Table>
          <TableHead>
            <TableRow>
              <table.TableExpandHeader @enableToggle={{true}} />
              {{#each table.headers key="key" as |header|}}
                <table.TableHeader
                  @header={{header}}
                >{{header.header}}</table.TableHeader>
              {{/each}}
            </TableRow>
          </TableHead>
          <TableBody>
            {{#each table.rows key="id" as |row|}}
              <table.TableExpandRow @row={{row}}>
                {{#each row.cells key="id" as |cell|}}
                  <table.TableCell
                    @cell={{cell}}
                  >{{cell.value}}</table.TableCell>
                {{/each}}
              </table.TableExpandRow>
              <table.TableExpandedRow @row={{row}} @colSpan={{7}}>
                <h3>Expandable row content</h3>
                <div>Description here</div>
              </table.TableExpandedRow>
            {{/each}}
          </TableBody>
        </Table>
      </table.TableContainer>
    </DataTable>
  {{/each}}
</template>
```
