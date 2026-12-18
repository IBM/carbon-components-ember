/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';

export interface BadgeIndicatorSignature {
  Element: HTMLDivElement;
  Args: {
    /** The count it shows, as `999+` past 999. Without one, it's a dot. */
    count?: number;
  };
}

/** Carbon React's internal `BadgeIndicator`, on an IconButton. */
export default class BadgeIndicator extends Component<BadgeIndicatorSignature> {
  get displayCount() {
    const { count } = this.args;

    return count && count > 999 ? '999+' : count;
  }

  <template>
    <div
      class="cds--badge-indicator {{if @count 'cds--badge-indicator--count'}}"
      ...attributes
    >{{this.displayCount}}</div>
  </template>
}
