# Table/TableSelectRow

`TableSelectRow` is the cell that selects a row, as Carbon React's. It renders a checkbox, or a radio button with `@radio={{true}}` for a single selection (give the rows the same `@name`). `@onSelect` receives the `click` event, and `@onChange` the new state, the control's `id` (a radio button's `name`) and the `change` event. Keep the selection yourself and pass `@checked`. `@ariaLabel` names the control, and `class` and other attributes go on the `<td>`.

```gts
<TableRow @isSelected={{this.isSelected "a"}}>
  <TableSelectRow
    @id="select-a"
    @name="rows"
    @radio={{true}}
    @ariaLabel="Select Load Balancer 3"
    @checked={{this.isSelected "a"}}
    @onSelect={{this.select "a"}}
  />
  <TableCell>Load Balancer 3</TableCell>
</TableRow>
```

```js
import { TableSelectRow } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@ariaLabel` | `string` |  | Names the control: Carbon React's `aria-label`. |
| `@checked` | `boolean` |  | Whether the row is selected. The control goes back to this unless you update it. |
| `@disabled` | `boolean` |  | Disables the control. |
| `@id` (required) | `string` |  | The `id` of the control. |
| `@name` | `string` |  | The `name` of the control. Defaults to a unique one. |
| `@onChange` | `(checked: boolean, name: string, event: Event) => void` |  | Called each time the control changes, with whether it is checked, its `id` (a radio button's `name`) and the `change` event. A radio button reports `true`, where Carbon React's reports its empty value's `false`. |
| `@onSelect` (required) | `(event: MouseEvent) => void` |  | Called with the `click` event when a user clicks the control. |
| `@radio` | `boolean` |  | Renders a radio button rather than a checkbox. |

## Element

`...attributes` are applied to `HTMLTableCellElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### With Radio Selection

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
  TableSelectRow,
} from 'carbon-components-ember/components';
import { ROWS } from '../fixtures/data-table.gts';

const onSelect = (...values: unknown[]) => console.log('onSelect', ...values);

const state = trackedObject<{ selected: string | null }>({
  selected: null,
});
const isSelected = (id: string) => state.selected === id;

const select = (id: string) => (event: MouseEvent) => {
  state.selected = id;
  onSelect(event);
};

<template>
  <Table aria-label="Load balancers">
    <TableHead>
      <TableRow>
        <TableHeader>Select</TableHeader>
        <TableHeader>Name</TableHeader>
        <TableHeader>Status</TableHeader>
      </TableRow>
    </TableHead>
    <TableBody>
      {{#each ROWS key="id" as |row|}}
        <TableRow @isSelected={{isSelected row.id}}>
          <TableSelectRow
            @id="select-{{row.id}}"
            @name="rows"
            @radio={{true}}
            @ariaLabel="Select {{row.name}}"
            @checked={{isSelected row.id}}
            @onSelect={{select row.id}}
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
