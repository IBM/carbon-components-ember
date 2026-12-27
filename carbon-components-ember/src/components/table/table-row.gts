/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import TableDecoratorRow from './table-decorator-row.gts';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';
import type AILabel from '../ai-label.gts';

export interface TableRowSignature {
  Element: HTMLTableRowElement;
  Args: {
    /** Styles the row as selected. */
    isSelected?: boolean;
  };
  Blocks: {
    default: [];
    /**
     * **Experimental:** the row's AI label, in its first cell, as a
     * `TableDecoratorRow` child in Carbon React. Yields an `AILabel` already
     * set up for it. The row takes Carbon's AI row styles, so put only an AI
     * label here. The block renders only with `as |AILabel|`. Without it, the
     * cell is empty and anything in the block is left out, as React's
     * `<TableDecoratorRow decorator={null} />` does:
     * `<:decorator></:decorator>` lines a row without a label up with the
     * labelled ones.
     */
    decorator: [AILabel: WithBoundArgs<typeof AILabel, 'size'>];
  };
}

/** A row of a `TableHead` or `TableBody`, as Carbon React's `TableRow`. */
const TableRow: TOC<TableRowSignature> = <template>
  <tr
    class={{if
      (has-block-params "decorator")
      (if
        @isSelected
        "cds--data-table--slug-row cds--data-table--ai-label-row cds--data-table--selected"
        "cds--data-table--slug-row cds--data-table--ai-label-row"
      )
      (if @isSelected "cds--data-table--selected")
    }}
    ...attributes
  >
    {{~#if (has-block-params "decorator")~}}
      <TableDecoratorRow>
        <:decorator as |AILabel|>{{yield AILabel to="decorator"}}</:decorator>
      </TableDecoratorRow>
    {{~else if (has-block "decorator")~}}
      <TableDecoratorRow />
    {{~/if~}}
    {{~yield~}}
  </tr>
</template>;

export default TableRow;
