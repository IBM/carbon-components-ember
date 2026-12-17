/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import type { TOC } from '@ember/component/template-only';
import type CardActions from './card-actions.gts';

export interface CardActionSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * @internal Set by the `Actions` that yields it, which moves it into its
     * overflow menu when it doesn't fit.
     */
    actions?: CardActions;
  };
  Blocks: {
    default: [];
  };
}

/**
 * Holds one button in a `Card`'s header `Actions` or its footer. Avoid one
 * in a clickable card, a button that shouldn't hold controls; where you need
 * one, stop its click, or the card gets it too.
 */
const CardAction: TOC<CardActionSignature> = <template>
  <div
    class="cds--card__action"
    ...attributes
    {{(if @actions @actions.registerAction)}}
  >{{yield}}</div>
</template>;

export default CardAction;
