/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import TabsBase from './tabs/-tabs-base.ts';
import TabList from './tabs/tab-list.gts';
import TabPanels from './tabs/tab-panels.gts';

import type { WithBoundArgs } from '@glint/template';
import type { TabsSelectionArgs } from './tabs/-tabs-base.ts';

export interface TabsSignature {
  Args: TabsSelectionArgs & {
    /**
     * Renders a close button on every tab. Give `@onTabCloseRequest` too, and
     * remove the tab there.
     */
    dismissable?: boolean;
    /** Called with the index of the tab whose close button or Delete key was used. */
    onTabCloseRequest?: (index: number) => void;
  };
  Blocks: {
    default: [
      TabList: WithBoundArgs<typeof TabList, 'tabs'>,
      TabPanels: WithBoundArgs<typeof TabPanels, 'tabs'>,
    ];
  };
}

/**
 * Holds the selection of a `TabList` and its `TabPanels`, as Carbon React's
 * `Tabs`. It renders no element; the nth tab belongs to the nth panel.
 */
export default class Tabs extends TabsBase<TabsSignature> {
  // eslint-disable-next-line ember/template-require-splattributes -- renders no element of its own, like React's Tabs provider
  <template>
    {{yield (component TabList tabs=this) (component TabPanels tabs=this)}}
  </template>
}
