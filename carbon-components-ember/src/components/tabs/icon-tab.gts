/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import Tab from './tab.gts';
import Tooltip from '../tooltip.gts';
import { afterRender } from '../../utils/after-render.ts';

import type { TabSignature } from './tab.gts';
import type TabList from './tab-list.gts';

export interface IconTabSignature {
  Element: TabSignature['Element'];
  Args: {
    tabs: TabSignature['Args']['tabs'];
    list: TabList;
    /**
     * **Experimental**: shows a dot on the tab. Say what it means in
     * `@label`, such as "Notifications, new".
     */
    badgeIndicator?: boolean;
    /**
     * Opens the tooltip when first rendered.
     * @default false
     */
    defaultOpen?: boolean;
    /** Whether the tab can't be selected. */
    disabled?: boolean;
    /** Milliseconds to wait before the tooltip opens. */
    enterDelayMs?: number;
    /**
     * The tab's name, shown in its tooltip. It names the tab through
     * `aria-labelledby`, so screen readers don't read the icon's own label.
     */
    label: string;
    /**
     * Milliseconds to wait before the tooltip closes.
     * @default 0
     */
    leaveDelayMs?: number;
  };
  Blocks: {
    /** The icon, such as `<Activity />` or `<Activity @size={{20}} />`. */
    default: [];
  };
}

/**
 * A tab that shows only an icon, with its label in a tooltip, as Carbon
 * React's `IconTab`. Yielded by `TabList`; give the list `@iconSize`.
 */
export default class IconTab extends Component<IconTabSignature> {
  @tracked hasSize20 = false;

  get leaveDelayMs() {
    return this.args.leaveDelayMs ?? 0;
  }

  // Carbon React reads the size its icon is given; this reads the size it
  // rendered first, as the block's icon can't be tracked.
  readIconSize = modifier((element: HTMLElement) => {
    const icon = element.querySelector('.cds--tabs__nav-item-label svg');
    const hasSize20 = icon?.getAttribute('width') === '20';

    return afterRender(this, () => {
      if (this.hasSize20 !== hasSize20) {
        this.hasSize20 = hasSize20;
      }
    });
  });

  <template>
    <Tooltip
      class="cds--icon-tooltip"
      @align="bottom"
      @defaultOpen={{@defaultOpen}}
      @enterDelayMs={{@enterDelayMs}}
      @label={{@label}}
      @leaveDelayMs={{this.leaveDelayMs}}
      as |trigger|
    ><Tab
        @tabs={{@tabs}}
        @list={{@list}}
        @badgeIndicator={{@badgeIndicator}}
        @disabled={{@disabled}}
        class="cds--tabs__nav-item--icon-only
          {{if this.hasSize20 'cds--tabs__nav-item--icon-only__20'}}"
        ...attributes
        {{trigger}}
        {{this.readIconSize}}
      >{{yield}}</Tab></Tooltip>
  </template>
}
