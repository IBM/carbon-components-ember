# NumberInput

NumberInput allows the user to enter a number, and to increment/decrement the value using stepper buttons.

Pass `@defaultValue` for an uncontrolled input, or `@value` with `@onChange` to control it; `@onChange` receives the event and `{ value, direction }`, as in Carbon React.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/number-input.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/number-input/usage) | [Accessibility](https://www.carbondesignsystem.com/components/number-input/accessibility)

```js
import { NumberInput } from 'carbon-components-ember/components';
```

## Configurable start value with stepStartValue

In an empty input, the stepper buttons start from about zero. Where that makes no sense, set `@stepStartValue`: the current year for a year, for example. The input still starts empty, so a value in it when the form is submitted is one the user put there.

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@invalid` | `boolean` | `false` | Specify whether the control is currently invalid. |
| `@invalidText` | `string` |  | Provide the text that is displayed when the control is in an invalid state. |
| `@warn` | `boolean` | `false` | Specify whether the control is currently in warning state. |
| `@warnText` | `string` |  | Provide the text that is displayed when the control is in warning state. |
| `@helperText` | `string` |  | Provide text that is used alongside the control label for additional help. |
| `@readOnly` | `boolean` | `false` | Whether the control can be read and focused, but not changed. |
| `@hideLabel` | `boolean` | `false` | Specify whether you want the label (`@labelText`, or a list box's `@titleText`) to be visually hidden. Assistive technology still reads it. |
| `@className` | `string` |  | Classes for the wrapper, as Carbon React's `className`. `class` and the other attributes go on the `<input>`. |
| `@id` | `string` |  | The `id` of the `<input>`. Defaults to a generated one. |
| `@label` | `string` |  | The label's text. Use `@hideLabel` to hide it visually. |
| `@value` | `string \| number` |  | The value (controlled): the field goes back to it unless `@onChange` updates it. With `type="text"`, a string is parsed with `@locale` and `@formatOptions`, and an empty one is `NaN`. |
| `@defaultValue` | `string \| number` |  | The starting value of an uncontrolled input: 0, or `NaN` when `type="text"`. |
| `@type` | `"number" \| "text"` | `'number'` | **Experimental:** `'text'` parses and formats the value with `@locale` and `@formatOptions`, and `@onChange` is called on blur and on steps, not on each keystroke. Guide input with `inputmode` and your own `pattern`: it has none by default, as formatted text wouldn't match. |
| `@locale` | `string` |  | **Experimental:** a BCP 47 language tag for parsing and formatting with `type="text"`. Defaults to the app's locale (`carbon.i18n`), else `en-US`. Has no effect with `type="number"`. |
| `@formatOptions` | `NumberFormatOptions` |  | **Experimental:** `Intl.NumberFormat` options for parsing and formatting with `type="text"`. Has no effect with `type="number"`. |
| `@validate` | `(value: string, locale: string) => boolean \| undefined` |  | Checks the text with `type="text"`, before the other checks: `false` is invalid, and `true` or `undefined` leaves it to `@min`, `@max` and `@allowEmpty`. On blur, as in Carbon React, only `true` formats the text and calls `@onChange`. Pass `validateNumberSeparators` for the locale's separators. |
| `@min` | `number` |  | The smallest value; the decrement stepper stops at it, and a lower value is invalid. |
| `@max` | `number` |  | The largest value; the increment stepper stops at it, and a higher value is invalid. |
| `@step` | `number` | `1` | How much a stepper changes the value. |
| `@stepStartValue` | `number` | `0` | The value a step starts from when the input is empty. |
| `@allowEmpty` | `boolean` | `false` | `true` to let the field be empty, rather than invalid. `@onChange` then gets `''` when the user clears it, and `0` without this. With `type="text"`, it gets `NaN` either way. |
| `@disabled` | `boolean` | `false` | `true` to disable the input and its steppers. |
| `@hideSteppers` | `boolean` |  | `true` to hide the steppers. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs"` | `'md'` | The input's height. |
| `@light` | `boolean` |  | `true` to use the light version. |
| `@iconDescription` | `string` |  | The steppers' label, used only when their translation is empty, as in Carbon React. |
| `@translateWithId` | `(id: NumberInputTranslationId) => string \| undefined` |  | Returns the text for each message: the steppers' labels, or `undefined` for the app's translation (`carbon.i18n`), else Carbon's English. |
| `@onChange` | `(event: Event, state: NumberInputChange) => void` |  | Called on each change, as Carbon React's `onChange`: with the `input` event when typing, or the stepper's `click` event, and the new value and the direction it moved in. With `type="text"`, only on blur, after the text is parsed and formatted, and on a step. |
| `@onClick` | `(event: MouseEvent, state?: NumberInputChange \| undefined) => void` |  | Called when the input or a stepper is clicked. A stepper's click also passes the new value and the direction it moved in, as in Carbon React. |
| `@onBlur` | `(event: FocusEvent, value?: string \| number \| undefined) => void` |  | Called on blur, with the value: the parsed one when `type="text"`. |
| `@onStepperBlur` | `(event: FocusEvent) => void` |  | Called when a stepper button loses focus. |
| `@disableWheel` | `boolean` | `false` | Stops the mouse wheel changing the value while the input has focus. |

## Blocks

- `<:decorator>`: **Experimental:** an AI label, or any other decorator, shown in the field. Yields an `AILabel` already set up for it.
  - yields `AILabel` (component)
- `<:label>`: The label, in place of `@label`, when it's more than plain text, such as one with a required marker.
- `<:invalidText>`: The text of the invalid state, in place of `@invalidText`, when it's more than plain text, such as one with a link.
- `<:warnText>`: The text of the warning state, in place of `@warnText`, when it's more than plain text, such as one with a link.
- `<:helperText>`: The helper text, in place of `@helperText`, when it's more than plain text, such as one with a link.

## Element

`...attributes` are applied to `HTMLInputElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

A controlled input: the story keeps `@value` in tracked state and updates it from `@onChange`.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { NumberInput } from 'carbon-components-ember/components';

import type { NumberInputChange } from 'carbon-components-ember/components/number-input';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject<{ value?: number | string }>({
  value: 50,
});

const onChange = (event: Event, change: NumberInputChange) => {
  state.value = change.value;
  args.onChange?.(event, change);
};

<template>
  <NumberInput
    @label="NumberInput label"
    @helperText="Optional helper text."
    @min={{-100000000}}
    @max={{100000000}}
    @step={{1}}
    @disableWheel={{false}}
    @value={{state.value}}
    @onChange={{onChange}}
    inputmode="decimal"
  />
  <p class="number-input-story__value">value: {{state.value}}</p>
</template>
```

### Uncontrolled

```gts
import { NumberInput } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <NumberInput
    @label="Quantity"
    @helperText="Optional"
    @min={{-100000000}}
    @max={{100000000}}
    @step={{1}}
    @disableWheel={{false}}
    @onChange={{onChange}}
  />
</template>
```

### Small

```gts
import { NumberInput } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <NumberInput
    @label="Small"
    @helperText="Optional helper text."
    @min={{-100000000}}
    @max={{100000000}}
    @step={{1}}
    @disableWheel={{false}}
    @onChange={{onChange}}
    @size="sm"
  />
</template>
```

### Large

```gts
import { NumberInput } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <NumberInput
    @label="Large"
    @helperText="Optional helper text."
    @min={{-100000000}}
    @max={{100000000}}
    @step={{1}}
    @disableWheel={{false}}
    @onChange={{onChange}}
    @size="lg"
  />
</template>
```

### Min Max

```gts
import { NumberInput } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <NumberInput
    @label="Min/max"
    @helperText="Between 0 and 10"
    @min={{0}}
    @max={{10}}
    @step={{1}}
    @disableWheel={{false}}
    @onChange={{onChange}}
    @defaultValue={{5}}
  />
</template>
```

### Step

```gts
import { NumberInput } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <NumberInput
    @label="Step by 5"
    @helperText="Optional helper text."
    @min={{-100000000}}
    @max={{100000000}}
    @step={{5}}
    @disableWheel={{false}}
    @onChange={{onChange}}
    @defaultValue={{10}}
  />
</template>
```

### Without Steppers

```gts
import { NumberInput } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <NumberInput
    @label="Without steppers"
    @helperText="Optional helper text."
    @min={{-100000000}}
    @max={{100000000}}
    @step={{1}}
    @disableWheel={{false}}
    @onChange={{onChange}}
    @hideSteppers={{true}}
  />
</template>
```

### Invalid

A value outside `@min`..`@max` shows `@invalidText`, as does `@invalid={{true}}`.

```gts
import { NumberInput } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <NumberInput
    @label="Invalid"
    @helperText="Optional helper text."
    @min={{-100000000}}
    @max={{10}}
    @step={{1}}
    @disableWheel={{false}}
    @onChange={{onChange}}
    @defaultValue={{20}}
    @invalidText="Value must be 10 or less"
  />
</template>
```

### Warning

```gts
import { NumberInput } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <NumberInput
    @label="Warning"
    @helperText="Optional helper text."
    @min={{-100000000}}
    @max={{100000000}}
    @step={{1}}
    @disableWheel={{false}}
    @onChange={{onChange}}
    @warn={{true}}
    @warnText="This value may cause issues"
  />
</template>
```

### Disabled

```gts
import { NumberInput } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <NumberInput
    @label="Disabled"
    @helperText="Optional helper text."
    @min={{-100000000}}
    @max={{100000000}}
    @step={{1}}
    @disableWheel={{false}}
    @onChange={{onChange}}
    @disabled={{true}}
    @defaultValue={{42}}
  />
</template>
```

### Read Only

```gts
import { NumberInput } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <NumberInput
    @label="Read-only"
    @helperText="Optional helper text."
    @min={{-100000000}}
    @max={{100000000}}
    @step={{1}}
    @disableWheel={{false}}
    @onChange={{onChange}}
    @readOnly={{true}}
    @defaultValue={{42}}
  />
</template>
```

### With AI Label

The `decorator` block yields an `AILabel` already set up for the field, which gets the AI styling.

```gts
import { NumberInput } from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <NumberInput
    @label="NumberInput label"
    @defaultValue={{50}}
    @helperText="Optional helper text."
    @min={{-100000000}}
    @max={{100000000}}
    @step={{1}}
    @disableWheel={{false}}
    @invalidText="Number is not valid"
    @onChange={{onChange}}
    inputmode="decimal"
  >
    <:decorator as |AILabel|>
      <AILabel @align="bottom-end" as |label|>
        <ExplainedLabel @label={{label}} />
      </AILabel>
    </:decorator>
  </NumberInput>
</template>

// app/fixtures/ai-label.gts
import { Button } from 'carbon-components-ember/components';
import FolderOpen from 'carbon-components-ember/components/icons/folder-open';
import Folders from 'carbon-components-ember/components/icons/folders';
import View from 'carbon-components-ember/components/icons/view';

import type { TOC } from '@ember/component/template-only';
import type { AILabelSignature } from 'carbon-components-ember/components/ai-label';

export const AIExplanation: TOC<object> = <template>
  <div class="ai-label-explanation">
    <p class="secondary">AI Explained</p>
    <p class="heading">84%</p>
    <p class="secondary bold">Confidence score</p>
    <p class="secondary">
      Lorem ipsum dolor sit amet, di os consectetur adipiscing elit, sed do
      eiusmod tempor incididunt ut fsil labore et dolore magna aliqua.
    </p>
    <hr />
    <p class="secondary">Model type</p>
    <p class="bold">Foundation model</p>
  </div>
</template>;

export const ExplainedLabel: TOC<{
  Args: { label: AILabelSignature['Blocks']['default'][0] };
  Blocks: { default: [] };
}> = <template>
  <@label.Content>
    <AIExplanation />
    {{yield}}
    <@label.Actions>
      <Button @kind="ghost" @hasIconOnly={{true}} @iconDescription="View">
        <View />
      </Button>
      <Button
        @kind="ghost"
        @hasIconOnly={{true}}
        @iconDescription="Open Folder"
      >
        <FolderOpen />
      </Button>
      <Button @kind="ghost" @hasIconOnly={{true}} @iconDescription="Folders">
        <Folders />
      </Button>
      <Button>View details</Button>
    </@label.Actions>
  </@label.Content>
</template>;
```

### With Type Of Text

`@type="text"` parses what is typed and formats it with `@locale` and `@formatOptions` on blur, and when stepping with the arrow keys or the steppers. `@onChange` is called then, not on each keystroke.

```gts
import { NumberInput } from 'carbon-components-ember/components';

const formatOptions = {};
const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <NumberInput
    @label="NumberInput label"
    @helperText="Optional helper text."
    @defaultValue={{50}}
    @type="text"
    @locale="en-US"
    @formatOptions={{formatOptions}}
    @min={{-100000000}}
    @max={{100000000}}
    @step={{1}}
    @stepStartValue={{0}}
    @disableWheel={{false}}
    @invalidText="Number is not valid. Must be between -100000000 and 100000000"
    @onChange={{onChange}}
    inputmode="decimal"
  />
</template>
```

### With Type Of Text Controlled

A controlled `@type="text"` input: the story keeps `@value` as `NaN` to start, updates it from `@onChange`, and a button sets it to 50.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { NumberInput } from 'carbon-components-ember/components';

import type { NumberInputChange } from 'carbon-components-ember/components/number-input';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};
const formatOptions = {};
const onBlur = (...values: unknown[]) => console.log('onBlur', ...values);

const state = trackedObject<{ value: number | string }>({ value: NaN });

const onChange = (event: Event, change: NumberInputChange) => {
  state.value = change.value;
  args.onChange?.(event, change);
};

const setTo50 = () => {
  state.value = 50;
};

<template>
  <NumberInput
    @label="NumberInput label"
    @helperText="Optional helper text."
    @type="text"
    @locale="en-US"
    @formatOptions={{formatOptions}}
    @min={{-100000000}}
    @max={{100000000}}
    @step={{1}}
    @stepStartValue={{0}}
    @disableWheel={{false}}
    @invalidText="Number is not valid. Must be between -100000000 and 100000000"
    @value={{state.value}}
    @onChange={{onChange}}
    inputmode="decimal"
    @onBlur={{onBlur}}
  />
  <button type="button" {{on "click" setTo50}}>set to 50</button>
</template>
```

### With Type Of Custom Validation

`@validate` checks the text before `@min` and `@max`. `validateNumberSeparators`, from `carbon-components-ember/components/number-input`, rejects separators the `@locale` doesn't use.

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  NumberInput,
  validateNumberSeparators,
} from 'carbon-components-ember/components';

import type { NumberInputChange } from 'carbon-components-ember/components/number-input';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};
const formatOptions = {};

const state = trackedObject<{ value: number | string }>({ value: NaN });

const onChange = (event: Event, change: NumberInputChange) => {
  state.value = change.value;
  args.onChange?.(event, change);
};

const setTo1000 = () => {
  state.value = 1000;
};

<template>
  <NumberInput
    @label="NumberInput label"
    @helperText="Optional helper text."
    @type="text"
    @locale="en-US"
    @formatOptions={{formatOptions}}
    @validate={{validateNumberSeparators}}
    @min={{-100000000}}
    @max={{100000000}}
    @step={{1}}
    @stepStartValue={{0}}
    @disableWheel={{false}}
    @allowEmpty={{true}}
    @invalidText="Number is not valid. Must be between -100000000 and 100000000"
    @value={{state.value}}
    @onChange={{onChange}}
    inputmode="decimal"
  />
  <button type="button" {{on "click" setTo1000}}>set to 1000</button>
</template>
```

### Skeleton

`NumberInputSkeleton` stands in for the component while its content loads. Its own page has controls for its arguments.

```gts
import { NumberInputSkeleton } from 'carbon-components-ember/components';

<template><NumberInputSkeleton /></template>
```
