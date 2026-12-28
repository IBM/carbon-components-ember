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
import { flexGridClasses } from './-classes.ts';
import './flex-grid.scss';

import type { GridAlign, GridSignature } from '../grid.gts';

export interface FlexGridSignature {
  Element: GridSignature['Element'];
  Args: {
    /**
     * The element to render.
     * @default 'div'
     */
    as?: keyof HTMLElementTagNameMap;
    /**
     * Taken for parity with Carbon React; alignment only applies to the CSS
     * Grid, so it has no effect here.
     */
    align?: GridAlign;
    /**
     * Collapse the gutter to 1px. Useful for fluid layouts.
     * Rows have 1px of margin between them to match gutter.
     * @default false
     */
    condensed?: boolean;
    /**
     * Remove the default max width that the grid has set
     * @default false
     */
    fullWidth?: boolean;
    /**
     * Container hangs 16px into the gutter. Useful for
     * typographic alignment with and without containers.
     * @default false
     */
    narrow?: boolean;
    /**
     * Add a row gap to the grid that matches the current gutter size.
     * This is useful when you want consistent vertical spacing between rows.
     * @default false
     */
    withRowGap?: boolean;
  };
  Blocks: GridSignature['Blocks'];
}

/**
 * The flexbox grid: rows of columns.
 *
 * ```gts
 * <FlexGrid as |g|>
 *   <g.Row>
 *     <g.Column @sm={{2}} @lg={{8}}>Content</g.Column>
 *   </g.Row>
 * </FlexGrid>
 * ```
 */
export default class FlexGrid extends Component<FlexGridSignature> {
  get tag(): keyof HTMLElementTagNameMap {
    return this.args.as ?? 'div';
  }

  get classes(): string {
    return flexGridClasses(this.args);
  }

  <template>
    {{#let (element this.tag) as |Tag|~}}
      <Tag class={{this.classes}} ...attributes>
        {{~yield
          (hash
            Grid=(component Grid subgrid=false)
            Column=(component Column mode="flexbox")
            Row=Row
            ColumnHang=ColumnHang
            mode="flexbox"
          )
        ~}}
      </Tag>
    {{~/let}}
  </template>
}
