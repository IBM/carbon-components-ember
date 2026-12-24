/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { modifier } from 'ember-modifier';

const ATTRIBUTE = 'aria-describedby';

function idsOn(element: Element): string[] {
  return element.getAttribute(ATTRIBUTE)?.match(/\S+/g) ?? [];
}

/**
 * Joins a component's own ids, such as its error's, with a caller's
 * `aria-describedby`, as Carbon React's TimePicker does. The template still
 * binds its own, before the `...attributes` that bring the caller's.
 */
export default modifier((element: Element, [ids]: [string | undefined]) => {
  if (!ids) {
    return;
  }

  const own = ids.split(' ');

  const join = () => {
    const joined = [...new Set([...own, ...idsOn(element)])].join(' ');

    if (element.getAttribute(ATTRIBUTE) !== joined) {
      element.setAttribute(ATTRIBUTE, joined);
    }
  };

  // Nothing tells the component when a caller's value changes, which replaces
  // the joined one.
  const observer = new MutationObserver(join);

  join();
  observer.observe(element, { attributeFilter: [ATTRIBUTE] });

  return () => {
    observer.disconnect();

    const others = idsOn(element).filter((id) => !own.includes(id));

    if (others.length > 0) {
      element.setAttribute(ATTRIBUTE, others.join(' '));
    } else {
      element.removeAttribute(ATTRIBUTE);
    }
  };
});
