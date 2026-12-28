import Component from '@glimmer/component';
import ListItem from './list-item.gts';

export interface UnorderedListSignature {
  Element: HTMLUListElement;
  Args: {
    /**
     * `true` for a list inside another list's item.
     * @default false
     */
    nested?: boolean;
    /**
     * `true` to use the expressive type.
     * @default false
     */
    isExpressive?: boolean;
  };
  Blocks: {
    default: [ListItem: typeof ListItem];
  };
}

export default class UnorderedList extends Component<UnorderedListSignature> {
  get classes() {
    const classes = ['cds--list--unordered'];

    if (this.args.nested) {
      classes.push('cds--list--nested');
    }

    if (this.args.isExpressive) {
      classes.push('cds--list--expressive');
    }

    return classes.join(' ');
  }

  <template>
    <ul class={{this.classes}} ...attributes>
      {{~yield ListItem~}}
    </ul>
  </template>
}
