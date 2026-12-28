/**
 * Copyright IBM Corp. 2025, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { registerDestructor } from '@ember/destroyable';
import TearsheetHeaderContent from './tearsheet-header-content.gts';
import TearsheetNavigationBar from './tearsheet-navigation-bar.gts';
import modifierByValue from '../../modifiers/modifier-by-value.ts';
import { afterRender } from '../../utils/after-render.ts';

import type Owner from '@ember/owner';
import type { WithBoundArgs } from '@glint/template';
import type ModalHeader from '../composed-modal/modal-header.gts';
import type Tearsheet from '../tearsheet.gts';

export interface TearsheetHeaderSignature {
  Element: HTMLDivElement;
  Args: {
    /** The Tearsheet it's in: `Tearsheet` yields this part bound to itself. */
    tearsheet: Tearsheet;
    /** The modal's header, which Tearsheet binds to its modal. */
    modalHeader: WithBoundArgs<typeof ModalHeader, 'modal' | 'closeModal'>;
    /**
     * Names the close button, for assistive technology.
     * @default 'Close'
     */
    closeIconDescription?: string;
    /**
     * Hides the close button, which shows by default.
     * @default false
     */
    hideCloseButton?: boolean;
    /**
     * Turns off the header collapsing as the main content scrolls, and
     * expanding as it scrolls back.
     */
    disableHeaderCollapse?: boolean;
    /**
     * Called with `true` when the header has collapsed completely, and with
     * `false` when it expands, and once it renders.
     */
    onHeaderCollapse?: (collapsed: boolean) => void;
  };
  Blocks: {
    /** The header's content, and the navigation bar under it. */
    default: [
      HeaderContent: WithBoundArgs<
        typeof TearsheetHeaderContent,
        'tearsheet' | 'header'
      >,
      NavigationBar: WithBoundArgs<typeof TearsheetNavigationBar, 'tearsheet'>,
    ];
  };
}

/** A Tearsheet's header: its title and actions, and a navigation bar. */
export default class TearsheetHeader extends Component<TearsheetHeaderSignature> {
  constructor(owner: Owner, args: TearsheetHeaderSignature['Args']) {
    super(owner, args);
    // The tearsheet read its header during this render; register after it.
    afterRender(this, () => {
      args.tearsheet.header = this;
      registerDestructor(this, () => {
        if (args.tearsheet.header === this) {
          args.tearsheet.header = undefined;
        }
      });
    });
  }

  get collapsed() {
    return this.args.tearsheet.fullyCollapsed;
  }

  // Tells the caller where the header is, once it renders and as it changes.
  announceCollapse = modifierByValue(
    (
      _element: HTMLElement,
      collapsed: boolean,
      onHeaderCollapse: ((collapsed: boolean) => void) | undefined,
    ) => {
      return afterRender(this, () => onHeaderCollapse?.(collapsed));
    },
  );

  <template>
    <@modalHeader
      class="cds--tearsheet__header
        {{unless @hideCloseButton 'cds--tearsheet__header--with-close-icon'}}
        {{if this.collapsed 'cds--tearsheet__header-collapsed'}}"
      @closeClassName="cds--tearsheet__header--no-close-icon"
      ...attributes
      {{this.announceCollapse this.collapsed @onHeaderCollapse}}
    >
      {{~yield
        (component TearsheetHeaderContent tearsheet=@tearsheet header=this)
        (component TearsheetNavigationBar tearsheet=@tearsheet)
      ~}}
    </@modalHeader>
  </template>
}
