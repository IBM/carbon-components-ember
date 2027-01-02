# TimePicker/TimePickerSelect

A compact native `<select>` rendered next to the `TimePicker` field, e.g. for AM/PM or a time zone. Render it with the one `TimePicker` yields (`<TimePicker as |TimePickerSelect|>`), which takes the picker's `@disabled` and `@readOnly`, fill it with the `SelectItem` it yields, and name it with `aria-label` (it defaults to "open list of options"). Pass `@defaultValue` for an uncontrolled select, or `@value` to control it: the select goes back to it after a change that isn't passed back.

```js
import { TimePickerSelect } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@className` | `string` |  | Classes for the wrapper, as Carbon React's `className`. `class` and the other attributes go on the `<select>`. |
| `@id` | `string` |  | Specify a custom `id` for the `<select>` |
| `@disabled` | `boolean` | `false` | Specify whether the control is disabled |
| `@readOnly` | `boolean` |  | Specify whether the `<select>` is read-only. One a read-only `TimePicker` yields always is, unless it's disabled. |
| `@value` | `string` |  | Specify the value of the `<select>` |
| `@defaultValue` | `string` |  | Optionally provide the default value of the `<select>` |
| `@picker` | `TimePicker` |  | Bound by the `TimePicker` that yields this select. |

## Blocks

- default block: Yields `SelectItem` for the options. With it, `@value` selects one that renders later too, where it can't see a plain `<option>` do so.
  - yields `SelectItem` (component)

## Element

`...attributes` are applied to `HTMLSelectElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { TimePicker } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <TimePicker @labelText="Select a time" as |TimePickerSelect|>
    <TimePickerSelect
      @defaultValue="PM"
      @disabled={{false}}
      @readOnly={{false}}
      aria-label="Period"
      {{on "change" onChange}}
      as |SelectItem|
    >
      <SelectItem @value="AM" @text="AM" />
      <SelectItem @value="PM" @text="PM" />
    </TimePickerSelect>
    <TimePickerSelect aria-label="Time zone" as |SelectItem|>
      <SelectItem @value="Time zone 1" @text="Time zone 1" />
      <SelectItem @value="Time zone 2" @text="Time zone 2" />
    </TimePickerSelect>
  </TimePicker>
</template>
```
