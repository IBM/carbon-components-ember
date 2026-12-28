/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import ChevronUp from '../icons/chevron-up.ts';
import { ArgState } from '../../utils/arg-state.ts';
import { textDefaults } from '../../utils/translator.ts';
import './reasoning-steps.scss';

export interface ReasoningStepsToggleSignature {
  Element: HTMLButtonElement;
  Args: {
    /**
     * Whether the panel this toggle controls is open.
     * @default false
     */
    open?: boolean;
    /**
     * The toggle's text while the panel is open.
     * @default 'Hide reasoning steps'
     */
    openLabelText?: string;
    /**
     * The toggle's text while the panel is closed.
     * @default 'Show reasoning steps'
     */
    closedLabelText?: string;
    /** `aria-controls` target — typically a `ReasoningSteps`' own id. */
    panelId?: string;
    /**
     * `true` to disable the toggle: clicking it does nothing.
     * @default false
     */
    disabled?: boolean;
    /** Called with the new open state whenever the button is clicked. */
    onToggle?: (open: boolean) => void;
  };
}

/**
 * Standalone disclosure button for a `ReasoningSteps` panel, DOM-decoupled
 * from it (same as `ChainOfThoughtToggle`/`ChainOfThought`).
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-reasoning-steps-toggle`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/reasoning-steps).
 */
export default class ReasoningStepsToggle extends Component<ReasoningStepsToggleSignature> {
  defaultText = textDefaults(this, 'ai-chat.reasoning-steps-toggle', {
    'closed-label-text': 'Show reasoning steps',
    'open-label-text': 'Hide reasoning steps',
  });

  #own = new ArgState(() => this.args.open ?? false);

  get isControlled() {
    return Boolean(this.args.onToggle) && this.args.open !== undefined;
  }

  get open() {
    const own = this.#own.value;

    return this.isControlled ? Boolean(this.args.open) : own;
  }

  get labelText() {
    return this.open
      ? (this.args.openLabelText ?? this.defaultText('open-label-text'))
      : (this.args.closedLabelText ?? this.defaultText('closed-label-text'));
  }

  handleClick = () => {
    if (this.args.disabled) {
      return;
    }

    const next = !this.open;

    if (!this.isControlled) {
      this.#own.value = next;
    }

    this.args.onToggle?.(next);
  };

  <template>
    <button
      type="button"
      class="cds-aichat-reasoning-steps-toggle cds-aichat-reasoning-steps-toggle__button
        {{if this.open 'cds-aichat-reasoning-steps-toggle--open'}}"
      aria-expanded={{if this.open "true" "false"}}
      aria-controls={{@panelId}}
      disabled={{@disabled}}
      {{on "click" this.handleClick}}
      ...attributes
    >
      <span
        class="cds-aichat-reasoning-steps-toggle__label"
      >{{this.labelText}}</span>
      <span class="cds-aichat-reasoning-steps-toggle__caret" aria-hidden="true">
        <ChevronUp @size="16" />
      </span>
    </button>
  </template>
}
