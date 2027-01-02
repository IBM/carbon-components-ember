# Feedback

`Feedback` renders a panel requesting free-text and/or categorized feedback on a chat response, typically opened from a `FeedbackButtons` thumbs-down click.

`@isReadonly` disables every control (categories, text area, disclaimer checkbox, submit) without hiding the panel. `@initialValues` seeds (and, on identity change, resets) the text area and selected categories.

```js
import { Feedback } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@isOpen` | `boolean` | `false` | Whether the feedback panel is expanded. |
| `@isReadonly` | `boolean` | `false` | Renders every control disabled/non-interactive without dimming the panel. |
| `@initialValues` | `FeedbackDetails` |  | Seeds (and, on identity change, resets) the text area and selected categories. |
| `@maxLength` | `number` |  | The most characters the text area takes. |
| `@title` | `string` | `'Provide additional feedback'` | The panel's title, which also names the text area. |
| `@body` | `string` | `'What do you think of this response?'` | Shown only when `@showBody` is `true`. |
| `@categories` | `string[]` |  | Toggle-able category chips. |
| `@disclaimer` | `string` |  | Rendered through `Markdown` below the categories/text area. |
| `@disclaimerCheckbox` | `string` |  | Label for a checkbox gating the submit button. When set, submit starts disabled until the checkbox is checked; when omitted, no checkbox renders and submit is enabled from the start (matching upstream). |
| `@placeholder` | `string` | `'Provide additional feedback...'` | The text shown while the text area is empty. |
| `@primaryLabel` | `string` | `'Submit'` | The submit button's text. |
| `@categoriesLabel` | `string` | `'Feedback categories'` | The accessible name of the group of `@categories`. |
| `@showTextArea` | `boolean` | `false` | `true` to show the text area for written feedback. |
| `@showBody` | `boolean` | `false` | `true` to show `@body` under the title. |
| `@id` | `string` |  | The id of the panel. Defaults to a generated one. |
| `@onSubmit` | `(details: FeedbackDetails) => void` |  | Called with the feedback details, the selected categories and the text, when the submit button is clicked. |
| `@onClose` | `() => void` |  | Called when the panel's close button is clicked. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { Feedback } from 'carbon-components-ember/ai-chat';

const onSubmit = (...values: unknown[]) => console.log('onSubmit', ...values);
const onClose = (...values: unknown[]) => console.log('onClose', ...values);

<template>
  <div class="ai-chat-feedback-story__container">
    <Feedback
      @isOpen={{true}}
      @isReadonly={{false}}
      @title="Additional feedback"
      @body="Why did you choose this rating?"
      @placeholder="Add a comment"
      @primaryLabel="Submit"
      @showTextArea={{true}}
      @showBody={{true}}
      @maxLength={{1000}}
      @onSubmit={{onSubmit}}
      @onClose={{onClose}}
    />
  </div>
</template>
```

### With Categories

```gts
import { Feedback } from 'carbon-components-ember/ai-chat';

const NEGATIVE_CATEGORIES = [
  'Inaccurate',
  'Unhelpful',
  'Inappropriate',
  'Not relevant',
  'Too verbose',
  'Missing information',
];

const onSubmit = (...values: unknown[]) => console.log('onSubmit', ...values);
const onClose = (...values: unknown[]) => console.log('onClose', ...values);

<template>
  <div class="ai-chat-feedback-story__container">
    <Feedback
      @isOpen={{true}}
      @isReadonly={{false}}
      @title="Additional feedback"
      @body="Why did you choose this rating?"
      @placeholder="Add a comment"
      @primaryLabel="Submit"
      @showTextArea={{true}}
      @showBody={{true}}
      @maxLength={{1000}}
      @onSubmit={{onSubmit}}
      @onClose={{onClose}}
      @categoriesLabel="Feedback categories"
      @categories={{NEGATIVE_CATEGORIES}}
    />
  </div>
</template>
```

### With Disclaimer

```gts
import { Feedback } from 'carbon-components-ember/ai-chat';

const POSITIVE_CATEGORIES = [
  'Accurate',
  'Helpful',
  'Well-formatted',
  'Clear explanation',
  'Comprehensive',
];

const onSubmit = (...values: unknown[]) => console.log('onSubmit', ...values);
const onClose = (...values: unknown[]) => console.log('onClose', ...values);

<template>
  <div class="ai-chat-feedback-story__container">
    <Feedback
      @isOpen={{true}}
      @isReadonly={{false}}
      @title="Additional feedback"
      @body="Why did you choose this rating?"
      @placeholder="Add a comment"
      @primaryLabel="Submit"
      @showTextArea={{true}}
      @showBody={{true}}
      @maxLength={{1000}}
      @onSubmit={{onSubmit}}
      @onClose={{onClose}}
      @categories={{POSITIVE_CATEGORIES}}
      @disclaimer="To better understand your feedback, a dedicated IBM team may review additional information (such as your prompt and the model output) to drive improvement of AI-powered features. Your content will not be used to train or enhance the AI model."
      @disclaimerCheckbox="I agree to IBM collecting information related to my feedback."
    />
  </div>
</template>
```

### Read Only

```gts
import { Feedback } from 'carbon-components-ember/ai-chat';

const NEGATIVE_CATEGORIES = [
  'Inaccurate',
  'Unhelpful',
  'Inappropriate',
  'Not relevant',
  'Too verbose',
  'Missing information',
];

const onSubmit = (...values: unknown[]) => console.log('onSubmit', ...values);
const onClose = (...values: unknown[]) => console.log('onClose', ...values);
const initialValues = {
  text: "The response was inaccurate and didn't address my question properly. It also included irrelevant information.",
  selectedCategories: ['Inaccurate', 'Not relevant'],
};

<template>
  <div class="ai-chat-feedback-story__container">
    <Feedback
      @isOpen={{true}}
      @isReadonly={{true}}
      @title="Additional feedback"
      @showTextArea={{true}}
      @showBody={{false}}
      @maxLength={{1000}}
      @onSubmit={{onSubmit}}
      @onClose={{onClose}}
      @categories={{NEGATIVE_CATEGORIES}}
      @initialValues={{initialValues}}
    />
  </div>
</template>
```
