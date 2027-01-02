# Table/TableSelectAll

`TableSelectAll` is the header cell that selects every row, as Carbon React's. `@onSelect` receives the `click` event; keep the selection yourself, and pass `@checked` when every row is selected or `@indeterminate` when only some are. `@ariaLabel` names the checkbox, and defaults to "Select all rows in the table". `class` and other attributes go on the `<th>`. Pair it with `TableSelectRow` in each row.

```gts
<TableHead>
  <TableRow>
    <TableSelectAll
      @id="select-all"
      @name="select-all"
      @checked={{this.all}}
      @indeterminate={{this.some}}
      @onSelect={{this.toggleAll}}
    />
    <TableHeader>Name</TableHeader>
  </TableRow>
</TableHead>
```

```js
import { TableSelectAll } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@ariaLabel` | `string` | `'Select all rows in the table'` | Names the checkbox: Carbon React's `aria-label`. |
| `@checked` | `boolean` |  | Whether every row is selected. The checkbox goes back to this unless you update it. |
| `@disabled` | `boolean` |  | Disables the checkbox. |
| `@id` (required) | `string` |  | The `id` of the checkbox. |
| `@indeterminate` | `boolean` |  | Whether only some of the rows are selected. |
| `@name` (required) | `string` |  | The `name` of the checkbox. |
| `@onSelect` (required) | `(event: MouseEvent) => void` |  | Called with the `click` event when a user clicks the checkbox. |

## Element

`...attributes` are applied to `HTMLTableCellElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
  TableSelectAll,
  TableSelectRow,
} from 'carbon-components-ember/components';
import { ROWS } from '../fixtures/data-table.gts';

const onSelect = (...values: unknown[]) => console.log('onSelect', ...values);

const state = trackedObject<{ selected: string[] }>({ selected: [] });
const all = () => state.selected.length === ROWS.length;
const some = () => state.selected.length > 0 && !all();
const isSelected = (id: string) => state.selected.includes(id);

const toggleAll = (event: MouseEvent) => {
  state.selected = all() ? [] : ROWS.map((row) => row.id);
  onSelect(event);
};

const toggle = (id: string) => () => {
  state.selected = isSelected(id)
    ? state.selected.filter((selected) => selected !== id)
    : [...state.selected, id];
};

<template>
  <Table aria-label="Load balancers">
    <TableHead>
      <TableRow>
        <TableSelectAll
          @id="select-all"
          @name="select-all"
          @checked={{(all)}}
          @indeterminate={{(some)}}
          @onSelect={{toggleAll}}
        />
        <TableHeader>Name</TableHeader>
        <TableHeader>Status</TableHeader>
      </TableRow>
    </TableHead>
    <TableBody>
      {{#each ROWS key="id" as |row|}}
        <TableRow @isSelected={{isSelected row.id}}>
          <TableSelectRow
            @id="select-{{row.id}}"
            @ariaLabel="Select {{row.name}}"
            @checked={{isSelected row.id}}
            @onSelect={{toggle row.id}}
          />
          <TableCell>{{row.name}}</TableCell>
          <TableCell>{{row.status}}</TableCell>
        </TableRow>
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
```
