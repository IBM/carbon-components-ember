/**
 * Copyright IBM Corp. 2025, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { guidFor } from '@ember/object/internals';
import Layer from '../layer.gts';
import ModalContentSize from '../-private/modal-content-size.ts';

import type Dialog from '../dialog.gts';
import type { LayerSignature } from '../layer.gts';

export interface DialogBodySignature {
  Element: LayerSignature['Element'];
  Args: {
    /** @internal The dialog, bound by `Dialog`, which the body is named after. */
    dialog?: Dialog;
    /** Specify whether the content has overflow that should be scrollable */
    hasScrollingContent?: boolean;
  };
  Blocks: {
    /** The dialog's content. */
    default: [];
  };
}

/**
 * A `Dialog`'s content. Content taller than its box scrolls, and is named
 * after the dialog's subtitle, or else its title.
 */
export default class DialogBody extends Component<DialogBodySignature> {
  content = new ModalContentSize();

  guid = guidFor(this);

  get scrolls() {
    return !!this.args.hasScrollingContent || this.content.scrollable;
  }

  get labelledBy() {
    const { dialog } = this.args;

    return dialog?.subtitleId ?? dialog?.titleId;
  }

  <template>
    <Layer
      id="cds--dialog-body--{{this.guid}}"
      class="cds--dialog-content
        {{if this.scrolls 'cds--dialog-scroll-content'}}
        {{if
          (lte this.content.height 300)
          'cds--dialog-scroll-content--no-fade'
        }}"
      tabindex={{if this.scrolls "0"}}
      role={{if this.scrolls "region"}}
      aria-labelledby={{if this.scrolls this.labelledBy}}
      ...attributes
      {{this.content.measure}}
    >{{yield}}</Layer>
  </template>
}
