/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import ErrorFilled from '../icons/error-filled.ts';
import './inline-error.scss';

import type { TOC } from '@ember/component/template-only';

export interface InlineErrorSignature {
  Element: HTMLDivElement;
  Args: {
    /** Accessible label for the error icon. Without one the icon is hidden from assistive technology. */
    iconLabel?: string;
  };
  Blocks: {
    /** The error text, as plain text or a `Markdown`. */
    default: [];
  };
}

/**
 * An error row: an error icon followed by error text.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-inline-error`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/inline-error).
 */
const InlineError: TOC<InlineErrorSignature> = <template>
  <div class="cds-aichat-inline-error" ...attributes>
    <span class="cds-aichat-inline-error__icon">
      <ErrorFilled @size="16" @ariaLabel={{@iconLabel}} />
    </span>
    <span class="cds-aichat-inline-error__text">{{~yield~}}</span>
  </div>
</template>;

export default InlineError;
