/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import Search from '../search.gts';
import { afterRender } from '../../utils/after-render.ts';

import type Owner from '@ember/owner';
import type { SearchSignature } from '../search.gts';
import type ListComponent from '../list.gts';

export interface ListSearchInputSignature<T> {
  Element: SearchSignature['Element'];
  Args: Omit<SearchSignature['Args'], 'value'> & {
    list: ListComponent<T>;
  };
}

/**
 * The list's search, filtering its items as it's typed into, starting from
 * `@defaultValue`. It's light and small unless `@light` or `@size` say
 * otherwise.
 */
export default class ListSearchInput<T> extends Component<
  ListSearchInputSignature<T>
> {
  constructor(owner: Owner, args: ListSearchInputSignature<T>['Args']) {
    super(owner, args);
    const { defaultValue, list } = args;

    // The list read its search during this render; seed it after.
    if (defaultValue !== undefined) {
      afterRender(this, () => (list.currentSearch ??= defaultValue));
    }
  }

  get light() {
    return this.args.light ?? true;
  }

  <template>
    <Search
      @className={{@className}}
      @closeButtonLabelText={{@closeButtonLabelText}}
      @defaultValue={{@defaultValue}}
      @disabled={{@disabled}}
      @expandable={{@expandable}}
      @id={{@id}}
      @isExpanded={{@isExpanded}}
      @isLoading={{@isLoading}}
      @labelText={{@labelText}}
      @light={{this.light}}
      @onClear={{@onClear}}
      @size={{or @size "sm"}}
      @value={{@list.currentSearch}}
      {{on "input" @list.setCurrentSearch}}
      ...attributes
    />
  </template>
}
