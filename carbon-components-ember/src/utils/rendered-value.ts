/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import { afterRender } from './after-render.ts';

/**
 * A child's value that its parent reads, such as whether a menu's item is the
 * current link, as it was once the child rendered: `{{this.current.follow
 * this.isCurrent}}` on the child's element, and `item.current.value` in the
 * parent.
 *
 * Read from the child's arguments, it's used before the child renders. A keyed
 * `{{#each}}` around the child whose objects are replaced then updates them
 * too late, which Ember throws on in development.
 */
export class RenderedValue<T> {
  @tracked value?: T;

  follow = modifier((_element: Element, [value]: [value: T]) =>
    afterRender(this, () => {
      if (this.value !== value) {
        this.value = value;
      }
    }),
  );
}
