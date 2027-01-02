# TimePicker

`TimePicker` renders a text `<input>` for entering a time, optionally paired with one or more `TimePickerSelect` components (e.g. for AM/PM and time zone) rendered next to it: the block yields one that takes `@disabled` and `@readOnly` from the picker.

Pass `@defaultValue` for an uncontrolled field, or `@value` and update it from `{{on "input"}}` to make the `<input>` fully controlled.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/time-picker.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/date-picker/usage#time-picker) | [Accessibility](https://www.carbondesignsystem.com/components/date-picker/accessibility)

```js
import { TimePicker } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@invalid` | `boolean` | `false` | Specify whether the control is currently invalid. |
| `@invalidText` | `string` |  | Provide the text that is displayed when the control is in an invalid state. |
| `@readOnly` | `boolean` | `false` | Whether the control can be read and focused, but not changed. |
| `@labelText` | `string` |  | The label's text, shown with the control and read by assistive technology. |
| `@hideLabel` | `boolean` | `false` | Specify whether you want the label (`@labelText`, or a list box's `@titleText`) to be visually hidden. Assistive technology still reads it. |
| `@className` | `string` |  | Classes for the wrapper, as Carbon React's `className`. `class` and the other attributes go on the `<input>`. |
| `@id` | `string` |  | Specify a custom `id` for the `<input>` |
| `@value` | `string` |  | The value. The field goes back to it unless your `input` listener updates it. |
| `@defaultValue` | `string` |  | Optionally provide the initial value of the `<input>` when uncontrolled |
| `@size` | `"sm" \| "md" \| "lg"` | `'md'` | Specify the size of the Time Picker |
| `@disabled` | `boolean` | `false` | Specify whether the `<input>` should be disabled |
| `@warning` | `boolean` | `false` | Specify a warning message |
| `@warningText` | `string` |  | Provide the text that is displayed when the control is in a warning state |
| `@light` | `boolean` | `false` | The `light` prop for `TimePicker` has been deprecated. It will be removed in v12. Use the `Layer` component instead. |
| `@inputClassName` | `string` |  | Specify an optional className to be applied to the `<input>` node |
| `@pickerClassName` | `string` |  | Specify an optional className to be applied to the container that wraps the `<input>` and select option(s) |

## Blocks

- `<:warningText>`: The text of the warning state, in place of `@warningText`, when it's more than plain text, such as one with a link.
- default block: Render `TimePickerSelect`s next to the `<input>` with the one it yields. As in Carbon React, it takes the picker's `@disabled` unless given its own, and is read-only while the picker is, unless it's disabled.
  - yields `TimePickerSelect` (component)
- `<:labelText>`: The label, in place of `@labelText`, when it's more than plain text, such as one with a required marker.
- `<:invalidText>`: The text of the invalid state, in place of `@invalidText`, when it's more than plain text, such as one with a link.

## Element

`...attributes` are applied to `HTMLInputElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`TimePicker` is a text input for a time, with the `TimePickerSelect`s it yields beside it, here for AM or PM and a time zone.

```gts
import { TimePicker } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <TimePicker
    @labelText="Select a time"
    @hideLabel={{false}}
    @disabled={{false}}
    @invalid={{false}}
    @warning={{false}}
    {{on "input" onInput}}
    as |TimePickerSelect|
  >
    <TimePickerSelect as |SelectItem|>
      <SelectItem @value="AM" @text="AM" />
      <SelectItem @value="PM" @text="PM" />
    </TimePickerSelect>
    <TimePickerSelect as |SelectItem|>
      <SelectItem @value="Time zone 1" @text="Time zone 1" />
      <SelectItem @value="Time zone 2" @text="Time zone 2" />
    </TimePickerSelect>
  </TimePicker>
</template>
```

### Controlled

Passing `@value` and updating it from `{{on "input"}}` makes the `<input>` fully controlled.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { TimePicker } from 'carbon-components-ember/components';

const args = {
  onInput: (...values: unknown[]) => console.log('onInput', ...values),
};

const state = trackedObject({ value: '11:00' });

const onInput = (event: Event) => {
  state.value = (event.target as HTMLInputElement).value;
  args.onInput(event);
};

<template>
  <TimePicker
    @labelText="Select a time"
    @value={{state.value}}
    {{on "input" onInput}}
  />
  <p>value: {{state.value}}</p>
</template>
```

### Sizes

`@size` accepts `sm`, `md` (the default), or `lg`.

```gts
import { TimePicker } from 'carbon-components-ember/components';

<template>
  <TimePicker @labelText="Small" @size="sm" />
  <br />
  <TimePicker @labelText="Medium" @size="md" />
  <br />
  <TimePicker @labelText="Large" @size="lg" />
</template>
```

### Invalid

```gts
import { TimePicker } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <TimePicker
    @labelText="Select a time"
    @hideLabel={{false}}
    @disabled={{false}}
    @invalid={{true}}
    @invalidText="Enter a valid time"
    @warning={{false}}
    {{on "input" onInput}}
    as |TimePickerSelect|
  >
    <TimePickerSelect as |SelectItem|>
      <SelectItem @value="AM" @text="AM" />
      <SelectItem @value="PM" @text="PM" />
    </TimePickerSelect>
    <TimePickerSelect as |SelectItem|>
      <SelectItem @value="Time zone 1" @text="Time zone 1" />
      <SelectItem @value="Time zone 2" @text="Time zone 2" />
    </TimePickerSelect>
  </TimePicker>
</template>
```

### Warning

```gts
import { TimePicker } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <TimePicker
    @labelText="Select a time"
    @hideLabel={{false}}
    @disabled={{false}}
    @invalid={{false}}
    @warning={{true}}
    @warningText="This value may cause issues"
    {{on "input" onInput}}
    as |TimePickerSelect|
  >
    <TimePickerSelect as |SelectItem|>
      <SelectItem @value="AM" @text="AM" />
      <SelectItem @value="PM" @text="PM" />
    </TimePickerSelect>
    <TimePickerSelect as |SelectItem|>
      <SelectItem @value="Time zone 1" @text="Time zone 1" />
      <SelectItem @value="Time zone 2" @text="Time zone 2" />
    </TimePickerSelect>
  </TimePicker>
</template>
```

### Disabled

```gts
import { TimePicker } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <TimePicker
    @labelText="Select a time"
    @hideLabel={{false}}
    @value="11:00"
    @disabled={{true}}
    @invalid={{false}}
    @warning={{false}}
    {{on "input" onInput}}
    as |TimePickerSelect|
  >
    <TimePickerSelect as |SelectItem|>
      <SelectItem @value="AM" @text="AM" />
      <SelectItem @value="PM" @text="PM" />
    </TimePickerSelect>
    <TimePickerSelect as |SelectItem|>
      <SelectItem @value="Time zone 1" @text="Time zone 1" />
      <SelectItem @value="Time zone 2" @text="Time zone 2" />
    </TimePickerSelect>
  </TimePicker>
</template>
```

### Read Only

```gts
import { TimePicker } from 'carbon-components-ember/components';

<template>
  <TimePicker
    @labelText="Select a time"
    @readOnly={{true}}
    @value="11:00"
    as |TimePickerSelect|
  >
    <TimePickerSelect aria-label="Period" as |SelectItem|>
      <SelectItem @value="AM" @text="AM" />
      <SelectItem @value="PM" @text="PM" />
    </TimePickerSelect>
  </TimePicker>
</template>
```

### Hidden Label

```gts
import { TimePicker } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <TimePicker
    @labelText="Select a time"
    @hideLabel={{true}}
    @disabled={{false}}
    @invalid={{false}}
    @warning={{false}}
    {{on "input" onInput}}
    as |TimePickerSelect|
  >
    <TimePickerSelect as |SelectItem|>
      <SelectItem @value="AM" @text="AM" />
      <SelectItem @value="PM" @text="PM" />
    </TimePickerSelect>
    <TimePickerSelect as |SelectItem|>
      <SelectItem @value="Time zone 1" @text="Time zone 1" />
      <SelectItem @value="Time zone 2" @text="Time zone 2" />
    </TimePickerSelect>
  </TimePicker>
</template>
```

### With Layer

The field takes its background from the layer it is on, so it stays visible inside nested layers.

```gts
import { Layer, TimePicker } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

const Story = <template>
  <TimePicker
    @labelText="Select a time"
    @hideLabel={{false}}
    @disabled={{false}}
    @invalid={{false}}
    @warning={{false}}
    {{on "input" onInput}}
    as |TimePickerSelect|
  >
    <TimePickerSelect as |SelectItem|>
      <SelectItem @value="AM" @text="AM" />
      <SelectItem @value="PM" @text="PM" />
    </TimePickerSelect>
    <TimePickerSelect as |SelectItem|>
      <SelectItem @value="Time zone 1" @text="Time zone 1" />
      <SelectItem @value="Time zone 2" @text="Time zone 2" />
    </TimePickerSelect>
  </TimePicker>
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
