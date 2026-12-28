/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Button from '../button.gts';

import type { TOC } from '@ember/component/template-only';
import type { ButtonSignature } from '../button.gts';

export interface NotificationActionButtonSignature {
  Element: ButtonSignature['Element'];
  Args: Omit<ButtonSignature['Args'], 'kind' | 'size'> & {
    /**
     * Specify if the visual treatment of the button should be for an inline
     * notification: a ghost button instead of a tertiary one.
     */
    inline?: boolean;
    /** The button's style. Defaults to `tertiary`, or `ghost` with `@inline`. */
    kind?: ButtonSignature['Args']['kind'];
    /**
     * The button's size.
     * @default 'sm'
     */
    size?: ButtonSignature['Args']['size'];
  };
  Blocks: {
    /** The button's label. */
    default: [];
  };
}

/**
 * The action button of `ActionableNotification` and `Callout`. It takes
 * Button's arguments; handle its clicks with `{{on "click"}}`.
 */
const NotificationActionButton: TOC<NotificationActionButtonSignature> =
  <template>
    <Button
      @as={{@as}}
      @autoAlign={{@autoAlign}}
      @badgeCount={{@badgeCount}}
      @dangerDescription={{@dangerDescription}}
      @disabled={{@disabled}}
      @externalRoute={{@externalRoute}}
      @hasIconOnly={{@hasIconOnly}}
      @href={{@href}}
      @iconDescription={{@iconDescription}}
      @isExpressive={{@isExpressive}}
      @isSelected={{@isSelected}}
      @kind={{if @kind @kind (if @inline "ghost" "tertiary")}}
      @models={{@models}}
      @query={{@query}}
      @renderIcon={{@renderIcon}}
      @route={{@route}}
      @size={{if @size @size "sm"}}
      @tooltipAlignment={{@tooltipAlignment}}
      @tooltipDropShadow={{@tooltipDropShadow}}
      @tooltipHighContrast={{@tooltipHighContrast}}
      @tooltipPosition={{@tooltipPosition}}
      class="cds--actionable-notification__action-button"
      ...attributes
    >
      {{~yield~}}
    </Button>
  </template>;

export default NotificationActionButton;
