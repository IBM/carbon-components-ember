/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import DataTableSkeleton from '../data-table-skeleton.gts';
import IconButton from '../icon-button.gts';
import Pagination from '../pagination.gts';
import Search from '../search.gts';
import ArrowUp from '../icons/arrow-up.ts';
import ArrowsVertical from '../icons/arrows-vertical.ts';
import Download from '../icons/download.ts';
import { stringifyCSV } from './-csv.ts';
import { afterRender } from '../../utils/after-render.ts';
import { appLocale, textDefaults } from '../../utils/translator.ts';
import rightToLeft from '../../modifiers/right-to-left.ts';
import './rounded.scss';
import './table.scss';

import type { PaginationChange } from '../pagination.gts';
import type { ComponentLike } from '@glint/template';

export type AiChatTableCell = {
  text: string;
  /**
   * Rich content rendered instead of `text`, which sorting, filtering and the
   * download still use. It gets the cell as `@cell`.
   */
  component?: ComponentLike<{ Args: { cell: AiChatTableCell } }>;
};

export type AiChatTableRow = {
  cells: AiChatTableCell[];
};

type Slice = {
  page: number;
  itemsPerPage: number;
};

export interface TableSignature {
  Element: HTMLDivElement;
  Args: {
    /** The table's title, shown above it. */
    tableTitle?: string;
    /** Text under the title. Shown only with `@tableTitle`. */
    tableDescription?: string;
    /** The column headers. */
    headers?: AiChatTableCell[];
    /** The table's rows, each with its cells. */
    rows?: AiChatTableRow[];
    /**
     * `true` to show a loading skeleton instead of the table.
     * @default false
     */
    loading?: boolean;
    /**
     * The filter field's label and placeholder.
     * @default 'Filter table...'
     */
    filterPlaceholderText?: string;
    /**
     * Names the pagination's previous page button.
     * @default 'Previous page'
     */
    previousPageText?: string;
    /**
     * Names the pagination's next page button.
     * @default 'Next page'
     */
    nextPageText?: string;
    /**
     * Text for the pagination's "items per page" label.
     * @default 'Items per page:'
     */
    itemsPerPageText?: string;
    /**
     * Names the download button.
     * @default 'Download table data'
     */
    downloadLabelText?: string;
    /** BCP 47 locale used for sorting column values via `Intl.Collator`. Defaults to the app's (`carbon.i18n`), else `en`. */
    locale?: string;
    /**
     * How many rows a page has at first. Defaults to `10` where the table has
     * more than 400px, and to `5` elsewhere.
     */
    defaultPageSize?: number;
    /**
     * Formats the text after the pagination's page select, from the number of
     * pages. Defaults to "of 2 pages".
     */
    getPaginationSupplementalText?: (info: { count: number }) => string;
    /**
     * Formats the range of rows on the page. Defaults to "1–5 of 12 items".
     */
    getPaginationStatusText?: (info: {
      start: number;
      end: number;
      count: number;
    }) => string;
  };
}

const PAGE_SIZE_OPTIONS = [5, 10, 15, 20, 50];
const NARROW_PAGE_SIZE = 5;
const WIDE_PAGE_SIZE = 10;
const WIDE_TABLE = 400;

const firstPage = (itemsPerPage: number): Slice => ({
  page: 1,
  itemsPerPage,
});

/**
 * Sortable, filterable, paginated data table for Carbon AI Chat, with a
 * CSV download action.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-table`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/table).
 * Upstream is always internally-controlled (no `@onChange`-style callback
 * exists for sort/filter/page state, confirmed via the published
 * `custom-elements.json` manifest), so this port keeps all of that state
 * internal too rather than inventing controlled props upstream doesn't
 * have.
 *
 * Reuses this addon's own `Search`/`Pagination`/`IconButton` components rather
 * than upstream's DOM-attribute `data-hidden` row-hiding trick, which only
 * exists because upstream renders through Carbon Web Components' own
 * `cds-table`/`cds-pagination` custom elements.
 *
 * In a flush `Card`, `data-rounded` gives it the card's corners.
 */
export default class Table extends Component<TableSignature> {
  defaultText = textDefaults(this, 'ai-chat.table', {
    'download-label-text': 'Download table data',
    'filter-placeholder-text': 'Filter table...',
  });

  #appLocale = appLocale(this);

  get filterPlaceholderText() {
    return (
      this.args.filterPlaceholderText ??
      this.defaultText('filter-placeholder-text')
    );
  }

  get downloadLabelText() {
    return (
      this.args.downloadLabelText ?? this.defaultText('download-label-text')
    );
  }

  @tracked filterTerm = '';
  @tracked isRtl = false;
  @tracked sortColumnIndex: number | null = null;
  @tracked sortDirection: 'ascending' | 'descending' = 'ascending';
  @tracked rowsPerPageChanged = false;
  @tracked currentSlice = firstPage(
    this.args.defaultPageSize ?? NARROW_PAGE_SIZE,
  );

  get headers() {
    return this.args.headers ?? [];
  }

  get rows() {
    return this.args.rows ?? [];
  }

  // Each row's place in `@rows` keys it, so sorting keeps it with its cells.
  get filteredRows() {
    const rows = this.rows.map(({ cells }, id) => ({ id, cells }));
    const term = this.filterTerm.trim().toLowerCase();

    if (!term) {
      return rows;
    }

    return rows.filter((row) =>
      row.cells.some((cell) => cell.text.toLowerCase().includes(term)),
    );
  }

  get sortedRows() {
    const index = this.sortColumnIndex;

    if (index === null) {
      return this.filteredRows;
    }

    const collator = new Intl.Collator(
      this.args.locale ?? this.#appLocale() ?? 'en',
    );
    const direction = this.sortDirection === 'ascending' ? 1 : -1;

    return [...this.filteredRows].sort(
      (a, b) =>
        direction *
        collator.compare(
          a.cells[index]?.text ?? '',
          b.cells[index]?.text ?? '',
        ),
    );
  }

  // The user's page, or the last one where the rows no longer reach it.
  get page() {
    const { page, itemsPerPage } = this.currentSlice;
    const pages = Math.ceil(this.filteredRows.length / itemsPerPage);

    return Math.min(page, Math.max(pages, 1));
  }

  get pagedRows() {
    const { itemsPerPage } = this.currentSlice;
    const start = (this.page - 1) * itemsPerPage;

    return this.sortedRows.slice(start, start + itemsPerPage);
  }

  get pageSizes() {
    const total = this.rows.length;
    const options = PAGE_SIZE_OPTIONS.filter((size) => size < total);

    // Pagination shows its first size in place of one it doesn't have.
    const sizes = new Set([...options, total, this.currentSlice.itemsPerPage]);

    sizes.delete(0);

    return [...sizes].sort((a, b) => a - b);
  }

  get showPagination() {
    return (
      this.filteredRows.length > this.currentSlice.itemsPerPage ||
      this.rowsPerPageChanged
    );
  }

  search = (event: Event) => {
    this.filterTerm = (event.target as HTMLInputElement).value;
    this.currentSlice = firstPage(this.currentSlice.itemsPerPage);
  };

  changePage = ({ page, pageSize }: PaginationChange) => {
    if (pageSize !== this.currentSlice.itemsPerPage) {
      this.rowsPerPageChanged = true;
    }

    this.currentSlice = { page, itemsPerPage: pageSize };
  };

  // Ascending, then descending, then the rows' own order.
  sortBy = (index: number) => {
    if (this.sortColumnIndex !== index) {
      this.sortColumnIndex = index;
      this.sortDirection = 'ascending';
    } else if (this.sortDirection === 'ascending') {
      this.sortDirection = 'descending';
    } else {
      this.sortColumnIndex = null;
    }

    this.currentSlice = firstPage(this.currentSlice.itemsPerPage);
  };

  isSortedBy = (index: number, direction?: 'descending') =>
    this.sortColumnIndex === index &&
    (direction === undefined || this.sortDirection === direction);

  setRtl = () => {
    this.isRtl = true;
  };

  // As upstream, measures again as the rows change until there's room for the
  // larger page, but leaves the user's own page and page size alone.
  fitPageSize = modifier(
    (
      element: HTMLElement,
      [defaultPageSize, rows, loading]: [
        defaultPageSize: number | undefined,
        rows: AiChatTableRow[],
        loading: boolean | undefined,
      ],
    ) => {
      void rows;
      void loading;

      // Markdown moves a new table into the page once it has rendered.
      return afterRender(this, () => {
        const { page, itemsPerPage } = this.currentSlice;

        if (
          defaultPageSize === undefined &&
          !this.rowsPerPageChanged &&
          page === 1 &&
          itemsPerPage === NARROW_PAGE_SIZE &&
          element.offsetWidth > WIDE_TABLE
        ) {
          this.currentSlice = firstPage(WIDE_PAGE_SIZE);
        }
      });
    },
  );

  get itemRangeText() {
    const format = this.args.getPaginationStatusText;

    return format
      ? (start: number, end: number, count: number) =>
          format({ start, end, count })
      : undefined;
  }

  get pageRangeText() {
    const format = this.args.getPaginationSupplementalText;

    return format
      ? (_current: number, count: number) => format({ count })
      : undefined;
  }

  download = () => {
    const table = [
      this.headers.map((cell) => cell.text),
      ...this.rows.map((row) => row.cells.map((cell) => cell.text)),
    ];
    // Excel picks a CSV's delimiter from the OS/Excel locale's list
    // separator, not from the file's actual content - on any locale where
    // that's a semicolon (common outside en-US), double-clicking a plain
    // comma-delimited file like `stringifyCSV`'s output dumps every column
    // into column A. A leading `sep=,` line is Excel's own documented
    // escape hatch to force comma parsing regardless of locale; it isn't
    // part of RFC 4180 (upstream's `stringifyCSV` deliberately doesn't add
    // it, staying a spec-compliant formatter), so it's prepended here in
    // the Ember-specific download glue instead.
    const csvContent = `sep=,\n${stringifyCSV(table)}`;
    const dataUrl = `data:text/csv;charset=utf-8,${encodeURIComponent(csvContent)}`;

    const link = document.createElement('a');

    link.setAttribute('href', dataUrl);
    link.setAttribute('download', 'table-data.csv');
    link.hidden = true;
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
  };

  <template>
    <div
      class="cds-aichat-table-container"
      ...attributes
      {{rightToLeft this.setRtl}}
      {{this.fitPageSize @defaultPageSize this.rows @loading}}
    >
      {{#if @loading}}
        <DataTableSkeleton
          data-loading
          @columnCount={{2}}
          @rowCount={{this.currentSlice.itemsPerPage}}
          @showHeader={{false}}
        />
      {{else}}
        <div class="cds--data-table-container">
          {{#if @tableTitle}}
            <div class="cds--data-table-header">
              <h4 class="cds--data-table-header__title">{{@tableTitle}}</h4>
              {{#if @tableDescription}}
                <p class="cds--data-table-header__description">
                  {{~@tableDescription~}}
                </p>
              {{/if}}
            </div>
          {{/if}}
          <div class="cds--table-toolbar">
            <div class="cds--toolbar-content">
              <Search
                @labelText={{this.filterPlaceholderText}}
                @expandable={{false}}
                @defaultValue={{this.filterTerm}}
                placeholder={{this.filterPlaceholderText}}
                {{on "input" this.search}}
              />
              <IconButton
                @kind="ghost"
                @label={{this.downloadLabelText}}
                @align={{if this.isRtl "right-start" "left-start"}}
                {{on "click" this.download}}
              >
                <Download @size={{16}} @fill="currentColor" />
              </IconButton>
            </div>
          </div>
          <div class="cds--data-table-content">
            <table
              class="cds--data-table cds--data-table--md cds--data-table--sort cds--data-table--zebra"
            >
              <thead>
                <tr>
                  {{#each this.headers key="@index" as |header index|}}
                    <th
                      aria-sort={{if
                        (this.isSortedBy index)
                        this.sortDirection
                        "none"
                      }}
                    >
                      <div class="cds-aichat-table__header">
                        {{#if header.component}}
                          {{! Beside the button, which can't hold a link. }}
                          <span
                            class="cds--table-header-label cds-aichat-table__header-label"
                          >
                            <header.component @cell={{header}} />
                          </span>
                        {{/if}}
                        <button
                          type="button"
                          class="cds--table-sort
                            {{if
                              (this.isSortedBy index)
                              'cds--table-sort--active'
                            }}
                            {{if
                              (this.isSortedBy index 'descending')
                              'cds--table-sort--descending'
                            }}"
                          aria-label={{if header.component header.text}}
                          {{on "click" (fn this.sortBy index)}}
                        >
                          <span class="cds--table-sort__flex">
                            <span class="cds--table-header-label">
                              {{~unless header.component header.text~}}
                            </span>
                            <ArrowUp
                              @size="20"
                              @svgClass="cds--table-sort__icon"
                            />
                            <ArrowsVertical
                              @size="20"
                              @svgClass="cds--table-sort__icon-unsorted"
                            />
                          </span>
                        </button>
                      </div>
                    </th>
                  {{/each}}
                </tr>
              </thead>
              <tbody>
                {{#each this.pagedRows key="id" as |row|}}
                  <tr>
                    {{#each row.cells key="@index" as |cell|}}
                      <td>
                        {{#if cell.component}}
                          <cell.component @cell={{cell}} />
                        {{else}}
                          {{cell.text}}
                        {{/if}}
                      </td>
                    {{/each}}
                  </tr>
                {{/each}}
              </tbody>
            </table>
          </div>
          {{#if this.showPagination}}
            <Pagination
              @totalItems={{this.filteredRows.length}}
              @page={{this.page}}
              @pageSize={{this.currentSlice.itemsPerPage}}
              @pageSizes={{this.pageSizes}}
              @onChange={{this.changePage}}
              @itemsPerPageText={{@itemsPerPageText}}
              @backwardText={{@previousPageText}}
              @forwardText={{@nextPageText}}
              @itemRangeText={{this.itemRangeText}}
              @pageRangeText={{this.pageRangeText}}
            />
          {{/if}}
        </div>
      {{/if}}
    </div>
  </template>
}
