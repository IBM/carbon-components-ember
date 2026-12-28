/**
 * Copyright IBM Corp. 2019, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import AILabel from './ai-label.gts';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';

export interface TileSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * **Experimental:** rounds the tile's corners. Only applies with a
     * `decorator`.
     * @default false
     */
    hasRoundedCorners?: boolean;
  };
  Blocks: {
    /** The tile's content. */
    default: [];
    /**
     * **Experimental:** an AI label, or any other decorator, shown in the
     * tile's corner. Yields an `AILabel` already set up for it.
     */
    decorator: [AILabel: WithBoundArgs<typeof AILabel, 'size'>];
  };
}

const Tile: TOC<TileSignature> = <template>
  <div
    class="cds--tile
      {{if (has-block 'decorator') 'cds--tile--decorator'}}
      {{if
        (and (has-block 'decorator') @hasRoundedCorners)
        'cds--tile--decorator-rounded'
      }}"
    ...attributes
  >
    {{~yield~}}
    {{~#if (has-block "decorator")~}}
      <div class="cds--tile--inner-decorator">
        {{~yield (component AILabel size="xs") to="decorator"~}}
      </div>
    {{~/if~}}
  </div>
</template>;

export default Tile;
