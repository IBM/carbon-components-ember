/**
 * Copyright IBM Corp. 2025, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import captureElement from '../../modifiers/capture-element.ts';
import collapsible from '../../modifiers/collapsible.ts';

import type Tearsheet from '../tearsheet.gts';

export interface TearsheetMainContentSignature {
  Element: HTMLDivElement;
  Args: {
    /** The Tearsheet it's in: `TearsheetBody` yields this part bound to it. */
    tearsheet: Tearsheet;
    /** Makes the content take the full width, with no padding. */
    isFlush?: boolean;
  };
  Blocks: {
    /** The content. Scrolling it collapses the tearsheet's header. */
    default: [];
  };
}

/**
 * A Tearsheet's main content. As it scrolls, the header collapses, and
 * expands again as it scrolls back to the top.
 */
export default class TearsheetMainContent extends Component<TearsheetMainContentSignature> {
  element?: HTMLElement;

  captureContainer = (element: HTMLElement) => {
    this.element = element;
  };

  collapseHeader = (collapse: boolean) => {
    const container = this.element;
    const { tearsheet } = this.args;

    if (!container) {
      return;
    }

    if (collapse) {
      // Only when there's something to scroll.
      if (container.scrollHeight > container.clientHeight) {
        tearsheet.fullyCollapsed = true;
      }
    } else if (container.scrollTop === 0) {
      tearsheet.fullyCollapsed = false;
    }
  };

  <template>
    <div
      class="cds--tearsheet__main-content
        {{if @isFlush 'cds--tearsheet__flush'}}"
      ...attributes
      {{captureElement this.captureContainer}}
      {{collapsible this.collapseHeader @tearsheet.disableHeaderCollapse}}
    >{{yield}}</div>
  </template>
}
