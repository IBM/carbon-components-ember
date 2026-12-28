/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { guidFor } from '@ember/object/internals';
import { modifier } from 'ember-modifier';
import InlineLoading from '../inline-loading.gts';
import CheckmarkFilled from '../icons/checkmark-filled.ts';
import ChevronRight from '../icons/chevron-right.ts';
import ErrorFilled from '../icons/error-filled.ts';
import { stopKey } from '../../utils/keyboard.ts';
import { ArgState } from '../../utils/arg-state.ts';
import { afterRender } from '../../utils/after-render.ts';
import { textDefaults } from '../../utils/translator.ts';
import './chain-of-thought.scss';

import type { WithBoundArgs } from '@glint/template';

export type ChainOfThoughtStepStatus = 'processing' | 'failure' | 'success';

export interface ChainOfThoughtStepSignature {
  Element: HTMLDivElement;
  Args: {
    /** Numbered label, e.g. `"1: Searching the web"`. Ignored if `@labelText` is set. */
    title?: string;
    /**
     * 1-based position, used to number the title and alternate row shading.
     * @default 0
     */
    stepNumber?: number;
    /** Overrides the numbered `@title` entirely when set. */
    labelText?: string;
    /**
     * How the step went, which its icon shows.
     * @default 'success'
     */
    status?: ChainOfThoughtStepStatus;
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
    /**
     * Assistive text when the step has succeeded.
     * @default 'Succeeded'
     */
    statusSucceededLabelText?: string;
    /**
     * Assistive text when the step failed.
     * @default 'Failed'
     */
    statusFailedLabelText?: string;
    /**
     * Assistive text while the step is processing.
     * @default 'Processing'
     */
    statusProcessingLabelText?: string;
    /** Called with the step's new open state when a click or Escape toggles it. */
    onToggle?: (open: boolean) => void;
  };
  Blocks: {
    /**
     * The step's body content. Upstream derives whether a header is
     * interactive from live slot occupancy (and auto-closes an empty,
     * uncontrolled step); this port uses `{{has-block}}` instead, which is
     * static per invocation — a step is either given body content or it
     * isn't, so the auto-close-when-emptied behavior doesn't apply here.
     */
    default: [];
    /**
     * Replaces the title, number included. It's inside the step's button, so
     * it can't hold a link or a control.
     */
    title: [];
  };
}

const numberFormatter = new Intl.NumberFormat('en-US');

interface StepStatusSignature {
  Element: HTMLSpanElement;
  Args: Pick<
    ChainOfThoughtStepSignature['Args'],
    | 'statusSucceededLabelText'
    | 'statusFailedLabelText'
    | 'statusProcessingLabelText'
  > & { status: ChainOfThoughtStepStatus };
}

class StepStatus extends Component<StepStatusSignature> {
  defaultText = textDefaults(this, 'ai-chat.chain-of-thought-step', {
    'status-failed-label-text': 'Failed',
    'status-processing-label-text': 'Processing',
    'status-succeeded-label-text': 'Succeeded',
  });

  <template>
    <span class="cds-aichat-chain-of-thought-step__header-status" ...attributes>
      {{#if (eq @status "processing")}}
        <InlineLoading
          @iconDescription={{or
            @statusProcessingLabelText
            (this.defaultText "status-processing-label-text")
          }}
        />
      {{else if (eq @status "failure")}}
        <span
          class="cds-aichat-chain-of-thought-step__header-status--failure"
          aria-label={{or
            @statusFailedLabelText
            (this.defaultText "status-failed-label-text")
          }}
        >
          <ErrorFilled @size="16" />
        </span>
      {{else}}
        <span
          class="cds-aichat-chain-of-thought-step__header-status--success"
          aria-label={{or
            @statusSucceededLabelText
            (this.defaultText "status-succeeded-label-text")
          }}
        >
          <CheckmarkFilled @size="16" />
        </span>
      {{/if}}
    </span>
  </template>
}

class ChainOfThoughtStep extends Component<ChainOfThoughtStepSignature> {
  #own = new ArgState(() => this.args.open ?? false);

  guid = guidFor(this);

  get isOpen() {
    const own = this.#own.value;

    return this.args.controlled ? Boolean(this.args.open) : own;
  }

  get headerTitle() {
    if (this.args.labelText) {
      return this.args.labelText;
    }

    if (this.args.stepNumber && this.args.stepNumber > 0) {
      const formatted = numberFormatter.format(this.args.stepNumber);

      return `${formatted}: ${this.args.title ?? ''}`;
    }

    return this.args.title ?? '';
  }

  get status(): ChainOfThoughtStepStatus {
    return this.args.status ?? 'success';
  }

  get stepParityClass() {
    if (!this.args.stepNumber || this.args.stepNumber <= 0) {
      return '';
    }

    return this.args.stepNumber % 2 === 0
      ? 'cds-aichat-chain-of-thought-step--even'
      : 'cds-aichat-chain-of-thought-step--odd';
  }

  contentId = `cds-aichat-chain-of-thought-step-content-${this.guid}`;
  headerId = `cds-aichat-chain-of-thought-step-header-${this.guid}`;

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
      class="cds-aichat-chain-of-thought-step {{this.stepParityClass}}"
      role="listitem"
      ...attributes
    >
      {{#if (has-block)}}
        <button
          id={{this.headerId}}
          type="button"
          class="cds-aichat-chain-of-thought-step__header"
          aria-expanded={{if this.isOpen "true" "false"}}
          aria-controls={{this.contentId}}
          {{on "click" this.toggle}}
          {{on "keydown" this.handleKeydown}}
        >
          <span
            class="cds-aichat-chain-of-thought-step__header-chevron
              {{if
                this.isOpen
                'cds-aichat-chain-of-thought-step__header-chevron--open'
              }}"
            aria-hidden="true"
          >
            <ChevronRight @size="16" />
          </span>
          <span class="cds-aichat-chain-of-thought-step__header-title">
            {{~#if (has-block "title")~}}
              {{~yield to="title"~}}
            {{~else~}}
              {{~this.headerTitle~}}
            {{~/if~}}
          </span>
          <StepStatus
            @status={{this.status}}
            @statusSucceededLabelText={{@statusSucceededLabelText}}
            @statusFailedLabelText={{@statusFailedLabelText}}
            @statusProcessingLabelText={{@statusProcessingLabelText}}
          />
        </button>
      {{else}}
        <div
          class="cds-aichat-chain-of-thought-step__static"
          id={{this.headerId}}
        >
          <span
            class="cds-aichat-chain-of-thought-step__header-chevron"
            aria-hidden="true"
          >
            &mdash;
          </span>
          <span class="cds-aichat-chain-of-thought-step__header-title">
            {{~#if (has-block "title")~}}
              {{~yield to="title"~}}
            {{~else~}}
              {{~this.headerTitle~}}
            {{~/if~}}
          </span>
          <StepStatus
            @status={{this.status}}
            @statusSucceededLabelText={{@statusSucceededLabelText}}
            @statusFailedLabelText={{@statusFailedLabelText}}
            @statusProcessingLabelText={{@statusProcessingLabelText}}
            aria-hidden="true"
          />
        </div>
      {{/if}}
      <div
        id={{this.contentId}}
        class="cds-aichat-chain-of-thought-step__content"
        aria-hidden={{if this.isOpen "false" "true"}}
        hidden={{if (and (has-block) this.isOpen) false true}}
        role={{if (has-block) "region"}}
        aria-labelledby={{if (has-block) this.headerId}}
      >
        {{#if (has-block)}}
          <div class="cds-aichat-chain-of-thought-step__item">
            {{~yield~}}
          </div>
        {{/if}}
      </div>
    </div>
  </template>
}

export interface ChainOfThoughtSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * Whether the panel that wraps this chain of thought's steps is open.
     * @default false
     */
    open?: boolean;
    /**
     * When `true`, propagated to every yielded step as its own `@controlled`.
     * @default false
     */
    controlled?: boolean;
    /** ID applied to the content panel `<div>`. */
    panelId?: string;
    /** Called with the new open state when `@open` changes after the first render. */
    onToggle?: (open: boolean) => void;
  };
  Blocks: {
    /**
     * Renders one `<ChainOfThoughtStep>` per step. Yields the step
     * component pre-bound with `@controlled`, mirroring `Layer`'s
     * `WithBoundArgs` pattern for propagating a single arg down an
     * arbitrary number of children.
     */
    default: [
      ChainOfThoughtStep: WithBoundArgs<
        typeof ChainOfThoughtStep,
        'controlled'
      >,
    ];
  };
}

/**
 * Container for a list of `ChainOfThoughtStep`s, wrapped in its own
 * open/closed panel (typically revealed via a `ChainOfThoughtToggle`
 * button, linked by `@panelId`/`aria-controls` — this addon doesn't wire
 * that link automatically, matching upstream, which also leaves the two
 * components DOM-decoupled).
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-chain-of-thought`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/chain-of-thought).
 *
 * Upstream also aggregates a `chain-of-thought-step-toggled` DOM event
 * bubbling up from any child step into its own `@onStepToggle` callback.
 * That relies on DOM-tree event bubbling, which has no clean equivalent
 * for a block-yielded child in Ember — not reproduced; pass a step-level
 * `@onToggle` to each individual step instead.
 */
export default class ChainOfThought extends Component<ChainOfThoughtSignature> {
  previousOpen?: boolean;

  get open() {
    return Boolean(this.args.open);
  }

  get panelId() {
    return (
      this.args.panelId ?? `cds-aichat-chain-of-thought-panel-${guidFor(this)}`
    );
  }

  // Fires `@onToggle` whenever `@open` actually changes after the initial
  // render — not on mount itself, which upstream's own `firstUpdated()`
  // guard also excludes from its `chain-of-thought-toggled` dispatch.
  watchOpen = modifier<{
    Element: HTMLDivElement;
    Args: { Positional: [boolean] };
  }>((_element, [open]) => {
    if (this.previousOpen !== undefined && this.previousOpen !== open) {
      // Outside the modifier, so it can update state that it reads.
      afterRender(this, () => this.args.onToggle?.(open));
    }

    this.previousOpen = open;
  });

  <template>
    <div
      class="cds-aichat-chain-of-thought"
      {{this.watchOpen this.open}}
      ...attributes
    >
      <div
        id={{this.panelId}}
        role="list"
        class="cds-aichat-chain-of-thought__content
          {{if this.open 'cds-aichat-chain-of-thought__content--open'}}"
        aria-hidden={{if this.open "false" "true"}}
        hidden={{if this.open false true}}
      >
        {{~yield (component ChainOfThoughtStep controlled=@controlled)~}}
      </div>
    </div>
  </template>
}
