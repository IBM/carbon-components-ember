/**
 * Copyright IBM Corp. 2025, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import TearsheetMainContent from './tearsheet-main-content.gts';
import TearsheetSummaryContent from './tearsheet-summary-content.gts';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';
import type Tearsheet from '../tearsheet.gts';

export interface TearsheetBodySignature {
  Element: HTMLDivElement;
  Args: {
    /** The Tearsheet it's in: `Tearsheet` yields this part bound to itself. */
    tearsheet: Tearsheet;
  };
  Blocks: {
    /** The main content, and the summary beside it. */
    default: [
      MainContent: WithBoundArgs<typeof TearsheetMainContent, 'tearsheet'>,
      SummaryContent: WithBoundArgs<
        typeof TearsheetSummaryContent,
        'tearsheet'
      >,
    ];
  };
}

/** A Tearsheet's body: its main content and summary. */
const TearsheetBody: TOC<TearsheetBodySignature> = <template>
  <div class="cds--tearsheet__body" ...attributes>
    {{~yield
      (component TearsheetMainContent tearsheet=@tearsheet)
      (component TearsheetSummaryContent tearsheet=@tearsheet)
    ~}}
  </div>
</template>;

export default TearsheetBody;
