/**
 * Copyright IBM Corp. 2025, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import IconButton from '../icon-button.gts';
import ChevronUp from '../icons/chevron-up.ts';
import { textDefaults } from '../../utils/translator.ts';

import type { IconButtonSignature } from '../icon-button.gts';
import type { RouteArgs } from '../-private/router-link.gts';
import type Tearsheet from '../tearsheet.gts';

export interface TearsheetScrollButtonSignature {
  Element: IconButtonSignature['Element'];
  Args: Omit<
    IconButtonSignature['Args'],
    | 'as'
    | 'isExpressive'
    | 'kind'
    | 'label'
    | 'renderIcon'
    | 'size'
    | keyof RouteArgs
  > & {
    /** The Tearsheet it's in: `Tearsheet` yields this part bound to itself. */
    tearsheet: Tearsheet;
    /**
     * Keeps the button's tooltip within the viewport.
     * @default true
     */
    autoAlign?: boolean;
    /**
     * The button's style.
     * @default 'ghost'
     */
    kind?: IconButtonSignature['Args']['kind'];
    /**
     * The button's size.
     * @default 'md'
     */
    size?: IconButtonSignature['Args']['size'];
    /**
     * The button's label while the header shows.
     * @default 'Collapse'
     */
    collapseText?: string;
    /**
     * The button's label once the header has collapsed.
     * @default 'Expand'
     */
    expandText?: string;
  };
}

/** A button that collapses a Tearsheet's header, or expands it again. */
export default class TearsheetScrollButton extends Component<TearsheetScrollButtonSignature> {
  defaultText = textDefaults(this, 'tearsheet-scroll-button', {
    'collapse-text': 'Collapse',
    'expand-text': 'Expand',
    header: 'header',
  });

  get collapsed() {
    return this.args.tearsheet.fullyCollapsed;
  }

  get collapseText() {
    return this.args.collapseText || this.defaultText('collapse-text');
  }

  get expandText() {
    return this.args.expandText || this.defaultText('expand-text');
  }

  get label() {
    return this.collapsed ? this.expandText : this.collapseText;
  }

  // On by default, as in Carbon React, but a caller can turn it off.
  get autoAlign() {
    return this.args.autoAlign ?? true;
  }

  get ariaLabel() {
    return `${this.label} ${this.defaultText('header')}`;
  }

  toggle = () => {
    this.args.tearsheet.fullyCollapsed = !this.collapsed;
  };

  <template>
    <span class="cds--tearsheet__scroller-container">
      <IconButton
        class="cds--tearsheet__scroller-button"
        aria-label={{this.ariaLabel}}
        aria-expanded={{if this.collapsed "false" "true"}}
        @align={{@align}}
        @autoAlign={{this.autoAlign}}
        @badgeCount={{@badgeCount}}
        @closeOnActivation={{@closeOnActivation}}
        @dangerDescription={{@dangerDescription}}
        @defaultOpen={{@defaultOpen}}
        @disabled={{@disabled}}
        @dropShadow={{@dropShadow}}
        @enterDelayMs={{@enterDelayMs}}
        @highContrast={{@highContrast}}
        @href={{@href}}
        @isSelected={{@isSelected}}
        @kind={{or @kind "ghost"}}
        @label={{this.label}}
        @leaveDelayMs={{@leaveDelayMs}}
        @size={{or @size "md"}}
        @wrapperClasses={{@wrapperClasses}}
        ...attributes
        {{on "click" this.toggle}}
      ><ChevronUp
          @svgClass="cds--tearsheet__scroller-button-icon
            {{if
            this.collapsed
            'cds--tearsheet__scroller-button-icon-collapsed'
          }}"
        /></IconButton>
    </span>
  </template>
}
