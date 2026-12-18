/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { modifier } from 'ember-modifier';
import Tooltip from '../tooltip.gts';

import type { TOC } from '@ember/component/template-only';
import type { ModifierLike } from '@glint/template';

const noTrigger = modifier(() => {});

// Opens on focus, not hover, as Carbon React's Tooltip given `onMouseEnter`:
// hovering shows the tab's `title`.
class FocusTooltip extends Tooltip {
  override onMouseEnter = () => {};
}

export interface TruncationTooltipSignature {
  Args: {
    /** Whether the tab's label is cut off, which puts the tooltip around it. */
    truncated: boolean;
    label: string;
  };
  Blocks: {
    default: [trigger: ModifierLike<{ Element: Element }>];
  };
}

/**
 * The tooltip Carbon React puts around a vertical tab whose label is cut
 * off; otherwise just the block, with a `trigger` that does nothing.
 */
// eslint-disable-next-line ember/template-require-splattributes -- the tab in the block takes the attributes
const TruncationTooltip: TOC<TruncationTooltipSignature> = <template>
  {{~#if @truncated~}}
    <FocusTooltip
      @align="top"
      @autoAlign={{true}}
      @closeOnActivation={{true}}
      @label={{@label}}
      @leaveDelayMs={{0}}
      as |trigger|
    >{{~yield trigger~}}</FocusTooltip>
  {{~else~}}
    {{~yield noTrigger~}}
  {{~/if~}}
</template>;

export default TruncationTooltip;
