/**
 * Copyright IBM Corp. 2025, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { registerDestructor } from '@ember/destroyable';
import SidePanel from '../side-panel.gts';
import { afterRender } from '../../utils/after-render.ts';
import { textDefaults } from '../../utils/translator.ts';

import type Owner from '@ember/owner';
import type Tearsheet from '../tearsheet.gts';

export interface TearsheetInfluencerSignature {
  Element: HTMLElement;
  Args: {
    /** The Tearsheet it's in: `Tearsheet` yields this part bound to itself. */
    tearsheet: Tearsheet;
    /** Makes the content take the full width, with no padding. */
    isFlush?: boolean;
    /**
     * Whether the influencer panel is open. On a small screen the influencer
     * is hidden, and opens as a panel.
     * @default false
     */
    influencerPanelOpen?: boolean;
    /** Called when the influencer panel's close button is activated. */
    onInfluencerPanelClose?: () => void;
    /**
     * The button that opened the panel, which gets focus back when it
     * closes.
     */
    influencerPanelTriggerRef?: HTMLElement | null;
    /**
     * Names the influencer panel.
     * @default 'Influencer panel'
     */
    influencerPanelAriaLabel?: string;
  };
  Blocks: {
    /** The influencer, such as a vertical progress indicator. */
    default: [];
  };
}

/**
 * A panel at the start of a Tearsheet's body, which becomes a side panel on a
 * small screen.
 */
export default class TearsheetInfluencer extends Component<TearsheetInfluencerSignature> {
  defaultText = textDefaults(this, 'tearsheet-influencer', {
    'influencer-panel-aria-label': 'Influencer panel',
  });

  constructor(owner: Owner, args: TearsheetInfluencerSignature['Args']) {
    super(owner, args);
    // The tearsheet read its influencer during this render; register after it.
    afterRender(this, () => {
      args.tearsheet.influencer = this;
      registerDestructor(this, () => {
        if (args.tearsheet.influencer === this) {
          args.tearsheet.influencer = undefined;
        }
      });
    });
  }

  get influencerPanelAriaLabel() {
    return (
      this.args.influencerPanelAriaLabel ||
      this.defaultText('influencer-panel-aria-label')
    );
  }

  <template>
    {{#if @tearsheet.isSm}}
      <SidePanel
        class="cds--tearsheet__side-panel"
        @size="sm"
        @open={{if @influencerPanelOpen true false}}
        @onRequestClose={{@onInfluencerPanelClose}}
        @launcherButtonRef={{@influencerPanelTriggerRef}}
        @placement="left"
        aria-label={{this.influencerPanelAriaLabel}}
        aria-modal="true"
        ...attributes
      >{{yield}}</SidePanel>
    {{else}}
      <aside
        class="cds--tearsheet__influencer
          {{if @isFlush 'cds--tearsheet__flush'}}"
        aria-label={{this.influencerPanelAriaLabel}}
        ...attributes
      >{{yield}}</aside>
    {{/if}}
  </template>
}
