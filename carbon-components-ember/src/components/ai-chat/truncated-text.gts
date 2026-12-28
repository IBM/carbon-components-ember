/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { task, timeout } from 'ember-concurrency';
import { modifier } from 'ember-modifier';
import style from 'ember-style-modifier';
import { LayerContext } from '../-private/layer-context.ts';
import { default as Tooltip } from '../tooltip.gts';
import './truncated-text.scss';
import { ContextConsumer } from '../../utils/context.ts';
import { observeResize } from '../../utils/resize-observer.ts';
import { hidesLines, observeContent } from '../../utils/truncation.ts';
import { isActivationKey } from '../../utils/keyboard.ts';

import type { PopoverAlignment } from '../popover.gts';

export interface TruncatedTextSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * Tooltip alignment when `@type` is `'tooltip'`.
     * @default 'top'
     */
    align?: PopoverAlignment;
    /**
     * Auto-align the tooltip so it stays within the viewport.
     * @default false
     */
    autoalign?: boolean;
    /** Label for the collapse ("show less") button in `'expand'` mode. */
    collapseLabel?: string;
    /** Label for the expand ("show more") button in `'expand'` mode. */
    expandLabel?: string;
    /** The id of the text element, which the expand toggle controls. Defaults to a generated one. */
    id?: string;
    /**
     * Maximum number of lines to show before truncating. Defaults to `0` (no clamping).
     * @default 0
     */
    lines?: number;
    /**
     * How the full text is revealed once truncated: a `'tooltip'` on
     * hover/focus, or an inline `'expand'`/collapse toggle.
     * @default 'tooltip'
     */
    type?: 'tooltip' | 'expand';
    /** The string to truncate. Ignored if a default block is passed. */
    value?: string;
  };
  Blocks: {
    /** Alternative to `@value` for rich/slotted content. */
    default: [];
  };
}

/**
 * Truncates text (or arbitrary content) to a maximum number of lines,
 * revealing the rest via a tooltip or an inline expand/collapse toggle.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-truncated-text`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/truncated-text).
 * Upstream sets `--line-clamp-value`/`--max-height-value` custom
 * properties through a shared shadow-DOM stylesheet helper needed only
 * because of Lit shadow DOM + a strict CSP; this addon renders in light
 * DOM, so the `{{style}}` modifier sets them on the element instead.
 *
 * The tooltip variant's label always uses `@value` (plain text), even
 * when a default block is passed for the visible content — matching
 * upstream's own behavior.
 */
export default class TruncatedText extends Component<TruncatedTextSignature> {
  layer = new ContextConsumer(LayerContext);
  @tracked isOverflowing = false;
  @tracked isExpanded = false;
  // Only a toggle animates, not the first measurement.
  @tracked isAnimated = false;
  @tracked isClosing = false;
  @tracked maxHeight = 'none';
  lineHeight = 0;
  contentElement?: HTMLElement;

  // Upstream's toggle has the layer's background inside any layer.
  get isLayered() {
    return this.layer.value !== undefined;
  }

  get type() {
    return this.args.type ?? 'tooltip';
  }

  get lines() {
    return this.args.lines ?? 0;
  }

  get contentId() {
    return this.args.id ?? `${guidFor(this)}-truncated-text`;
  }

  get lineClampValue() {
    return this.lines === 0 ? 'none' : String(this.lines);
  }

  get maxHeightValue() {
    return this.maxHeight || 'none';
  }

  get contentStyles() {
    return {
      '--line-clamp-value': this.lineClampValue,
      '--max-height-value': this.maxHeightValue,
    };
  }

  get showTooltip() {
    return this.type === 'tooltip' && this.isOverflowing;
  }

  get showToggleButton() {
    return this.lines > 0 && (this.isOverflowing || this.isExpanded);
  }

  // Each toggle between the tooltip/expand '{{#if}}' branches tears down and
  // recreates the content element, and Glimmer may install the new element's
  // modifier before tearing down the old one. The RAF/observer handles are
  // therefore kept per element (closure locals), so one element's teardown
  // can never cancel the next element's setup.
  watchContent = modifier((element: HTMLElement) => {
    this.contentElement = element;
    let pendingRaf: number | undefined = requestAnimationFrame(() => {
      pendingRaf = undefined;
      this.lineHeight = parseFloat(getComputedStyle(element).lineHeight);
      this.updateOverflowStatus();
    });
    const stopResize = observeResize(element, () =>
      this.updateOverflowStatus(),
    );
    // A block's content can change without this rendering again.
    const stopContent = observeContent(element, () =>
      this.updateOverflowStatus(),
    );

    return () => {
      if (pendingRaf !== undefined) {
        cancelAnimationFrame(pendingRaf);
      }

      stopResize();
      stopContent();

      if (this.contentElement === element) {
        this.contentElement = undefined;
      }
    };
  });

  // Re-measures whenever '@lines' or '@value' change; kept separate from
  // 'watchContent' so those changes don't rebuild the observer. Function
  // modifiers only track the args they actually read, which the positional
  // destructuring below does for both.
  remeasure = modifier(
    (_element: HTMLElement, [lines, value]: [number, string | undefined]) => {
      // Read so a change of either re-runs this.
      void [lines, value];
      this.updateOverflowStatus();
    },
  );

  updateOverflowStatus = () => {
    const element = this.contentElement;

    if (!element) {
      return;
    }

    if (this.lines <= 0) {
      this.isOverflowing = false;
      this.maxHeight = 'none';

      return;
    }

    this.updateMaxHeight();

    // Nothing is cut off while it's open or closing, but the toggle has to
    // stay, as it has focus. 'remeasure' runs this again once it has closed.
    if (!this.isExpanded && !this.isClosing) {
      this.isOverflowing = hidesLines(element);
    }
  };

  updateMaxHeight = () => {
    if (this.type !== 'expand') {
      return;
    }

    this.maxHeight =
      this.lines > 0 && !this.isExpanded
        ? `${this.lines * this.lineHeight}px`
        : `${this.contentElement?.scrollHeight ?? 0}px`;
  };

  toggleExpansion = () => {
    this.isAnimated = true;
    this.isExpanded = !this.isExpanded;
    this.updateMaxHeight();

    if (this.isExpanded) {
      void this.close.cancelAll();
    } else {
      void this.close.perform();
    }
  };

  // Line clamping can't animate, so it comes back once the height has.
  close = task({ restartable: true }, async () => {
    this.isClosing = true;

    try {
      await timeout(100);
    } finally {
      this.isClosing = false;
    }
  });

  handleKeydown = (event: KeyboardEvent) => {
    if (isActivationKey(event)) {
      event.preventDefault();
      this.toggleExpansion();
    }
  };

  <template>
    {{~this.layer.marker~}}
    <div class="cds-aichat-truncated-text" ...attributes>
      {{#if this.showTooltip}}
        <Tooltip @align={{@align}} @autoAlign={{@autoalign}}>
          <:default as |trigger|>
            <div
              id={{this.contentId}}
              class="cds-aichat-truncated-text__content
                {{if
                  this.isExpanded
                  'cds-aichat-truncated-text__content--expanded'
                }}"
              {{style this.contentStyles}}
              {{this.watchContent}}
              {{this.remeasure this.lines @value}}
              {{trigger}}
            >
              {{~#if (has-block)~}}
                {{yield}}
              {{~else~}}
                {{@value}}
              {{~/if~}}
            </div>
          </:default>
          <:content>
            {{~@value~}}
          </:content>
        </Tooltip>
      {{else}}
        <div
          id={{this.contentId}}
          class="cds-aichat-truncated-text__content
            {{if
              (eq this.type 'expand')
              'cds-aichat-truncated-text__content--expand-type'
            }}
            {{if
              this.isExpanded
              'cds-aichat-truncated-text__content--expanded'
            }}
            {{if
              this.isAnimated
              'cds-aichat-truncated-text__content--animated'
            }}
            {{if this.isClosing 'cds-aichat-truncated-text__content--closing'}}"
          {{style this.contentStyles}}
          {{this.watchContent}}
          {{this.remeasure this.lines @value}}
        >
          {{~#if (has-block)~}}
            {{yield}}
          {{~else~}}
            {{@value}}
          {{~/if~}}
        </div>
        {{#if this.showToggleButton}}
          <span
            aria-controls={{this.contentId}}
            aria-expanded={{if this.isExpanded "true" "false"}}
            class="cds-aichat-truncated-text__toggle
              {{if
                this.isExpanded
                'cds-aichat-truncated-text__toggle--collapse'
                'cds-aichat-truncated-text__toggle--expand'
              }}
              {{if
                this.isLayered
                'cds-aichat-truncated-text__toggle--layered'
              }}"
            role="button"
            tabindex="0"
            {{on "click" this.toggleExpansion}}
            {{on "keydown" this.handleKeydown}}
          >
            {{~if this.isExpanded @collapseLabel @expandLabel~}}
          </span>
        {{/if}}
      {{/if}}
    </div>
  </template>
}
