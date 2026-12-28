import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';

import Feedback from '../../../src/components/ai-chat/feedback.gts';
import FeedbackButtons from '../../../src/components/ai-chat/feedback-buttons.gts';

import type { FeedbackDetails } from '../../../src/components/ai-chat/feedback.gts';

/** What the user thinks of an answer. */
export interface Rating extends Partial<FeedbackDetails> {
  isPositive: boolean;
}

export interface AnswerFeedbackSignature {
  Element: HTMLDivElement;
  Args: {
    /** Starts the id of the panel that asks for more. */
    id: string;
    /** What the user said, once they have. */
    rating?: Rating;
    onRate: (rating: Rating) => void;
  };
}

const PROBLEMS = [
  'Inaccurate',
  'Not relevant',
  'Too long',
  'Missing information',
];

// The panel opens below the answer, which can be out of sight.
const showWhen = modifier((panel: HTMLElement, [isOpen]: [boolean]) => {
  if (isOpen) {
    panel.scrollIntoView({ block: 'nearest' });
  }
});

/** Asks what the user thinks of an answer, and what's wrong with a bad one. */
export default class AnswerFeedback extends Component<AnswerFeedbackSignature> {
  @tracked asksWhy = false;

  get isGood() {
    return !this.asksWhy && this.args.rating?.isPositive === true;
  }

  get isBad() {
    return this.asksWhy || this.args.rating?.isPositive === false;
  }

  /** What the user said last time, to change it. */
  get initialValues() {
    const { rating } = this.args;

    return rating?.isPositive === false ? rating : null;
  }

  get panelId() {
    return `${this.args.id}-feedback-negative`;
  }

  rate = (isPositive: boolean) => {
    if (!isPositive) {
      this.asksWhy = !this.asksWhy;
    } else if (!this.isGood) {
      this.asksWhy = false;
      this.args.onRate({ isPositive });
    }
  };

  submit = (details: FeedbackDetails) => {
    this.args.onRate({ isPositive: false, ...details });
    this.close();
  };

  close = () => {
    this.asksWhy = false;
    // Back to the button that opened the panel.
    document
      .querySelector<HTMLElement>(`[aria-controls="${this.panelId}"]`)
      ?.focus();
  };

  <template>
    <div class="ai-chat-example__feedback" ...attributes>
      <FeedbackButtons
        @panelId={{@id}}
        @hasNegativeDetails={{true}}
        @isNegativeOpen={{this.asksWhy}}
        @isPositiveSelected={{this.isGood}}
        @isNegativeSelected={{this.isBad}}
        @onClick={{this.rate}}
      />
      <Feedback
        @id={{this.panelId}}
        @isOpen={{this.asksWhy}}
        @initialValues={{this.initialValues}}
        @title="What went wrong?"
        @categories={{PROBLEMS}}
        @showTextArea={{true}}
        @maxLength={{1000}}
        @onSubmit={{this.submit}}
        @onClose={{this.close}}
        {{showWhen this.asksWhy}}
      />
    </div>
  </template>
}
