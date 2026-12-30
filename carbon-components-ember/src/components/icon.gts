import Component from '@glimmer/component';
import { modifier } from 'ember-modifier';
import svgContent from './icon/-svg-content.ts';

import type { ComponentLike } from '@glint/template';

/** An icon descriptor from `@carbon/icons` (e.g. `@carbon/icons/es/add/16`). */
export type IconType = {
  name: string;
  elem: string;
  attrs: Record<string, string | number>;
  content: {
    elem: string;
    attrs: Record<string, string | number>;
  }[];
  size: number;
};

const IconMap: Record<string, IconType> = {};

export function registerIcon(name: string, icon: IconType) {
  IconMap[name] = icon;
}

export interface IconSignature {
  Element: SVGSVGElement;
  Args: {
    /** The icon to draw: the name it was registered with, or its descriptor. */
    icon?: string | IconType;
    /**
     * Size of the icon, as in `@carbon/icons-react`. A size the icon has no
     * artwork for scales its 32px drawing; `"glyph"` draws its glyph, where it
     * has one.
     * @default 16
     */
    // eslint-disable-next-line @typescript-eslint/no-redundant-type-constituents
    size?: 16 | 20 | 24 | 32 | number | string;
    /**
     * Classes for the `<svg>`, as `class`. Components give the icons they take
     * their classes with it.
     */
    svgClass?: string;
    /**
     * The `<svg>`'s `fill`.
     * @default 'currentColor'
     */
    fill?: string;
    /**
     * Text for an SVG `<title>` element inside the icon, making it accessible
     * to screen readers. Matches `@carbon/icons-react`'s `children` pattern
     * (callers pass `<title>{description}</title>` as children). An empty string
     * renders an empty `<title></title>`, matching React's behaviour when a
     * description prop is present but empty.
     */
    title?: string;
    /**
     * Labels the icon for assistive technology, making it an image
     * (`role="img"`) rather than decorative. `aria-label` does too, but one
     * that comes or goes after the icon renders needs this argument.
     */
    ariaLabel?: string;
  };
}

/**
 * A component taken as an icon, as `@renderIcon` or `@icon`: one of the
 * per-icon components in `icons/`, or any component that takes the
 * arguments they're given.
 */
export type IconComponent = ComponentLike<{
  Args: Pick<
    IconSignature['Args'],
    'size' | 'svgClass' | 'fill' | 'title' | 'ariaLabel'
  >;
}>;

// An icon with a label is an image, and one without is hidden. The label can
// come through `...attributes`, which only the element knows. `label` is
// `@ariaLabel`, to look again when it changes.
const hideUnlessLabelled = modifier(
  (svg: SVGSVGElement, [label]: [label: string | undefined]) => {
    void label;
    const isLabelled =
      svg.getAttribute('aria-label') || svg.getAttribute('aria-labelledby');
    const [name, value] = isLabelled
      ? ['role', 'img']
      : ['aria-hidden', 'true'];

    // What the caller set, to put back.
    const theirs = svg.getAttribute(name);

    svg.setAttribute(name, value);

    return () => {
      if (theirs === null) {
        svg.removeAttribute(name);
      } else {
        svg.setAttribute(name, theirs);
      }
    };
  },
);

export default class Icon extends Component<IconSignature> {
  // As in @carbon/icons-react.
  get size() {
    return this.args.size ?? 16;
  }

  get svg() {
    if (typeof this.args.icon === 'string') {
      return IconMap[this.args.icon];
    }

    return this.args.icon;
  }

  <template>
    {{~#if this.svg~}}
      <svg
        focusable="false"
        preserveAspectRatio="xMidYMid meet"
        xmlns="http://www.w3.org/2000/svg"
        fill={{or @fill "currentColor"}}
        width={{this.size}}
        height={{this.size}}
        viewBox={{this.svg.attrs.viewBox}}
        aria-label={{@ariaLabel}}
        class={{@svgClass}}
        ...attributes
        {{hideUnlessLabelled @ariaLabel}}
      >
        {{~svgContent this.svg @title~}}
      </svg>
    {{~/if~}}
  </template>
}
