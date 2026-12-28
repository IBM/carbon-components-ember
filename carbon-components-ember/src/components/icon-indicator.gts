/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import DefinitionTooltip from './definition-tooltip.gts';
import ErrorFilled from './icons/error-filled.ts';
import CheckmarkFilled from './icons/checkmark-filled.ts';
import CheckmarkOutline from './icons/checkmark-outline.ts';
import WarningAltFilled from './icons/warning-alt-filled.ts';
import WarningAltInvertedFilled from './icons/warning-alt-inverted-filled.ts';
import UndefinedFilled from './icons/undefined-filled.ts';
import InProgress from './icons/in-progress.ts';
import Incomplete from './icons/incomplete.ts';
import CircleDash from './icons/circle-dash.ts';
import PendingFilled from './icons/pending-filled.ts';
import UnknownFilled from './icons/unknown-filled.ts';
import WarningSquareFilled from './icons/warning-square-filled.ts';

import type { PopoverAlignment } from './popover.gts';

export const IconIndicatorKinds = [
  'failed',
  'caution-major',
  'caution-minor',
  'undefined',
  'succeeded',
  'normal',
  'in-progress',
  'incomplete',
  'not-started',
  'pending',
  'unknown',
  'informative',
] as const;

export type IconIndicatorKind = (typeof IconIndicatorKinds)[number];

const icons: Record<IconIndicatorKind, typeof ErrorFilled> = {
  failed: ErrorFilled,
  'caution-major': WarningAltInvertedFilled,
  'caution-minor': WarningAltFilled,
  undefined: UndefinedFilled,
  succeeded: CheckmarkFilled,
  normal: CheckmarkOutline,
  'in-progress': InProgress,
  incomplete: Incomplete,
  'not-started': CircleDash,
  pending: PendingFilled,
  unknown: UnknownFilled,
  informative: WarningSquareFilled,
};

export interface IconIndicatorSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * Specify how the tooltip should align with the icon in compact mode
     * @default 'right'
     */
    align?: PopoverAlignment;
    /**
     * Will auto-align the tooltip in compact mode so it stays within the
     * viewport, moving it to another side when it would otherwise overflow
     */
    autoAlign?: boolean;
    /**
     * When true, displays only the icon with the label in a tooltip
     */
    compact?: boolean;
    /**
     * Description for the icon announced to screen readers in compact mode.
     * Defaults to `label` when not provided.
     */
    iconDescription?: string;
    /**
     * Specify the kind of icon to be used
     */
    kind: IconIndicatorKind;
    /**
     * Label next to the icon
     */
    label: string;
    /**
     * Specify the size of the Icon Indicator.
     * @default 16
     */
    size?: 16 | 20;
    /** The tooltip trigger's tab order with `@compact`. */
    tabIndex?: number;
  };
}

/**
 * `IconIndicator` pairs a status icon with a label to communicate the state
 * of an item, e.g. `failed`, `succeeded`, `in-progress`.
 *
 * ```gjs
 * import { IconIndicator } from 'carbon-components-ember/components';
 *
 * <template>
 *   <IconIndicator @kind='succeeded' @label='Succeeded' />
 * </template>
 * ```
 *
 * Pass `@compact={{true}}` to render only the icon, with the label shown in
 * a tooltip on hover/focus.
 */
export default class IconIndicator extends Component<IconIndicatorSignature> {
  get size() {
    return this.args.size ?? 16;
  }

  get icon() {
    return icons[this.args.kind];
  }

  get classes() {
    const classes = ['cds--icon-indicator'];

    if (this.size === 20) {
      classes.push('cds--icon-indicator--20');
    }

    return classes.join(' ');
  }

  get iconClass() {
    return `cds--icon-indicator--${this.args.kind}`;
  }

  get accessibleLabel() {
    return this.args.iconDescription ?? this.args.label;
  }

  <template>
    {{#if this.icon~}}
      <div class={{this.classes}} ...attributes>
        {{#if @compact}}
          <DefinitionTooltip
            @align={{if @align @align "right"}}
            @autoAlign={{@autoAlign}}
            @openOnHover={{true}}
            @definition={{@label}}
            @triggerClassName="cds--icon-indicator__button"
            {{! eslint-disable-next-line ember/template-no-positive-tabindex -- the caller's tab order, as Carbon React's tabIndex }}
            tabindex={{@tabIndex}}
          >
            <this.icon
              @size={{this.size}}
              @svgClass={{this.iconClass}}
              @fill="currentColor"
            />
            <span class="cds--visually-hidden">{{this.accessibleLabel}}</span>
          </DefinitionTooltip>
        {{else}}
          <this.icon
            @size={{this.size}}
            @svgClass={{this.iconClass}}
            @fill="currentColor"
          />
          {{~@label~}}
        {{/if~}}
      </div>
    {{~/if}}
  </template>
}
