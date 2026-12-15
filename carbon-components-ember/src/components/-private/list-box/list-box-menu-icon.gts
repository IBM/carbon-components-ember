/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import ChevronDown from '../../icons/chevron-down.ts';
import type { TOC } from '@ember/component/template-only';

/** The messages of a list box's menu icon or trigger, as Carbon React's `ListBoxMenuIconTranslationKey`. */
export type ListBoxMenuIconTranslationId = 'close.menu' | 'open.menu';

export interface ListBoxMenuIconSignature {
  Element: HTMLDivElement;
  Args: {
    isOpen?: boolean;
    /** Returns the text for each message. */
    translateWithId?: (id: ListBoxMenuIconTranslationId) => string;
  };
}

const defaultTranslations: Record<ListBoxMenuIconTranslationId, string> = {
  'close.menu': 'Close menu',
  'open.menu': 'Open menu',
};

const descriptionFor = (
  isOpen: boolean | undefined,
  translateWithId: ListBoxMenuIconSignature['Args']['translateWithId'],
) =>
  (translateWithId ?? ((id) => defaultTranslations[id]))(
    isOpen ? 'close.menu' : 'open.menu',
  );

const ListBoxMenuIcon: TOC<ListBoxMenuIconSignature> = <template>
  <div
    class="cds--list-box__menu-icon
      {{if @isOpen 'cds--list-box__menu-icon--open'}}"
    ...attributes
  >
    {{#let (descriptionFor @isOpen @translateWithId) as |description|}}
      <ChevronDown
        @size="16"
        @title={{description}}
        @ariaLabel={{description}}
      />
    {{/let}}
  </div>
</template>;

export default ListBoxMenuIcon;
