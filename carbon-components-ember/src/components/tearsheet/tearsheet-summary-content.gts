/**
 * Copyright IBM Corp. 2025, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import SidePanel from '../side-panel.gts';
import { textDefaults } from '../../utils/translator.ts';

import type Tearsheet from '../tearsheet.gts';

export interface TearsheetSummaryContentSignature {
  Element: HTMLElement;
  Args: {
    /** The Tearsheet it's in: `TearsheetBody` yields this part bound to it. */
    tearsheet: Tearsheet;
    /** Makes the content take the full width, with no padding. */
    isFlush?: boolean;
    /**
     * Whether the summary panel is open. On a small screen the summary is
     * hidden, and opens as a panel.
     * @default false
     */
    summaryPanelOpen?: boolean;
    /** Called when the summary panel's close button is activated. */
    onSummaryPanelClose?: () => void;
    /**
     * The button that opened the panel, which gets focus back when it
     * closes.
     */
    summaryPanelTriggerRef?: HTMLElement | null;
    /**
     * Names the summary panel.
     * @default 'Summary panel'
     */
    summaryPanelAriaLabel?: string;
  };
  Blocks: {
    /** The summary. */
    default: [];
  };
}

/**
 * A summary beside a Tearsheet's main content, which becomes a side panel on
 * a small screen.
 */
export default class TearsheetSummaryContent extends Component<TearsheetSummaryContentSignature> {
  defaultText = textDefaults(this, 'tearsheet-summary-content', {
    'summary-panel-aria-label': 'Summary panel',
  });

  get summaryPanelAriaLabel() {
    return (
      this.args.summaryPanelAriaLabel ||
      this.defaultText('summary-panel-aria-label')
    );
  }

  <template>
    {{#if @tearsheet.isSm}}
      <SidePanel
        class="cds--tearsheet__side-panel"
        @size="sm"
        @open={{if @summaryPanelOpen true false}}
        @onRequestClose={{@onSummaryPanelClose}}
        @launcherButtonRef={{@summaryPanelTriggerRef}}
        aria-label={{this.summaryPanelAriaLabel}}
        aria-modal="true"
        ...attributes
      >{{yield}}</SidePanel>
    {{else}}
      <div
        class="cds--tearsheet__summary-content
          {{if @isFlush 'cds--tearsheet__flush'}}"
        ...attributes
      >
        <aside aria-label={{this.summaryPanelAriaLabel}}>{{yield}}</aside>
      </div>
    {{/if}}
  </template>
}
