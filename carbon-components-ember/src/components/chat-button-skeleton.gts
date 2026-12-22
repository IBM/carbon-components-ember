/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { concat } from '@ember/helper';

import type { TOC } from '@ember/component/template-only';
import type { ChatButtonSignature } from './chat-button.gts';

export interface ChatButtonSkeletonSignature {
  Element: HTMLDivElement;
  Args: {
    /** The size of the button it stands in for. */
    size?: ChatButtonSignature['Args']['size'];
  };
}

/** A loading placeholder for a `ChatButton`. */
const ChatButtonSkeleton: TOC<ChatButtonSkeletonSignature> = <template>
  <div
    class="cds--skeleton cds--btn cds--chat-btn
      {{if @size (concat 'cds--layout--size-' @size)}}"
    ...attributes
  ></div>
</template>;

export default ChatButtonSkeleton;
