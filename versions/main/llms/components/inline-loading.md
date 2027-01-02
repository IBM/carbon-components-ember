# InlineLoading

Shows that something is in progress, finished or failed, in place of the control that started it. `@status` is `inactive`, `active` (the default), `finished` or `error`; `@description` is the text next to the icon, and `@iconDescription` labels the icon. `@onSuccess` runs `@successDelay` milliseconds (1500 by default) after the status becomes `finished`, which is the moment to swap the original control back in.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/inline-loading.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/inline-loading/usage) | [Accessibility](https://www.carbondesignsystem.com/components/inline-loading/accessibility)

```js
import { InlineLoading } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@status` | `"inactive" \| "active" \| "finished" \| "error"` | `'active'` | The loading status. |
| `@description` | `string` |  | Text shown next to the icon. |
| `@iconDescription` | `string` |  | Labels the icon. Defaults to "loading", or to the status when it's finished or an error. |
| `@onSuccess` | `() => void` |  | Called `@successDelay` milliseconds after `@status` becomes `"finished"`. |
| `@successDelay` | `number` | `1500` | How long to wait before calling `@onSuccess`, in milliseconds. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Ux Example

`InlineLoading` next to a Cancel and a Submit button, as it would show while a form submits. `@status` is `active` while submitting and `finished` after, and `@onSuccess` is called once the finished state has been shown.

```gts
import { tracked } from '@glimmer/tracking';
import { task, timeout } from 'ember-concurrency';
import { ButtonSet, InlineLoading } from 'carbon-components-ember/components';

const SUBMIT_MS = 2000;

// A task that submits, then shows the result until InlineLoading calls
// @onSuccess. `drop: true` ignores clicks while it runs.
class Submission {
  @tracked success = false;

  submit = task({ drop: true }, async () => {
    await timeout(SUBMIT_MS);
    this.success = true;
  });

  reset = () => {
    this.success = false;
  };
}

const submission = new Submission();

<template>
  <ButtonSet class="inline-loading-story__btn-set" as |SetButton|>
    <SetButton
      @kind="secondary"
      @disabled={{or submission.submit.isRunning submission.success}}
    >Cancel</SetButton>
    {{#if (or submission.submit.isRunning submission.success)}}
      <InlineLoading
        class="inline-loading-story__status"
        @status={{if submission.success "finished" "active"}}
        @description={{if submission.success "Submitted!" "Submitting..."}}
        @onSuccess={{submission.reset}}
      />
    {{else}}
      <SetButton {{on "click" submission.submit.perform}}>Submit</SetButton>
    {{/if}}
  </ButtonSet>
</template>
```

### Default

`@status` sets the state (`active`, `inactive`, `finished` or `error`), and `@description` the text beside the icon.

```gts
import { InlineLoading } from 'carbon-components-ember/components';

const onSuccess = (...values: unknown[]) => console.log('onSuccess', ...values);

<template>
  <InlineLoading
    @description="Loading"
    @iconDescription="Loading data..."
    @status="active"
    @onSuccess={{onSuccess}}
  />
</template>
```

### Without ember-concurrency

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Button, InlineLoading } from 'carbon-components-ember/components';

const SUBMIT_MS = 2000;

const state = trackedObject({ submitting: false, success: false });

const submit = async () => {
  state.submitting = true;

  try {
    await new Promise((resolve) => setTimeout(resolve, SUBMIT_MS));
    state.success = true;
  } finally {
    state.submitting = false;
  }
};

const reset = () => {
  state.success = false;
};

<template>
  {{#if (or state.submitting state.success)}}
    <InlineLoading
      @status={{if state.success "finished" "active"}}
      @description={{if state.success "Submitted!" "Submitting..."}}
      @onSuccess={{reset}}
    />
  {{else}}
    <Button {{on "click" submit}}>Submit</Button>
  {{/if}}
</template>
```
