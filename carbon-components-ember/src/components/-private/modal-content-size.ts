/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import { observeResize } from '../../utils/resize-observer.ts';

/** Whether a modal's content scrolls, and how tall it is, as Carbon React measures them. */
export default class ModalContentSize {
  /** The content is taller than its box. */
  @tracked scrollable = false;

  @tracked height = 0;

  // Content taller than its box scrolls, which Carbon marks with a fade. The
  // class adds room below the content, so it can't flip back and forth.
  measure = modifier((content: HTMLElement) =>
    observeResize(content, (entry) => {
      this.scrollable = content.scrollHeight > content.clientHeight;
      this.height = entry.contentRect.height;
    }),
  );
}
