# Table/TableExpandRow

`TableExpandRow` is a row with a button that expands the `TableExpandedRow` after it, as Carbon React's `TableExpandRow` and `TableExpandedRow`. `TableExpandHeader` heads the button column, and with `@enableToggle` it adds an expand all button. They keep no state: pass `@isExpanded` and handle `@onExpand`. `@colSpan` on `TableExpandedRow` spans the table's columns, counting the button column.

The row's `decorator` block puts its AI label in the row's first cell, which Carbon React does with a `TableDecoratorRow` child; it yields an `AILabel` set up for the cell. An empty `<:decorator></:decorator>`, without `as |AILabel|`, renders that cell empty, so a row without a label lines up with the labelled ones. The header row needs a cell for the labels too, before `TableExpandHeader`.

```gts
<Table>
  <TableHead>
    <TableRow>
      <TableExpandHeader />
      <TableHeader>Name</TableHeader>
    </TableRow>
  </TableHead>
  <TableBody>
    <TableExpandRow
      @isExpanded={{this.expanded}}
      @onExpand={{this.toggle}}
      @ariaLabel="Expand row"
    >
      <TableCell>Load Balancer 3</TableCell>
    </TableExpandRow>
    {{#if this.expanded}}
      <TableExpandedRow @colSpan={{2}}>Details</TableExpandedRow>
    {{/if}}
  </TableBody>
</Table>
```

```js
import { TableExpandRow } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@ariaControls` | `string` |  | The `id`s of the `TableExpandedRow`s the button controls, separated by spaces. |
| `@ariaLabel` | `string` |  | Labels the expand button for assistive technology. |
| `@expandHeader` | `string` | `'expand'` | The `id` of the `TableExpandHeader` above the expand button. |
| `@expandIconDescription` | `string` |  | The expand button's title, and the chevron's label. |
| `@isExpanded` | `boolean` |  | Whether the row is expanded. |
| `@isSelected` | `boolean` |  | Styles the row as selected. |
| `@onExpand` (required) | `(event: MouseEvent) => void` |  | Called when the expand button is clicked. |

## Blocks

- default block: The row's cells, after the expand button's.
- `<:decorator>`: **Experimental:** the row's AI label, in a cell before the expand button's, as a `TableDecoratorRow` child in Carbon React. Yields an `AILabel` already set up for it. The row takes Carbon's AI row styles, so put only an AI label here. The block renders only with `as \|AILabel\|`. Without it, the cell is empty and anything in the block is left out, as React's `<TableDecoratorRow decorator={null} />` does: `<:decorator></:decorator>` lines a row without a label up with the labelled ones.
  - yields `AILabel` (component)

## Element

`...attributes` are applied to `HTMLTableRowElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  Table,
  TableBody,
  TableCell,
  TableExpandHeader,
  TableExpandRow,
  TableExpandedRow,
  TableHead,
  TableHeader,
  TableRow,
} from 'carbon-components-ember/components';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

const onExpand = (...values: unknown[]) => console.log('onExpand', ...values);

const state = trackedObject<Record<string, boolean>>({});
const isOpen = (id: string) => Boolean(state[id]);

const toggle = (id: string) => (event: MouseEvent) => {
  state[id] = !state[id];
  onExpand(event);
};

<template>
  <Table aria-label="Load balancers">
    <TableHead>
      <TableRow>
        <TableExpandHeader>
          <span class="cds--visually-hidden">Expand rows</span>
        </TableExpandHeader>
        {{#each HEADERS as |header|}}
          <TableHeader>{{header.header}}</TableHeader>
        {{/each}}
      </TableRow>
    </TableHead>
    <TableBody>
      {{#each ROWS as |row|}}
        <TableExpandRow
          @isExpanded={{isOpen row.id}}
          @onExpand={{toggle row.id}}
          @ariaLabel="Expand current row"
        >
          <TableCell>{{row.name}}</TableCell>
          <TableCell>{{row.protocol}}</TableCell>
          <TableCell>{{row.port}}</TableCell>
          <TableCell>{{row.rule}}</TableCell>
          <TableCell>{{row.attached_groups}}</TableCell>
          <TableCell>{{row.status}}</TableCell>
        </TableExpandRow>
        {{#if (isOpen row.id)}}
          <TableExpandedRow @colSpan={{7}}>
            Details of
            {{row.name}}
          </TableExpandedRow>
        {{/if}}
      {{/each}}
    </TableBody>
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

### Batch Expansion

```gts
// As in an example above: app/fixtures/data-table.gts.

import { trackedObject } from '@ember/reactive/collections';
import {
  Table,
  TableBody,
  TableCell,
  TableExpandHeader,
  TableExpandRow,
  TableExpandedRow,
  TableHead,
  TableHeader,
  TableRow,
} from 'carbon-components-ember/components';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

const onExpand = (...values: unknown[]) => console.log('onExpand', ...values);

const state = trackedObject<Record<string, boolean>>({});
const allExpanded = () => ROWS.every((row) => state[row.id]);

const toggleAll = (event: MouseEvent) => {
  const next = !allExpanded();

  onExpand(event);

  for (const row of ROWS) {
    state[row.id] = next;
  }
};

const isOpen = (id: string) => Boolean(state[id]);

const toggle = (id: string) => (event: MouseEvent) => {
  state[id] = !state[id];
  onExpand(event);
};

<template>
  <Table aria-label="Load balancers">
    <TableHead>
      <TableRow>
        <TableExpandHeader
          @enableToggle={{true}}
          @isExpanded={{(allExpanded)}}
          @onExpand={{toggleAll}}
          @ariaLabel="Expand all rows"
        />
        {{#each HEADERS as |header|}}
          <TableHeader>{{header.header}}</TableHeader>
        {{/each}}
      </TableRow>
    </TableHead>
    <TableBody>
      {{#each ROWS as |row|}}
        <TableExpandRow
          @isExpanded={{isOpen row.id}}
          @onExpand={{toggle row.id}}
          @ariaLabel="Expand current row"
        >
          <TableCell>{{row.name}}</TableCell>
          <TableCell>{{row.protocol}}</TableCell>
          <TableCell>{{row.port}}</TableCell>
          <TableCell>{{row.rule}}</TableCell>
          <TableCell>{{row.attached_groups}}</TableCell>
          <TableCell>{{row.status}}</TableCell>
        </TableExpandRow>
        {{#if (isOpen row.id)}}
          <TableExpandedRow @colSpan={{7}}>
            Details of
            {{row.name}}
          </TableExpandedRow>
        {{/if}}
      {{/each}}
    </TableBody>
  </Table>
</template>
```

### AI Label With Expansion

```gts
// As in an example above: ROWS.

import { trackedObject } from '@ember/reactive/collections';
import {
  Table,
  TableBody,
  TableCell,
  TableExpandHeader,
  TableExpandRow,
  TableExpandedRow,
  TableHead,
  TableHeader,
  TableRow,
} from 'carbon-components-ember/components';
import { ROWS } from '../fixtures/data-table.gts';

const onExpand = (...values: unknown[]) => console.log('onExpand', ...values);

const state = trackedObject<Record<string, boolean>>({});
const isOpen = (id: string) => Boolean(state[id]);

const toggle = (id: string) => (event: MouseEvent) => {
  state[id] = !state[id];
  onExpand(event);
};

<template>
  <Table aria-label="Load balancers">
    <TableHead>
      <TableRow>
        <th scope="col"><span class="cds--visually-hidden">AI label</span></th>
        <TableExpandHeader>
          <span class="cds--visually-hidden">Expand rows</span>
        </TableExpandHeader>
        <TableHeader>Name</TableHeader>
        <TableHeader>Status</TableHeader>
      </TableRow>
    </TableHead>
    <TableBody>
      {{#each ROWS as |row|}}
        <TableExpandRow
          @isExpanded={{isOpen row.id}}
          @onExpand={{toggle row.id}}
          @ariaLabel="Expand current row"
        >
          <:decorator as |AILabel|>
            <AILabel @ariaLabel="AI Explained" />
          </:decorator>
          <:default>
            <TableCell>{{row.name}}</TableCell>
            <TableCell>{{row.status}}</TableCell>
          </:default>
        </TableExpandRow>
        {{#if (isOpen row.id)}}
          <TableExpandedRow @colSpan={{4}}>
            Details of
            {{row.name}}
          </TableExpandedRow>
        {{/if}}
      {{/each}}
    </TableBody>
  </Table>
</template>

// app/fixtures/data-table.gts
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
```
