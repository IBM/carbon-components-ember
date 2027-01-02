# DataTable/Dynamic

`DataTable` follows the `@rows` and `@headers` it is given: rows and headers can be added at any time, and the sort, the filter, and the selection and expansion of the rows that stay carry over. A row that leaves `@rows` loses its selection and expansion. Replace the arrays, as here, rather than changing them in place.

```gts
<DataTable @rows={{this.rows}} @headers={{this.headers}} as |table|>
  {{! the table }}
</DataTable>
```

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
  DataTable,
  IconIndicator,
  TableBatchAction,
  TableBody,
  TableHead,
  TableRow,
} from 'carbon-components-ember/components';
import Download from 'carbon-components-ember/components/icons/download';
import Save from 'carbon-components-ember/components/icons/save';
import TrashCan from 'carbon-components-ember/components/icons/trash-can';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

import type {
  DataTableHeader,
  DataTableInputRow,
} from 'carbon-components-ember/components/data-table';
import type { IconIndicatorKind } from 'carbon-components-ember/components/icon-indicator';

interface Status {
  kind: IconIndicatorKind;
  label: string;
}

const STATUSES: Record<string, Status> = {
  Disabled: { kind: 'failed', label: 'Failed' },
  Starting: { kind: 'in-progress', label: 'In progress' },
  Active: { kind: 'succeeded', label: 'Succeeded' },
};

// A row's status as an indicator, as React's `IconIndicator` in its cell.
const INITIAL_ROWS: DataTableInputRow[] = ROWS.map((row) => ({
  ...row,
  status: STATUSES[row.status],
}));

const status = (value: unknown) =>
  typeof value === 'object' && value !== null && 'kind' in value
    ? (value as Status)
    : undefined;

const text = (value: unknown) =>
  typeof value === 'string' || typeof value === 'number' ? value : '';

const matches = (row: DataTableInputRow, search: string) =>
  search === '' ||
  Object.values(row).some(
    (value) =>
      typeof value === 'string' && value.toLowerCase().includes(search),
  );

const onBatchAction = (...values: unknown[]) =>
  console.log('onBatchAction', ...values);

const state = trackedObject<{
  rows: DataTableInputRow[];
  headers: DataTableHeader[];
  id: number;
  search: string;
}>({ rows: INITIAL_ROWS, headers: HEADERS, id: 0, search: '' });

const shown = () =>
  state.rows.filter((row) => matches(row, state.search.trim().toLowerCase()));

const search = (_event: unknown, value?: string) => {
  state.search = value ?? '';
};

// Every column: the expand and select cells, and the headers.
const colSpan = () => state.headers.length + 2;

const addHeader = () => {
  const length = state.headers.length;
  const header = { key: `header_${length}`, header: `Header ${length}` };

  state.rows = state.rows.map((row) => ({
    ...row,
    [header.key]: header.header,
  }));
  state.headers = [...state.headers, header];
};

const addRow = () => {
  const id = state.id + 1;
  const row: DataTableInputRow = {
    id: `${id}`,
    name: `New Row ${id}`,
    protocol: 'HTTP',
    port: id * 100,
    rule: id % 2 === 0 ? 'Round robin' : 'DNS delegation',
    attached_groups: `Row ${id}'s VM Groups`,
    status: 'Starting',
  };

  for (const { key, header } of state.headers) {
    if (row[key] === undefined) {
      row[key] = header;
    }
  }

  const index = (id * 2) % (state.rows.length + 1);

  state.id = id;
  state.rows = [...state.rows.slice(0, index), row, ...state.rows.slice(index)];
};

<template>
  <DataTable
    @rows={{(shown)}}
    @headers={{state.headers}}
    @isSortable={{false}}
    @locale="en"
    @radio={{false}}
    @size="lg"
    @stickyHeader={{false}}
    @useStaticWidth={{false}}
    @useZebraStyles={{false}}
    as |table|
  >
    <table.TableContainer
      @title="DataTable"
      @description="Use the toolbar menu to add rows and headers"
      as |Table|
    >
      <table.TableToolbar as |Content|>
        <table.TableBatchActions>
          <TableBatchAction
            tabindex={{if table.batchActionProps.shouldShowBatchActions 0 -1}}
            @iconDescription="Delete the selected rows"
            @renderIcon={{TrashCan}}
            {{on "click" (fn onBatchAction "Delete" table.selectedRows)}}
          >Delete</TableBatchAction>
          <TableBatchAction
            tabindex={{if table.batchActionProps.shouldShowBatchActions 0 -1}}
            @iconDescription="Save the selected rows"
            @renderIcon={{Save}}
            {{on "click" (fn onBatchAction "Save" table.selectedRows)}}
          >Save</TableBatchAction>
          <TableBatchAction
            tabindex={{if table.batchActionProps.shouldShowBatchActions 0 -1}}
            @iconDescription="Download the selected rows"
            @renderIcon={{Download}}
            {{on "click" (fn onBatchAction "Download" table.selectedRows)}}
          >Download</TableBatchAction>
        </table.TableBatchActions>
        <Content
          aria-hidden={{if
            table.batchActionProps.shouldShowBatchActions
            "true"
            "false"
          }}
          as |Search Menu|
        >
          <Search
            tabindex={{if table.batchActionProps.shouldShowBatchActions -1 0}}
            @onChange={{search}}
          />
          <Menu
            tabindex={{if table.batchActionProps.shouldShowBatchActions -1 0}}
            as |Action|
          >
            <Action {{on "click" addRow}}>Add row</Action>
            <Action {{on "click" addHeader}}>Add header</Action>
          </Menu>
        </Content>
      </table.TableToolbar>
      <Table>
        <TableHead>
          <TableRow>
            <table.TableExpandHeader><span class="cds--visually-hidden">Expand
                row</span></table.TableExpandHeader>
            <table.TableSelectAll />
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
              <table.TableSelectRow @row={{row}} />
              {{#each row.cells key="id" as |cell|}}
                <table.TableCell @cell={{cell}}>
                  {{#let (status cell.value) as |indicator|~}}
                    {{~#if indicator~}}
                      <IconIndicator
                        @kind={{indicator.kind}}
                        @label={{indicator.label}}
                      />
                    {{~else~}}
                      {{text cell.value}}
                    {{~/if~}}
                  {{~/let}}
                </table.TableCell>
              {{/each}}
            </table.TableExpandRow>
            <table.TableExpandedRow @row={{row}} @colSpan={{(colSpan)}}>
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
