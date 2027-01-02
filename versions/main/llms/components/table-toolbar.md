# Table/TableToolbar

`TableToolbar` sits above a table, as Carbon React's. Its yielded `Content` holds a search, a menu and your own buttons, and gives the search and menu the toolbar's `@size`. `TableToolbarSearch` expands when focused unless `@persistent`. `TableToolbarMenu` is an overflow menu of `TableToolbarAction`s; handle a click with `{{on "click"}}`.

```gts
<TableToolbar @size="sm" as |Content|>
  <Content as |Search Menu|>
    <Search @persistent={{true}} />
    <Menu as |Action|>
      <Action {{on "click" this.refresh}}>Refresh data</Action>
    </Menu>
    <Button @size="sm">Add</Button>
  </Content>
</TableToolbar>
```

```js
import { TableToolbar } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@size` | `"sm" \| "lg" \| "xs"` |  | The toolbar's size, which its search and menu take too. |

## Blocks

- default block: The toolbar's content, which yields its search and menu.
  - yields `TableToolbarContent` (component)

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import {
  Button,
  TableContainer,
  TableToolbar,
} from 'carbon-components-ember/components';
import { LoadBalancerRows } from '../fixtures/table.gts';

<template>
  <TableContainer
    @title="Load balancers"
    @description="With a toolbar"
    as |Table|
  >
    <TableToolbar as |Content|>
      <Content as |Search|>
        <Search />
        <Button @kind="primary">Primary Button</Button>
      </Content>
    </TableToolbar>
    <Table><LoadBalancerRows /></Table>
  </TableContainer>
</template>

// app/fixtures/table.gts
import {
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from 'carbon-components-ember/components';
import { HEADERS, ROWS } from './data-table.gts';

import type { TOC } from '@ember/component/template-only';

// The load balancers' head and body, to put in a hand-built `Table`.
export const LoadBalancerRows: TOC<{ Blocks: Record<string, never> }> =
  <template>
    <TableHead>
      <TableRow>
        {{#each HEADERS as |header|}}
          <TableHeader>{{header.header}}</TableHeader>
        {{/each}}
      </TableRow>
    </TableHead>
    <TableBody>
      {{#each ROWS as |row|}}
        <TableRow>
          <TableCell>{{row.name}}</TableCell>
          <TableCell>{{row.protocol}}</TableCell>
          <TableCell>{{row.port}}</TableCell>
          <TableCell>{{row.rule}}</TableCell>
          <TableCell>{{row.attached_groups}}</TableCell>
          <TableCell>{{row.status}}</TableCell>
        </TableRow>
      {{/each}}
    </TableBody>
  </template>;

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
// As in an example above: app/fixtures/table.gts, app/fixtures/data-table.gts.

import {
  Button,
  TableContainer,
  TableToolbar,
} from 'carbon-components-ember/components';
import { LoadBalancerRows } from '../fixtures/table.gts';

<template>
  <TableContainer
    @title="Load balancers"
    @description="With a persistent search"
    as |Table|
  >
    <TableToolbar as |Content|>
      <Content as |Search|>
        <Search @persistent={{true}} />
        <Button @kind="primary">Primary Button</Button>
      </Content>
    </TableToolbar>
    <Table><LoadBalancerRows /></Table>
  </TableContainer>
</template>
```

### Small Persistent Toolbar

```gts
// As in an example above: app/fixtures/table.gts, app/fixtures/data-table.gts.

import {
  Button,
  TableContainer,
  TableToolbar,
} from 'carbon-components-ember/components';
import { LoadBalancerRows } from '../fixtures/table.gts';

<template>
  <TableContainer
    @title="Load balancers"
    @description="With a small persistent toolbar"
    as |Table|
  >
    <TableToolbar @size="sm" as |Content|>
      <Content as |Search|>
        <Search @persistent={{true}} />
        <Button @kind="primary" @size="sm">Primary Button</Button>
      </Content>
    </TableToolbar>
    <Table @size="sm"><LoadBalancerRows /></Table>
  </TableContainer>
</template>
```

### With Overflow Menu

```gts
// As in an example above: app/fixtures/table.gts, app/fixtures/data-table.gts.

import {
  Button,
  TableContainer,
  TableToolbar,
} from 'carbon-components-ember/components';
import { LoadBalancerRows } from '../fixtures/table.gts';

const onRefresh = (...values: unknown[]) => console.log('onRefresh', ...values);

<template>
  <TableContainer
    @title="Load balancers"
    @description="With an overflow menu"
    as |Table|
  >
    <TableToolbar as |Content|>
      <Content as |Search Menu|>
        <Search @persistent={{true}} />
        <Menu as |Action|>
          <Action {{on "click" onRefresh}}>Refresh data</Action>
          <Action {{on "click" onRefresh}}>Download data</Action>
        </Menu>
        <Button @kind="primary">Primary Button</Button>
      </Content>
    </TableToolbar>
    <Table><LoadBalancerRows /></Table>
  </TableContainer>
</template>
```
