# Table/TableHeader

`TableHeader` is a column header. With `@isSortable` it renders Carbon's sort button and icons; `@isSortHeader` and `@sortDirection` (`NONE`, `ASC` or `DESC`, as `sortStates`) say which header the table is sorted by, and an `{{on "click"}}` on the header runs when the button is clicked. The table keeps the sort state. `@translateWithId` translates the button's description. Put a column's AI label in the `<:decorator>` block.

```gts
<TableHeader
  @isSortable={{true}}
  @isSortHeader={{this.sortKey "name"}}
  @sortDirection={{this.direction}}
  {{on "click" this.sortByName}}
>Name</TableHeader>
```

```js
import { TableHeader } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@className` | `string` |  | Classes for the `<th>`, and for a sortable header's button, as Carbon React's `className`. `class` goes where the attributes go. |
| `@colSpan` | `number` |  | How many columns the header spans. |
| `@id` | `string` |  | The `id` of the `<th>`. |
| `@isSortHeader` | `boolean` |  | Whether the table is sorted by this header. |
| `@isSortable` | `boolean` | `false` | Lets users sort by this header. The header renders a button, which takes the attributes and modifiers, such as `{{on "click"}}`. |
| `@scope` | `string` | `'col'` | The `<th>`'s `scope`. |
| `@sortDirection` | `"NONE" \| "ASC" \| "DESC"` |  | The direction the table is sorted in, when this is the sort header. |
| `@translateWithId` | `(messageId: string, args: TableHeaderTranslateArgs) => string \| undefined` |  | Translates the sort button's description. It gets `carbon.table.header.icon.description` and what that description names, and `undefined` falls back to the app's translation (`carbon.i18n`), else Carbon's English. |

## Blocks

- default block: The header's label. A sortable header reads its text for the sort description once, when it renders.
- `<:decorator>`: **Experimental:** the column's AI label, shown after the header's label. Yields an `AILabel` already sized for the header. The header takes Carbon's AI column styles, so put only an AI label here.
  - yields `AILabel` (component)

## Element

`...attributes` are applied to `HTMLButtonElement | HTMLTableCellElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Sorting

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
  sortStates,
} from 'carbon-components-ember/components';
import { ROWS } from '../fixtures/data-table.gts';

import type { SortState } from 'carbon-components-ember/components/table/table-header';

const COLUMNS = [
  { key: 'name', label: 'Name' },
  { key: 'protocol', label: 'Protocol' },
  { key: 'port', label: 'Port' },
  { key: 'status', label: 'Status' },
] as const;

type Key = (typeof COLUMNS)[number]['key'];

const NEXT: Record<SortState, SortState> = {
  NONE: sortStates.ASC,
  ASC: sortStates.DESC,
  DESC: sortStates.NONE,
};

const state = trackedObject<{ key: Key | null; direction: SortState }>({
  key: null,
  direction: sortStates.NONE,
});

const sortBy = (key: Key) => () => {
  state.direction = state.key === key ? NEXT[state.direction] : 'ASC';
  state.key = state.key === key && state.direction === 'NONE' ? null : key;
};

const rows = () => {
  const { key, direction } = state;

  if (!key || direction === 'NONE') {
    return ROWS;
  }

  const sign = direction === 'ASC' ? 1 : -1;

  return [...ROWS].sort(
    (a, b) => sign * String(a[key]).localeCompare(String(b[key])),
  );
};

<template>
  <Table @isSortable={{true}} aria-label="Load balancers">
    <TableHead>
      <TableRow>
        {{#each COLUMNS as |column|}}
          <TableHeader
            @isSortable={{true}}
            @isSortHeader={{if (eq state.key column.key) true}}
            @sortDirection={{if (eq state.key column.key) state.direction}}
            {{on "click" (sortBy column.key)}}
          >{{column.label}}</TableHeader>
        {{/each}}
      </TableRow>
    </TableHead>
    <TableBody>
      {{#each (rows) as |row|}}
        <TableRow>
          <TableCell>{{row.name}}</TableCell>
          <TableCell>{{row.protocol}}</TableCell>
          <TableCell>{{row.port}}</TableCell>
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

### Column AI Label Sort

```gts
// As in an example above: app/fixtures/data-table.gts.

import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from 'carbon-components-ember/components';
import { AIExplanation } from '../fixtures/ai-label.gts';
import { ROWS } from '../fixtures/data-table.gts';

<template>
  <Table @isSortable={{true}} aria-label="Load balancers">
    <TableHead>
      <TableRow>
        <TableHeader @isSortable={{true}}>
          <:default>Name</:default>
          <:decorator as |AILabel|>
            <AILabel @align="bottom-start" as |label|>
              <label.Content><AIExplanation /></label.Content>
            </AILabel>
          </:decorator>
        </TableHeader>
        <TableHeader @isSortable={{true}}>Protocol</TableHeader>
        <TableHeader @isSortable={{true}}>Port</TableHeader>
      </TableRow>
    </TableHead>
    <TableBody>
      {{#each ROWS as |row|}}
        <TableRow>
          <TableCell @hasAILabelHeader={{true}}>{{row.name}}</TableCell>
          <TableCell>{{row.protocol}}</TableCell>
          <TableCell>{{row.port}}</TableCell>
        </TableRow>
      {{/each}}
    </TableBody>
  </Table>
</template>

// app/fixtures/ai-label.gts
import type { TOC } from '@ember/component/template-only';

export const AIExplanation: TOC<object> = <template>
  <div class="ai-label-explanation">
    <p class="secondary">AI Explained</p>
    <p class="heading">84%</p>
    <p class="secondary bold">Confidence score</p>
    <p class="secondary">
      Lorem ipsum dolor sit amet, di os consectetur adipiscing elit, sed do
      eiusmod tempor incididunt ut fsil labore et dolore magna aliqua.
    </p>
    <hr />
    <p class="secondary">Model type</p>
    <p class="bold">Foundation model</p>
  </div>
</template>;
```
