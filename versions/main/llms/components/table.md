# Table/Table

`Table` and its parts build a data table by hand, as Carbon React's `Table`, `TableHead`, `TableBody`, `TableRow`, `TableHeader` and `TableCell`, imported from `carbon-components-ember/components`. They render Carbon's markup and take its options (`@size`, `@useZebraStyles`, `@stickyHeader`, `@useStaticWidth`); the rows, sorting and selection are yours to keep. Wrap the table in `TableContainer` for a title and description. `@experimentalAutoAlign` top-aligns the cells once a cell's or header's text wraps.

```gts
<Table @size="md">
  <TableHead>
    <TableRow><TableHeader>Name</TableHeader></TableRow>
  </TableHead>
  <TableBody>
    <TableRow><TableCell>Load Balancer 3</TableCell></TableRow>
  </TableBody>
</Table>
```

```js
import { Table } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@stickyHeader` | `boolean` |  | Makes the header stay put while the rows scroll. |
| `@useStaticWidth` | `boolean` |  | Sets the table's width to `auto` rather than 100%. |
| `@useZebraStyles` | `boolean` |  | Stripes the rows. |
| `@isSortable` | `boolean` | `false` | Styles the sortable headers. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs" \| "xl"` | `'lg'` | The row height. |
| `@overflowMenuOnHover` | `boolean` | `true` | Whether an overflow menu in a row shows only on hover. |
| `@experimentalAutoAlign` | `boolean` | `false` | **Experimental:** top-aligns the cells when a body cell or a header label wraps its text. Measured when the table renders, when it resizes, once fonts have loaded and when `@size` changes. Might have performance issues; intended for smaller tables. |
| `@container` | `TableContainer` |  | The `TableContainer` it is in, which names the table by its title and description. Set by the container's yielded `Table`. |

## Blocks

- default block

## Element

`...attributes` are applied to `HTMLTableElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from 'carbon-components-ember/components';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

import type { TOC } from '@ember/component/template-only';

const Rows: TOC<{ Args: { twoLines?: boolean } }> = <template>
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
        <TableCell>
          {{#if @twoLines}}
            <div>{{row.name}}</div>
            <div class="cds--label">{{row.id}}</div>
          {{else}}
            {{row.name}}
          {{/if}}
        </TableCell>
        <TableCell>{{row.protocol}}</TableCell>
        <TableCell>{{row.port}}</TableCell>
        <TableCell>{{row.rule}}</TableCell>
        <TableCell>{{row.attached_groups}}</TableCell>
        <TableCell>{{row.status}}</TableCell>
      </TableRow>
    {{/each}}
  </TableBody>
</template>;

<template>
  <Table
    @size="lg"
    @useZebraStyles={{false}}
    @useStaticWidth={{false}}
    @stickyHeader={{false}}
    aria-label="Load balancers"
  >
    <Rows />
  </Table>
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

### Extra Small

```gts
// As in an example above: Rows, app/fixtures/data-table.gts.

import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from 'carbon-components-ember/components';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

import type { TOC } from '@ember/component/template-only';

<template>
  <Table
    @size="xs"
    @useZebraStyles={{false}}
    @useStaticWidth={{false}}
    @stickyHeader={{false}}
    aria-label="Load balancers"
  >
    <Rows />
  </Table>
</template>
```

### XL With Two Lines

```gts
// As in an example above: Rows, app/fixtures/data-table.gts.

import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from 'carbon-components-ember/components';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

import type { TOC } from '@ember/component/template-only';

<template>
  <Table @size="xl" @useZebraStyles={{false}} aria-label="Load balancers">
    <Rows @twoLines={{true}} />
  </Table>
</template>
```

### Auto Align

```gts
// As in an example above: Rows, app/fixtures/data-table.gts.

import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from 'carbon-components-ember/components';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

import type { TOC } from '@ember/component/template-only';

<template>
  <div class="table-table-story__narrow">
    <Table
      @size="lg"
      @useZebraStyles={{false}}
      @experimentalAutoAlign={{true}}
      aria-label="Load balancers"
      tabindex="0"
    >
      <Rows @twoLines={{true}} />
    </Table>
  </div>
</template>
```

### Zebra

```gts
// As in an example above: Rows, app/fixtures/data-table.gts.

import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from 'carbon-components-ember/components';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

import type { TOC } from '@ember/component/template-only';

<template>
  <Table
    @size="lg"
    @useZebraStyles={{true}}
    @useStaticWidth={{false}}
    @stickyHeader={{false}}
    aria-label="Load balancers"
  >
    <Rows />
  </Table>
</template>
```

### Sticky Header

```gts
// As in an example above: Rows, app/fixtures/data-table.gts.

import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from 'carbon-components-ember/components';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

import type { TOC } from '@ember/component/template-only';

<template>
  <Table
    @size="lg"
    @useZebraStyles={{false}}
    @useStaticWidth={{false}}
    @stickyHeader={{true}}
    aria-label="Load balancers"
    tabindex="0"
  >
    <Rows />
  </Table>
</template>
```

### Static Width

```gts
// As in an example above: Rows, app/fixtures/data-table.gts.

import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from 'carbon-components-ember/components';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

import type { TOC } from '@ember/component/template-only';

<template>
  <Table
    @size="lg"
    @useZebraStyles={{false}}
    @useStaticWidth={{true}}
    @stickyHeader={{false}}
    aria-label="Load balancers"
  >
    <Rows />
  </Table>
</template>
```
