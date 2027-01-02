# SelectItemGroup

`SelectItemGroup` renders a native `<optgroup>` element, which groups related `SelectItem`s inside a `Select`.

```js
import { SelectItemGroup } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@label` (required) | `string` |  | Specify the label to be displayed |
| `@disabled` | `boolean` | `false` | Specify whether the SelectItemGroup should be disabled |

## Blocks

- default block

## Element

`...attributes` are applied to `HTMLOptGroupElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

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

### Disabled

```gts
import { Select, SelectItemGroup } from 'carbon-components-ember/components';

<template>
  <Select as |SelectItem|>
    <SelectItemGroup @label="Group 1" @disabled={{true}}>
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
