/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { cached } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import { MarkdownLinks } from './-markdown-links.ts';
import { morph } from './-markdown-morph.ts';
import Table from './table.gts';

import type {
  MarkdownInlineResult,
  MarkdownRenderResult,
  MarkdownRendererTableArgs,
  TableCellData,
} from './-markdown-render.ts';
import type {
  AiChatTableCell,
  AiChatTableRow,
  TableSignature,
} from './table.gts';

type TableArgs = TableSignature['Args'];

/** `Markdown`'s arguments for the `Table`s it renders tables in. */
export interface MarkdownTableLabelArgs {
  /**
   * The label and placeholder of a table's filter field.
   * @default 'Filter table...'
   */
  tableFilterPlaceholderText?: TableArgs['filterPlaceholderText'];
  /**
   * Names a table's previous page button.
   * @default 'Previous page'
   */
  tablePreviousPageText?: TableArgs['previousPageText'];
  /**
   * Names a table's next page button.
   * @default 'Next page'
   */
  tableNextPageText?: TableArgs['nextPageText'];
  /**
   * Labels a table's page size select.
   * @default 'Items per page:'
   */
  tableItemsPerPageText?: TableArgs['itemsPerPageText'];
  /**
   * Names a table's download button.
   * @default 'Download table data'
   */
  tableDownloadLabelText?: TableArgs['downloadLabelText'];
  /** BCP 47 locale a table's columns sort in. Defaults to the app's (`carbon.i18n`), else `en`. */
  tableLocale?: TableArgs['locale'];
  /** Formats the text after a table's page select. */
  tableGetPaginationSupplementalText?: TableArgs['getPaginationSupplementalText'];
  /** Formats the range of rows a table shows. */
  tableGetPaginationStatusText?: TableArgs['getPaginationStatusText'];
}

interface MarkdownTableCellSignature {
  Element: HTMLSpanElement;
  Args: {
    cell: AiChatTableCell;
  };
}

// What renders each cell with more than text in it.
const cellRenderers = new WeakMap<
  AiChatTableCell,
  () => MarkdownInlineResult
>();

class MarkdownTableCell extends Component<MarkdownTableCellSignature> {
  #links = new MarkdownLinks();

  get rendered() {
    return cellRenderers.get(this.args.cell)!();
  }

  mount = modifier(
    (element: HTMLElement, [{ html, links }]: [MarkdownInlineResult]) => {
      const template = document.createElement('template');

      template.innerHTML = html;
      morph(element, template.content, new Map(), () => false);
      this.#links.apply(element, links);
    },
  );

  <template>
    <span {{this.mount this.rendered}} ...attributes></span>
  </template>
}

export interface MarkdownTableSignature {
  Element: TableSignature['Element'];
  Args: {
    /** The table, as the `table` block gets it. */
    table: MarkdownRendererTableArgs;
    /** Renders a cell's tokens. */
    renderInline: MarkdownRenderResult['renderInline'];
    /** `Markdown`'s own arguments. */
    options: MarkdownTableLabelArgs;
  };
}

interface Content {
  source?: string | undefined;
  headers: AiChatTableCell[];
  rows: AiChatTableRow[];
}

const NO_CONTENT: Content = { headers: [], rows: [] };

function sourceOf(table: MarkdownRendererTableArgs): string | undefined {
  try {
    return JSON.stringify([table.headers, table.rows]);
  } catch {
    // A plugin's `meta` may be circular.
    return undefined;
  }
}

/** What `Markdown` renders a table as. */
export default class MarkdownTable extends Component<MarkdownTableSignature> {
  #content = NO_CONTENT;

  #cell = ({ text, tokens }: TableCellData): AiChatTableCell => {
    if (!tokens) {
      return { text };
    }

    const cell = { text, component: MarkdownTableCell };

    cellRenderers.set(cell, () => this.args.renderInline(tokens));

    return cell;
  };

  // The same rows while the table stays the same, so they stay rendered, with
  // their focus, while the content after it streams.
  #contentOf = (table: MarkdownRendererTableArgs): Content => {
    const source = sourceOf(table);

    if (source === undefined || source !== this.#content.source) {
      this.#content = {
        source,
        headers: table.headers.map(this.#cell),
        rows: table.rows.map((row) => ({ cells: row.map(this.#cell) })),
      };
    }

    return this.#content;
  };

  @cached
  get content(): Content {
    const { table } = this.args;

    return table.isLoading ? NO_CONTENT : this.#contentOf(table);
  }

  <template>
    <Table
      @headers={{this.content.headers}}
      @rows={{this.content.rows}}
      @loading={{@table.isLoading}}
      @filterPlaceholderText={{@options.tableFilterPlaceholderText}}
      @previousPageText={{@options.tablePreviousPageText}}
      @nextPageText={{@options.tableNextPageText}}
      @itemsPerPageText={{@options.tableItemsPerPageText}}
      @downloadLabelText={{@options.tableDownloadLabelText}}
      @locale={{@options.tableLocale}}
      @getPaginationSupplementalText={{@options.tableGetPaginationSupplementalText}}
      @getPaginationStatusText={{@options.tableGetPaginationStatusText}}
      ...attributes
    />
  </template>
}
