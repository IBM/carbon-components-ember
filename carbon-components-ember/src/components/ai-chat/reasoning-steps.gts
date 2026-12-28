/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { guidFor } from '@ember/object/internals';
import ChevronDown from '../icons/chevron-down.ts';
import { stopKey } from '../../utils/keyboard.ts';
import { ArgState } from '../../utils/arg-state.ts';
import './reasoning-steps.scss';

import type { WithBoundArgs } from '@glint/template';

export interface ReasoningStepSignature {
  Element: HTMLDivElement;
  Args: {
    /** Title shown in the step's own trigger/static header. */
    title?: string;
    /**
     * Whether the step's body panel is expanded. Without `@controlled`, a click changes it too.
     * @default false
     */
    open?: boolean;
    /**
     * When `true`, `@open` is the sole source of truth; a click only calls `@onToggle`.
     * @default false
     */
    controlled?: boolean;
    /** Called with the step's new open state when a click or Escape toggles it. */
    onToggle?: (open: boolean) => void;
  };
  Blocks: {
    /**
     * The step's body content. As with `ChainOfThoughtStep`, whether a
     * header is interactive is decided by `{{has-block}}` (static per
     * invocation), not upstream's live slot-occupancy sniffing.
     */
    default: [];
    /**
     * Replaces `@title`. It's inside the step's button, so it can't hold a
     * link or a control.
     */
    title: [];
  };
}

class ReasoningStep extends Component<ReasoningStepSignature> {
  #own = new ArgState(() => this.args.open ?? false);

  guid = guidFor(this);
  contentId = `cds-aichat-reasoning-step-content-${this.guid}`;
  headerId = `cds-aichat-reasoning-step-header-${this.guid}`;

  get isOpen() {
    const own = this.#own.value;

    return this.args.controlled ? Boolean(this.args.open) : own;
  }

  toggle = () => {
    const next = !this.isOpen;

    if (!this.args.controlled) {
      this.#own.value = next;
    }

    this.args.onToggle?.(next);
  };

  handleKeydown = (event: KeyboardEvent) => {
    if (this.isOpen && (event.key === 'Escape' || event.key === 'Esc')) {
      stopKey(event);

      if (!this.args.controlled) {
        this.#own.value = false;
      }

      this.args.onToggle?.(false);
    }
  };

  <template>
    <div
      class="cds-aichat-reasoning-step
        {{if (and this.isOpen (has-block)) 'cds-aichat-reasoning-step--open'}}"
      role="listitem"
      ...attributes
    >
      {{#if (has-block)}}
        <button
          id={{this.headerId}}
          type="button"
          class="cds-aichat-reasoning-step__trigger"
          aria-expanded={{if this.isOpen "true" "false"}}
          aria-controls={{this.contentId}}
          {{on "click" this.toggle}}
          {{on "keydown" this.handleKeydown}}
        >
          <span class="cds-aichat-reasoning-step__icon" aria-hidden="true">
            <ChevronDown @size="16" />
          </span>
          <div class="cds-aichat-reasoning-step__title">
            {{~#if (has-block "title")~}}
              {{~yield to="title"~}}
            {{~else~}}
              {{~@title~}}
            {{~/if~}}
          </div>
        </button>
      {{else}}
        <div class="cds-aichat-reasoning-step__static" id={{this.headerId}}>
          <span
            class="cds-aichat-reasoning-step__static-icon"
            aria-hidden="true"
          >&mdash;</span>
          <div class="cds-aichat-reasoning-step__title">
            {{~#if (has-block "title")~}}
              {{~yield to="title"~}}
            {{~else~}}
              {{~@title~}}
            {{~/if~}}
          </div>
        </div>
      {{/if}}
      <div
        id={{this.contentId}}
        class="cds-aichat-reasoning-step__panel
          {{unless (has-block) 'cds-aichat-reasoning-step__panel--hidden'}}"
        aria-hidden={{if this.isOpen "false" "true"}}
        inert={{unless this.isOpen true}}
        role={{if (has-block) "region"}}
        aria-labelledby={{if (has-block) this.headerId}}
        hidden={{if (has-block) false true}}
      >
        <div
          class="cds-aichat-reasoning-step__panel-body"
          data-visible={{if (and this.isOpen (has-block)) "true" "false"}}
        >
          {{~#if (has-block)~}}
            {{yield}}
          {{~/if~}}
        </div>
      </div>
    </div>
  </template>
}

export interface ReasoningStepsSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * Whether the panel that wraps this reasoning-steps list is open.
     * @default false
     */
    open?: boolean;
    /**
     * When `true`, propagated to every yielded step as its own `@controlled`.
     * @default false
     */
    controlled?: boolean;
  };
  Blocks: {
    /**
     * Renders one `<ReasoningStep>` per step. Yields the step component
     * pre-bound with `@controlled`, mirroring `Layer`'s `WithBoundArgs`
     * pattern.
     */
    default: [ReasoningStep: WithBoundArgs<typeof ReasoningStep, 'controlled'>];
  };
}

/**
 * Container for a list of `ReasoningStep`s, collapsible as a whole via
 * `@open` (typically paired with a `ReasoningStepsToggle` button — DOM-
 * decoupled from this container, same as `ChainOfThought`/
 * `ChainOfThoughtToggle`).
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-reasoning-steps`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/reasoning-steps).
 *
 * Upstream also emits `reasoning-animation-start`/`reasoning-animation-end`
 * composed events timed against the panel's CSS transition, purely for its
 * own (unported) message-list scroll manager to resync scroll position
 * against. Not reproduced — no consumer in this port needs them, and
 * without the scroll manager there's nothing to keep in sync. Likewise,
 * upstream's `markLastVisibleStep()` (a DOM query tagging the last non-
 * hidden step with `data-last-item`) has no matching CSS rule anywhere in
 * this port's own or upstream's fetched `.scss` — a pre-existing dead hook
 * even upstream doesn't currently style — so it isn't reproduced either.
 */
export default class ReasoningSteps extends Component<ReasoningStepsSignature> {
  get open() {
    return Boolean(this.args.open);
  }

  <template>
    <div class="cds-aichat-reasoning-steps" ...attributes>
      <div
        class="cds-aichat-reasoning-steps__wrapper
          {{if this.open 'cds-aichat-reasoning-steps__wrapper--open'}}"
        aria-hidden={{if this.open "false" "true"}}
        {{! Upstream marks each step inert while closed; inert on the wrapper
          covers them all, so nothing hidden stays focusable. }}
        inert={{unless this.open true}}
      >
        <div class="cds-aichat-reasoning-steps__body" role="list">
          {{~yield (component ReasoningStep controlled=@controlled)~}}
        </div>
      </div>
    </div>
  </template>
}
