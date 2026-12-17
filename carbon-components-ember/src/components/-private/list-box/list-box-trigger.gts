/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import ChevronDown from '../../icons/chevron-down.ts';
import { translator } from '../../../utils/translator.ts';

import type { ListBoxMenuIconTranslationId } from './list-box-menu-icon.gts';

export interface ListBoxTriggerSignature {
  Element: HTMLButtonElement;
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
  'close.menu': 'Close',
  'open.menu': 'Open',
};

/**
 * The button that opens and closes a list box's menu, as Carbon React's
 * `ListBoxTrigger`.
 */
export default class ListBoxTrigger extends Component<ListBoxTriggerSignature> {
  t = translator(
    this,
    'list-box-trigger',
    () => this.args.translateWithId,
    defaultTranslations,
  );

  get description() {
    return this.t(this.args.isOpen ? 'close.menu' : 'open.menu');
  }

  <template>
    <button
      ...attributes
      type="button"
      class="cds--list-box__menu-icon
        {{if @isOpen 'cds--list-box__menu-icon--open'}}"
      tabindex="-1"
      aria-label={{this.description}}
      title={{this.description}}
    >
      <ChevronDown @size="16" />
    </button>
  </template>
}
