/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import InlineCheckbox from '../inline-checkbox.gts';
import { textDefaults } from '../../utils/translator.ts';

export interface TableSelectAllSignature {
  Element: HTMLTableCellElement;
  Args: {
    /**
     * Names the checkbox: Carbon React's `aria-label`. Defaults to `Select
     * all rows in the table`.
     */
    ariaLabel?: string;
    /** Whether every row is selected. The checkbox goes back to this unless you update it. */
    checked?: boolean;
    /** Disables the checkbox. */
    disabled?: boolean;
    /** The `id` of the checkbox. */
    id: string;
    /** Whether only some of the rows are selected. */
    indeterminate?: boolean;
    /** The `name` of the checkbox. */
    name: string;
    /** Called with the `click` event when a user clicks the checkbox. */
    onSelect: (event: MouseEvent) => void;
  };
}

/**
 * The header cell that selects every row, as Carbon React's
 * `TableSelectAll`. `class` and the other attributes go on the `<th>`.
 */
export default class TableSelectAll extends Component<TableSelectAllSignature> {
  defaultText = textDefaults(this, 'table-select-all', {
    'aria-label': 'Select all rows in the table',
  });

  get ariaLabel() {
    return this.args.ariaLabel || this.defaultText('aria-label');
  }

  <template>
    <th
      aria-live="off"
      scope="col"
      class="cds--table-column-checkbox"
      ...attributes
    >
      <InlineCheckbox
        @ariaLabel={{this.ariaLabel}}
        @checked={{@checked}}
        @id={{@id}}
        @indeterminate={{@indeterminate}}
        @name={{@name}}
        @onClick={{@onSelect}}
        @disabled={{@disabled}}
      />
    </th>
  </template>
}
