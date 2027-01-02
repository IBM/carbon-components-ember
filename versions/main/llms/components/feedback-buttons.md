# Feedback/Buttons

`FeedbackButtons` renders a thumbs-up / thumbs-down pair used to collect quick feedback on a chat response, each optionally wired to its own details panel (typically a `Feedback`) via `aria-controls` (`@panelId` + `-feedback-positive`/`-feedback-negative`).

```js
import { FeedbackButtons } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@isPositiveOpen` | `boolean` | `false` | `true` while the thumbs-up button's details panel is open, setting its `aria-expanded`. |
| `@isNegativeOpen` | `boolean` | `false` | `true` while the thumbs-down button's details panel is open, setting its `aria-expanded`. |
| `@isPositiveSelected` | `boolean` | `false` | `true` to show the thumbs-up button as selected. |
| `@isNegativeSelected` | `boolean` | `false` | `true` to show the thumbs-down button as selected. |
| `@hasPositiveDetails` | `boolean` | `false` | `true` if the thumbs-up button has a details panel, so it gets `aria-expanded`. |
| `@hasNegativeDetails` | `boolean` | `false` | `true` if the thumbs-down button has a details panel, so it gets `aria-expanded`. |
| `@isPositiveDisabled` | `boolean` | `false` | `true` to disable the thumbs-up button. |
| `@isNegativeDisabled` | `boolean` | `false` | `true` to disable the thumbs-down button. |
| `@positiveLabel` | `string` | `'Good response'` | The thumbs-up button's label. |
| `@negativeLabel` | `string` | `'Bad response'` | The thumbs-down button's label. |
| `@panelId` | `string` |  | Starts the ids of the details panels, for the `aria-controls` of the button that has one: `<panelId>-feedback-positive` and `-negative`. |
| `@onClick` | `(isPositive: boolean) => void` |  | Called with `true` for the thumbs-up button, `false` for thumbs-down. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { FeedbackButtons } from 'carbon-components-ember/ai-chat';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <div class="ai-chat-feedback-buttons-story__padded">
    <p class="ai-chat-feedback-buttons-story__text">
      Click the buttons to provide feedback on this message.
    </p>
    <FeedbackButtons
      @isPositiveSelected={{false}}
      @isNegativeSelected={{false}}
      @isPositiveDisabled={{false}}
      @isNegativeDisabled={{false}}
      @positiveLabel="I like this response"
      @negativeLabel="I dislike this response"
      @onClick={{onClick}}
    />
  </div>
</template>
```

### With Details Panel

```gts
import { tracked } from '@glimmer/tracking';
import { Feedback, FeedbackButtons } from 'carbon-components-ember/ai-chat';

import type { FeedbackDetails } from 'carbon-components-ember/components/ai-chat/feedback';

const POSITIVE_CATEGORIES = [
  'Accurate',
  'Helpful',
  'Clear explanation',
  'Comprehensive',
];

const NEGATIVE_CATEGORIES = [
  'Inaccurate',
  'Unhelpful',
  'Inappropriate',
  'Too verbose',
];

type Submission = {
  isPositive: boolean;
  text: string;
  selectedCategories: string[];
};

class FeedbackDemoState {
  @tracked submitted = false;
  @tracked positiveSelected = false;
  @tracked negativeSelected = false;
  @tracked positiveOpen = false;
  @tracked negativeOpen = false;
  @tracked lastSubmission: Submission | null = null;

  hasPositiveDetails: boolean;
  hasNegativeDetails: boolean;
  onClick?: (isPositive: boolean) => void;

  constructor(
    hasPositiveDetails: boolean,
    hasNegativeDetails: boolean,
    onClick?: (isPositive: boolean) => void,
  ) {
    this.hasPositiveDetails = hasPositiveDetails;
    this.hasNegativeDetails = hasNegativeDetails;
    this.onClick = onClick;
  }

  get positiveDisabled() {
    return this.negativeSelected || this.submitted;
  }

  get negativeDisabled() {
    return this.positiveSelected || this.submitted;
  }

  get positiveInitialValues() {
    return this.initialValuesFor(true);
  }

  get negativeInitialValues() {
    return this.initialValuesFor(false);
  }

  initialValuesFor(isPositive: boolean): FeedbackDetails | null {
    const last = this.lastSubmission;

    if (last && last.isPositive === isPositive) {
      return { text: last.text, selectedCategories: last.selectedCategories };
    }

    return null;
  }

  toggle = (isPositive: boolean) => {
    this.onClick?.(isPositive);

    if (this.submitted) {
      return;
    }

    const currentlySelected = isPositive
      ? this.positiveSelected
      : this.negativeSelected;
    const toggleToSelected = !currentlySelected;
    const hasDetails = isPositive
      ? this.hasPositiveDetails
      : this.hasNegativeDetails;
    const openDetails = hasDetails && toggleToSelected;

    if (toggleToSelected && !hasDetails) {
      this.record(isPositive, { text: '', selectedCategories: [] });
    } else {
      this.positiveOpen = openDetails && isPositive;
      this.negativeOpen = openDetails && !isPositive;
    }

    if (!toggleToSelected) {
      this.positiveOpen = false;
      this.negativeOpen = false;
    }

    this.positiveSelected = isPositive ? toggleToSelected : false;
    this.negativeSelected = isPositive ? false : toggleToSelected;
  };

  closePositive = () => this.close(true);
  closeNegative = () => this.close(false);

  close(isPositive: boolean) {
    if (this.submitted) {
      return;
    }

    if (isPositive) {
      this.positiveSelected = false;
      this.positiveOpen = false;
    } else {
      this.negativeSelected = false;
      this.negativeOpen = false;
    }
  }

  submitPositive = (details: FeedbackDetails) => this.submit(true, details);
  submitNegative = (details: FeedbackDetails) => this.submit(false, details);

  submit(isPositive: boolean, details: FeedbackDetails) {
    this.record(isPositive, details);
    this.positiveOpen = false;
    this.negativeOpen = false;
  }

  record(isPositive: boolean, details: FeedbackDetails) {
    this.submitted = true;
    this.positiveSelected = isPositive;
    this.negativeSelected = !isPositive;
    this.lastSubmission = {
      isPositive,
      text: details.text ?? '',
      selectedCategories: details.selectedCategories ?? [],
    };
  }
}

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

const state = new FeedbackDemoState(true, true, onClick);
const panelId = 'feedback-panel-example';
const positivePanelId = `${panelId}-feedback-positive`;
const negativePanelId = `${panelId}-feedback-negative`;

<template>
  <div class="ai-chat-feedback-buttons-story__padded">
    <p class="ai-chat-feedback-buttons-story__text">
      Both buttons open details panels for collecting more information. Try
      clicking the thumbs up or thumbs down buttons to provide feedback.
    </p>
    <FeedbackButtons
      @hasPositiveDetails={{true}}
      @hasNegativeDetails={{true}}
      @isPositiveOpen={{state.positiveOpen}}
      @isNegativeOpen={{state.negativeOpen}}
      @isPositiveSelected={{state.positiveSelected}}
      @isNegativeSelected={{state.negativeSelected}}
      @isPositiveDisabled={{state.positiveDisabled}}
      @isNegativeDisabled={{state.negativeDisabled}}
      @positiveLabel="I like this response"
      @negativeLabel="I dislike this response"
      @panelId={{panelId}}
      @onClick={{state.toggle}}
    />
    <div class="ai-chat-feedback-buttons-story__details">
      <Feedback
        @id={{positivePanelId}}
        @isOpen={{state.positiveOpen}}
        @isReadonly={{state.submitted}}
        @categories={{POSITIVE_CATEGORIES}}
        @initialValues={{state.positiveInitialValues}}
        @title="Additional feedback"
        @body="Why did you choose this rating?"
        @placeholder="Add a comment"
        @primaryLabel="Submit"
        @showBody={{true}}
        @showTextArea={{true}}
        @onClose={{state.closePositive}}
        @onSubmit={{state.submitPositive}}
      />

      <Feedback
        @id={{negativePanelId}}
        @isOpen={{state.negativeOpen}}
        @isReadonly={{state.submitted}}
        @categories={{NEGATIVE_CATEGORIES}}
        @initialValues={{state.negativeInitialValues}}
        @title="Additional feedback"
        @body="Why did you choose this rating?"
        @placeholder="Add a comment"
        @primaryLabel="Submit"
        @showBody={{true}}
        @showTextArea={{true}}
        @onClose={{state.closeNegative}}
        @onSubmit={{state.submitNegative}}
      />
    </div>
    {{#if state.lastSubmission}}
      <p class="feedback-demo-note ai-chat-feedback-buttons-story__hint">
        Last submission:
        <strong>
          {{if state.lastSubmission.isPositive "Positive" "Negative"}}
        </strong>
        {{#if state.lastSubmission.text}}
          —
          {{state.lastSubmission.text}}
        {{/if}}
      </p>
    {{/if}}
  </div>
</template>
```
