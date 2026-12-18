import Icon from '../../components/icon.gts';
import Component from '@glimmer/component';

import type ListComponent from '../../components/list.gts';

export interface ListRowSignature<T> {
  Args: {
    onSelect?(item: T): void;
    list: ListComponent<T>;
    isHeader: boolean;
    item: T;
  };
  Element: HTMLDivElement;
  Blocks: {
    default: [];
  };
}

export default class ListRow<T> extends Component<ListRowSignature<T>> {
  onSelect = (item: T) => {
    this.args.onSelect?.(item);
  };

  <template>
    <div
      class="cds--structured-list-row
        {{if @isHeader 'cds--structured-list-row--header-row'}}"
      ...attributes
    >
      {{yield}}
      {{#if @list.args.selectable}}
        <input
          {{! The radio should name its row (#1505). }}
          {{! eslint-disable-next-line ember/template-no-bare-strings }}
          aria-label="none"
          type="radio"
          checked={{eq @list.currentItem @item}}
          class="cds--structured-list-input cds--visually-hidden"
          {{on "click" (fn this.onSelect @item)}}
        />
        <div class="cds--structured-list-td">
          <Icon @icon="checkmark--filled" />
        </div>
      {{/if}}
    </div>
  </template>
}
