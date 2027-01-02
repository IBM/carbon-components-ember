# Table

The AI Chat `Table` (exported as `Table`, not `DataTable` — see `DataTable` for the general-purpose Carbon data table) is a sortable, filterable, paginated table for [Carbon AI Chat](https://github.com/carbon-design-system/carbon-ai-chat), with a built-in CSV download action.

It's always internally-controlled — sort/filter/page state live inside the component, matching upstream, which has no equivalent change callbacks.

```js
import { Table } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@tableTitle` | `string` |  | The table's title, shown above it. |
| `@tableDescription` | `string` |  | Text under the title. Shown only with `@tableTitle`. |
| `@headers` | `AiChatTableCell[]` |  | The column headers. |
| `@rows` | `AiChatTableRow[]` |  | The table's rows, each with its cells. |
| `@loading` | `boolean` | `false` | `true` to show a loading skeleton instead of the table. |
| `@filterPlaceholderText` | `string` | `'Filter table...'` | The filter field's label and placeholder. |
| `@previousPageText` | `string` | `'Previous page'` | Names the pagination's previous page button. |
| `@nextPageText` | `string` | `'Next page'` | Names the pagination's next page button. |
| `@itemsPerPageText` | `string` | `'Items per page:'` | Text for the pagination's "items per page" label. |
| `@downloadLabelText` | `string` | `'Download table data'` | Names the download button. |
| `@locale` | `string` |  | BCP 47 locale used for sorting column values via `Intl.Collator`. Defaults to the app's (`carbon.i18n`), else `en`. |
| `@defaultPageSize` | `number` |  | How many rows a page has at first. Defaults to `10` where the table has more than 400px, and to `5` elsewhere. |
| `@getPaginationSupplementalText` | `(info: { count: number; }) => string` |  | Formats the text after the pagination's page select, from the number of pages. Defaults to "of 2 pages". |
| `@getPaginationStatusText` | `(info: { start: number; end: number; count: number; }) => string` |  | Formats the range of rows on the page. Defaults to "1–5 of 12 items". |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { Card, Table } from 'carbon-components-ember/ai-chat';
import { ROSTER_HEADERS, ROSTER_ROWS } from '../fixtures/ai-chat-workspace.gts';

<template>
  <Card @isFlush={{true}}>
    <:body>
      <Table
        data-rounded
        @tableTitle="Agent roster"
        @tableDescription="Operational view of AI chat team members."
        @headers={{ROSTER_HEADERS}}
        @rows={{ROSTER_ROWS}}
        @loading={{false}}
        @filterPlaceholderText="Filter rows"
        @previousPageText="Previous page"
        @nextPageText="Next page"
        @itemsPerPageText="Items per page"
        @locale="en"
      />
    </:body>
  </Card>
</template>

// app/fixtures/ai-chat-workspace.gts
export const ROSTER_HEADERS = [
  { text: 'Name' },
  { text: 'Role' },
  { text: 'Location' },
  { text: 'Status' },
];

export const ROSTER_ROWS = [
  ['Jordan Smith', 'Conversation Designer', 'Austin, TX', 'Active'],
  ['Priya Patel', 'Applied Scientist', 'Bengaluru, IN', 'Active'],
  ['Lee Chen', 'Product Manager', 'Singapore', 'Paused'],
  ['Morgan Reyes', 'Researcher', 'Toronto, CA', 'Active'],
  ['Samira Khan', 'Engineer', 'San Jose, CA', 'Active'],
  ['Alex Kim', 'Designer', 'Seoul, KR', 'Inactive'],
].map((cells) => ({ cells: cells.map((text) => ({ text })) }));
```

### Loading

```gts
// As in an example above: app/fixtures/ai-chat-workspace.gts.

import { Card, Table } from 'carbon-components-ember/ai-chat';
import { ROSTER_HEADERS, ROSTER_ROWS } from '../fixtures/ai-chat-workspace.gts';

<template>
  <Card @isFlush={{true}}>
    <:body>
      <Table
        data-rounded
        @tableTitle="Agent roster"
        @tableDescription="Operational view of AI chat team members."
        @headers={{ROSTER_HEADERS}}
        @rows={{ROSTER_ROWS}}
        @loading={{true}}
        @filterPlaceholderText="Filter rows"
        @previousPageText="Previous page"
        @nextPageText="Next page"
        @itemsPerPageText="Items per page"
        @locale="en"
      />
    </:body>
  </Card>
</template>
```

### Invoices

```gts
import { Table } from 'carbon-components-ember/ai-chat';

const INVOICE_HEADERS = [
  { text: 'Name' },
  { text: 'Status' },
  { text: 'Owner' },
];

const INVOICE_ROWS = [
  ['invoice-001.pdf', 'Complete', 'Amanda'],
  ['invoice-002.pdf', 'Pending', 'Bilal'],
  ['invoice-003.pdf', 'Complete', 'Chidi'],
  ['invoice-004.pdf', 'Failed', 'Amanda'],
  ['invoice-005.pdf', 'Complete', 'Dara'],
  ['invoice-006.pdf', 'Pending', 'Bilal'],
  ['invoice-007.pdf', 'Complete', 'Chidi'],
].map((cells) => ({ cells: cells.map((text) => ({ text })) }));

<template>
  <Table
    @tableTitle="Invoices"
    @tableDescription="Generated by the assistant"
    @headers={{INVOICE_HEADERS}}
    @rows={{INVOICE_ROWS}}
    @loading={{false}}
    @filterPlaceholderText="Filter table"
    @previousPageText="Previous page"
    @nextPageText="Next page"
    @itemsPerPageText="Items per page"
    @downloadLabelText="Download as CSV"
    @locale="en"
    @defaultPageSize={{5}}
  />
</template>
```
