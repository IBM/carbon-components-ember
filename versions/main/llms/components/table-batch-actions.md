# Table/TableBatchActions

`TableBatchActions` replaces a table's toolbar while rows are selected, as Carbon React's. Show it with `@shouldShowBatchActions` and give it the selection's size in `@totalSelected`; `@onCancel` is called by Cancel, and `@onSelectAll` adds a "Select all" button with `@totalCount`. Its actions are `TableBatchAction`s (a button with an add icon unless you give another `@renderIcon`), and `@translateWithId` translates its messages. The table keeps the selection.

```gts
<TableBatchActions
  @shouldShowBatchActions={{this.selected.length}}
  @totalSelected={{this.selected.length}}
  @onCancel={{this.clearSelection}}
>
  <TableBatchAction @renderIcon={{Delete}} {{on "click" this.remove}}>Delete</TableBatchAction>
</TableBatchActions>
```

```js
import { TableBatchActions } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@onCancel` (required) | `(event: MouseEvent) => void` |  | Called when Cancel is pressed. |
| `@onSelectAll` | `(event: MouseEvent) => void` |  | Shows a "Select all" button, and is called when it is pressed. |
| `@shouldShowBatchActions` | `boolean` |  | Shows the bar. |
| `@totalCount` | `number` |  | The number of items in the table, for "Select all". |
| `@totalSelected` (required) | `number` |  | The number of selected items. |
| `@translateWithId` | `(id: TableBatchActionsTranslationId, args?: TableBatchActionsTranslationArgs \| undefined) => string \| undefined` |  | Returns the text for each message, or `undefined` for the app's translation (`carbon.i18n`), else Carbon's English. |

## Blocks

- default block: The actions: `TableBatchAction`s.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  TableBatchAction,
  TableBatchActions,
  TableContainer,
  TableToolbar,
} from 'carbon-components-ember/components';
import Delete from 'carbon-components-ember/components/icons/delete';
import Download from 'carbon-components-ember/components/icons/download';
import Save from 'carbon-components-ember/components/icons/save';
import { LoadBalancerRows } from '../fixtures/table.gts';

const onCancel = (...values: unknown[]) => console.log('onCancel', ...values);
const onSelectAll = (...values: unknown[]) =>
  console.log('onSelectAll', ...values);
const onAction = (...values: unknown[]) => console.log('onAction', ...values);

const state = trackedObject({ selected: 2 });

const cancel = () => {
  state.selected = 0;
  onCancel();
};

const selectAll = () => {
  state.selected = 8;
  onSelectAll();
};

const remove = () => onAction('Delete');
const save = () => onAction('Save');
const download = () => onAction('Download');

<template>
  <TableContainer
    @title="Load balancers"
    @description="With batch actions"
    as |Table|
  >
    <TableToolbar>
      <TableBatchActions
        @shouldShowBatchActions={{true}}
        @totalSelected={{state.selected}}
        @totalCount={{8}}
        @onCancel={{cancel}}
        @onSelectAll={{selectAll}}
      >
        <TableBatchAction @renderIcon={{Delete}} {{on "click" remove}}>
          Delete
        </TableBatchAction>
        <TableBatchAction @renderIcon={{Save}} {{on "click" save}}>
          Save
        </TableBatchAction>
        <TableBatchAction @renderIcon={{Download}} {{on "click" download}}>
          Download
        </TableBatchAction>
      </TableBatchActions>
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

### One Selected

```gts
// As in an example above: app/fixtures/table.gts, app/fixtures/data-table.gts.

import { trackedObject } from '@ember/reactive/collections';
import {
  TableBatchAction,
  TableBatchActions,
  TableContainer,
  TableToolbar,
} from 'carbon-components-ember/components';
import Delete from 'carbon-components-ember/components/icons/delete';
import Download from 'carbon-components-ember/components/icons/download';
import Save from 'carbon-components-ember/components/icons/save';
import { LoadBalancerRows } from '../fixtures/table.gts';

const onCancel = (...values: unknown[]) => console.log('onCancel', ...values);
const onSelectAll = (...values: unknown[]) =>
  console.log('onSelectAll', ...values);
const onAction = (...values: unknown[]) => console.log('onAction', ...values);

const state = trackedObject({ selected: 1 });

const cancel = () => {
  state.selected = 0;
  onCancel();
};

const selectAll = () => {
  state.selected = 8;
  onSelectAll();
};

const remove = () => onAction('Delete');
const save = () => onAction('Save');
const download = () => onAction('Download');

<template>
  <TableContainer
    @title="Load balancers"
    @description="With batch actions"
    as |Table|
  >
    <TableToolbar>
      <TableBatchActions
        @shouldShowBatchActions={{true}}
        @totalSelected={{state.selected}}
        @totalCount={{8}}
        @onCancel={{cancel}}
        @onSelectAll={{selectAll}}
      >
        <TableBatchAction @renderIcon={{Delete}} {{on "click" remove}}>
          Delete
        </TableBatchAction>
        <TableBatchAction @renderIcon={{Save}} {{on "click" save}}>
          Save
        </TableBatchAction>
        <TableBatchAction @renderIcon={{Download}} {{on "click" download}}>
          Download
        </TableBatchAction>
      </TableBatchActions>
    </TableToolbar>
    <Table><LoadBalancerRows /></Table>
  </TableContainer>
</template>
```
