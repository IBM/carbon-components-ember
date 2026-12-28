/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { textDefaults } from '../utils/translator.ts';

import type { DataTableHeader } from './data-table/-state.ts';

export interface DataTableSkeletonSignature {
  Element: HTMLTableElement;
  Args: {
    /**
     * How many columns to show. Without it, `@headers` gives one each.
     * @default 5
     */
    columnCount?: number;
    /**
     * Column headings to show in place of placeholders: `DataTable`'s
     * `@headers`, or anything with a `header`.
     */
    headers?: (Pick<DataTableHeader, 'header'> | undefined | null)[];
    /**
     * How many rows to draw.
     * @default 5
     */
    rowCount?: number;
    /**
     * Shows placeholders for the title and description.
     * @default true
     */
    showHeader?: boolean;
    /**
     * Shows a placeholder toolbar.
     * @default true
     */
    showToolbar?: boolean;
    /**
     * The toolbar's accessible name.
     * @default 'data table toolbar'
     */
    toolbarLabel?: string;
    /**
     * Row height.
     * @default 'lg'
     */
    size?: 'xs' | 'sm' | 'md' | 'lg' | 'xl';
    /**
     * `true` to stripe the rows.
     * @default false
     */
    zebra?: boolean;
  };
}

/**
 * A loading placeholder for a table, as Carbon React's DataTableSkeleton. A
 * `DataTable` shows the same with `@isLoading`.
 */
export default class DataTableSkeleton extends Component<DataTableSkeletonSignature> {
  defaultText = textDefaults(this, 'data-table-skeleton', {
    'toolbar-label': 'data table toolbar',
  });

  get columns() {
    const { headers } = this.args;

    return Array.from(
      { length: this.args.columnCount ?? headers?.length ?? 5 },
      (_, i) => headers?.[i]?.header,
    );
  }

  get toolbarLabel() {
    return this.args.toolbarLabel ?? this.defaultText('toolbar-label');
  }

  get rows() {
    return Array.from({ length: this.args.rowCount ?? 5 });
  }

  get tableClasses() {
    const classes = [
      'cds--skeleton',
      'cds--data-table',
      `cds--data-table--${this.args.size ?? 'lg'}`,
    ];

    if (this.args.zebra) {
      classes.push('cds--data-table--zebra');
    }

    return classes.join(' ');
  }

  <template>
    <div class="cds--skeleton cds--data-table-container">
      {{#unless (eq @showHeader false)}}
        <div class="cds--data-table-header">
          <div class="cds--data-table-header__title"></div>
          <div class="cds--data-table-header__description"></div>
        </div>
      {{/unless}}
      {{#unless (eq @showToolbar false)}}
        <section aria-label={{this.toolbarLabel}} class="cds--table-toolbar">
          <div class="cds--toolbar-content">
            <span class="cds--skeleton cds--btn cds--btn--sm"></span>
          </div>
        </section>
      {{/unless}}
      <table class={{this.tableClasses}} ...attributes>
        <thead>
          <tr>
            {{#each this.columns key="@index" as |header|}}
              <th>
                {{#if @headers}}
                  <div class="cds--table-header-label">{{header}}</div>
                {{else}}
                  <span></span>
                {{/if}}
              </th>
            {{/each}}
          </tr>
        </thead>
        <tbody>
          {{#each this.rows key="@index"}}
            <tr>
              {{#each this.columns key="@index"}}
                <td><span></span></td>
              {{/each}}
            </tr>
          {{/each}}
        </tbody>
      </table>
    </div>
  </template>
}
