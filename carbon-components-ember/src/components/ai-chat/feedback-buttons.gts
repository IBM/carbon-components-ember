/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import Button from '../button.gts';
import ThumbsDown from '../icons/thumbs-down.ts';
import ThumbsDownFilled from '../icons/thumbs-down-filled.ts';
import ThumbsUp from '../icons/thumbs-up.ts';
import ThumbsUpFilled from '../icons/thumbs-up-filled.ts';
import { textDefaults } from '../../utils/translator.ts';
import './feedback.scss';

export interface FeedbackButtonsSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * `true` while the thumbs-up button's details panel is open, setting its `aria-expanded`.
     * @default false
     */
    isPositiveOpen?: boolean;
    /**
     * `true` while the thumbs-down button's details panel is open, setting its `aria-expanded`.
     * @default false
     */
    isNegativeOpen?: boolean;
    /**
     * `true` to show the thumbs-up button as selected.
     * @default false
     */
    isPositiveSelected?: boolean;
    /**
     * `true` to show the thumbs-down button as selected.
     * @default false
     */
    isNegativeSelected?: boolean;
    /**
     * `true` if the thumbs-up button has a details panel, so it gets `aria-expanded`.
     * @default false
     */
    hasPositiveDetails?: boolean;
    /**
     * `true` if the thumbs-down button has a details panel, so it gets `aria-expanded`.
     * @default false
     */
    hasNegativeDetails?: boolean;
    /**
     * `true` to disable the thumbs-up button.
     * @default false
     */
    isPositiveDisabled?: boolean;
    /**
     * `true` to disable the thumbs-down button.
     * @default false
     */
    isNegativeDisabled?: boolean;
    /**
     * The thumbs-up button's label.
     * @default 'Good response'
     */
    positiveLabel?: string;
    /**
     * The thumbs-down button's label.
     * @default 'Bad response'
     */
    negativeLabel?: string;
    /**
     * Starts the ids of the details panels, for the `aria-controls` of the
     * button that has one: `<panelId>-feedback-positive` and `-negative`.
     */
    panelId?: string;
    /** Called with `true` for the thumbs-up button, `false` for thumbs-down. */
    onClick?: (isPositive: boolean) => void;
  };
}

/**
 * Thumbs-up / thumbs-down pair used to collect quick feedback on a chat
 * response, each optionally wired to its own details panel (typically a
 * `Feedback`) via `aria-controls`.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-feedback-buttons`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/feedback).
 */
export default class FeedbackButtons extends Component<FeedbackButtonsSignature> {
  defaultText = textDefaults(this, 'ai-chat.feedback-buttons', {
    'negative-label': 'Bad response',
    'positive-label': 'Good response',
  });

  get positiveControls() {
    return this.args.panelId && this.args.hasPositiveDetails
      ? `${this.args.panelId}-feedback-positive`
      : undefined;
  }

  get negativeControls() {
    return this.args.panelId && this.args.hasNegativeDetails
      ? `${this.args.panelId}-feedback-negative`
      : undefined;
  }

  get positiveExpanded() {
    if (this.args.isPositiveDisabled || !this.args.hasPositiveDetails) {
      return undefined;
    }

    return this.args.isPositiveOpen ? 'true' : 'false';
  }

  get negativeExpanded() {
    if (this.args.isNegativeDisabled || !this.args.hasNegativeDetails) {
      return undefined;
    }

    return this.args.isNegativeOpen ? 'true' : 'false';
  }

  clickPositive = () => {
    this.args.onClick?.(true);
  };

  clickNegative = () => {
    this.args.onClick?.(false);
  };

  <template>
    <div class="cds-aichat-feedback-buttons" ...attributes>
      <Button
        @kind="ghost"
        @hasIconOnly={{true}}
        @iconDescription={{or
          @positiveLabel
          (this.defaultText "positive-label")
        }}
        @tooltipAlignment="start"
        @autoAlign={{true}}
        @size="sm"
        @disabled={{@isPositiveDisabled}}
        class="cds-aichat-feedback-buttons__positive"
        aria-pressed={{if @isPositiveSelected "true" undefined}}
        aria-expanded={{this.positiveExpanded}}
        aria-controls={{this.positiveControls}}
        {{on "click" this.clickPositive}}
      >
        {{#if @isPositiveSelected}}
          <ThumbsUpFilled @size="16" />
        {{else}}
          <ThumbsUp @size="16" />
        {{/if}}
      </Button>
      <Button
        @kind="ghost"
        @hasIconOnly={{true}}
        @iconDescription={{or
          @negativeLabel
          (this.defaultText "negative-label")
        }}
        @tooltipAlignment="start"
        @autoAlign={{true}}
        @size="sm"
        @disabled={{@isNegativeDisabled}}
        class="cds-aichat-feedback-buttons__negative"
        aria-pressed={{if @isNegativeSelected "true" undefined}}
        aria-expanded={{this.negativeExpanded}}
        aria-controls={{this.negativeControls}}
        {{on "click" this.clickNegative}}
      >
        {{#if @isNegativeSelected}}
          <ThumbsDownFilled @size="16" />
        {{else}}
          <ThumbsDown @size="16" />
        {{/if}}
      </Button>
    </div>
  </template>
}
