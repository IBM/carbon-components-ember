import { trackedObject } from '@ember/reactive/collections';
import { expect, fn as spy } from 'storybook/test';

import { illustration } from '#storybook/examples/empty-state/assets.ts';
import EmptyState from '#storybook/examples/empty-state/empty-state.gts';
import TableToolbarFilter from '#storybook/examples/table-toolbar-filter/table-toolbar-filter.gts';
import {
  DATA_TABLE_ARGS,
  DATA_TABLE_ARG_TYPES,
  HEADERS,
  ROWS,
} from '#storybook/fixtures/data-table.gts';
import preview from '#storybook/preview.ts';
import Button from '../button.gts';
import DataTable from '../data-table.gts';
import TableBody from '../table/table-body.gts';
import TableHead from '../table/table-head.gts';
import TableRow from '../table/table-row.gts';
import guide from './filtering.guide.md?raw';

import '#storybook/styles/data-table/filtering.css';

import type {
  LoadBalancer,
  TableArgs,
} from '#storybook/fixtures/data-table.gts';
import type { FilterRowsFn } from '../data-table.gts';

// Carbon React's `DataTable/Filtering` page: `Default`. `ByName` is
// Ember-only.
//
// Its filter menu and empty state are examples in Carbon's repository, not
// parts of `@carbon/react` or the addon: ours are in `.storybook/examples/`.

type StoryArgs = TableArgs & {
  onAction: (action: string) => void;
  onClick: () => void;
};

type OnInputChange = (event: Event | '', value?: string) => void;

const FILTERS = ['Marc', '300', '80', 'Robin'];

const matches = (row: LoadBalancer, option: string) =>
  Object.values(row).some((value) =>
    String(value).toLowerCase().includes(option.toLowerCase()),
  );

const isEmpty = (rows: unknown[]) => rows.length === 0;

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Components/DataTable/Filtering',
  component: DataTable,
  parameters: {
    guide,
    docs: {
      description: {
        component: `Give a \`TableToolbarSearch\` \`@onChange={{table.onInputChange}}\` and the table shows the rows with a cell that contains the search, ignoring case. \`@filterRows\` replaces that: it gets the \`inputValue\`, the \`headers\`, the \`rowIds\` and the cells by id, and returns the ids to show.

\`\`\`gts
<DataTable @rows={{this.rows}} @headers={{this.headers}} as |table|>
  <table.TableToolbar as |Content|>
    <Content as |Search|>
      <Search @onChange={{table.onInputChange}} />
    </Content>
  </table.TableToolbar>
  {{! the table }}
</DataTable>
\`\`\`

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/data-table.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/data-table/usage) | [Accessibility](https://www.carbondesignsystem.com/components/data-table/accessibility)`,
      },
    },
  },
  args: {
    ...DATA_TABLE_ARGS,
    rows: ROWS,
    headers: HEADERS,
    onAction: spy(),
    onClick: spy(),
  },
  argTypes: DATA_TABLE_ARG_TYPES,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`TableToolbarSearch` with `@onChange={{table.onInputChange}}` filters the rows to those with a cell that contains the search, ignoring case. The filter menu beside it, an example to copy, not part of the package, applies several filters together: the story gives `@rows` only the rows that match one of them.',
      },
    },
  },
  render: (args: StoryArgs) => {
    const state = trackedObject<{ options: string[]; search: string }>({
      options: [],
      search: '',
    });

    // The rows that match any of the applied options.
    const rows = () =>
      state.options.length === 0
        ? args.rows
        : args.rows.filter((row) =>
            state.options.some((option) => matches(row, option)),
          );

    const search = (
      onInputChange: OnInputChange,
      event: Event | '',
      value = '',
    ) => {
      state.search = value;
      onInputChange(event, value);
    };

    const applyFilter = (options: string[]) => {
      state.options = options;
    };

    const resetFilter = (onInputChange: OnInputChange) => {
      state.options = [];
      search(onInputChange, '');
    };

    const clearSearch = (onInputChange: OnInputChange) => ({
      text: 'Clear search',
      kind: 'tertiary' as const,
      onClick: () => resetFilter(onInputChange),
    });

    return <template>
      <DataTable
        @rows={{(rows)}}
        @headers={{args.headers}}
        @isSortable={{args.isSortable}}
        @locale={{args.locale}}
        @size={{args.size}}
        @stickyHeader={{args.stickyHeader}}
        @useStaticWidth={{args.useStaticWidth}}
        @useZebraStyles={{args.useZebraStyles}}
        @filterRows={{args.filterRows}}
        as |table|
      >
        <table.TableContainer
          @title="DataTable"
          @description="With filtering"
          as |Table|
        >
          <table.TableToolbar as |Content|>
            <Content as |Search Menu|>
              <Search
                @value={{state.search}}
                @onChange={{fn search table.onInputChange}}
              />
              <TableToolbarFilter
                @options={{FILTERS}}
                @applied={{state.options}}
                @onApplyFilter={{applyFilter}}
                @onResetFilter={{fn resetFilter table.onInputChange}}
              />
              <Menu as |Action|>
                <Action {{on "click" (fn args.onAction "Action 1")}}>Action 1</Action>
                <Action {{on "click" (fn args.onAction "Action 2")}}>Action 2</Action>
                <Action {{on "click" (fn args.onAction "Action 3")}}>Action 3</Action>
              </Menu>
              <Button {{on "click" args.onClick}}>Primary Button</Button>
            </Content>
          </table.TableToolbar>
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
          {{#if (isEmpty table.rows)}}
            <div class="data-table-filtering-story__empty">
              <EmptyState
                @illustration={{illustration "not-found"}}
                @illustrationDescription="Not found illustration"
                @title="No results match the current filter"
                @subtitle="Clear the filter to see all results, or try a different search term."
                @action={{clearSearch table.onInputChange}}
              />
            </div>
          {{/if}}
        </table.TableContainer>
      </DataTable>
    </template>;
  },
});

Default.test(
  'filters rows by the search term',
  async ({ canvas, userEvent }) => {
    await expect(canvas.getAllByRole('row')).toHaveLength(ROWS.length + 1);
    const search = canvas.getByRole('searchbox');

    await userEvent.type(search, 'dns');
    await expect(canvas.getAllByRole('row')).toHaveLength(3);
    await expect(canvas.getByText('Load Balancer 2')).toBeVisible();
    await expect(canvas.getByText('Load Balancer 5')).toBeVisible();

    await userEvent.clear(search);
    await expect(canvas.getAllByRole('row')).toHaveLength(ROWS.length + 1);
  },
);

Default.test(
  'filters by the checked options together, and shows an empty state',
  async ({ canvas, userEvent }) => {
    await userEvent.click(canvas.getByRole('button', { name: 'Filtering' }));
    await userEvent.click(canvas.getByRole('checkbox', { name: 'Marc' }));
    await userEvent.click(canvas.getByRole('checkbox', { name: '80' }));
    await userEvent.click(canvas.getByRole('button', { name: 'Apply filter' }));
    await expect(canvas.getAllByRole('row')).toHaveLength(4);

    await userEvent.type(canvas.getByRole('searchbox'), 'nothing');
    await expect(canvas.getAllByRole('row')).toHaveLength(1);
    await userEvent.click(canvas.getByRole('button', { name: 'Clear search' }));
    await expect(canvas.getAllByRole('row')).toHaveLength(ROWS.length + 1);

    await userEvent.click(canvas.getByRole('button', { name: 'Filtering' }));
    await expect(
      canvas.getByRole('checkbox', { name: 'Marc' }),
    ).not.toBeChecked();
  },
);

// Shows the rows whose name contains the search.
const byName: FilterRowsFn = ({ cellsById, getCellId, inputValue, rowIds }) =>
  rowIds.filter((rowId) =>
    String(cellsById[getCellId(rowId, 'name')]?.value)
      .toLowerCase()
      .includes(inputValue.trim().toLowerCase()),
  );

export const ByName = meta.story({
  args: { filterRows: byName },
  argTypes: { filterRows: { control: false } },
  parameters: {
    docs: {
      description: {
        story:
          'A custom `@filterRows` that searches the name column alone, so `dns` finds nothing.',
      },
    },
  },
  render: (args: StoryArgs) => <template>
    <DataTable
      @rows={{args.rows}}
      @headers={{args.headers}}
      @isSortable={{args.isSortable}}
      @locale={{args.locale}}
      @size={{args.size}}
      @stickyHeader={{args.stickyHeader}}
      @useStaticWidth={{args.useStaticWidth}}
      @useZebraStyles={{args.useZebraStyles}}
      @filterRows={{args.filterRows}}
      as |table|
    >
      <table.TableContainer
        @title="DataTable"
        @description="With filtering"
        as |Table|
      >
        <table.TableToolbar as |Content|>
          <Content as |Search Menu|>
            <Search @onChange={{table.onInputChange}} />
            <Menu as |Action|>
              <Action {{on "click" (fn args.onAction "Action 1")}}>Action 1</Action>
              <Action {{on "click" (fn args.onAction "Action 2")}}>Action 2</Action>
              <Action {{on "click" (fn args.onAction "Action 3")}}>Action 3</Action>
            </Menu>
            <Button {{on "click" args.onClick}}>Primary Button</Button>
          </Content>
        </table.TableToolbar>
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
      </table.TableContainer>
    </DataTable>
  </template>,
});

ByName.test('searches the name column only', async ({ canvas, userEvent }) => {
  const search = canvas.getByRole('searchbox');

  await userEvent.type(search, 'dns');
  await expect(canvas.getAllByRole('row')).toHaveLength(1);
  await userEvent.clear(search);
  await userEvent.type(search, 'balancer 2');
  await expect(canvas.getAllByRole('row')).toHaveLength(2);
});
