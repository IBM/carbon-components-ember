/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import style from 'ember-style-modifier';
import Grid from './grid.gts';
import TabsBase from './tabs/-tabs-base.ts';
import TabListVertical from './tabs/tab-list-vertical.gts';
import TabPanels from './tabs/tab-panels.gts';
import { maxWidth, mediaQuery } from '../utils/media-query.ts';

import type { WithBoundArgs } from '@glint/template';
import type { TabsSelectionArgs } from './tabs/-tabs-base.ts';

export interface TabsVerticalSignature {
  Args: TabsSelectionArgs & {
    /**
     * The height of the tabs and their panels, as a CSS length such as
     * `400px`, from the `md` breakpoint up.
     */
    height?: string;
  };
  Blocks: {
    default: [
      TabListVertical: WithBoundArgs<typeof TabListVertical, 'tabs'>,
      TabPanels: WithBoundArgs<typeof TabPanels, 'tabs'>,
    ];
  };
}

/**
 * Holds the selection of a `TabListVertical` and its `TabPanels`, as Carbon
 * React's `TabsVertical`, and lays them out side by side in a `Grid`. Below
 * the `md` breakpoint the tabs go above their panels.
 */
export default class TabsVertical extends TabsBase<TabsVerticalSignature> {
  #sm = mediaQuery(this, maxWidth('md'));

  get isSm() {
    return this.#sm.matches;
  }

  // TabListVertical matches its panels' height only without one.
  get height() {
    return this.args.height;
  }

  // eslint-disable-next-line ember/template-require-splattributes -- Carbon React's TabsVertical takes no attributes for its Grid
  <template>
    {{~#if this.isSm~}}
      {{yield
        (component TabListVertical tabs=this)
        (component TabPanels tabs=this)
      }}
    {{~else~}}
      <Grid @mode="css-grid" {{style height=@height}}>
        {{~yield
          (component TabListVertical tabs=this)
          (component TabPanels tabs=this)
        ~}}
      </Grid>
    {{~/if~}}
  </template>
}
