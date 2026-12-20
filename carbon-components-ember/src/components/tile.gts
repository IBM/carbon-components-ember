/**
 * Copyright IBM Corp. 2019, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import type { TOC } from '@ember/component/template-only';

export interface TileSignature {
  Element: HTMLDivElement;
  Blocks: {
    /** The tile's content. */
    default: [];
  };
}

const Tile: TOC<TileSignature> = <template>
  <div class="cds--tile" ...attributes>
    {{~yield~}}
  </div>
</template>;

export default Tile;
