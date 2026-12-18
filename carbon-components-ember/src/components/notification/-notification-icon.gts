/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import CheckmarkFilled from '../icons/checkmark-filled.ts';
import ErrorFilled from '../icons/error-filled.ts';
import InformationFilled from '../icons/information-filled.ts';
import InformationSquareFilled from '../icons/information-square-filled.ts';
import WarningAltFilled from '../icons/warning-alt-filled.ts';
import WarningFilled from '../icons/warning-filled.ts';
import { textDefaults } from '../../utils/translator.ts';

export type NotificationKind =
  'error' | 'info' | 'info-square' | 'success' | 'warning' | 'warning-alt';

const icons = {
  error: ErrorFilled,
  success: CheckmarkFilled,
  warning: WarningFilled,
  'warning-alt': WarningAltFilled,
  info: InformationFilled,
  'info-square': InformationSquareFilled,
};

const iconFor = (kind: NotificationKind) => icons[kind];

export interface NotificationIconSignature {
  Args: {
    kind: NotificationKind;
    notificationType: 'inline' | 'toast';
    /** Defaults to `'<kind> icon'`. */
    iconDescription?: string;
  };
}

export default class NotificationIcon extends Component<NotificationIconSignature> {
  // An ICU message can't select on a hyphen, so it gets `info_square`.
  defaultText = textDefaults<'icon-description', { kind: string }>(
    this,
    'notification-icon',
    (_, { kind }) => `${kind.replace('_', '-')} icon`,
  );

  get description() {
    const { kind, iconDescription } = this.args;

    return (
      iconDescription ||
      this.defaultText('icon-description', { kind: kind.replace('-', '_') })
    );
  }

  // eslint-disable-next-line ember/template-require-splattributes -- renders an icon component, which takes no attributes
  <template>
    {{#let (iconFor @kind) as |KindIcon|}}
      {{#if KindIcon~}}
        <KindIcon
          @size={{20}}
          @svgClass="cds--{{@notificationType}}-notification__icon"
          @title={{this.description}}
          @ariaLabel={{this.description}}
        />
      {{~/if}}
    {{/let}}
  </template>
}
