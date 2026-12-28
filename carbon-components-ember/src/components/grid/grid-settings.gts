/**
 * Copyright IBM Corp. 2016, 2023
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import Grid from '../grid.gts';
import Column from './column.gts';
import ColumnHang from './column-hang.gts';
import Row from './row.gts';

import type { GridBlock } from '../grid.gts';
import type { GridMode } from './-types.ts';

export interface GridSettingsSignature {
  Args: {
    /**
     * Which grid the yielded `Column` is for.
     * @default 'flexbox'
     */
    mode?: GridMode;
    /**
     * Specify whether the yielded `Grid` should render as a subgrid.
     * @default false
     */
    subgrid?: boolean;
  };
  Blocks: {
    default: [grid: GridBlock];
  };
}

/**
 * Renders nothing itself, but yields `Grid`, `Column`, `Row` and `ColumnHang`
 * set up as Carbon React's `GridSettings` context sets them up: the `Column`
 * for `@mode`'s grid, and the `Grid` a subgrid with `@subgrid`.
 *
 * ```gts
 * <GridSettings @mode="css-grid" @subgrid={{true}} as |g|>
 *   <g.Grid>
 *     <g.Column @sm={{4}}>Column</g.Column>
 *   </g.Grid>
 * </GridSettings>
 * ```
 */
export default class GridSettings extends Component<GridSettingsSignature> {
  get mode(): GridMode {
    return this.args.mode ?? 'flexbox';
  }

  get subgrid(): boolean {
    return this.args.subgrid ?? false;
  }

  // eslint-disable-next-line ember/template-require-splattributes -- only yields pre-configured grid components
  <template>
    {{yield
      (hash
        Grid=(component Grid subgrid=this.subgrid)
        Column=(component Column mode=this.mode)
        Row=Row
        ColumnHang=ColumnHang
        mode=this.mode
      )
    }}
  </template>
}
