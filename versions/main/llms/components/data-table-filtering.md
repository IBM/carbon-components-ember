# DataTable/Filtering

Give a `TableToolbarSearch` `@onChange={{table.onInputChange}}` and the table shows the rows with a cell that contains the search, ignoring case. `@filterRows` replaces that: it gets the `inputValue`, the `headers`, the `rowIds` and the cells by id, and returns the ids to show.

```gts
<DataTable @rows={{this.rows}} @headers={{this.headers}} as |table|>
  <table.TableToolbar as |Content|>
    <Content as |Search|>
      <Search @onChange={{table.onInputChange}} />
    </Content>
  </table.TableToolbar>
  {{! the table }}
</DataTable>
```

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/data-table.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/data-table/usage) | [Accessibility](https://www.carbondesignsystem.com/components/data-table/accessibility)

```js
import { DataTable } from 'carbon-components-ember/components';
```

## Multiple filters with batch updates

The table filters by one search. For filters that [apply together](https://carbondesignsystem.com/patterns/filtering/#multiple-filters-with-batch-updates), such as checkboxes in a popover with an Apply button, keep the applied ones in your own component and give `@rows` only the rows that match. The search then looks through those, as in [Default](#default), whose [filter menu](https://github.com/IBM/carbon-components-ember/tree/main/carbon-components-ember/.storybook/examples/table-toolbar-filter) you can copy into your app.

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

### Default

`TableToolbarSearch` with `@onChange={{table.onInputChange}}` filters the rows to those with a cell that contains the search, ignoring case. The filter menu beside it, an example to copy, not part of the package, applies several filters together: the story gives `@rows` only the rows that match one of them.

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  DataTable,
  TableBody,
  TableHead,
  TableRow,
} from 'carbon-components-ember/components';
import { illustration } from '../examples/empty-state/assets.ts';
import EmptyState from '../examples/empty-state/empty-state.gts';
import TableToolbarFilter from '../examples/table-toolbar-filter/table-toolbar-filter.gts';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

import type { LoadBalancer } from '../fixtures/data-table.gts';

type OnInputChange = (event: Event | '', value?: string) => void;

const FILTERS = ['Marc', '300', '80', 'Robin'];

const matches = (row: LoadBalancer, option: string) =>
  Object.values(row).some((value) =>
    String(value).toLowerCase().includes(option.toLowerCase()),
  );

const isEmpty = (rows: unknown[]) => rows.length === 0;

const args = {
  onClick: (...values: unknown[]) => console.log('onClick', ...values),
};
const onAction = (...values: unknown[]) => console.log('onAction', ...values);

const state = trackedObject<{ options: string[]; search: string }>({
  options: [],
  search: '',
});

// The rows that match any of the applied options.
const rows = () =>
  state.options.length === 0
    ? ROWS
    : ROWS.filter((row) =>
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

<template>
  <DataTable
    @rows={{(rows)}}
    @headers={{HEADERS}}
    @isSortable={{false}}
    @locale="en"
    @size="lg"
    @stickyHeader={{false}}
    @useStaticWidth={{false}}
    @useZebraStyles={{false}}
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
            <Action {{on "click" (fn onAction "Action 1")}}>Action 1</Action>
            <Action {{on "click" (fn onAction "Action 2")}}>Action 2</Action>
            <Action {{on "click" (fn onAction "Action 3")}}>Action 3</Action>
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
                <table.TableCell @cell={{cell}}>{{cell.value}}</table.TableCell>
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
</template>

// app/examples/table-toolbar-filter/table-toolbar-filter.gts
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import {
  Button,
  Checkbox,
  Layer,
  Popover,
} from 'carbon-components-ember/components';
import FilterIcon from 'carbon-components-ember/components/icons/filter';

import type { PopoverSignature } from 'carbon-components-ember/components/popover';

export interface TableToolbarFilterSignature {
  Element: HTMLButtonElement;
  Args: {
    /** Where the menu opens. Defaults to `bottom-end`. */
    align?: PopoverSignature['Args']['align'];
    /** The checkboxes' labels. */
    options: string[];
    /** The options that filter the table now, which the menu opens with. */
    applied?: string[];
    /** Called with the checked options when the user applies them. */
    onApplyFilter?: (options: string[]) => void;
    /** Called when the user resets the filters. */
    onResetFilter?: () => void;
  };
}

export default class TableToolbarFilter extends Component<TableToolbarFilterSignature> {
  @tracked open = false;
  @tracked checked: string[] = [];

  isChecked = (option: string) => this.checked.includes(option);

  toggle = () => {
    this.open = !this.open;
    this.checked = this.args.applied ?? this.checked;
  };

  close = () => {
    this.open = false;
  };

  check = (option: string, _event: Event, data: { checked: boolean }) => {
    this.checked = data.checked
      ? [...this.checked, option]
      : this.checked.filter((other) => other !== option);
  };

  apply = () => {
    this.close();
    this.args.onApplyFilter?.(this.checked);
  };

  reset = () => {
    this.close();
    this.checked = [];
    this.args.onResetFilter?.();
  };

  <template>
    <Layer>
      <Popover
        @open={{this.open}}
        @isTabTip={{true}}
        @align={{if @align @align "bottom-end"}}
        @onRequestClose={{this.close}}
        as |PopoverContent trigger|
      >
        <button
          type="button"
          class="cds--toolbar-action"
          aria-label="Filtering"
          aria-expanded={{if this.open "true" "false"}}
          {{on "click" this.toggle}}
          {{trigger}}
          ...attributes
        >
          <FilterIcon />
        </button>
        <PopoverContent>
          <div class="table-toolbar-filter-story__options">
            <fieldset class="cds--fieldset">
              <legend class="cds--label">Filter options</legend>
              {{#each @options key="@identity" as |option|}}
                <Checkbox
                  @labelText={{option}}
                  @checked={{this.isChecked option}}
                  @onChange={{fn this.check option}}
                />
              {{/each}}
            </fieldset>
          </div>
          <Button @kind="secondary" {{on "click" this.reset}}>Reset filters</Button>
          <Button {{on "click" this.apply}}>Apply filter</Button>
        </PopoverContent>
      </Popover>
    </Layer>
  </template>
}

// app/examples/empty-state/empty-state.gts
import Component from '@glimmer/component';
import { Button, Link } from 'carbon-components-ember/components';

import type { ButtonSignature } from 'carbon-components-ember/components/button';
import type { IconComponent } from 'carbon-components-ember/components/icon';
import type { LinkSignature } from 'carbon-components-ember/components/link';

export interface EmptyStateAction extends Pick<
  ButtonSignature['Args'],
  'iconDescription' | 'renderIcon'
> {
  text: string;
  /** Defaults to `tertiary` for `@action` and `ghost` for `@secondaryAction`. */
  kind?: 'primary' | 'secondary' | 'tertiary' | 'ghost';
  onClick?: (event: MouseEvent) => void;
}

/** A link under the buttons. */
export interface EmptyStateLink extends Pick<
  LinkSignature['Args'],
  'href' | 'target'
> {
  text: string;
  href: string;
}

export interface EmptyStateSignature {
  Element: HTMLDivElement;
  Args: {
    /** A button under the subtitle, shown when it has `text`. */
    action?: EmptyStateAction;
    /** The heading's element. Defaults to `h3`. */
    headingAs?: 'h1' | 'h2' | 'h3' | 'h4' | 'h5' | 'h6';
    /**
     * The illustration: the `src` of an image, or a component such as a
     * Carbon pictogram.
     */
    illustration?: string | IconComponent;
    /**
     * The illustration's text: an image's `alt`, a component's `@ariaLabel`.
     * Defaults to `@title`.
     */
    illustrationDescription?: string;
    /** A link under the buttons, shown when it has `text` and `href`. */
    link?: EmptyStateLink;
    /** A button next to `@action`, shown when it has `text`. */
    secondaryAction?: EmptyStateAction;
    /** Sets the illustration's and the text's size. Defaults to `md`. */
    size?: 'md' | 'sm';
    /** Plain subtitle text. A `<:subtitle>` block takes rich content. */
    subtitle?: string;
    title: string;
  };
  Blocks: {
    /** Custom content at the end of the content, as React's `children`. */
    default: [];
    /** Rich content in place of `@subtitle`. */
    subtitle: [];
  };
}

export default class EmptyState extends Component<EmptyStateSignature> {
  get size() {
    return this.args.size ?? 'md';
  }

  get headingAs() {
    return this.args.headingAs ?? 'h3';
  }

  get illustrationLabel() {
    return this.args.illustrationDescription ?? this.args.title;
  }

  get image() {
    const { illustration } = this.args;

    return typeof illustration === 'string' ? illustration : undefined;
  }

  get Illustration() {
    const { illustration } = this.args;

    return typeof illustration === 'string' ? undefined : illustration;
  }

  get hasActions() {
    return Boolean(this.args.action?.text || this.args.secondaryAction?.text);
  }

  clickAction = (event: MouseEvent) => this.args.action?.onClick?.(event);

  clickSecondaryAction = (event: MouseEvent) =>
    this.args.secondaryAction?.onClick?.(event);

  <template>
    <div class="cds--empty-state cds--empty-state--{{this.size}}" ...attributes>
      {{~#if this.image~}}
        <img
          src={{this.image}}
          alt={{this.illustrationLabel}}
          class="cds--empty-state__illustration--{{this.size}}"
        />
      {{~/if~}}
      {{~#let this.Illustration as |Illustration|~}}
        {{~#if Illustration~}}
          <Illustration
            @svgClass="cds--empty-state__illustration--{{this.size}}"
            @ariaLabel={{this.illustrationLabel}}
          />
        {{~/if~}}
      {{~/let~}}
      <div class="cds--empty-state__content">
        {{~#let (element this.headingAs) as |Heading|~}}
          <Heading
            class="cds--empty-state__heading cds--empty-state__heading--{{this.size}}"
          >{{@title}}</Heading>
        {{~/let~}}
        {{~#if (or @subtitle (has-block "subtitle"))~}}
          <div
            class="cds--empty-state__subtitle{{if
                (eq this.size 'sm')
                ' cds--empty-state__subtitle--sm'
              }}"
          >
            {{~#if (has-block "subtitle")~}}
              {{~yield to="subtitle"~}}
            {{~else~}}
              {{~@subtitle~}}
            {{~/if~}}
          </div>
        {{~/if~}}
        {{~#if this.hasActions~}}
          <div class="cds--empty-state__actions">
            {{~#if @action.text~}}
              <Button
                class="cds--empty-state__action"
                @kind={{or @action.kind "tertiary"}}
                @renderIcon={{@action.renderIcon}}
                @iconDescription={{@action.iconDescription}}
                @size="sm"
                {{on "click" this.clickAction}}
              >{{@action.text}}</Button>
            {{~/if~}}
            {{~#if @secondaryAction.text~}}
              <Button
                class="cds--empty-state__action"
                @kind={{or @secondaryAction.kind "ghost"}}
                @renderIcon={{@secondaryAction.renderIcon}}
                @iconDescription={{@secondaryAction.iconDescription}}
                @size="sm"
                {{on "click" this.clickSecondaryAction}}
              >{{@secondaryAction.text}}</Button>
            {{~/if~}}
          </div>
        {{~/if~}}
        {{~#if (and @link.text @link.href)~}}
          <Link
            class="cds--empty-state__link"
            @href={{@link.href}}
            @target={{@link.target}}
          >{{@link.text}}</Link>
        {{~/if~}}
        {{~yield~}}
      </div>
      {{~! The tilde removes the whitespace before the closing tag, which React doesn't render. ~}}
    </div>
  </template>
}

// app/examples/empty-state/assets.ts
// The illustrations in .storybook/public/examples/empty-state/, which
// Storybook serves from its root: a relative URL works wherever it's deployed.
const FOLDER = 'examples/empty-state';

export type IllustrationKind =
  | 'error'
  | 'no-data'
  | 'no-tags'
  | 'not-found'
  | 'notification'
  | 'unauthorized';

export function illustration(
  kind: IllustrationKind,
  theme: 'light' | 'dark' = 'light',
) {
  return `${FOLDER}/${kind}-${theme}.svg`;
}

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

### By Name

A custom `@filterRows` that searches the name column alone, so `dns` finds nothing.

```gts
// As in an example above: app/fixtures/data-table.gts.

import {
  Button,
  DataTable,
  TableBody,
  TableHead,
  TableRow,
} from 'carbon-components-ember/components';
import { HEADERS, ROWS } from '../fixtures/data-table.gts';

import type { FilterRowsFn } from 'carbon-components-ember/components/data-table';

// Shows the rows whose name contains the search.
const byName: FilterRowsFn = ({ cellsById, getCellId, inputValue, rowIds }) =>
  rowIds.filter((rowId) =>
    String(cellsById[getCellId(rowId, 'name')]?.value)
      .toLowerCase()
      .includes(inputValue.trim().toLowerCase()),
  );

const onAction = (...values: unknown[]) => console.log('onAction', ...values);
const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <DataTable
    @rows={{ROWS}}
    @headers={{HEADERS}}
    @isSortable={{false}}
    @locale="en"
    @size="lg"
    @stickyHeader={{false}}
    @useStaticWidth={{false}}
    @useZebraStyles={{false}}
    @filterRows={{byName}}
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
            <Action {{on "click" (fn onAction "Action 1")}}>Action 1</Action>
            <Action {{on "click" (fn onAction "Action 2")}}>Action 2</Action>
            <Action {{on "click" (fn onAction "Action 3")}}>Action 3</Action>
          </Menu>
          <Button {{on "click" onClick}}>Primary Button</Button>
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
