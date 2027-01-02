# Fluid Components/FluidTimePicker

FluidTimePicker is a time field in the fluid style, with the `FluidTimePickerSelect`s it yields beside it, such as for AM and PM or the time zone. Its invalid or warning text shows once, under them all, and its `@disabled` and `@readOnly` reach its selects. With one select, the fields share the width equally.

Attributes go to the `<input>` of the field, so `{{on "input"}}` hears its `input` events; each select takes its own `{{on "change"}}`.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/fluid-time-picker.gts)

```js
import { FluidTimePicker } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@disabled` | `boolean` |  | `true` to disable the input. |
| `@id` | `string` |  | The `id` of the `<input>`. Defaults to a generated one. |
| `@readOnly` | `boolean` | `false` | Whether the control can be read and focused, but not changed. |
| `@invalid` | `boolean` | `false` | Specify whether the control is currently invalid. |
| `@invalidText` | `string` |  | Provide the text that is displayed when the control is in an invalid state. |
| `@warn` | `boolean` | `false` | Specify whether the control is currently in warning state. |
| `@warnText` | `string` |  | Provide the text that is displayed when the control is in warning state. |
| `@labelText` | `string` |  | The label's text, shown with the control and read by assistive technology. |
| `@translateWithId` | `(id: TextInputTranslationId, args?: CounterTranslationArgs \| undefined) => string \| undefined` |  | Returns the text for each message: what the counter announces, or `undefined` for the app's translation (`carbon.i18n`), else Carbon's English. |
| `@value` | `string` |  | The value. The field goes back to it unless your `input` listener updates it. |
| `@defaultValue` | `string` |  | The initial value, when it isn't controlled by `@value`. |
| `@enableCounter` | `boolean` |  | Shows the count against `@maxCount`, and stops typing at it. Not with `@isPassword`. |
| `@maxCount` | `number` |  | The most characters, announced as the value nears it. Not with `@isPassword`. |
| `@isPassword` | `boolean` |  | `true` to render a password input, with its show and hide toggle. |
| `@className` | `string` |  | Classes for the picker's wrapper, as Carbon React's `className`. |

## Blocks

- default block: Render `FluidTimePickerSelect`s beside the field with the one it yields. As in Carbon React, they're disabled while the picker is, and read-only while it is.
  - yields `FluidTimePickerSelect` (component)
- `<:labelText>`: The field's label, in place of `@labelText`, as FluidTextInput's.

## Element

`...attributes` are applied to `HTMLInputElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Skeleton

`FluidTimePickerSkeleton` stands in for the component while its content loads. `@isOnlyTwo` renders the variant with two inputs.

```gts
import { FluidTimePickerSkeleton } from 'carbon-components-ember/components';

<template>
  <div class="fluid-time-picker-story__skeletons">
    <FluidTimePickerSkeleton />
    <FluidTimePickerSkeleton @isOnlyTwo={{true}} />
  </div>
</template>
```

### Default

`FluidTimePicker` yields `FluidTimePickerSelect` for each select beside the time field, so a picker can have one or two. The label sits inside the field.

```gts
import { FluidTimePicker, Toggletip } from 'carbon-components-ember/components';
import Information from 'carbon-components-ember/components/icons/information';

const ClockToggletip = <template>
  <Toggletip @align="top-start" as |t|>
    <t.Button @label="Show information">
      <Information />
    </t.Button>
    <t.Content>
      <p>Additional field information here.</p>
    </t.Content>
  </Toggletip>
</template>;

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="fluid-time-picker-story__pickers">
    <div class="fluid-time-picker-story__picker">
      <FluidTimePicker
        @id="time-picker-1"
        @className="test-class"
        @disabled={{false}}
        @invalid={{false}}
        @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
        @labelText="Time"
        placeholder="hh:mm"
        @readOnly={{false}}
        @warn={{false}}
        @warnText="Warning message that is really long can wrap to more lines but should not be excessively long."
        {{on "input" onInput}}
        as |FluidTimePickerSelect|
      >
        <FluidTimePickerSelect
          @id="select-1"
          @labelText="Clock"
          as |SelectItem|
        >
          <SelectItem @value="am" @text="AM" />
          <SelectItem @value="pm" @text="PM" />
        </FluidTimePickerSelect>
        <FluidTimePickerSelect
          @id="select-2"
          @labelText="Timezone"
          as |SelectItem|
        >
          <SelectItem @value="et" @text="Eastern Time (ET)" />
          <SelectItem @value="ct" @text="Central Time (CT)" />
          <SelectItem @value="mt" @text="Mountain Time (MT)" />
          <SelectItem @value="pt" @text="Pacific Time (PT)" />
        </FluidTimePickerSelect>
      </FluidTimePicker>
      <span
        class="fluid-time-picker-story__toggletip fluid-time-picker-story__toggletip--three-inputs"
      ><ClockToggletip /></span>
    </div>
    <div class="fluid-time-picker-story__picker">
      <FluidTimePicker
        @id="time-picker-2"
        @className="test-class"
        @disabled={{false}}
        @invalid={{false}}
        @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
        @labelText="Time"
        placeholder="hh:mm"
        @readOnly={{false}}
        @warn={{false}}
        @warnText="Warning message that is really long can wrap to more lines but should not be excessively long."
        {{on "input" onInput}}
        as |FluidTimePickerSelect|
      >
        <FluidTimePickerSelect
          @id="select-3"
          @labelText="Clock"
          as |SelectItem|
        >
          <SelectItem @value="am" @text="AM" />
          <SelectItem @value="pm" @text="PM" />
        </FluidTimePickerSelect>
      </FluidTimePicker>
      <span
        class="fluid-time-picker-story__toggletip fluid-time-picker-story__toggletip--two-inputs"
      ><ClockToggletip /></span>
    </div>
  </div>
</template>
```
