/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { tracked } from '@glimmer/tracking';
import { renderSettled } from '@ember/renderer';
import { waitForPromise } from '@ember/test-waiters';
import { modifier } from 'ember-modifier';
import Tooltip from '../tooltip.gts';
import { observeTruncation } from '../../utils/truncation.ts';

import type { TOC } from '@ember/component/template-only';

/**
 * Whether a tag needs that tooltip: put `watchLabel` on its label, inside its
 * button. Once it does it stays, as in Carbon React: wrapping rebuilds the
 * button, and can change the layout enough to make the label fit again.
 */
export class TagLabelTruncation {
  @tracked truncated = false;

  #button?: HTMLButtonElement | null;

  watchLabel = modifier((label: HTMLElement) => {
    this.#button = label.closest('button');

    return observeTruncation(label, (truncated) => {
      if (truncated && !this.truncated) {
        this.#wrap();
      }
    });
  });

  #wrap() {
    const focused = this.#button?.matches(':focus');

    this.truncated = true;

    if (focused) {
      // Onto the button that replaces it, unless focus went elsewhere.
      void waitForPromise(
        renderSettled().then(() => {
          if (document.activeElement === document.body) {
            this.#button?.focus({ preventScroll: true });
          }
        }),
      );
    }
  }
}

export interface TagLabelTooltipSignature {
  Args: {
    /** Whether the tag's label has been cut off. */
    show: boolean;
    label?: string;
    closeOnActivation?: boolean;
  };
  Blocks: {
    default: [];
  };
}

/**
 * The tooltip Carbon React's OperationalTag and SelectableTag wrap themselves
 * in once their label is cut off, showing it whole.
 */
// eslint-disable-next-line ember/template-require-splattributes -- it renders the caller's tag, or wraps it in a Tooltip
const TagLabelTooltip: TOC<TagLabelTooltipSignature> = <template>
  {{~#if @show~}}
    <Tooltip
      class="cds--icon-tooltip cds--tag-label-tooltip"
      @align="bottom"
      @closeOnActivation={{@closeOnActivation}}
      @label={{@label}}
      @leaveDelayMs={{0}}
    >{{yield}}</Tooltip>
  {{~else~}}
    {{yield}}
  {{~/if~}}
</template>;

export default TagLabelTooltip;
