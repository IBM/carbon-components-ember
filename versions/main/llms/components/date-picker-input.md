# DatePicker/DatePickerInput

The text `<input>` rendered for each field of a `DatePicker`: one for a `single` or `simple` picker, two (start and end) for a `range` picker. Render it through the `DatePicker` block, which yields it already wired to the picker; pass `@value` to the `DatePicker`, not to the input.

```js
import { DatePickerInput } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@invalid` | `boolean` | `false` | Specify whether the control is currently invalid. |
| `@invalidText` | `string` |  | Provide the text that is displayed when the control is in an invalid state. |
| `@warn` | `boolean` | `false` | Specify whether the control is currently in warning state. |
| `@warnText` | `string` |  | Provide the text that is displayed when the control is in warning state. |
| `@helperText` | `string` |  | Provide text that is used alongside the control label for additional help. |
| `@readOnly` | `boolean` | `false` | Whether the control can be read and focused, but not changed. |
| `@labelText` | `string` |  | The label's text, shown with the control and read by assistive technology. |
| `@hideLabel` | `boolean` | `false` | Specify whether you want the label (`@labelText`, or a list box's `@titleText`) to be visually hidden. Assistive technology still reads it. |
| `@id` | `string` |  | The id of the `<input>`. Also used to associate the label with the field. Auto-generated when omitted. |
| `@size` | `"sm" \| "md" \| "lg"` | `'md'` | Specify the size of the field. |
| `@datePickerType` | `"single" \| "simple" \| "range"` |  | Set by the parent `DatePicker`. A `simple` picker renders no calendar icon unless it's fluid, invalid or warning. |
| `@disabled` | `boolean` | `false` | Specify whether or not the input should be disabled. |
| `@picker` | `DatePickerState` |  | Bound by the `DatePicker` that yields this input. |

## Blocks

- `<:decorator>`: **Experimental:** an AI label, or any other decorator, shown in the field. Yields an `AILabel` already set up for it.
  - yields `AILabel` (component)
- `<:labelText>`: The label, in place of `@labelText`, when it's more than plain text, such as one with a required marker.
- `<:invalidText>`: The text of the invalid state, in place of `@invalidText`, when it's more than plain text, such as one with a link.
- `<:warnText>`: The text of the warning state, in place of `@warnText`, when it's more than plain text, such as one with a link.
- `<:helperText>`: The helper text, in place of `@helperText`, when it's more than plain text, such as one with a link.

## Element

`...attributes` are applied to `HTMLInputElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { DatePicker } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);
const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <div class="date-picker-input-story__container">

    <DatePicker @datePickerType="single" as |Input|>
      <Input
        @labelText="Date Picker label"
        @hideLabel={{false}}
        placeholder="mm/dd/yyyy"
        @disabled={{false}}
        @invalid={{false}}
        @invalidText="A valid value is required"
        @warn={{false}}
        @warnText="Warning message that is really long can wrap to more lines"
        @helperText="Optional helper text"
        {{on "input" onInput}}
        {{on "click" onClick}}
      />
    </DatePicker>

  </div>
</template>
```
