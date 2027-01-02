# Table/TableContainer

`TableContainer` gives a hand-built table its title and description, as Carbon React's. It yields a `Table` that the title and description name for assistive technology (`aria-labelledby` and `aria-describedby`). Put an AI label or other decorator beside the title in the `<:decorator>` block.

```gts
<TableContainer @title="Load balancers" @description="Across all regions" as |Table|>
  <Table>…</Table>
</TableContainer>
```

```js
import { TableContainer } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@aiEnabled` | `boolean` |  | Marks the whole table as having AI generated content. |
| `@description` | `string` |  | A description shown under the title. |
| `@stickyHeader` | `boolean` |  | Makes the table's header stay put, and the container its full width. |
| `@title` | `string` |  | The table's title. |
| `@useStaticWidth` | `boolean` |  | Sizes the container to the table inside it, not to its parent. |

## Blocks

- default block: The table. `Table` names it by the title and description.
  - yields `Table` (component)
- `<:decorator>`: An AI label or other decorator, beside the title.

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import {
  TableBody,
  TableCell,
  TableContainer,
  TableHead,
  TableHeader,
  TableRow,
} from 'carbon-components-ember/components';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

<template>
  <TableContainer
    @title="Load balancers"
    @description="Across all regions"
    @stickyHeader={{false}}
    @useStaticWidth={{false}}
    as |Table|
  >
    <Table @stickyHeader={{false}}>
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
    </Table>
  </TableContainer>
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
  TableBody,
  TableCell,
  TableContainer,
  TableHead,
  TableHeader,
  TableRow,
} from 'carbon-components-ember/components';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

<template>
  <TableContainer
    @title="Load balancers"
    @description="Across all regions"
    @stickyHeader={{true}}
    @useStaticWidth={{false}}
    as |Table|
  >
    <Table @stickyHeader={{true}} tabindex="0">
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
    </Table>
  </TableContainer>
</template>
```
