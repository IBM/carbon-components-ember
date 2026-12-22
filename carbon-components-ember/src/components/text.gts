import Component from '@glimmer/component';

export type TextDir = 'ltr' | 'rtl' | 'auto';

export interface TextSignature {
  Element: HTMLElement;
  Args: {
    /** The element to render. Defaults to `'span'`. */
    as?: keyof HTMLElementTagNameMap;
    /**
     * The text direction: `'ltr'`, `'rtl'` or `'auto'`, which follows the text.
     * Defaults to `'auto'`.
     */
    dir?: TextDir;
  };
  Blocks: {
    default: [];
  };
}

export default class Text extends Component<TextSignature> {
  get tag(): keyof HTMLElementTagNameMap {
    return this.args.as ?? 'span';
  }

  get dir() {
    return this.args.dir ?? 'auto';
  }

  <template>
    {{#let (element this.tag) as |Tag|~}}
      <Tag dir={{this.dir}} ...attributes>
        {{~yield~}}
      </Tag>
    {{~/let}}
  </template>
}
