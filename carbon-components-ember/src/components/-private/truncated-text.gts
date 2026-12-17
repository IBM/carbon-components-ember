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
import Tooltip from '../tooltip.gts';
import { observeResize } from '../../utils/resize-observer.ts';
import { isActivationKey } from '../../utils/keyboard.ts';

import type { TooltipSignature } from '../tooltip.gts';

export interface TruncatedTextSignature {
  Element: HTMLDivElement;
  Args: {
    /** Where the tooltip variant's tooltip sits. Defaults to `top`. */
    align?: TooltipSignature['Args']['align'];
    /** Whether the tooltip variant's tooltip moves to stay in view. */
    autoAlign?: TooltipSignature['Args']['autoAlign'];
    /** The expand variant's toggle label once the text is expanded. */
    collapseLabel?: string;
    /** The expand variant's toggle label while the text is truncated. */
    expandLabel?: string;
    /** The text's id. Defaults to the block class, `-default-id-` and a unique suffix. */
    id?: string;
    /** The lines to show before truncating. Defaults to 2. */
    lines?: number;
    /** How to show all of the text once it's truncated: in a `tooltip` (the default), or with a toggle that expands it. */
    type?: 'tooltip' | 'expand';
    /** The text. */
    value?: string;
  };
}

/**
 * Carbon React's TruncatedText, which its PageHeader uses and it doesn't
 * export yet. Carbon for IBM Products' (`ibm-products/truncated-text.gts`)
 * renders the same with its own classes.
 */
export default class TruncatedText extends Component<TruncatedTextSignature> {
  blockClass = 'cds--truncated-text';
  componentName?: string = 'TruncatedText';

  @tracked expanded = false;
  @tracked truncated = false;

  // Upstream's default id is fixed; one per text keeps two on a page apart.
  get id() {
    return this.args.id ?? `${this.blockClass}-default-id-${guidFor(this)}`;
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
    const block = `${this.blockClass}__text-content`;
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
          this.truncated = element.offsetHeight < element.scrollHeight;
        }
      });
    },
  );

  <template>
    <div
      class={{this.blockClass}}
      data-component-name={{this.componentName}}
      ...attributes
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
            class="{{this.blockClass}}__tooltip-trigger"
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
            class="{{this.blockClass}}__expand-toggle"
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
