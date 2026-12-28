/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import Button from '../button.gts';
import AddFilled from '../icons/add-filled.ts';
import { textDefaults } from '../../utils/translator.ts';

import type { ButtonSignature } from '../button.gts';

export interface TableBatchActionSignature {
  Element: ButtonSignature['Element'];
  Args: ButtonSignature['Args'] & {
    /**
     * Names the button, in its tooltip, when `@hasIconOnly` is set.
     * @default 'Add'
     */
    iconDescription?: string;
  };
  Blocks: {
    /** The action's label. */
    default: [];
  };
}

/**
 * An action in a `TableBatchActions`, as Carbon React's `TableBatchAction`: a
 * button with an add icon unless you give it another `@renderIcon`.
 */
export default class TableBatchAction extends Component<TableBatchActionSignature> {
  defaultText = textDefaults(this, 'table-batch-action', {
    'icon-description': 'Add',
  });

  get iconDescription() {
    return this.args.iconDescription ?? this.defaultText('icon-description');
  }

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
      @iconDescription={{this.iconDescription}}
      @isExpressive={{@isExpressive}}
      @isSelected={{@isSelected}}
      @kind={{@kind}}
      @models={{@models}}
      @query={{@query}}
      @renderIcon={{if @renderIcon @renderIcon AddFilled}}
      @route={{@route}}
      @size={{@size}}
      @tooltipAlignment={{@tooltipAlignment}}
      @tooltipDropShadow={{@tooltipDropShadow}}
      @tooltipHighContrast={{@tooltipHighContrast}}
      @tooltipPosition={{@tooltipPosition}}
      ...attributes
    >{{yield}}</Button>
  </template>
}
