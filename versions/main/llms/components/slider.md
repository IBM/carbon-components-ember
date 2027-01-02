# Slider

Sliders provide a visual indication of adjustable content, where the user can increase or decrease the value by moving the handle along a horizontal track.

Pass `@value` (and `@unstable_valueUpper` for a second handle). With `@onChange`, which receives `{ value, valueUpper }`, they stay in charge, so update them from it; without it, they only set where the handles start, until they change. The handles move with the pointer or the arrow keys (Shift multiplies the step by `@stepMultiplier`), and the text input(s) next to the track accept typed values.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/slider.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/slider/usage) | [Accessibility](https://www.carbondesignsystem.com/components/slider/accessibility)

```js
import { Slider } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@invalid` | `boolean` | `false` | Specify whether the control is currently invalid. |
| `@invalidText` | `string` |  | Provide the text that is displayed when the control is in an invalid state. |
| `@warn` | `boolean` | `false` | Specify whether the control is currently in warning state. |
| `@warnText` | `string` |  | Provide the text that is displayed when the control is in warning state. |
| `@readOnly` | `boolean` | `false` | Whether the control can be read and focused, but not changed. |
| `@labelText` | `string` |  | The label's text, shown with the control and read by assistive technology. |
| `@hideLabel` | `boolean` | `false` | Specify whether you want the label (`@labelText`, or a list box's `@titleText`) to be visually hidden. Assistive technology still reads it. |
| `@className` | `string` |  | Classes for the wrapper, as Carbon React's `className`. `class` and the other attributes go on the `.cds--slider` track, and the labels and inputs beside it follow a `dir` there. |
| `@ariaLabelInput` | `string` |  | Names the text input and, with two handles, the lower handle. |
| `@unstable_ariaLabelInputUpper` | `string` |  | Names the upper text input and handle, with two handles. |
| `@disabled` | `boolean` | `false` | Disables the slider. |
| `@formatLabel` | `(value: number, label?: string \| undefined) => string` |  | Formats the minimum and maximum labels, given the value and the label text, and the handle's `aria-valuetext` and tooltip, given the value alone. |
| `@hideTextInput` | `boolean` | `false` | `true` to hide the text inputs. A tooltip on each handle shows its value instead. |
| `@id` | `string` |  | The `id` that the slider's label and parts derive from. Auto-generated when omitted. |
| `@inputType` | `string` | `'number'` | The text inputs' `type`. `@hideTextInput` hides them whatever it is. |
| `@max` (required) | `number` |  | The highest value the slider takes. |
| `@maxLabel` | `string` |  | The label beside the maximum value. |
| `@min` (required) | `number` |  | The lowest value the slider takes. |
| `@minLabel` | `string` |  | The label beside the minimum value. |
| `@name` | `string` |  | The `name` of the text input; with two handles, of the lower one. |
| `@unstable_nameUpper` | `string` |  | The `name` of the upper text input, with two handles. |
| `@onBlur` | `(data: { value: string; handlePosition?: HandlePosition \| undefined; }) => void` |  | Called when a text input loses focus, with its text and, with two handles, which handle it is for. |
| `@onChange` | `(data: { value: number; valueUpper?: number \| undefined; }) => void` |  | Called when the value changes, with `value` and, with two handles, `valueUpper`. |
| `@onInputKeyUp` | `(event: KeyboardEvent) => void` |  | Called with the `keyup` event when a key is released in a text input. |
| `@onRelease` | `(data: { value: number; valueUpper?: number \| undefined; }) => void` |  | Called when a handle is released, with `value` and, with two handles, `valueUpper`. |
| `@required` | `boolean` |  | Whether the text input is required. |
| `@step` | `number` | `1` | How much the value moves by a step, by dragging or the arrow keys. |
| `@stepMultiplier` | `number` | `4` | How many steps Shift plus an arrow key moves the value. |
| `@translateWithId` | `(id: "carbon.slider.auto-correct-announcement", args?: { correctedValue?: string \| undefined; } \| undefined) => string \| undefined` |  | Returns the text for each message, what it says when it corrects a value typed in its input, or `undefined` for the app's translation (`carbon.i18n`), else Carbon's English. |
| `@value` (required) | `number` |  | The slider's value; with two handles, the lower one's. |
| `@unstable_valueUpper` | `number` |  | The upper value. Setting it gives the slider two handles, with `@value` as the lower. |

## Blocks

- `<:labelText>`: The label, in place of `@labelText`, when it's more than plain text, such as one with a required marker.
- `<:invalidText>`: The text of the invalid state, in place of `@invalidText`, when it's more than plain text, such as one with a link.
- `<:warnText>`: The text of the warning state, in place of `@warnText`, when it's more than plain text, such as one with a link.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`@step` sets how far dragging or an arrow key moves the value, here `5`. A typed value can fall between steps.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Slider } from 'carbon-components-ember/components';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject({
  value: 50,
  valueUpper: undefined,
});

const onChange = (data: { value: number; valueUpper?: number }) => {
  state.value = data.value;
  state.valueUpper = data.valueUpper;
  args.onChange?.(data);
};

<template>
  <Slider
    @labelText="Slider (must be an increment of 5)"
    @min={{0}}
    @max={{100}}
    @step={{5}}
    @stepMultiplier={{10}}
    @value={{state.value}}
    @unstable_valueUpper={{state.valueUpper}}
    @onChange={{onChange}}
  />
</template>
```

### Slider With Hidden Inputs

`@hideTextInput` hides the text input. A tooltip on the handle shows the value instead.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Slider } from 'carbon-components-ember/components';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject({
  value: 50,
  valueUpper: undefined,
});

const onChange = (data: { value: number; valueUpper?: number }) => {
  state.value = data.value;
  state.valueUpper = data.valueUpper;
  args.onChange?.(data);
};

<template>
  <Slider
    @labelText="Slider label"
    @min={{0}}
    @max={{100}}
    @step={{1}}
    @stepMultiplier={{10}}
    @hideTextInput={{true}}
    @invalidText="Invalid message goes here"
    @value={{state.value}}
    @unstable_valueUpper={{state.valueUpper}}
    @onChange={{onChange}}
  />
</template>
```

### Slider With Custom Value Label

`@formatLabel` formats the value shown next to the track (and the min/max labels).

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Slider } from 'carbon-components-ember/components';

const formatLabel = (value: number) => {
  if (value < 25) {
    return 'Low';
  }

  if (value > 75) {
    return 'High';
  }

  return 'Medium';
};

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject({
  value: 50,
  valueUpper: undefined,
});

const onChange = (data: { value: number; valueUpper?: number }) => {
  state.value = data.value;
  state.valueUpper = data.valueUpper;
  args.onChange?.(data);
};

<template>
  <Slider
    @labelText="Slider label with low/medium/high"
    @min={{0}}
    @max={{100}}
    @step={{1}}
    @stepMultiplier={{50}}
    @hideTextInput={{true}}
    @formatLabel={{formatLabel}}
    @value={{state.value}}
    @unstable_valueUpper={{state.valueUpper}}
    @onChange={{onChange}}
  />
</template>
```

### Controlled Slider

The value can be changed from outside the slider.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Slider } from 'carbon-components-ember/components';

const random = () => Math.round(Math.random() * 100);

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject({ value: 87 });

const onChange = (data: { value: number }) => {
  state.value = data.value;
  args.onChange?.(data);
};

const randomize = () => {
  state.value = random();
};

<template>
  <button type="button" {{on "click" randomize}}>randomize value</button>
  <Slider
    @labelText="Slider label"
    @min={{0}}
    @max={{100}}
    @value={{state.value}}
    @onChange={{onChange}}
  />
  <h1>{{state.value}}</h1>
</template>
```

### With Layer

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Layer, Slider } from 'carbon-components-ember/components';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject({
  value: 50,
  valueUpper: undefined,
});

const onChange = (data: { value: number; valueUpper?: number }) => {
  state.value = data.value;
  state.valueUpper = data.valueUpper;
  args.onChange?.(data);
};

const Story = <template>
  <Slider
    @labelText="Slider label"
    @min={{0}}
    @max={{100}}
    @step={{1}}
    @stepMultiplier={{10}}
    @value={{state.value}}
    @unstable_valueUpper={{state.valueUpper}}
    @onChange={{onChange}}
  />
</template>;

<template>
  <div class="decorators-story__padded">
    <Story />
  </div>
  <Layer @withBackground={{true}} class="decorators-story__padded">
    <Story />
    <Layer @withBackground={{true}} class="decorators-story__next-layer">
      <Story />
    </Layer>
  </Layer>
</template>
```

### Controlled Slider With Layer

`Slider` on the background and inside two nested `Layer`s.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Layer, Slider } from 'carbon-components-ember/components';

const random = () => Math.round(Math.random() * 100);

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject({ value: 87 });

const onChange = (data: { value: number }) => {
  state.value = data.value;
  args.onChange?.(data);
};

const randomize = () => {
  state.value = random();
};

const Story = <template>
  <button type="button" {{on "click" randomize}}>randomize value</button>
  <Slider
    @labelText="Slider label"
    @min={{0}}
    @max={{100}}
    @value={{state.value}}
    @onChange={{onChange}}
  />
  <h1>{{state.value}}</h1>
</template>;

<template>
  <div class="decorators-story__padded">
    <Story />
  </div>
  <Layer @withBackground={{true}} class="decorators-story__padded">
    <Story />
    <Layer @withBackground={{true}} class="decorators-story__next-layer">
      <Story />
    </Layer>
  </Layer>
</template>
```

### Two Handle Slider

Passing `@unstable_valueUpper` in addition to `@value` renders two handles, for a range. `@value` is the lower bound, and `@onChange` receives both as `value` and `valueUpper`.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Slider } from 'carbon-components-ember/components';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject({
  value: 10,
  valueUpper: 90,
});

const onChange = (data: { value: number; valueUpper?: number }) => {
  state.value = data.value;
  state.valueUpper = data.valueUpper;
  args.onChange?.(data);
};

<template>
  <Slider
    @labelText="Slider label"
    @ariaLabelInput="Lower bound"
    @unstable_ariaLabelInputUpper="Upper bound"
    @min={{0}}
    @max={{100}}
    @step={{1}}
    @stepMultiplier={{10}}
    @invalidText="Invalid message goes here"
    @value={{state.value}}
    @unstable_valueUpper={{state.valueUpper}}
    @onChange={{onChange}}
  />
</template>
```

### Two Handle Slider With Hidden Inputs

A two-handle slider with `@hideTextInput`, whose handles each show their value in a tooltip.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Slider } from 'carbon-components-ember/components';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject({
  value: 10,
  valueUpper: 90,
});

const onChange = (data: { value: number; valueUpper?: number }) => {
  state.value = data.value;
  state.valueUpper = data.valueUpper;
  args.onChange?.(data);
};

<template>
  <Slider
    @labelText="Slider label"
    @ariaLabelInput="Lower bound"
    @unstable_ariaLabelInputUpper="Upper bound"
    @min={{0}}
    @max={{100}}
    @step={{1}}
    @stepMultiplier={{10}}
    @hideTextInput={{true}}
    @invalidText="Invalid message goes here"
    @value={{state.value}}
    @unstable_valueUpper={{state.valueUpper}}
    @onChange={{onChange}}
  />
</template>
```

### Disabled

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Slider } from 'carbon-components-ember/components';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject({
  value: 50,
  valueUpper: undefined,
});

const onChange = (data: { value: number; valueUpper?: number }) => {
  state.value = data.value;
  state.valueUpper = data.valueUpper;
  args.onChange?.(data);
};

<template>
  <Slider
    @labelText="Disabled"
    @min={{0}}
    @max={{100}}
    @step={{1}}
    @stepMultiplier={{10}}
    @disabled={{true}}
    @value={{state.value}}
    @unstable_valueUpper={{state.valueUpper}}
    @onChange={{onChange}}
  />
</template>
```

### Invalid

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Slider } from 'carbon-components-ember/components';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject({
  value: 50,
  valueUpper: undefined,
});

const onChange = (data: { value: number; valueUpper?: number }) => {
  state.value = data.value;
  state.valueUpper = data.valueUpper;
  args.onChange?.(data);
};

<template>
  <Slider
    @labelText="Invalid"
    @min={{0}}
    @max={{100}}
    @step={{1}}
    @stepMultiplier={{10}}
    @invalid={{true}}
    @invalidText="Invalid message goes here"
    @value={{state.value}}
    @unstable_valueUpper={{state.valueUpper}}
    @onChange={{onChange}}
  />
</template>
```

### Warning

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Slider } from 'carbon-components-ember/components';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject({
  value: 50,
  valueUpper: undefined,
});

const onChange = (data: { value: number; valueUpper?: number }) => {
  state.value = data.value;
  state.valueUpper = data.valueUpper;
  args.onChange?.(data);
};

<template>
  <Slider
    @labelText="Warning"
    @min={{0}}
    @max={{100}}
    @step={{1}}
    @stepMultiplier={{10}}
    @warn={{true}}
    @warnText="Warning message goes here"
    @value={{state.value}}
    @unstable_valueUpper={{state.valueUpper}}
    @onChange={{onChange}}
  />
</template>
```

### Skeleton

`SliderSkeleton` stands in for the slider while its content loads.

```gts
import { SliderSkeleton } from 'carbon-components-ember/components';

<template><SliderSkeleton /></template>
```

### Two Handle Skeleton

`SliderSkeleton` with `@twoHandles` stands in for a two-handle slider.

```gts
import { SliderSkeleton } from 'carbon-components-ember/components';

<template><SliderSkeleton @twoHandles={{true}} /></template>
```
