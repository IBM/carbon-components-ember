/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import IconButton from '../icon-button.gts';
import StopFilled from '../icons/stop-filled.ts';
import './stop-streaming-button.scss';

import type { TOC } from '@ember/component/template-only';
import type { IconButtonSignature } from '../icon-button.gts';

export interface StopStreamingButtonSignature {
  Element: IconButtonSignature['Element'];
  Args: {
    /** Names the button, in its tooltip. */
    label: string;
    /**
     * How the tooltip lines up with the button.
     * @default 'top'
     */
    tooltipAlignment?: IconButtonSignature['Args']['align'];
    /**
     * `true` to disable the button.
     * @default false
     */
    disabled?: boolean;
  };
}

/**
 * The button that stops a response while it streams. `InputSendControl`
 * renders it in place of its send button.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-stop-streaming-button`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/prompt-line).
 * A plain `{{on "click"}}` takes the place of its `onClick` property.
 */
const StopStreamingButton: TOC<StopStreamingButtonSignature> = <template>
  <IconButton
    @label={{@label}}
    @align={{@tooltipAlignment}}
    @kind="ghost"
    @size="sm"
    @disabled={{@disabled}}
    ...attributes
  >
    <span
      class="cds-aichat-stop-streaming-button__icon
        {{if @disabled 'cds-aichat-stop-streaming-button__icon--disabled'}}"
    ><StopFilled @size="16" /></span>
  </IconButton>
</template>;

export default StopStreamingButton;
