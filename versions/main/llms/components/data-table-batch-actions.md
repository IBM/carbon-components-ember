# DataTable/Batch Actions

`table.TableBatchActions` is the batch bar for the table's selected rows, shown once a row is selected and wired to the table's `Cancel`. Give it `TableBatchAction`s, and read the rows to act on from the yielded `table.selectedRows`. It goes in `table.TableToolbar`, next to its `Content`.

```gts
<table.TableToolbar as |Content|>
  <table.TableBatchActions>
    <TableBatchAction @renderIcon={{TrashCan}} {{on "click" (fn this.remove table.selectedRows)}}>Delete</TableBatchAction>
  </table.TableBatchActions>
  <Content as |Search|>
    <Search @onChange={{table.onInputChange}} />
  </Content>
</table.TableToolbar>
```

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/data-table.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/data-table/usage) | [Accessibility](https://www.carbondesignsystem.com/components/data-table/accessibility)

```js
import { DataTable } from 'carbon-components-ember/components';
```

## Keyboard and screen readers

The batch bar covers the toolbar's search and buttons, and both stay on the page. Give each of their controls a `tabindex` that depends on `table.batchActionProps.shouldShowBatchActions`, so <kbd>Tab</kbd> reaches only the ones that show, and hide the toolbar's `Content` from screen readers with `aria-hidden` while the bar is over it. [Default](#default) does both.

## Rows a search hides

A selected row stays selected when a search hides it, and `table.selectedRows` still has it, so say how many rows an action is about to change.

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

`TableBatchActions` replaces the toolbar with its `TableBatchAction`s while rows are selected. Each action gets the selected rows, and `table.batchActionProps` says whether the bar is showing.

```gts
import {
  Button,
  DataTable,
  TableBatchAction,
  TableBody,
  TableHead,
  TableRow,
} from 'carbon-components-ember/components';
import Download from 'carbon-components-ember/components/icons/download';
import Save from 'carbon-components-ember/components/icons/save';
import TrashCan from 'carbon-components-ember/components/icons/trash-can';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

const onBatchAction = (...values: unknown[]) =>
  console.log('onBatchAction', ...values);
const onToolbarAction = (...values: unknown[]) =>
  console.log('onToolbarAction', ...values);
const onAdd = (...values: unknown[]) => console.log('onAdd', ...values);
const onSelectRow = (...values: unknown[]) =>
  console.log('onSelectRow', ...values);

<template>
  <DataTable
    @rows={{ROWS}}
    @headers={{HEADERS}}
    @isSortable={{false}}
    @locale="en"
    @overflowMenuOnHover={{true}}
    @size="lg"
    @stickyHeader={{false}}
    @useStaticWidth={{false}}
    @useZebraStyles={{false}}
    as |table|
  >
    <table.TableContainer
      @title="DataTable"
      @description="With batch actions"
      as |Table|
    >
      <table.TableToolbar as |Content|>
        <table.TableBatchActions>
          <TableBatchAction
            tabindex={{if table.batchActionProps.shouldShowBatchActions 0 -1}}
            @renderIcon={{TrashCan}}
            {{on "click" (fn onBatchAction "Delete" table.selectedRows)}}
          >Delete</TableBatchAction>
          <TableBatchAction
            tabindex={{if table.batchActionProps.shouldShowBatchActions 0 -1}}
            @renderIcon={{Save}}
            {{on "click" (fn onBatchAction "Save" table.selectedRows)}}
          >Save</TableBatchAction>
          <TableBatchAction
            tabindex={{if table.batchActionProps.shouldShowBatchActions 0 -1}}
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
            @onChange={{table.onInputChange}}
          />
          <Menu
            tabindex={{if table.batchActionProps.shouldShowBatchActions -1 0}}
            as |Action|
          >
            <Action {{on "click" (fn onToolbarAction "Action 1")}}>Action 1</Action>
            <Action {{on "click" (fn onToolbarAction "Action 2")}}>Action 2</Action>
            <Action {{on "click" (fn onToolbarAction "Action 3")}}>Action 3</Action>
          </Menu>
          <Button
            tabindex={{if table.batchActionProps.shouldShowBatchActions -1 0}}
            @kind="primary"
            {{on "click" onAdd}}
          >Add new</Button>
        </Content>
      </table.TableToolbar>
      <Table>
        <TableHead>
          <TableRow>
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
            <table.TableRow @row={{row}}>
              <table.TableSelectRow @row={{row}} @onChange={{onSelectRow}} />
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
