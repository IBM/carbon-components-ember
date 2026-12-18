/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import BreadcrumbItem from './breadcrumb/breadcrumb-item.gts';
import { textDefaults } from '../utils/translator.ts';

export interface BreadcrumbSignature {
  Element: HTMLElement;
  Args: {
    /**
     * Optional prop to omit the trailing slash for the breadcrumbs
     */
    noTrailingSlash?: boolean;
    /**
     * Specify the size of the Breadcrumb. Currently supports the following:
     * `sm` & `md` (default: 'md')
     */
    size?: 'sm' | 'md';
  };
  Blocks: {
    /** The trail: the yielded `BreadcrumbItem`s. */
    default: [BreadcrumbItem: typeof BreadcrumbItem];
  };
}

export default class Breadcrumb extends Component<BreadcrumbSignature> {
  defaultText = textDefaults(this, 'breadcrumb', {
    'aria-label': 'Breadcrumb',
  });

  <template>
    <nav aria-label={{this.defaultText "aria-label"}} ...attributes>
      <ol
        class="cds--breadcrumb
          {{if @noTrailingSlash 'cds--breadcrumb--no-trailing-slash'}}
          {{if (eq @size 'sm') 'cds--breadcrumb--sm'}}"
      >
        {{~yield BreadcrumbItem~}}
      </ol>
    </nav>
  </template>
}
