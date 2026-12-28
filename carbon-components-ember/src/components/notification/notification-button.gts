/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import Close from '../icons/close.ts';
import { textDefaults } from '../../utils/translator.ts';

import type { IconComponent } from '../icon.gts';

export interface NotificationButtonSignature {
  Element: HTMLButtonElement;
  Args: {
    /**
     * Specify a label to be read by screen readers on the button, also shown as
     * its tooltip. Carbon React's `aria-label`.
     * @default 'close notification'
     */
    ariaLabel?: string;
    /**
     * Specify the notification type: `'toast'` (default), `'inline'` or
     * `'actionable'`.
     * @default 'toast'
     */
    notificationType?: 'toast' | 'inline' | 'actionable';
    /**
     * A component used to render an icon, if something other than the
     * regular "close" icon is desirable. It gets no `@size`, as in Carbon
     * React, so Carbon's icons draw at their default 16px.
     */
    renderIcon?: IconComponent;
  };
}

/**
 * The close button of the notification components. Use it to build a custom
 * notification.
 */
export default class NotificationButton extends Component<NotificationButtonSignature> {
  defaultText = textDefaults(this, 'notification-button', {
    'aria-label': 'close notification',
  });

  get ariaLabel() {
    return this.args.ariaLabel || this.defaultText('aria-label');
  }

  <template>
    {{#let (or @notificationType "toast") this.ariaLabel as |type label|~}}
      <button
        type="button"
        aria-label={{label}}
        title={{label}}
        class="cds--{{type}}-notification__close-button"
        ...attributes
      >
        {{#if @renderIcon}}
          <@renderIcon @svgClass="cds--{{type}}-notification__close-icon" />
        {{else}}
          <Close
            @size={{16}}
            @svgClass="cds--{{type}}-notification__close-icon"
          />
        {{/if}}
      </button>
    {{~/let}}
  </template>
}
