/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { modifier } from 'ember-modifier';

/** Attributes for an element a component renders from an object's props. */
export type ElementAttributes = Record<string, string>;

/**
 * Sets attributes the component doesn't bind itself (`id`, `type`, `aria-`,
 * `data-`) on an element the caller can't reach, or over the caller's own, and
 * puts back what was there unless the template has rewritten it since.
 * Glimmer rewrites `class`, so templates bind `attributes.class` instead.
 */
export default modifier(
  (
    element: Element,
    [attributes, except]: [
      attributes: ElementAttributes | undefined,
      except?: readonly string[],
    ],
  ) => {
    const entries = Object.entries(attributes ?? {}).filter(
      ([name]) => name !== 'class' && !except?.includes(name),
    );
    const previous = entries.map(
      ([name, value]) => [name, element.getAttribute(name), value] as const,
    );

    for (const [name, value] of entries) {
      element.setAttribute(name, value);
    }

    return () => {
      for (const [name, value, set] of previous) {
        if (element.getAttribute(name) !== set) {
          continue;
        }

        if (value === null) {
          element.removeAttribute(name);
        } else {
          element.setAttribute(name, value);
        }
      }
    };
  },
);
