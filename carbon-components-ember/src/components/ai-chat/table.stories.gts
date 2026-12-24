import { expect, spyOn, waitFor } from 'storybook/test';

import {
  ROSTER_HEADERS,
  ROSTER_ROWS,
} from '#storybook/fixtures/ai-chat-workspace.gts';
import preview from '#storybook/preview.ts';
import Card from './card.gts';
import Table from './table.gts';

import type { TableSignature } from './table.gts';

// Mirrors `@carbon/ai-chat-components`' `table.stories.js` (`Default`,
// `Loading`), including its `useCard` wrapper toggle (renders the table in
// a flush `Card` body) and its `story-data.js` rows.
//
// docs-app coverage: its first demo (an "Invoices" table with a CSV
// download label, not wrapped in a card) is `Invoices`; its "Loading
// state" demo is covered by `Loading` (docs-app used `@defaultPageSize=3`
// and two headers; the skeleton simply renders one row per page-size slot).
//
// Upstream's stories pass `defaultPageSize: 5`, which it takes for its default
// and raises to 10 where there's room. Ours keeps the page size it's given, so
// they leave it out.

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

const bodyRowNames = (canvasElement: HTMLElement) =>
  Array.from(
    canvasElement.querySelectorAll('tbody tr td:first-child'),
    (cell) => cell.textContent?.trim(),
  );

type StoryArgs = TableSignature['Args'] & {
  /** Story-only: wrap the table in a flush `Card` (upstream `useCard`). */
  useCard?: boolean;
};

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'AI Chat/Table',
  component: Table,
  parameters: {
    docs: {
      description: {
        component:
          "The AI Chat `Table` (exported as `Table`, not `DataTable` — see `DataTable` for the general-purpose Carbon data table) is a sortable, filterable, paginated table for [Carbon AI Chat](https://github.com/carbon-design-system/carbon-ai-chat), with a built-in CSV download action.\n\nIt's always internally-controlled — sort/filter/page state live inside the component, matching upstream, which has no equivalent change callbacks.",
      },
    },
  },
  args: {
    useCard: true,
    tableTitle: 'Agent roster',
    tableDescription: 'Operational view of AI chat team members.',
    headers: ROSTER_HEADERS,
    rows: ROSTER_ROWS,
    loading: false,
    filterPlaceholderText: 'Filter rows',
    previousPageText: 'Previous page',
    nextPageText: 'Next page',
    itemsPerPageText: 'Items per page',
    locale: 'en',
  },
  argTypes: {
    useCard: { table: { category: 'Wrapper' } },
    headers: { control: false },
    rows: { control: false },
  },
  render: (args: StoryArgs) => <template>
    {{#if args.useCard}}
      <Card @isFlush={{true}}>
        <:body>
          <Table
            data-rounded
            @tableTitle={{args.tableTitle}}
            @tableDescription={{args.tableDescription}}
            @headers={{args.headers}}
            @rows={{args.rows}}
            @loading={{args.loading}}
            @filterPlaceholderText={{args.filterPlaceholderText}}
            @previousPageText={{args.previousPageText}}
            @nextPageText={{args.nextPageText}}
            @itemsPerPageText={{args.itemsPerPageText}}
            @downloadLabelText={{args.downloadLabelText}}
            @locale={{args.locale}}
            @defaultPageSize={{args.defaultPageSize}}
          />
        </:body>
      </Card>
    {{else}}
      <Table
        @tableTitle={{args.tableTitle}}
        @tableDescription={{args.tableDescription}}
        @headers={{args.headers}}
        @rows={{args.rows}}
        @loading={{args.loading}}
        @filterPlaceholderText={{args.filterPlaceholderText}}
        @previousPageText={{args.previousPageText}}
        @nextPageText={{args.nextPageText}}
        @itemsPerPageText={{args.itemsPerPageText}}
        @downloadLabelText={{args.downloadLabelText}}
        @locale={{args.locale}}
        @defaultPageSize={{args.defaultPageSize}}
      />
    {{/if}}
  </template>,
});

export const Default = meta.story();

Default.test(
  'sorts and filters rows',
  async ({ canvas, canvasElement, userEvent }) => {
    await waitFor(() => expect(bodyRowNames(canvasElement)).toHaveLength(6));
    await expect(bodyRowNames(canvasElement)[0]).toBe('Jordan Smith');

    const nameHeader = canvasElement.querySelector('thead th')!;

    await userEvent.click(canvas.getByRole('button', { name: 'Name' }));
    await expect(nameHeader).toHaveAttribute('aria-sort', 'ascending');
    await expect(bodyRowNames(canvasElement)[0]).toBe('Alex Kim');

    await userEvent.click(canvas.getByRole('button', { name: 'Name' }));
    await expect(nameHeader).toHaveAttribute('aria-sort', 'descending');
    await expect(bodyRowNames(canvasElement)[0]).toBe('Samira Khan');

    await userEvent.type(
      canvas.getByRole('searchbox', { name: 'Filter rows' }),
      'paused',
    );
    await waitFor(() =>
      expect(bodyRowNames(canvasElement)).toEqual(['Lee Chen']),
    );
  },
);

Default.test(
  'downloads every row as CSV',
  async ({ canvasElement, userEvent }) => {
    // Intercept the synthetic download link instead of letting the browser
    // download a file.
    let href: string | null = null;
    let filename: string | null = null;
    const click = spyOn(
      HTMLAnchorElement.prototype,
      'click',
    ).mockImplementation(function (this: HTMLAnchorElement) {
      href = this.getAttribute('href');
      filename = this.getAttribute('download');
    });

    try {
      await userEvent.click(
        canvasElement.querySelector<HTMLButtonElement>(
          '.cds--toolbar-content .cds--btn--icon-only',
        )!,
      );
    } finally {
      click.mockRestore();
    }

    await expect(filename).toBe('table-data.csv');
    const csv = decodeURIComponent(
      (href ?? '').replace('data:text/csv;charset=utf-8,', ''),
    );

    await expect(csv).toContain('Name,Role,Location,Status');
    await expect(csv).toContain('Alex Kim,Designer');
  },
);

export const Loading = meta.story({
  args: {
    loading: true,
  },
  parameters: {
    a11y: {
      config: {
        // A skeleton's headers are empty, as Carbon's are.
        rules: [{ id: 'empty-table-header', enabled: false }],
      },
    },
  },
});

Loading.test(
  'renders a skeleton instead of the table',
  async ({ canvasElement }) => {
    const skeleton = canvasElement.querySelector('[data-loading]');

    await expect(skeleton).toHaveClass('cds--skeleton');
    await expect(skeleton!.querySelectorAll('tbody tr')).toHaveLength(10);
  },
);

// docs-app's first demo.
export const Invoices = meta.story({
  args: {
    useCard: false,
    tableTitle: 'Invoices',
    tableDescription: 'Generated by the assistant',
    headers: INVOICE_HEADERS,
    rows: INVOICE_ROWS,
    filterPlaceholderText: 'Filter table',
    downloadLabelText: 'Download as CSV',
    defaultPageSize: 5,
  },
});

Invoices.test('pages rows', async ({ canvas, canvasElement, userEvent }) => {
  await waitFor(() => expect(bodyRowNames(canvasElement)).toHaveLength(5));
  await userEvent.click(canvas.getByRole('button', { name: 'Next page' }));
  await expect(bodyRowNames(canvasElement)).toEqual([
    'invoice-006.pdf',
    'invoice-007.pdf',
  ]);
});
