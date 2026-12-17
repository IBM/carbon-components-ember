/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { textDefaults } from '../../utils/translator.ts';

export interface SkipToContentSignature {
  Element: HTMLAnchorElement;
  Blocks: {
    /** The link's text. Defaults to "Skip to main content". */
    default: [];
  };
}

/**
 * The `Header`'s first link, shown only while focused, to `#main-content`:
 * give the `Content` that `id`, or the link another `href`.
 */
export default class SkipToContent extends Component<SkipToContentSignature> {
  defaultText = textDefaults(this, 'skip-to-content', {
    children: 'Skip to main content',
  });

  <template>
    <a
      href="#main-content"
      tabindex="0"
      ...attributes
      class="cds--skip-to-content"
    >
      {{~#if (has-block)}}{{yield}}{{else}}{{this.defaultText
          "children"
        }}{{/if~}}
    </a>
  </template>
}
