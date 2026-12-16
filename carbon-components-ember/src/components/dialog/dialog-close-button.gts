/**
 * Copyright IBM Corp. 2025, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import IconButton from '../icon-button.gts';
import Close from '../icons/close.ts';

import type { TOC } from '@ember/component/template-only';
import type { IconButtonSignature } from '../icon-button.gts';

export interface DialogCloseButtonSignature {
  Element: IconButtonSignature['Element'];
  Args: {
    /**
     * Names the button, in its tooltip and to assistive technology.
     * Defaults to `Close`.
     */
    label?: string;
  };
}

/**
 * A `Dialog`'s close button. It doesn't close the dialog: a click on it, as
 * on any button, is a plain `{{on "click"}}`.
 */
const DialogCloseButton: TOC<DialogCloseButtonSignature> = <template>
  <IconButton
    @kind="ghost"
    @label={{if @label @label "Close"}}
    @align="left"
    class="cds--dialog__close"
    title={{if @label @label "Close"}}
    aria-label={{if @label @label "Close"}}
    ...attributes
  >
    <Close @size={{20}} @svgClass="cds--icon__close" />
  </IconButton>
</template>;

export default DialogCloseButton;
