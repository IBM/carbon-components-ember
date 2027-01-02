# SelectItem

`SelectItem` renders a native `<option>` element. Use the one a `Select` yields (`<Select as |SelectItem|>`), and group options with `SelectItemGroup`.

```js
import { SelectItem } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@value` (required) | `string \| number` |  | Specify the value of the `<SelectItem>` |
| `@text` (required) | `string` |  | Provide the contents of your `<SelectItem>` |
| `@disabled` | `boolean` | `false` | Specify whether the `<SelectItem>` should be disabled |
| `@select` | `Pick<Select, "optionsChanged">` |  | Bound by the `Select` or `TimePickerSelect` that yields this item. |

## Element

`...attributes` are applied to `HTMLOptionElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { Select } from 'carbon-components-ember/components';

<template>
  <Select as |SelectItem|>
    <SelectItem @value="option-1" @text="Option 1" />
    <SelectItem @value="option-2" @text="Option 2" />
    <SelectItem @value="option-3" @text="Option 3" />
  </Select>
</template>
```

### Disabled

```gts
import { Select } from 'carbon-components-ember/components';

<template>
  <Select as |SelectItem|>
    <SelectItem @value="option-1" @text="Option 1" />
    <SelectItem @value="option-2" @text="Option 2" @disabled={{true}} />
    <SelectItem @value="option-3" @text="Option 3" />
  </Select>
</template>
```

### Grouped With Select Item Group

Wrap SelectItems in `SelectItemGroup`s to group them.

```gts
import { Select, SelectItemGroup } from 'carbon-components-ember/components';

<template>
  <Select as |SelectItem|>
    <SelectItemGroup @label="Group 1">
      <SelectItem @value="option-1" @text="Option 1" />
      <SelectItem @value="option-2" @text="Option 2" />
    </SelectItemGroup>
    <SelectItemGroup @label="Group 2" @disabled={{true}}>
      <SelectItem @value="option-3" @text="Option 3" />
      <SelectItem @value="option-4" @text="Option 4" />
    </SelectItemGroup>
  </Select>
</template>
```
