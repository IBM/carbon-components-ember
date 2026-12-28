/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import IconButton from '../icon-button.gts';
import ChevronUp from '../icons/chevron-up.ts';
import { scrollableAncestor } from './-page-header-utils.ts';
import { textDefaults } from '../../utils/translator.ts';

import type PageHeader from '../page-header.gts';
import type { RouteArgs } from '../-private/router-link.gts';
import type { IconButtonSignature } from '../icon-button.gts';

export interface PageHeaderScrollButtonSignature {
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
    /** The page header it's in: `PageHeader` yields this part bound to itself. */
    pageHeader: PageHeader;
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
     * The button's label while the content is showing.
     * @default 'Collapse'
     */
    collapseText?: string;
    /**
     * The button's label once the content has collapsed.
     * @default 'Expand'
     */
    expandText?: string;
  };
}

/** A button that scrolls the page to collapse a PageHeader's content, or back up to expand it. */
export default class PageHeaderScrollButton extends Component<PageHeaderScrollButtonSignature> {
  defaultText = textDefaults(this, 'page-header-scroll-button', {
    'collapse-text': 'Collapse',
    'expand-text': 'Expand',
  });

  get fullyCollapsed() {
    return this.args.pageHeader.fullyCollapsed;
  }

  get label() {
    return this.fullyCollapsed
      ? this.args.expandText || this.defaultText('expand-text')
      : this.args.collapseText || this.defaultText('collapse-text');
  }

  scroll = () => {
    const content = this.args.pageHeader.contentElement;

    if (!content) {
      return;
    }

    const target = scrollableAncestor(content);

    target?.scrollTo({
      top: this.fullyCollapsed ? 0 : content.offsetHeight,
      behavior: 'smooth',
    });
  };

  <template>
    <IconButton
      class="cds--page-header--scroller-button"
      @align={{@align}}
      @autoAlign={{@autoAlign}}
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
      {{on "click" this.scroll}}
      ...attributes
    ><ChevronUp
        @svgClass="cds--page-header--scroller-button-icon
          {{if
          this.fullyCollapsed
          'cds--page-header--scroller-button-icon-collapsed'
        }}"
      /></IconButton>
  </template>
}
