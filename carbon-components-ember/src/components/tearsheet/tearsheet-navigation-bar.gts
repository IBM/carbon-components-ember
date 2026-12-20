/**
 * Copyright IBM Corp. 2025, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import TearsheetScrollButton from './tearsheet-scroll-button.gts';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';
import type Tearsheet from '../tearsheet.gts';

export interface TearsheetNavigationBarSignature {
  Element: HTMLDivElement;
  Args: {
    /** The Tearsheet it's in: `Tearsheet` yields this part bound to itself. */
    tearsheet: Tearsheet;
  };
  Blocks: {
    /** The navigation, such as a `TabList`. */
    default: [];
    /** A `TearsheetScrollButton`, after the navigation. */
    scroller: [
      ScrollButton: WithBoundArgs<typeof TearsheetScrollButton, 'tearsheet'>,
    ];
  };
}

/** A bar under a Tearsheet's header content, for navigation. */
const TearsheetNavigationBar: TOC<TearsheetNavigationBarSignature> = <template>
  <div class="cds--tearsheet__navigation-bar" ...attributes>
    {{~yield~}}
    {{~yield
      (component TearsheetScrollButton tearsheet=@tearsheet)
      to="scroller"
    ~}}
  </div>
</template>;

export default TearsheetNavigationBar;
