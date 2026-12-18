/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { concat } from '@ember/helper';
import { modifier } from 'ember-modifier';
import Tab from './tab.gts';
import TabList from './tab-list.gts';
import { afterRender } from '../../utils/after-render.ts';
import { maxWidth, mediaQuery } from '../../utils/media-query.ts';
import { observeResize } from '../../utils/resize-observer.ts';
import { RovingFocus } from '../../utils/roving-focus.ts';

import type { WithBoundArgs } from '@glint/template';
import type TabsBase from './-tabs-base.ts';
import type { TabListSignature } from './tab-list.gts';

// A vertical tab's height, which Carbon React scrolls the list by.
const TAB_HEIGHT = 64;

export interface TabListVerticalSignature {
  Element: HTMLDivElement;
  Args: {
    tabs: TabsBase;
    activation?: TabListSignature['Args']['activation'];
    /** Classes for the outer `.cds--tabs` element, as Carbon React's `className`. */
    className?: string;
    /**
     * Scrolls the selected tab into view, on the horizontal tabs below the
     * `md` breakpoint. The vertical list always keeps it in view.
     */
    scrollIntoView?: boolean;
    /**
     * The size of the tabs. Carbon's default is `xl`; below the `md`
     * breakpoint, `xl` tabs are `lg`.
     */
    size?: 'sm' | 'md' | 'lg' | 'xl';
  };
  Blocks: {
    default: [Tab: WithBoundArgs<typeof Tab, 'tabs' | 'list'>];
  };
}

/**
 * Tabs stacked beside their panels, as Carbon React's `TabListVertical`,
 * inside `TabsVertical`. Below the `md` breakpoint it renders a contained
 * `TabList` instead.
 */
export default class TabListVertical extends Component<TabListVerticalSignature> {
  @tracked isOverflowingTop = false;
  @tracked isOverflowingBottom = false;
  tablist?: HTMLElement;
  readonly vertical = true;
  // As in Carbon React, the close button's hover doesn't apply here.
  readonly contained = false;
  readonly hasSecondaryLabelTabs = false;
  #sm = mediaQuery(this, maxWidth('md'));

  rovingFocus = new RovingFocus({
    orientation: 'vertical',
    loop: true,
    followFocus: false,
    onNavigate: (element) => {
      if (this.args.activation === 'manual') return;
      const { tabs } = this.args;
      const index = tabs.tabs.findIndex((tab) => tab.element === element);
      if (index >= 0) tabs.setSelectedIndex(index);
    },
  });

  get isSm() {
    return this.#sm.matches;
  }

  get horizontalSize() {
    const { size } = this.args;
    return size === 'xl' ? 'lg' : size;
  }

  // Re-runs, once the tabs are in the DOM, when they or the selection change.
  registerTablist = modifier(
    (element: HTMLElement, [count, selectedIndex]: [number, number]) => {
      this.tablist = element;
      void count;
      const update = () => {
        this.scrollToSelected(selectedIndex);
        this.updateOverflow();
      };
      const cancel = afterRender(this, update);
      const unobserve = observeResize(element, update);
      return () => {
        cancel();
        unobserve();
      };
    },
  );

  // As Carbon React's TabPanels: without TabsVertical's @height, the list is
  // as tall as the tallest panel, measured again as panels come and go and as
  // the selection changes (React measures on every render).
  matchPanelHeight = modifier(
    (element: HTMLElement, [count, selectedIndex]: [number, number]) => {
      void count;
      void selectedIndex;
      return afterRender(this, () => {
        if (element.parentElement?.style.height) return;
        const panels = this.args.tabs.panels.flatMap(({ element: panel }) =>
          panel ? [panel] : [],
        );
        if (panels.length === 0) return;
        const hidden = panels.map((panel) => panel.hidden);
        for (const panel of panels) panel.hidden = false;
        const height = Math.max(...panels.map((panel) => panel.offsetHeight));
        panels.forEach((panel, i) => (panel.hidden = hidden[i]!));
        element.style.height = `${height}px`;
      });
    },
  );

  // As Carbon React: scrolls when the selected tab isn't in view with half a
  // tab to spare.
  scrollToSelected(selectedIndex: number) {
    const { tablist } = this;
    const selected = this.args.tabs.tabs[selectedIndex]?.element;
    if (!tablist || !selected || !tablist.offsetHeight) return;
    const height = tablist.offsetHeight;
    const top = tablist.getBoundingClientRect().top;
    const selectedTop = selected.getBoundingClientRect().top;
    const half = TAB_HEIGHT / 2;
    if (
      selectedTop - half < top ||
      selectedTop - top + TAB_HEIGHT + half > height
    ) {
      tablist.scrollTo({
        top: (selectedIndex - 1) * TAB_HEIGHT,
        behavior: 'smooth',
      });
    }
  }

  updateOverflow = () => {
    const { tablist } = this;
    if (!tablist) return;
    const half = TAB_HEIGHT / 2;
    const { scrollTop, clientHeight, scrollHeight } = tablist;
    // A tracked field is dirtied by every assignment, so only change them.
    const bottom = scrollTop + clientHeight + half <= scrollHeight;
    const top = scrollTop > half;
    if (this.isOverflowingBottom !== bottom) this.isOverflowingBottom = bottom;
    if (this.isOverflowingTop !== top) this.isOverflowingTop = top;
  };

  <template>
    {{#if this.isSm}}
      <TabList
        @tabs={{@tabs}}
        @activation={{@activation}}
        @className={{@className}}
        @contained={{true}}
        @scrollIntoView={{@scrollIntoView}}
        @size={{this.horizontalSize}}
        ...attributes
        as |HorizontalTab|
      >{{yield HorizontalTab}}</TabList>
    {{else}}
      <div
        class="cds--tabs cds--tabs--vertical cds--tabs--contained
          {{if @size (concat 'cds--layout--size-' @size)}}
          {{@className}}"
        {{this.matchPanelHeight @tabs.panels.length @tabs.selectedIndex}}
      >
        {{#if this.isOverflowingTop}}
          <div class="cds--tab--list-gradient_top"></div>
        {{/if}}
        <div
          ...attributes
          role="tablist"
          class="cds--tab--list"
          {{this.registerTablist @tabs.tabs.length @tabs.selectedIndex}}
          {{this.rovingFocus.container}}
          {{on "scroll" this.updateOverflow}}
        >
          {{~yield (component Tab tabs=@tabs list=this)~}}
        </div>
        {{#if this.isOverflowingBottom}}
          <div class="cds--tab--list-gradient_bottom"></div>
        {{/if}}
      </div>
    {{/if}}
  </template>
}
