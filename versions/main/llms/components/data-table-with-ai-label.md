# DataTable/WithAILabel

A row's AI label goes in the `<:decorator>` block of its `table.TableRow`, or of its `table.TableExpandRow` if it expands. It renders in the row's first cell, and the row takes the AI styles. An empty `<:decorator></:decorator>` gives a row without one the empty cell that lines it up. A column's goes in the `<:decorator>` block of its `table.TableHeader`; set `decorator: true` on that header's data so its cells take the AI column styles (`hasAILabelHeader`), as Carbon React's `decorator` and `slug` do. A table's goes in `table.TableContainer`'s `<:decorator>` block, with `@aiEnabled`.

```gts
<table.TableHeader @header={{header}}>
  <:default>{{header.header}}</:default>
  <:decorator as |AILabel|>
    <AILabel as |label|><label.Content>Explanation</label.Content></AILabel>
  </:decorator>
</table.TableHeader>
```

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/data-table.gts)

```js
import { DataTable } from 'carbon-components-ember/components';
```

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

### AI Label With Selection

Rows with an AI label, beside selection checkboxes. The label goes in the row's `decorator` block and renders in its first cell. The other rows' empty `<:decorator></:decorator>` lines them up.

```gts
import {
  DataTable,
  TableBody,
  TableHead,
  TableRow,
} from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

// React's rows with an AI label: the second, fourth and fifth.
const hasLabel = (index: number) => index === 1 || index === 3 || index === 4;

<template>
  <DataTable
    @rows={{ROWS}}
    @headers={{HEADERS}}
    @isSortable={{false}}
    @locale="en"
    @radio={{false}}
    @size="lg"
    @stickyHeader={{false}}
    @useStaticWidth={{false}}
    @useZebraStyles={{false}}
    as |table|
  >
    <table.TableContainer
      @title="DataTable"
      @description="With selection"
      as |Table|
    >
      <Table>
        <TableHead>
          <TableRow>
            <th scope="col"><span class="cds--visually-hidden">AI label</span></th>
            <table.TableSelectAll />
            {{#each table.headers key="key" as |header|}}
              <table.TableHeader
                @header={{header}}
              >{{header.header}}</table.TableHeader>
            {{/each}}
          </TableRow>
        </TableHead>
        <TableBody>
          {{#each table.rows key="id" as |row index|}}
            {{#if (hasLabel index)}}
              <table.TableRow @row={{row}}>
                <:decorator as |AILabel|>
                  <AILabel as |label|>
                    <ExplainedLabel @label={{label}} />
                  </AILabel>
                </:decorator>
                <:default>
                  <table.TableSelectRow @row={{row}} />
                  {{#each row.cells key="id" as |cell|}}
                    <table.TableCell
                      @cell={{cell}}
                    >{{cell.value}}</table.TableCell>
                  {{/each}}
                </:default>
              </table.TableRow>
            {{else}}
              <table.TableRow @row={{row}}>
                <:decorator></:decorator>
                <:default>
                  <table.TableSelectRow @row={{row}} />
                  {{#each row.cells key="id" as |cell|}}
                    <table.TableCell
                      @cell={{cell}}
                    >{{cell.value}}</table.TableCell>
                  {{/each}}
                </:default>
              </table.TableRow>
            {{/if}}
          {{/each}}
        </TableBody>
      </Table>
    </table.TableContainer>
  </DataTable>
</template>

// app/fixtures/ai-label.gts
import { Button } from 'carbon-components-ember/components';
import FolderOpen from 'carbon-components-ember/components/icons/folder-open';
import Folders from 'carbon-components-ember/components/icons/folders';
import View from 'carbon-components-ember/components/icons/view';

import type { TOC } from '@ember/component/template-only';
import type { AILabelSignature } from 'carbon-components-ember/components/ai-label';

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

export const ExplainedLabel: TOC<{
  Args: { label: AILabelSignature['Blocks']['default'][0] };
  Blocks: { default: [] };
}> = <template>
  <@label.Content>
    <AIExplanation />
    {{yield}}
    <@label.Actions>
      <Button @kind="ghost" @hasIconOnly={{true}} @iconDescription="View">
        <View />
      </Button>
      <Button
        @kind="ghost"
        @hasIconOnly={{true}}
        @iconDescription="Open Folder"
      >
        <FolderOpen />
      </Button>
      <Button @kind="ghost" @hasIconOnly={{true}} @iconDescription="Folders">
        <Folders />
      </Button>
      <Button>View details</Button>
    </@label.Actions>
  </@label.Content>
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

### AI Label With Radio Selection

```gts
// As in an example above: app/fixtures/ai-label.gts, app/fixtures/data-table.gts.

import {
  DataTable,
  TableBody,
  TableHead,
  TableRow,
} from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

// React's rows with an AI label: the second, fourth and fifth.
const hasLabel = (index: number) => index === 1 || index === 3 || index === 4;

<template>
  <DataTable
    @rows={{ROWS}}
    @headers={{HEADERS}}
    @isSortable={{false}}
    @locale="en"
    @radio={{true}}
    @size="lg"
    @stickyHeader={{false}}
    @useStaticWidth={{false}}
    @useZebraStyles={{false}}
    as |table|
  >
    <table.TableContainer
      @title="DataTable"
      @description="With radio selection"
      as |Table|
    >
      <Table>
        <TableHead>
          <TableRow>
            <th scope="col"><span class="cds--visually-hidden">AI label</span></th>
            <th scope="col"><span class="cds--visually-hidden">Select row</span></th>
            {{#each table.headers key="key" as |header|}}
              <table.TableHeader
                @header={{header}}
              >{{header.header}}</table.TableHeader>
            {{/each}}
          </TableRow>
        </TableHead>
        <TableBody>
          {{#each table.rows key="id" as |row index|}}
            {{#if (hasLabel index)}}
              <table.TableRow @row={{row}}>
                <:decorator as |AILabel|>
                  <AILabel as |label|>
                    <ExplainedLabel @label={{label}} />
                  </AILabel>
                </:decorator>
                <:default>
                  <table.TableSelectRow @row={{row}} />
                  {{#each row.cells key="id" as |cell|}}
                    <table.TableCell
                      @cell={{cell}}
                    >{{cell.value}}</table.TableCell>
                  {{/each}}
                </:default>
              </table.TableRow>
            {{else}}
              <table.TableRow @row={{row}}>
                <:decorator></:decorator>
                <:default>
                  <table.TableSelectRow @row={{row}} />
                  {{#each row.cells key="id" as |cell|}}
                    <table.TableCell
                      @cell={{cell}}
                    >{{cell.value}}</table.TableCell>
                  {{/each}}
                </:default>
              </table.TableRow>
            {{/if}}
          {{/each}}
        </TableBody>
      </Table>
    </table.TableContainer>
  </DataTable>
</template>
```

### AI Label With Selection And Expansion

```gts
// As in an example above: app/fixtures/ai-label.gts, app/fixtures/data-table.gts.

import {
  DataTable,
  TableBody,
  TableHead,
  TableRow,
} from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

// React's rows with an AI label: the second, fourth and fifth.
const hasLabel = (index: number) => index === 1 || index === 3 || index === 4;

<template>
  <DataTable
    @rows={{ROWS}}
    @headers={{HEADERS}}
    @isSortable={{false}}
    @locale="en"
    @radio={{false}}
    @size="lg"
    @stickyHeader={{false}}
    @useStaticWidth={{false}}
    @useZebraStyles={{false}}
    as |table|
  >
    <table.TableContainer
      @title="DataTable"
      @description="With expansion"
      as |Table|
    >
      <Table>
        <TableHead>
          <TableRow>
            <th scope="col"><span class="cds--visually-hidden">AI label</span></th>
            <table.TableExpandHeader @enableToggle={{true}}><span
                class="cds--visually-hidden"
              >Expand row</span></table.TableExpandHeader>
            <table.TableSelectAll />
            {{#each table.headers key="key" as |header|}}
              <table.TableHeader
                @header={{header}}
              >{{header.header}}</table.TableHeader>
            {{/each}}
          </TableRow>
        </TableHead>
        <TableBody>
          {{#each table.rows key="id" as |row index|}}
            {{#if (hasLabel index)}}
              <table.TableExpandRow @row={{row}}>
                <:decorator as |AILabel|>
                  <AILabel as |label|>
                    <ExplainedLabel @label={{label}} />
                  </AILabel>
                </:decorator>
                <:default>
                  <table.TableSelectRow @row={{row}} />
                  {{#each row.cells key="id" as |cell|}}
                    <table.TableCell
                      @cell={{cell}}
                    >{{cell.value}}</table.TableCell>
                  {{/each}}
                </:default>
              </table.TableExpandRow>
            {{else}}
              <table.TableExpandRow @row={{row}}>
                <:decorator></:decorator>
                <:default>
                  <table.TableSelectRow @row={{row}} />
                  {{#each row.cells key="id" as |cell|}}
                    <table.TableCell
                      @cell={{cell}}
                    >{{cell.value}}</table.TableCell>
                  {{/each}}
                </:default>
              </table.TableExpandRow>
            {{/if}}
            <table.TableExpandedRow @row={{row}} @colSpan={{9}}>
              <h3>Expandable row content</h3>
              <div>Description here</div>
            </table.TableExpandedRow>
          {{/each}}
        </TableBody>
      </Table>
    </table.TableContainer>
  </DataTable>
</template>
```

### AI Label With Expansion

```gts
// As in an example above: app/fixtures/ai-label.gts, app/fixtures/data-table.gts.

import {
  DataTable,
  TableBody,
  TableHead,
  TableRow,
} from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

// React's rows with an AI label: the second, fourth and fifth.
const hasLabel = (index: number) => index === 1 || index === 3 || index === 4;

<template>
  <DataTable
    @rows={{ROWS}}
    @headers={{HEADERS}}
    @isSortable={{false}}
    @locale="en"
    @radio={{false}}
    @size="lg"
    @stickyHeader={{false}}
    @useStaticWidth={{false}}
    @useZebraStyles={{false}}
    as |table|
  >
    <table.TableContainer
      @title="DataTable"
      @description="With expansion"
      as |Table|
    >
      <Table>
        <TableHead>
          <TableRow>
            <th scope="col"><span class="cds--visually-hidden">AI label</span></th>
            <table.TableExpandHeader @enableToggle={{true}}><span
                class="cds--visually-hidden"
              >Expand row</span></table.TableExpandHeader>
            {{#each table.headers key="key" as |header|}}
              <table.TableHeader
                @header={{header}}
              >{{header.header}}</table.TableHeader>
            {{/each}}
          </TableRow>
        </TableHead>
        <TableBody>
          {{#each table.rows key="id" as |row index|}}
            {{#if (hasLabel index)}}
              <table.TableExpandRow @row={{row}}>
                <:decorator as |AILabel|>
                  <AILabel as |label|>
                    <ExplainedLabel @label={{label}} />
                  </AILabel>
                </:decorator>
                <:default>
                  {{#each row.cells key="id" as |cell|}}
                    <table.TableCell
                      @cell={{cell}}
                    >{{cell.value}}</table.TableCell>
                  {{/each}}
                </:default>
              </table.TableExpandRow>
            {{else}}
              <table.TableExpandRow @row={{row}}>
                <:decorator></:decorator>
                <:default>
                  {{#each row.cells key="id" as |cell|}}
                    <table.TableCell
                      @cell={{cell}}
                    >{{cell.value}}</table.TableCell>
                  {{/each}}
                </:default>
              </table.TableExpandRow>
            {{/if}}
            <table.TableExpandedRow @row={{row}} @colSpan={{8}}>
              <h3>Expandable row content</h3>
              <div>Description here</div>
            </table.TableExpandedRow>
          {{/each}}
        </TableBody>
      </Table>
    </table.TableContainer>
  </DataTable>
</template>
```

### Column AI Label With Selection And Expansion

Columns with an AI label, on a table with selectable and expandable rows. The label goes in the `decorator` block of the column's `table.TableHeader`.

```gts
// As in an example above: app/fixtures/ai-label.gts, app/fixtures/data-table.gts.

import {
  DataTable,
  TableBody,
  TableHead,
  TableRow,
} from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

import type { DataTableHeader } from 'carbon-components-ember/components/data-table';

const COLUMN_HEADERS: DataTableHeader[] = HEADERS.map((header) =>
  header.key === 'attached_groups' ? { ...header, decorator: true } : header,
);

<template>
  <DataTable
    @rows={{ROWS}}
    @headers={{COLUMN_HEADERS}}
    @isSortable={{false}}
    @locale="en"
    @radio={{false}}
    @size="lg"
    @stickyHeader={{false}}
    @useStaticWidth={{false}}
    @useZebraStyles={{false}}
    as |table|
  >
    <table.TableContainer
      class="data-table-with-ai-label-story__table"
      @title="DataTable"
      @description="With expansion"
      as |Table|
    >
      <Table>
        <TableHead>
          <TableRow>
            <table.TableExpandHeader @enableToggle={{true}}><span
                class="cds--visually-hidden"
              >Expand row</span></table.TableExpandHeader>
            <table.TableSelectAll />
            {{#each table.headers key="key" as |header|}}
              {{#if header.decorator}}
                <table.TableHeader @header={{header}}>
                  <:default>{{header.header}}</:default>
                  <:decorator as |AILabel|>
                    <AILabel as |label|>
                      <ExplainedLabel @label={{label}} />
                    </AILabel>
                  </:decorator>
                </table.TableHeader>
              {{else}}
                <table.TableHeader
                  @header={{header}}
                >{{header.header}}</table.TableHeader>
              {{/if}}
            {{/each}}
          </TableRow>
        </TableHead>
        <TableBody>
          {{#each table.rows key="id" as |row|}}
            <table.TableExpandRow @row={{row}}>
              <table.TableSelectRow @row={{row}} />
              {{#each row.cells key="id" as |cell|}}
                <table.TableCell @cell={{cell}}>{{cell.value}}</table.TableCell>
              {{/each}}
            </table.TableExpandRow>
            <table.TableExpandedRow @row={{row}} @colSpan={{8}}>
              <h3>Expandable row content</h3>
              <div>Description here</div>
            </table.TableExpandedRow>
          {{/each}}
        </TableBody>
      </Table>
    </table.TableContainer>
  </DataTable>
</template>
```

### Column AI Label Sort

```gts
// As in an example above: app/fixtures/ai-label.gts, app/fixtures/data-table.gts.

import {
  DataTable,
  TableBody,
  TableHead,
  TableRow,
} from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

import type { DataTableHeader } from 'carbon-components-ember/components/data-table';

const COLUMN_HEADERS: DataTableHeader[] = HEADERS.map((header) =>
  header.key === 'attached_groups' ? { ...header, decorator: true } : header,
);

<template>
  <DataTable
    @rows={{ROWS}}
    @headers={{COLUMN_HEADERS}}
    @isSortable={{true}}
    @locale="en"
    @size="lg"
    @stickyHeader={{false}}
    @useStaticWidth={{false}}
    @useZebraStyles={{false}}
    as |table|
  >
    <table.TableContainer
      class="data-table-with-ai-label-story__table"
      @title="DataTable"
      @description="With sorting"
      as |Table|
    >
      <Table>
        <TableHead>
          <TableRow>
            {{#each table.headers key="key" as |header|}}
              {{#if header.decorator}}
                <table.TableHeader @header={{header}}>
                  <:default>{{header.header}}</:default>
                  <:decorator as |AILabel|>
                    <AILabel as |label|>
                      <ExplainedLabel @label={{label}} />
                    </AILabel>
                  </:decorator>
                </table.TableHeader>
              {{else}}
                <table.TableHeader
                  @header={{header}}
                >{{header.header}}</table.TableHeader>
              {{/if}}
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

### Full Table AI

```gts
// As in an example above: app/fixtures/ai-label.gts, app/fixtures/data-table.gts.

import {
  AILabel,
  DataTable,
  TableBody,
  TableHead,
  TableRow,
} from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

<template>
  <DataTable
    @rows={{ROWS}}
    @headers={{HEADERS}}
    @isSortable={{true}}
    @locale="en"
    @size="lg"
    @stickyHeader={{false}}
    @useStaticWidth={{false}}
    @useZebraStyles={{false}}
    as |table|
  >
    <table.TableContainer
      class="data-table-with-ai-label-story__table"
      @aiEnabled={{true}}
      @title="DataTable"
      @description="AI, full table"
    >
      <:default as |Table|>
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
                  <table.TableCell
                    @cell={{cell}}
                  >{{cell.value}}</table.TableCell>
                {{/each}}
              </table.TableRow>
            {{/each}}
          </TableBody>
        </Table>
      </:default>
      <:decorator>
        <AILabel as |label|>
          <ExplainedLabel @label={{label}} />
        </AILabel>
      </:decorator>
    </table.TableContainer>
  </DataTable>
</template>
```
