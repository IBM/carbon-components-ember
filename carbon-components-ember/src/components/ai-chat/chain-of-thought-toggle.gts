/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import ChevronDown from '../icons/chevron-down.ts';
import { ArgState } from '../../utils/arg-state.ts';
import { textDefaults } from '../../utils/translator.ts';
import './chain-of-thought.scss';

export interface ChainOfThoughtToggleSignature {
  Element: HTMLButtonElement;
  Args: {
    /**
     * Whether the panel this toggle controls is open.
     * @default false
     */
    open?: boolean;
    /**
     * The toggle's text while the panel is open.
     * @default 'Hide chain of thought'
     */
    openLabelText?: string;
    /**
     * The toggle's text while the panel is closed.
     * @default 'Show chain of thought'
     */
    closedLabelText?: string;
    /** `aria-controls` target — typically a `ChainOfThought`'s `@panelId`. */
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
 * Standalone disclosure button for a `ChainOfThought` panel. Upstream keeps
 * this DOM-decoupled from `cds-aichat-chain-of-thought` (they only agree via
 * `panel-id`/`aria-controls` and whatever event listeners a host wires up),
 * so this port does too — this button doesn't render or control a
 * `ChainOfThought` directly; wire `@onToggle` to whatever should happen
 * (typically setting a `ChainOfThought`'s own `@open`).
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-chain-of-thought-toggle`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/chain-of-thought).
 */
export default class ChainOfThoughtToggle extends Component<ChainOfThoughtToggleSignature> {
  defaultText = textDefaults(this, 'ai-chat.chain-of-thought-toggle', {
    'closed-label-text': 'Show chain of thought',
    'open-label-text': 'Hide chain of thought',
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
      class="cds-aichat-chain-of-thought-toggle cds-aichat-chain-of-thought-toggle__button
        {{if this.open 'cds-aichat-chain-of-thought-toggle--open'}}"
      aria-expanded={{if this.open "true" "false"}}
      aria-controls={{@panelId}}
      disabled={{@disabled}}
      {{on "click" this.handleClick}}
      ...attributes
    >
      <span
        class="cds-aichat-chain-of-thought-toggle__chevron"
        aria-hidden="true"
      >
        <ChevronDown @size="16" />
      </span>
      <span
        class="cds-aichat-chain-of-thought-toggle__label"
        title={{this.labelText}}
      >
        {{~this.labelText~}}
      </span>
    </button>
  </template>
}
