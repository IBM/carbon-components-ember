/**
 * Copyright IBM Corp. 2025, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import IconButton from '../icon-button.gts';
import Close from '../icons/close.ts';
import { textDefaults } from '../../utils/translator.ts';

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
export default class DialogCloseButton extends Component<DialogCloseButtonSignature> {
  defaultText = textDefaults(this, 'dialog-close-button', { label: 'Close' });

  get label() {
    return this.args.label || this.defaultText('label');
  }

  <template>
    <IconButton
      @kind="ghost"
      @label={{this.label}}
      @align="left"
      class="cds--dialog__close"
      title={{this.label}}
      aria-label={{this.label}}
      ...attributes
    >
      <Close @size={{20}} @svgClass="cds--icon__close" />
    </IconButton>
  </template>
}
