/**
 * Copyright IBM Corp. 2019, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import type { TOC } from '@ember/component/template-only';

export interface TileAboveTheFoldContentSignature {
  Element: HTMLDivElement;
  Blocks: {
    /** The content above the fold. */
    default: [];
  };
}

const TileAboveTheFoldContent: TOC<TileAboveTheFoldContentSignature> =
  <template>
    <div class="cds--tile-content__above-the-fold" ...attributes>
      {{~yield~}}
    </div>
  </template>;

export default TileAboveTheFoldContent;
