/**
 * Copyright IBM Corp. 2016, 2023
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import Column from './grid/column.gts';
import ColumnHang from './grid/column-hang.gts';
import Row from './grid/row.gts';
import { flexGridClasses } from './grid/-classes.ts';
import { ScopedFeatureFlags } from '../utils/feature-flags.ts';
import './grid/flex-grid.scss';

import type { GridAlign, GridMode, SubgridMode } from './grid/-types.ts';
import type { WithBoundArgs } from '@glint/template';

export type { GridAlign, GridMode, SubgridMode };

export interface GridBlock {
  /**
   * A nested `Grid`. Inside a CSS Grid it renders a subgrid that inherits
   * the parent's column tracks.
   */
  Grid: WithBoundArgs<typeof Grid, 'subgrid'>;
  /**
   * A `Column` for this grid: a CSS Grid column in a CSS Grid, a flexbox
   * column in a flexbox grid.
   */
  Column: WithBoundArgs<typeof Column, 'mode'>;
  /**
   * A `Row`, for the flexbox grid. The CSS Grid has no rows.
   */
  Row: typeof Row;
  /**
   * Renders content that hangs into the gutter, so it stays aligned across
   * different gutter modes.
   */
  ColumnHang: typeof ColumnHang;
  /**
   * Which grid this is.
   */
  mode: GridMode;
}

export interface GridSignature {
  Element: HTMLElement;
  Args: {
    /**
     * The element to render.
     * @default 'div'
     */
    as?: keyof HTMLElementTagNameMap;
    /**
     * Specify grid alignment.
     * @default 'center'
     */
    align?: GridAlign;
    /**
     * Collapse the gutter to 1px. Useful for fluid layouts.
     * Rows have 1px of margin between them to match gutter.
     */
    condensed?: boolean;
    /**
     * Remove the default max width that the grid has set
     */
    fullWidth?: boolean;
    /**
     * Container hangs 16px into the gutter. Useful for
     * typographic alignment with and without containers.
     */
    narrow?: boolean;
    /**
     * Render as a subgrid of the surrounding CSS Grid. Set on the `Grid`
     * a CSS Grid yields.
     */
    subgrid?: boolean;
    /**
     * Add a row gap to the grid that matches the current gutter size.
     * This is useful when you want consistent vertical spacing between rows.
     */
    withRowGap?: boolean;
  };
  Blocks: {
    default: [grid: GridBlock];
  };
}

/**
 * The 2x Grid. Renders the CSS Grid, or the flexbox grid `FlexGrid` renders
 * when the `enable-css-grid` feature flag is off, as in Carbon React.
 *
 * ```gts
 * <Grid as |g|>
 *   <g.Column @sm={{4}} @md={{8}} @lg={{16}}>Content</g.Column>
 * </Grid>
 * ```
 */
export default class Grid extends Component<GridSignature> {
  featureFlags = new ScopedFeatureFlags(this);

  get tag(): keyof HTMLElementTagNameMap {
    return this.args.as ?? 'div';
  }

  get mode(): GridMode {
    return this.featureFlags.enabled('enable-css-grid')
      ? 'css-grid'
      : 'flexbox';
  }

  /**
   * A grid nested inside a CSS Grid renders as a subgrid.
   */
  get isSubgrid(): boolean {
    return this.mode === 'css-grid' && Boolean(this.args.subgrid);
  }

  /**
   * Grids yielded from this one are subgrids whenever we're a CSS Grid.
   */
  get nestedSubgrid(): boolean {
    return this.mode === 'css-grid';
  }

  get gutterMode(): SubgridMode {
    if (this.args.narrow) {
      return 'narrow';
    }

    if (this.args.condensed) {
      return 'condensed';
    }

    return 'wide';
  }

  get classes() {
    if (this.mode === 'flexbox') {
      return flexGridClasses(this.args);
    }

    const classes: string[] = [];

    if (this.isSubgrid) {
      classes.push('cds--subgrid', `cds--subgrid--${this.gutterMode}`);

      if (this.args.withRowGap) {
        classes.push('cds--subgrid--with-row-gap');
      }

      return classes.join(' ');
    }

    classes.push('cds--css-grid');

    if (this.gutterMode === 'condensed') {
      classes.push('cds--css-grid--condensed');
    }

    if (this.gutterMode === 'narrow') {
      classes.push('cds--css-grid--narrow');
    }

    if (this.args.fullWidth) {
      classes.push('cds--css-grid--full-width');
    }

    if (this.args.align === 'start') {
      classes.push('cds--css-grid--start');
    }

    if (this.args.align === 'end') {
      classes.push('cds--css-grid--end');
    }

    if (this.args.withRowGap) {
      classes.push('cds--css-grid--with-row-gap');
    }

    return classes.join(' ');
  }

  <template>
    {{~this.featureFlags.marker~}}
    {{#let (element this.tag) as |Tag|~}}
      <Tag class={{this.classes}} ...attributes>
        {{~yield
          (hash
            Grid=(component Grid subgrid=this.nestedSubgrid)
            Column=(component Column mode=this.mode)
            Row=Row
            ColumnHang=ColumnHang
            mode=this.mode
          )
        ~}}
      </Tag>
    {{~/let}}
  </template>
}
