# DataTable/Toolbar

`table.TableToolbar` takes the table's size when it is `xs` or `sm`, and yields `Content`, which yields the toolbar's search and menu with that size. The search expands on focus unless it is `@persistent`; give it `@onChange={{table.onInputChange}}` to filter the table. The menu yields `TableToolbarAction`s, which take `{{on "click"}}`.

```gts
<table.TableToolbar as |Content|>
  <Content as |Search Menu|>
    <Search @persistent={{true}} @onChange={{table.onInputChange}} />
    <Menu as |Action|>
      <Action {{on "click" this.refresh}}>Refresh</Action>
    </Menu>
    <Button @kind="primary">Add</Button>
  </Content>
</table.TableToolbar>
```

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/data-table.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/data-table/usage) | [Accessibility](https://www.carbondesignsystem.com/components/data-table/accessibility)

```js
import { DataTable } from 'carbon-components-ember/components';
```

## Overflow Menu

A row's own actions go in an `OverflowMenu` in its last cell: a `TableCell` with the class `cds--table-column-menu`. Set `@flipped={{true}}` on the menu, so it opens inward from the table's edge, and add a `TableHeader` for that column with a name only screen readers get. [With Overflow Menu](#with-overflow-menu) shows it.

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

`table.TableToolbar` yields a `Content` that holds a search, a menu of actions and a button. The search filters the rows through `@onChange={{table.onInputChange}}`.

```gts
import {
  Button,
  DataTable,
  TableBody,
  TableHead,
  TableRow,
} from 'carbon-components-ember/components';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

const onAction = (...values: unknown[]) => console.log('onAction', ...values);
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
      @description="With toolbar"
      as |Table|
    >
      <table.TableToolbar as |Content|>
        <Content as |Search Menu|>
          <Search @persistent={{false}} @onChange={{table.onInputChange}} />
          <Menu as |Action|>
            <Action {{on "click" (fn onAction "Action 1")}}>Action 1</Action>
            <Action {{on "click" (fn onAction "Action 2")}}>Action 2</Action>
            <Action {{on "click" (fn onAction "Action 3")}}>Action 3</Action>
          </Menu>
          <Button @kind="primary" {{on "click" onClick}}>Primary Button</Button>
        </Content>
      </table.TableToolbar>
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

### Persistent Toolbar

```gts
// As in an example above: app/fixtures/data-table.gts.

import {
  Button,
  DataTable,
  TableBody,
  TableHead,
  TableRow,
} from 'carbon-components-ember/components';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

const onAction = (...values: unknown[]) => console.log('onAction', ...values);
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
      @description="With toolbar"
      as |Table|
    >
      <table.TableToolbar as |Content|>
        <Content as |Search Menu|>
          <Search @persistent={{true}} @onChange={{table.onInputChange}} />
          <Menu as |Action|>
            <Action {{on "click" (fn onAction "Action 1")}}>Action 1</Action>
            <Action {{on "click" (fn onAction "Action 2")}}>Action 2</Action>
            <Action {{on "click" (fn onAction "Action 3")}}>Action 3</Action>
          </Menu>
          <Button @kind="primary" {{on "click" onClick}}>Primary Button</Button>
        </Content>
      </table.TableToolbar>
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

### Small Persistent Toolbar

```gts
// As in an example above: app/fixtures/data-table.gts.

import {
  Button,
  DataTable,
  TableBody,
  TableHead,
  TableRow,
} from 'carbon-components-ember/components';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

const onAction = (...values: unknown[]) => console.log('onAction', ...values);
const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <DataTable
    @rows={{ROWS}}
    @headers={{HEADERS}}
    @isSortable={{false}}
    @locale="en"
    @size="sm"
    @stickyHeader={{false}}
    @useStaticWidth={{false}}
    @useZebraStyles={{false}}
    as |table|
  >
    <table.TableContainer
      @title="DataTable"
      @description="With toolbar"
      as |Table|
    >
      <table.TableToolbar as |Content|>
        <Content as |Search Menu|>
          <Search @persistent={{true}} @onChange={{table.onInputChange}} />
          <Menu as |Action|>
            <Action {{on "click" (fn onAction "Action 1")}}>Action 1</Action>
            <Action {{on "click" (fn onAction "Action 2")}}>Action 2</Action>
            <Action {{on "click" (fn onAction "Action 3")}}>Action 3</Action>
          </Menu>
          <Button @kind="primary" {{on "click" onClick}}>Primary Button</Button>
        </Content>
      </table.TableToolbar>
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

### With Overflow Menu

```gts
// As in an example above: app/fixtures/data-table.gts.

import {
  Button,
  DataTable,
  OverflowMenu,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from 'carbon-components-ember/components';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

const onAction = (...values: unknown[]) => console.log('onAction', ...values);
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
    @overflowMenuOnHover={{false}}
    as |table|
  >
    <table.TableContainer
      @title="DataTable"
      @description="With overflow menu"
      as |Table|
    >
      <table.TableToolbar as |Content|>
        <Content as |Search Menu|>
          <Search @persistent={{false}} @onChange={{table.onInputChange}} />
          <Menu as |Action|>
            <Action {{on "click" (fn onAction "Action 1")}}>Action 1</Action>
            <Action {{on "click" (fn onAction "Action 2")}}>Action 2</Action>
            <Action {{on "click" (fn onAction "Action 3")}}>Action 3</Action>
          </Menu>
          <Button @kind="primary" {{on "click" onClick}}>Primary Button</Button>
        </Content>
      </table.TableToolbar>
      <Table>
        <TableHead>
          <TableRow>
            {{#each table.headers key="key" as |header|}}
              <table.TableHeader
                @header={{header}}
              >{{header.header}}</table.TableHeader>
            {{/each}}
            <TableHeader><span class="cds--visually-hidden">Overflow actions</span></TableHeader>
          </TableRow>
        </TableHead>
        <TableBody>
          {{#each table.rows key="id" as |row|}}
            <table.TableRow @row={{row}}>
              {{#each row.cells key="id" as |cell|}}
                <table.TableCell @cell={{cell}}>{{cell.value}}</table.TableCell>
              {{/each}}
              <TableCell class="cds--table-column-menu">
                <OverflowMenu @size="sm" @flipped={{true}} as |Item|>
                  <Item @itemText="Stop app" />
                  <Item @itemText="Restart app" />
                  <Item @itemText="Rename app" />
                </OverflowMenu>
              </TableCell>
            </table.TableRow>
          {{/each}}
        </TableBody>
      </Table>
    </table.TableContainer>
  </DataTable>
</template>
```
