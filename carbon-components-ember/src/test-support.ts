/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { click, find, getRootElement } from '@ember/test-helpers';

import type { TestContext } from '@ember/test-helpers';

interface Hooks {
  beforeEach(callback: (this: TestContext) => void): void;
}

/**
 * Renders menus, portals, toasts and DatePicker calendars in the test root
 * rather than in `document.body`, so `click`, `find` and `assert.dom` find
 * them. Call it after ember-qunit's `setupRenderingTest` or
 * `setupApplicationTest`.
 */
export function setupCarbon(hooks: Hooks): void {
  hooks.beforeEach(function () {
    const layers = this.owner.lookup('service:carbon.layers');
    const root = getRootElement();

    layers.root = root instanceof Element ? root : null;
  });
}

const textOf = (element: Element) =>
  element.textContent?.replace(/\s+/g, ' ').trim();

/**
 * Picks the item with this text in a Dropdown, ComboBox, MultiSelect or
 * FilterableMultiSelect, or a fluid one, opening its menu first if it's
 * closed. `target` is the component's element or a selector for it, as its
 * attributes put it. A ComboBox or FilterableMultiSelect lists only the items
 * matching its input's text, so clear it first (`fillIn(input, '')`) to pick
 * another.
 */
export async function selectItem(
  target: string | Element,
  text: string,
): Promise<void> {
  const element = typeof target === 'string' ? find(target) : target;
  const name = typeof target === 'string' ? target : 'the element';
  const combobox = element?.matches('[role="combobox"]')
    ? element
    : element?.querySelector('[role="combobox"]');

  if (!combobox) {
    throw new Error(`selectItem: no Carbon list box at ${name}`);
  }

  if (combobox.getAttribute('aria-expanded') !== 'true') {
    await click(combobox);
  }

  if (combobox.getAttribute('aria-expanded') !== 'true') {
    throw new Error(`selectItem: ${name}'s menu didn't open`);
  }

  const id = combobox.getAttribute('aria-controls');
  const menu = id
    ? document.getElementById(id)
    : combobox.closest('.cds--list-box')?.querySelector('[role="listbox"]');
  const items = [...(menu?.querySelectorAll('[role="option"]') ?? [])];
  const item = items.find((option) => textOf(option) === text);

  if (!item) {
    const names = items.map(textOf);

    throw new Error(
      `selectItem: no "${text}" in ${name}'s items (${names.join(', ')})`,
    );
  }

  if (item.hasAttribute('disabled')) {
    throw new Error(`selectItem: "${text}" is disabled in ${name}`);
  }

  await click(item);
}
