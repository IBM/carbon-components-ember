/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import TruncatedText from './truncated-text.gts';

import type { TOC } from '@ember/component/template-only';

export interface ToolbarTitleSignature {
  Args: {
    titleText?: string;
    nameText?: string;
    /** Right to left, the tooltip is mirrored. */
    mirrorTooltip: boolean;
  };
}

/**
 * Toolbar's title and name on one truncated line. Shared with ChatHeader,
 * whose title block takes over Toolbar's.
 */
const ToolbarTitle: TOC<ToolbarTitleSignature> = <template>
  {{! It's part of its parent's title, which takes no attributes. }}
  {{! eslint-disable-next-line ember/template-require-splattributes }}
  <TruncatedText
    @lines={{1}}
    @type="tooltip"
    @align={{if @mirrorTooltip "bottom-end" "bottom-start"}}
    @value="{{@titleText}} {{@nameText}}"
  >
    {{#if @titleText}}<span>{{@titleText}}</span>{{/if}}
    {{#if @nameText}}<span
        class="cds-aichat-toolbar__name"
      >{{@nameText}}</span>{{/if}}
  </TruncatedText>
</template>;

export default ToolbarTitle;
