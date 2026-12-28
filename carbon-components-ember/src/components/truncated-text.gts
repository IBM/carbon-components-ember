/**
 * Copyright IBM Corp. 2025, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { modifier } from 'ember-modifier';
import style from 'ember-style-modifier';
import Tooltip from './tooltip.gts';
import { observeResize } from '../utils/resize-observer.ts';
import { hidesLines } from '../utils/truncation.ts';
import { isActivationKey } from '../utils/keyboard.ts';

import type { TooltipSignature } from './tooltip.gts';

export interface TruncatedTextSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * Where the tooltip variant's tooltip sits.
     * @default 'top'
     */
    align?: TooltipSignature['Args']['align'];
    /** Whether the tooltip variant's tooltip moves to stay in view. */
    autoAlign?: TooltipSignature['Args']['autoAlign'];
    /** The expand variant's toggle label once the text is expanded. */
    collapseLabel?: string;
    /** The expand variant's toggle label while the text is truncated. */
    expandLabel?: string;
    /** The text's id. Defaults to `cds--truncated-text-default-id-` and a unique suffix. */
    id?: string;
    /**
     * The lines to show before truncating.
     * @default 2
     */
    lines?: number;
    /**
     * How to show all of the text once it's truncated: in a `tooltip`, or with a toggle that expands it.
     * @default 'tooltip'
     */
    type?: 'tooltip' | 'expand';
    /** The text. */
    value?: string;
  };
}

/**
 * Text cut off after a number of lines, as Carbon React's TruncatedText,
 * which its PageHeader uses and v12 exports.
 */
export default class TruncatedText extends Component<TruncatedTextSignature> {
  @tracked expanded = false;
  @tracked truncated = false;

  // Upstream's default id is fixed; one per text keeps two on a page apart.
  get id() {
    return this.args.id ?? `cds--truncated-text-default-id-${guidFor(this)}`;
  }

  get lines() {
    return this.args.lines ?? 2;
  }

  get isExpand() {
    return this.args.type === 'expand';
  }

  get clamp() {
    return {
      '-webkit-line-clamp':
        this.isExpand && this.expanded ? 'none' : String(this.lines),
    };
  }

  get textContentClass() {
    const block = 'cds--truncated-text__text-content';

    return this.expanded ? `${block} ${block}--expanded` : block;
  }

  toggle = () => {
    this.expanded = !this.expanded;
  };

  toggleOnKey = (event: KeyboardEvent) => {
    if (isActivationKey(event)) {
      // Space would scroll the page, as it doesn't on a button.
      event.preventDefault();
      this.toggle();
    }
  };

  // Measures on each change of the text, its lines or a toggle, and whenever
  // its element changes size. Expanded text keeps its toggle.
  measure = modifier(
    (
      element: HTMLElement,
      [value, lines, expanded]: [string?, number?, boolean?],
    ) => {
      void value;
      void lines;

      return observeResize(element, () => {
        if (!expanded) {
          this.truncated = hidesLines(element);
        }
      });
    },
  );

  <template>
    <div
      class="cds--truncated-text"
      ...attributes
      data-component-name="TruncatedText"
    >
      {{#if (and this.truncated (not this.isExpand))}}
        <Tooltip
          @align={{or @align "top"}}
          @autoAlign={{@autoAlign}}
          @label={{@value}}
          as |trigger|
        >
          <button
            type="button"
            class="cds--truncated-text__tooltip-trigger"
            aria-label={{@value}}
            {{trigger}}
          >
            <span
              class={{this.textContentClass}}
              id={{this.id}}
              {{style this.clamp}}
              {{this.measure @value this.lines this.expanded}}
            >{{@value}}</span>
          </button>
        </Tooltip>
      {{else}}
        <span
          class={{this.textContentClass}}
          id={{this.id}}
          {{style this.clamp}}
          {{this.measure @value this.lines this.expanded}}
        >{{@value}}</span>
        {{#if this.truncated}}
          <span
            aria-controls={{this.id}}
            aria-expanded={{if this.expanded "true" "false"}}
            class="cds--truncated-text__expand-toggle"
            role="button"
            tabindex="0"
            {{on "click" this.toggle}}
            {{on "keydown" this.toggleOnKey}}
          >{{if this.expanded @collapseLabel @expandLabel}}</span>
        {{/if}}
      {{/if}}
    </div>
  </template>
}
