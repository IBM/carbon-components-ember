/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import DefinitionTooltip from './definition-tooltip.gts';
import style from 'ember-style-modifier';
import Critical from './icons/critical.ts';
import CriticalSeverity from './icons/critical-severity.ts';
import Caution from './icons/caution.ts';
import DiamondFill from './icons/diamond-fill.ts';
import LowSeverity from './icons/low-severity.ts';
import CircleFill from './icons/circle-fill.ts';
import CircleStroke from './icons/circle-stroke.ts';

import type { TOC } from '@ember/component/template-only';
import type { PopoverAlignment } from './popover.gts';

export const ShapeIndicatorKinds = [
  'failed',
  'critical',
  'high',
  'medium',
  'low',
  'cautious',
  'undefined',
  'stable',
  'informative',
  'incomplete',
  'draft',
] as const;

export type ShapeIndicatorKind = (typeof ShapeIndicatorKinds)[number];

export interface ShapeIndicatorSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * Specify how the tooltip should align with the shape in compact mode
     * @default 'right'
     */
    align?: PopoverAlignment;
    /**
     * Will auto-align the tooltip in compact mode so it stays within the
     * viewport, moving it to another side when it would otherwise overflow
     */
    autoAlign?: boolean;
    /** The status to show, which picks the shape and its color. */
    kind: ShapeIndicatorKind;
    /** The text beside the shape. */
    label: string;
    /** `true` to show only the shape, with the label in a tooltip. */
    compact?: boolean;
    /** Describes the shape for assistive technology. Defaults to `@label`. */
    shapeDescription?: string;
    /**
     * The label's font size in pixels, `12` or `14`.
     * @default 12
     */
    textSize?: 12 | 14;
    /** The tooltip trigger's tab order with `@compact`. */
    tabIndex?: number;
  };
}

const shapeIcons: Record<string, typeof Critical> = {
  failed: Critical,
  critical: CriticalSeverity,
  high: Caution,
  medium: DiamondFill,
  low: LowSeverity,
  cautious: Caution,
  undefined: DiamondFill,
  stable: CircleFill,
  informative: LowSeverity,
  draft: CircleStroke,
};

interface IncompleteIconSignature {
  Element: SVGElement;
}

// `incomplete` has no dedicated icon in `@carbon/icons`, so it's reproduced
// here as an inline svg, matching the react implementation.
const IncompleteIcon: TOC<IncompleteIconSignature> = <template>
  <svg
    xmlns="http://www.w3.org/2000/svg"
    width="16"
    height="16"
    fill="none"
    aria-hidden="true"
    ...attributes
  >
    <path
      fill="#fff"
      fill-opacity="0.01"
      d="M0 0h16v16H0z"
      {{! Carbon React sets this inline too (DOM-parity covers it). }}
      {{style mixBlendMode="multiply"}}
    />
    <path
      fill="#161616"
      d="M8 2a6 6 0 1 0 0 12A6 6 0 0 0 8 2Zm0 2a4.004 4.004 0 0 1 4 4H4a4.004 4.004 0 0 1 4-4Z"
    />
  </svg>
</template>;

export default class ShapeIndicator extends Component<ShapeIndicatorSignature> {
  get isValidKind() {
    return ShapeIndicatorKinds.includes(this.args.kind);
  }

  get shapeIcon() {
    return shapeIcons[this.args.kind];
  }

  get classes() {
    const classes = ['cds--shape-indicator'];

    if (this.args.textSize === 14) {
      classes.push('cds--shape-indicator--14');
    }

    return classes.join(' ');
  }

  get iconClass() {
    return `cds--shape-indicator--${this.args.kind}`;
  }

  get accessibleLabel() {
    return this.args.shapeDescription ?? this.args.label;
  }

  <template>
    {{#if this.isValidKind~}}
      <div class={{this.classes}} ...attributes>
        {{#if @compact}}
          <DefinitionTooltip
            @align={{if @align @align "right"}}
            @autoAlign={{@autoAlign}}
            @openOnHover={{true}}
            @definition={{@label}}
            @triggerClassName="cds--shape-indicator__button"
            {{! eslint-disable-next-line ember/template-no-positive-tabindex -- the caller's tab order, as Carbon React's tabIndex }}
            tabindex={{@tabIndex}}
          >
            {{#if this.shapeIcon}}
              <this.shapeIcon
                @size={{16}}
                @svgClass={{this.iconClass}}
                @fill="currentColor"
              />
            {{else}}
              <IncompleteIcon class={{this.iconClass}} />
            {{/if}}
            <span class="cds--visually-hidden">{{this.accessibleLabel}}</span>
          </DefinitionTooltip>
        {{else}}
          {{#if this.shapeIcon~}}
            <this.shapeIcon
              @size={{16}}
              @svgClass={{this.iconClass}}
              @fill="currentColor"
            />
          {{~else~}}
            <IncompleteIcon class={{this.iconClass}} />
          {{~/if~}}
          {{@label~}}
        {{/if~}}
      </div>
    {{~/if}}
  </template>
}
