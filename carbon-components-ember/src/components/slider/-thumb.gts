/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { concat } from '@ember/helper';
import style from 'ember-style-modifier';
import captureElement from '../../modifiers/capture-element.ts';
import {
  LowerHandle,
  LowerHandleFocus,
  UpperHandle,
  UpperHandleFocus,
} from './-handles.gts';

import type { HandlePosition } from '../slider.gts';

export interface SliderThumbSignature {
  Element: HTMLDivElement;
  Args: {
    position: HandlePosition;
    twoHandles: boolean;
    percent: number;
    id?: string;
    disabled?: boolean;
    readOnly?: boolean;
    ariaValueText?: string;
    ariaValueMax?: number;
    ariaValueMin?: number;
    ariaValueNow?: number;
    ariaLabel?: string;
    ariaLabelledby?: string;
    /** The handle whose icon it shows: right to left, the other one's, as in Carbon React. */
    icon: HandlePosition;
    iconLabel?: string;
    onFocus: () => void;
    registerElement: (element: HTMLElement) => void;
  };
}

/**
 * Renders a single slider handle (thumb), used once per handle position by
 * `Slider`. The lower and upper handles differ only in a `--lower`/`--upper`
 * class suffix and which resolved values each reads, so `Slider` resolves
 * those differences into plain args and this component only renders markup.
 */
export default class SliderThumb extends Component<SliderThumbSignature> {
  get suffix() {
    return this.args.twoHandles ? this.args.position : '';
  }

  get insetInlineStart() {
    return `${this.args.percent}%`;
  }

  get tabindex() {
    return this.args.readOnly || this.args.disabled ? undefined : 0;
  }

  <template>
    <div
      class="cds--icon-tooltip cds--slider__thumb-wrapper
        {{if this.suffix (concat 'cds--slider__thumb-wrapper--' this.suffix)}}"
      {{style insetInlineStart=this.insetInlineStart}}
      ...attributes
    >
      <div
        class="cds--slider__thumb
          {{if this.suffix (concat 'cds--slider__thumb--' this.suffix)}}"
        role="slider"
        id={{@id}}
        {{! Forwards the slider's tabindex, as Carbon React's tabIndex prop does. }}
        {{! eslint-disable-next-line ember/template-no-positive-tabindex }}
        tabindex={{this.tabindex}}
        aria-valuetext={{@ariaValueText}}
        aria-valuemax={{@ariaValueMax}}
        aria-valuemin={{@ariaValueMin}}
        aria-valuenow={{@ariaValueNow}}
        aria-labelledby={{@ariaLabelledby}}
        aria-label={{@ariaLabel}}
        {{captureElement @registerElement}}
        {{on "focus" @onFocus}}
      >
        {{~#if @twoHandles}}
          {{#if (eq @icon "lower")}}
            <LowerHandle aria-label={{@iconLabel}} />
            <LowerHandleFocus aria-label={{@iconLabel}} />
          {{else}}
            <UpperHandle aria-label={{@iconLabel}} />
            <UpperHandleFocus aria-label={{@iconLabel}} />
          {{/if}}
        {{/if~}}
      </div>
    </div>
  </template>
}
