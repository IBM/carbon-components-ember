/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { concat } from '@ember/helper';
import Component from '@glimmer/component';
import TableToolbarContent from './table-toolbar-content.gts';
import { textDefaults } from '../../utils/translator.ts';

import type { WithBoundArgs } from '@glint/template';

export interface TableToolbarSignature {
  Element: HTMLElement;
  Args: {
    /** The toolbar's size, which its search and menu take too. */
    size?: 'xs' | 'sm' | 'lg';
  };
  Blocks: {
    /** The toolbar's content, which yields its search and menu. */
    default: [
      TableToolbarContent: WithBoundArgs<
        typeof TableToolbarContent,
        'toolbarSize'
      >,
    ];
  };
}

/**
 * The toolbar above a table, as Carbon React's `TableToolbar`. It is a group
 * named "data table toolbar" unless you set `aria-label`.
 */
export default class TableToolbar extends Component<TableToolbarSignature> {
  defaultText = textDefaults(this, 'table-toolbar', {
    'aria-label': 'data table toolbar',
  });

  <template>
    <section
      role="group"
      aria-label={{this.defaultText "aria-label"}}
      class="cds--table-toolbar
        {{if @size (concat 'cds--table-toolbar--' @size)}}
        {{if @size (concat 'cds--layout--size-' @size)}}"
      ...attributes
    >{{yield (component TableToolbarContent toolbarSize=@size)}}</section>
  </template>
}
