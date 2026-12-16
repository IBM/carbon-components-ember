/**
 * Copyright IBM Corp. 2025, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import type { TOC } from '@ember/component/template-only';

export interface DialogControlsSignature {
  Element: HTMLDivElement;
  Blocks: {
    /** The controls, such as a `DialogCloseButton`. */
    default: [];
  };
}

/** The controls in a `DialogHeader`'s corner. */
const DialogControls: TOC<DialogControlsSignature> = <template>
  <div class="cds--dialog__header-controls" ...attributes>{{yield}}</div>
</template>;

export default DialogControls;
