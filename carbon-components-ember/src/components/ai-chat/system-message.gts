/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import './system-message.scss';

import type { TOC } from '@ember/component/template-only';
import type { IconComponent } from '../icon.gts';

export interface SystemMessageSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * The message sits inside a message bubble, which owns the spacing, so it
     * adds no outer margin. By default it adds its own outer spacing.
     * @default false
     */
    inline?: boolean;
    /**
     * Draws a divider line above the message.
     * @default false
     */
    divider?: boolean;
    /**
     * Renders the "response stopped" indicator styling.
     * @default false
     */
    responseStopped?: boolean;
    /** An optional icon shown before the text. It's hidden from screen readers, so the text must carry the meaning. */
    icon?: IconComponent;
  };
  Blocks: {
    /** The text of the message. */
    default: [];
  };
}

/**
 * A status line between messages. Its `role="status"` already announces
 * changes politely, so it adds no `aria-live`.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-system-message`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/system-message).
 */
const SystemMessage: TOC<SystemMessageSignature> = <template>
  <div
    role="status"
    class="cds-aichat-system-message
      {{if @inline 'cds-aichat-system-message--inline'}}
      {{if @divider 'cds-aichat-system-message--divider'}}
      {{if @responseStopped 'cds-aichat-system-message--response-stopped'}}"
    ...attributes
  >
    {{~#if @icon~}}
      <span class="cds-aichat-system-message__icon" aria-hidden="true"><@icon
        /></span>
    {{~/if~}}
    <span
      class="cds-aichat-system-message__text
        {{if
          @responseStopped
          'cds-aichat-system-message__text--response-stopped'
        }}"
    >{{~yield~}}</span>
  </div>
</template>;

export default SystemMessage;
