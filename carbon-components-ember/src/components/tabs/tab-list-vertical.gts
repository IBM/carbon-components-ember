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
import watchChildren from '../../modifiers/watch-children.ts';
import { afterRender } from '../../utils/after-render.ts';
import { maxWidth, mediaQuery } from '../../utils/media-query.ts';
import { observeResize } from '../../utils/resize-observer.ts';
import { RovingFocus } from '../../utils/roving-focus.ts';

import type { WithBoundArgs } from '@glint/template';
import type TabsBase from './-tabs-base.ts';
import type { TabListSignature } from './tab-list.gts';

// A vertical tab's height in Carbon React, which shows a gradient once half
// a tab is out of view.
const TAB_HEIGHT = 64;

export interface TabListVerticalSignature {
  Element: HTMLDivElement;
  Args: {
    tabs: TabsBase & { height?: string };
    /**
     * `automatic` selects a tab as soon as an arrow key moves focus to it.
     * `manual` only moves focus; pressing the tab selects it.
     * @default 'automatic'
     */
    activation?: TabListSignature['Args']['activation'];
    /** Classes for the outer `.cds--tabs` element, as Carbon React's `className`. */
    className?: string;
    /**
     * Scrolls the selected tab into view, on the horizontal tabs below the
     * `md` breakpoint. The vertical list always keeps it in view.
     */
    scrollIntoView?: boolean;
    /**
     * The size of the tabs. Below the `md` breakpoint, `xl` tabs are `lg`.
     * @default 'xl'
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
      if (this.args.activation === 'manual') {
        return;
      }

      const { tabs } = this.args;
      const index = tabs.tabs.findIndex((tab) => tab.element === element);

      if (index >= 0) {
        tabs.setSelectedIndex(index);
      }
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
  // as tall as the tallest panel, measured again as panels come and go, as
  // the selection changes and as the shown panel grows (React measures on
  // every render).
  matchPanelHeight = modifier(
    (
      element: HTMLElement,
      [count, selectedIndex, height]: [number, number, string | undefined],
    ) => {
      void count;

      if (height) {
        element.style.removeProperty('height');

        return;
      }

      const panels = () =>
        this.args.tabs.panels.flatMap(({ element: panel }) =>
          panel ? [panel] : [],
        );

      const measure = () => {
        const all = panels();

        if (all.length === 0) {
          return;
        }

        const hidden = all.map((panel) => panel.hidden);

        for (const panel of all) {
          panel.hidden = false;
        }

        const max = Math.max(...all.map((panel) => panel.offsetHeight));

        all.forEach((panel, i) => (panel.hidden = hidden[i]!));
        element.style.height = `${max}px`;
      };

      // Hidden panels don't resize, so only the shown one is watched.
      let unobserve: (() => void) | undefined;
      const cancel = afterRender(this, () => {
        measure();
        const shown = this.args.tabs.panels[selectedIndex]?.element;

        if (shown) {
          unobserve = observeResize(shown, measure);
        }
      });

      return () => {
        cancel();
        unobserve?.();
      };
    },
  );

  // As Carbon React: when the selected tab isn't in view with half a tab to
  // spare, scrolls the tab before it to the top. React assumes 64px tabs;
  // this measures them, as smaller sizes are shorter.
  scrollToSelected(selectedIndex: number) {
    const { tablist } = this;
    const selected = this.args.tabs.tabs[selectedIndex]?.element;

    if (!tablist || !selected || !tablist.offsetHeight) {
      return;
    }

    const list = tablist.getBoundingClientRect();
    // Transforms scale the rects; scrolling is in layout pixels.
    const scale = list.height ? tablist.offsetHeight / list.height : 1;
    const top = (selected.getBoundingClientRect().top - list.top) * scale;
    const height = selected.offsetHeight;
    const half = height / 2;

    if (top - half < 0 || top + height + half > tablist.offsetHeight) {
      tablist.scrollTo({
        top: tablist.scrollTop + top - height,
        behavior: 'smooth',
      });
    }
  }

  // A tab that grows can overflow the list without resizing it.
  watchTab = modifier((element: HTMLElement) =>
    observeResize(element, this.updateOverflow),
  );

  updateOverflow = () => {
    const { tablist } = this;

    if (!tablist) {
      return;
    }

    const half = TAB_HEIGHT / 2;
    const { scrollTop, clientHeight, scrollHeight } = tablist;
    // A tracked field is dirtied by every assignment, so only change them.
    const bottom = scrollTop + clientHeight + half <= scrollHeight;
    const top = scrollTop > half;

    if (this.isOverflowingBottom !== bottom) {
      this.isOverflowingBottom = bottom;
    }

    if (this.isOverflowingTop !== top) {
      this.isOverflowingTop = top;
    }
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
        {{this.matchPanelHeight
          @tabs.panels.length
          @tabs.selectedIndex
          @tabs.height
        }}
      >
        {{#if this.isOverflowingTop}}
          <div class="cds--tab--list-gradient_top"></div>
        {{/if}}
        <div
          ...attributes
          role="tablist"
          aria-orientation="vertical"
          class="cds--tab--list"
          {{watchChildren @tabs.reorder}}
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
