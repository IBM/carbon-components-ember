/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import Search from '../search.gts';
import Pagination from '../pagination.gts';
import IconButton from '../icon-button.gts';
import Download from '../icons/download.ts';
import { stringifyCSV } from './-csv.ts';
import { appLocale, textDefaults } from '../../utils/translator.ts';
import rightToLeft from '../../modifiers/right-to-left.ts';
import './table.scss';

import type { PaginationChange } from '../pagination.gts';
import type { ComponentLike } from '@glint/template';

export type AiChatTableCell = {
  text: string;
  /** Optional rich content rendered instead of `text`. */
  component?: ComponentLike;
};

export type AiChatTableRow = {
  cells: AiChatTableCell[];
};

type Slice = {
  page: number;
  itemsPerPage: number;
  start: number;
  end: number;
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
    /** `true` to show a loading skeleton instead of the table. */
    loading?: boolean;
    /** The filter field's label and placeholder. Defaults to `'Filter table...'`. */
    filterPlaceholderText?: string;
    /** Names the pagination's previous page button. */
    previousPageText?: string;
    /** Names the pagination's next page button. */
    nextPageText?: string;
    /**
     * Text for the pagination's "items per page" label.
     */
    itemsPerPageText?: string;
    /** Names the download button. Defaults to `'Download table data'`. */
    downloadLabelText?: string;
    /** BCP 47 locale used for sorting column values via `Intl.Collator`. Defaults to the app's (`carbon.i18n`), else `en`. */
    locale?: string;
    /**
     * Initial page size. Upstream calculates this from the rendered
     * component's width (10 above ~400px, 5 below); this port skips that
     * DOM-measurement heuristic and simply defaults to `5`.
     */
    defaultPageSize?: number;
    /** Accepted for parity; not wired: the pagination uses Carbon React's range texts. */
    getPaginationSupplementalText?: (info: { count: number }) => string;
    /** Accepted for parity; not wired: the pagination uses Carbon React's range texts. */
    getPaginationStatusText?: (info: {
      start: number;
      end: number;
      count: number;
    }) => string;
  };
}

const PAGE_SIZE_OPTIONS = [5, 10, 15, 20, 50];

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
 * Upstream also accepts a `data-rounded` attribute (set by an outer shell)
 * that clips/rounds the table's own corners via `overflow: hidden`. Not
 * exposed here for the same reason `Card` doesn't expose it either —
 * nothing in this port provides that outer shell context.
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
  @tracked currentSlice: Slice = {
    page: 1,
    itemsPerPage: this.args.defaultPageSize ?? 5,
    start: 0,
    end: this.args.defaultPageSize ?? 5,
  };

  get headers() {
    return this.args.headers ?? [];
  }

  get rows() {
    return this.args.rows ?? [];
  }

  get filteredRows() {
    const term = this.filterTerm.trim().toLowerCase();

    if (!term) {
      return this.rows;
    }

    return this.rows.filter((row) =>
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

  get pagedRows() {
    return this.sortedRows.slice(
      this.currentSlice.start,
      this.currentSlice.end,
    );
  }

  get pageSizes() {
    const total = this.rows.length;
    const options = PAGE_SIZE_OPTIONS.filter((size) => size < total);

    return total > 0 ? [...options, total] : options;
  }

  get showPagination() {
    return (
      this.filteredRows.length > this.currentSlice.itemsPerPage ||
      this.rowsPerPageChanged
    );
  }

  get skeletonRows() {
    // Matches upstream's `tableSkeletonTemplate`, which always renders a
    // fixed 2-column skeleton regardless of the real header count.
    return Array.from({ length: this.currentSlice.itemsPerPage }, (_, i) => i);
  }

  search = (event: Event) => {
    this.filterTerm = (event.target as HTMLInputElement).value;
    this.currentSlice = {
      ...this.currentSlice,
      page: 1,
      start: 0,
      end: this.currentSlice.itemsPerPage,
    };
  };

  changePage = ({ page, pageSize }: PaginationChange) => {
    if (pageSize !== this.currentSlice.itemsPerPage) {
      this.rowsPerPageChanged = true;
    }

    const start = (page - 1) * pageSize;

    this.currentSlice = {
      page,
      itemsPerPage: pageSize,
      start,
      end: start + pageSize,
    };
  };

  sortBy = (index: number) => {
    if (this.sortColumnIndex === index) {
      this.sortDirection =
        this.sortDirection === 'ascending' ? 'descending' : 'ascending';
    } else {
      this.sortColumnIndex = index;
      this.sortDirection = 'ascending';
    }
  };

  setRtl = () => {
    this.isRtl = true;
  };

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
    >
      {{#if @loading}}
        <div class="cds--data-table-container cds--skeleton" data-loading>
          <table class="cds--data-table">
            <tbody>
              {{#each this.skeletonRows}}
                <tr>
                  <td><div class="cds--skeleton__text"></div></td>
                  <td><div class="cds--skeleton__text"></div></td>
                </tr>
              {{/each}}
            </tbody>
          </table>
        </div>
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
          <table class="cds--data-table cds--data-table--sort">
            <thead>
              <tr>
                {{#each this.headers as |header index|}}
                  <th
                    aria-sort={{if
                      (eq this.sortColumnIndex index)
                      this.sortDirection
                      "none"
                    }}
                  >
                    <button
                      type="button"
                      class="cds--table-sort"
                      {{on "click" (fn this.sortBy index)}}
                    >
                      <span class="cds--table-sort__flex">
                        {{#if header.component}}
                          <header.component />
                        {{else}}
                          {{header.text}}
                        {{/if}}
                      </span>
                    </button>
                  </th>
                {{/each}}
              </tr>
            </thead>
            <tbody>
              {{#each this.pagedRows as |row|}}
                <tr>
                  {{#each row.cells as |cell|}}
                    <td>
                      {{#if cell.component}}
                        <cell.component />
                      {{else}}
                        {{cell.text}}
                      {{/if}}
                    </td>
                  {{/each}}
                </tr>
              {{/each}}
            </tbody>
          </table>
          {{#if this.showPagination}}
            <Pagination
              @totalItems={{this.filteredRows.length}}
              @page={{this.currentSlice.page}}
              @pageSize={{this.currentSlice.itemsPerPage}}
              @pageSizes={{this.pageSizes}}
              @onChange={{this.changePage}}
              @itemsPerPageText={{@itemsPerPageText}}
              @backwardText={{@previousPageText}}
              @forwardText={{@nextPageText}}
            />
          {{/if}}
        </div>
      {{/if}}
    </div>
  </template>
}
