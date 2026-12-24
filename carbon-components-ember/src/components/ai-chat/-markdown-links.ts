/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import type { MarkdownLinkOverride } from './-markdown-render.ts';

/**
 * Gives rendered links what a `link` renderer returned that sanitizing drops:
 * their `target` and click handler.
 */
export class MarkdownLinks {
  #clicks = new WeakMap<EventTarget, (event: MouseEvent) => void>();

  #onClick = (event: MouseEvent) => {
    this.#clicks.get(event.currentTarget!)?.(event);
  };

  apply(root: ParentNode, overrides: Map<string, MarkdownLinkOverride>): void {
    this.#clicks = new WeakMap();

    for (const link of root.querySelectorAll<HTMLAnchorElement>(
      'a[data-cds-aichat-link]',
    )) {
      const override = overrides.get(
        link.getAttribute('data-cds-aichat-link')!,
      );

      link.removeAttribute('data-cds-aichat-link');

      if (override?.target !== undefined) {
        link.target = override.target;
      }

      if (override?.onClick) {
        this.#clicks.set(link, override.onClick);
        // The same listener each time, so adding it again adds nothing.
        link.addEventListener('click', this.#onClick);
      }
    }
  }
}
