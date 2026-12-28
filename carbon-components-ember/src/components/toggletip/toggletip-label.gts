import Component from '@glimmer/component';

export interface ToggletipLabelSignature {
  Element: HTMLSpanElement;
  Args: {
    /**
     * The element type to render the label as.
     * @default 'span'
     */
    as?: keyof HTMLElementTagNameMap;
  };
  Blocks: {
    default: [];
  };
}

/**
 * Used to render the label for a `Toggletip`.
 */
export default class ToggletipLabel extends Component<ToggletipLabelSignature> {
  // Typed as the span `@as` stands in for, so callers can pass a `<span>`'s
  // attributes.
  get tag() {
    return (this.args.as ?? 'span') as 'span';
  }

  <template>
    {{#let (element this.tag) as |Tag|~}}
      <Tag class="cds--toggletip-label" ...attributes>
        {{~yield~}}
      </Tag>
    {{~/let}}
  </template>
}
