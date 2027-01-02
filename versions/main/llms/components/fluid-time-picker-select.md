# Fluid Components/FluidTimePicker/FluidTimePickerSelect

A FluidSelect for beside a `FluidTimePicker`'s field, such as for AM and PM. The picker yields it already set up, so its `@disabled` and `@readOnly` reach it; on its own, it's a FluidSelect with fewer options. It yields `SelectItem` for the options.

```js
import { FluidTimePickerSelect } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@disabled` | `boolean` | `false` | Specify whether the control is disabled |
| `@id` | `string` |  | Specify a custom `id` for the `<select>` |
| `@readOnly` | `boolean` | `false` | Whether the control can be read and focused, but not changed. |
| `@labelText` | `string` | `'Select'` | The label's text, shown with the control and read by assistive technology.The field's label. |
| `@className` | `string` |  | Classes for the wrapper, after Carbon's `cds--select--fluid`. |
| `@defaultValue` | `string \| number` |  | Optionally provide the default value of the `<select>` |
| `@picker` | `FluidTimePicker` |  | Bound by the `FluidTimePicker` that yields this select. |

## Blocks

- default block
  - yields `SelectItem` (component)

## Element

`...attributes` are applied to `HTMLSelectElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { FluidTimePickerSelect } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="fluid-time-picker-select-story__container">
    <FluidTimePickerSelect
      @id="select-1"
      @disabled={{false}}
      @labelText="Clock"
      @readOnly={{false}}
      {{on "change" onChange}}
      as |SelectItem|
    >
      <SelectItem @value="am" @text="AM" />
      <SelectItem @value="pm" @text="PM" />
    </FluidTimePickerSelect>
  </div>
</template>
```
