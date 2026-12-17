/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import ChevronDown from '../../icons/chevron-down.ts';
import { translator } from '../../../utils/translator.ts';

/** The messages of a list box's menu icon or trigger, as Carbon React's `ListBoxMenuIconTranslationKey`. */
export type ListBoxMenuIconTranslationId = 'close.menu' | 'open.menu';

export interface ListBoxMenuIconSignature {
  Element: HTMLDivElement;
  Args: {
    isOpen?: boolean;
    /**
     * Returns the text for each message, or `undefined` for the app's
     * translation (`carbon.i18n`), else Carbon's English.
     */
    translateWithId?: (id: ListBoxMenuIconTranslationId) => string | undefined;
  };
}

const defaultTranslations: Record<ListBoxMenuIconTranslationId, string> = {
  'close.menu': 'Close menu',
  'open.menu': 'Open menu',
};

export default class ListBoxMenuIcon extends Component<ListBoxMenuIconSignature> {
  t = translator(
    this,
    'list-box-menu-icon',
    () => this.args.translateWithId,
    defaultTranslations,
  );

  get description() {
    return this.t(this.args.isOpen ? 'close.menu' : 'open.menu');
  }

  <template>
    <div
      class="cds--list-box__menu-icon
        {{if @isOpen 'cds--list-box__menu-icon--open'}}"
      ...attributes
    >
      <ChevronDown
        @size="16"
        @title={{this.description}}
        @ariaLabel={{this.description}}
      />
    </div>
  </template>
}
