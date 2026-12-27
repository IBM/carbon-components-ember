/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { afterRender } from '../../utils/after-render.ts';
import { inDocumentOrder } from '../../utils/roving-focus.ts';

import type Tab from './tab.gts';
import type TabPanel from './tab-panel.gts';

/** The selection arguments `Tabs` and `TabsVertical` take. */
export interface TabsSelectionArgs {
  /**
   * Which tab is selected when first rendered, when `@selectedIndex` isn't
   * given. Defaults to `0`.
   */
  defaultSelectedIndex?: number;
  /**
   * Which tab is selected. When given, it wins over the selection the
   * user makes; pair it with `@onChange` to follow it.
   */
  selectedIndex?: number;
  /** Called with the new `selectedIndex` whenever the selected tab changes. */
  onChange?: (state: { selectedIndex: number }) => void;
}

interface TabsBaseArgs extends TabsSelectionArgs {
  dismissable?: boolean;
  onTabCloseRequest?: (index: number) => void;
}

/**
 * The selection a tab list and its panels share, as Carbon React's
 * `TabsContext`: `Tabs` and `TabsVertical` extend it. The nth tab belongs to
 * the nth panel.
 */
export default class TabsBase<
  S extends { Args: TabsBaseArgs } = { Args: TabsBaseArgs },
> extends Component<S> {
  @tracked tabs: Tab[] = [];
  @tracked panels: TabPanel[] = [];
  @tracked uncontrolledIndex: number = this.args.defaultSelectedIndex ?? 0;
  baseId = guidFor(this);
  #checkedInitialTab = false;

  get selectedIndex(): number {
    return this.args.selectedIndex ?? this.uncontrolledIndex;
  }

  // The selected tab, or the first enabled one when that is missing or
  // disabled, so the tablist stays reachable.
  get tabStop(): Tab | undefined {
    const selected = this.tabs[this.selectedIndex];

    return selected && !selected.args.disabled
      ? selected
      : this.tabs.find((tab) => !tab.args.disabled);
  }

  // As Carbon React, this calls `@onChange` even when the index is the same.
  setSelectedIndex = (index: number) => {
    if (
      this.args.selectedIndex === undefined &&
      index !== this.uncontrolledIndex
    ) {
      this.uncontrolledIndex = index;
    }

    this.args.onChange?.({ selectedIndex: index });
  };

  // The list calls it as its tabs move. TabsVertical replaces them all, and
  // the panels, at the md breakpoint.
  reorder = () => {
    const tabs = inDocumentOrder(this.tabs);
    const panels = inDocumentOrder(this.panels);

    if (tabs !== this.tabs) {
      this.tabs = tabs;
    }

    if (panels !== this.panels) {
      this.panels = panels;
    }
  };

  registerTab(tab: Tab) {
    this.tabs = inDocumentOrder([...this.tabs, tab]);
    this.#selectFirstEnabledTab();
  }

  unregisterTab(tab: Tab) {
    // Its place when it was closed: `reorder` puts a removed tab last.
    const { closedAt } = tab;

    this.tabs = this.tabs.filter((other) => other !== tab);

    if (closedAt === undefined) {
      return;
    }

    // The closed tab had focus; hand it to the next enabled tab, else the previous.
    const isEnabled = (other: Tab) => !other.args.disabled;
    const next =
      this.tabs.slice(closedAt).find(isEnabled) ??
      this.tabs.slice(0, closedAt).reverse().find(isEnabled);

    afterRender(this, () => {
      if (!document.activeElement || document.activeElement === document.body) {
        next?.element?.focus();
      }
    });
  }

  registerPanel(panel: TabPanel) {
    this.panels = inDocumentOrder([...this.panels, panel]);
  }

  unregisterPanel(panel: TabPanel) {
    this.panels = this.panels.filter((other) => other !== panel);
  }

  // Once, as Carbon React does on mount: when the tab selected at the start is
  // disabled, select the first enabled one. Registered tabs queue their
  // registration in render order, so this runs after the first ones.
  #selectFirstEnabledTab() {
    if (this.#checkedInitialTab) {
      return;
    }

    this.#checkedInitialTab = true;
    afterRender(this, () => {
      if (!this.tabs[this.selectedIndex]?.args.disabled) {
        return;
      }

      const first = this.tabs.findIndex((tab) => !tab.args.disabled);

      if (first >= 0) {
        this.setSelectedIndex(first);
      }
    });
  }
}
