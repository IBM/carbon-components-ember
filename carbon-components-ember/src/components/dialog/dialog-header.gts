/**
 * Copyright IBM Corp. 2025, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import type { TOC } from '@ember/component/template-only';

export interface DialogHeaderSignature {
  Element: HTMLDivElement;
  Blocks: {
    /** The header's `DialogSubtitle`, `DialogTitle` and `DialogControls`. */
    default: [];
  };
}

/** A `Dialog`'s header, which holds its title, subtitle and controls. */
const DialogHeader: TOC<DialogHeaderSignature> = <template>
  <div class="cds--dialog__header" ...attributes>{{yield}}</div>
</template>;

export default DialogHeader;
