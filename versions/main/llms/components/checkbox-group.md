# Checkbox/CheckboxGroup

A `<fieldset>` that groups `Checkbox`es under a legend (`@legendText`, with `@legendId` for the fieldset to be labelled by), with `@helperText`, or `@invalidText` and `@warnText` for `@invalid` and `@warn`. It yields a `Checkbox` already given the group's `@invalid`, `@readOnly`, `@warn` and `@disabled`; a `Checkbox` that is passed its own keeps it, except that a disabled group's fieldset disables them all. `@orientation` is `vertical` or `horizontal`. The `decorator` block yields an `AILabel` for the legend.

```js
import { CheckboxGroup } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@helperText` | `string` |  | Provide text that is used alongside the control label for additional help. |
| `@readOnly` | `boolean` | `false` | Whether the control can be read and focused, but not changed. |
| `@invalid` | `boolean` | `false` | Specify whether the control is currently invalid. |
| `@invalidText` | `string` |  | Provide the text that is displayed when the control is in an invalid state. |
| `@warn` | `boolean` | `false` | Specify whether the control is currently in warning state. |
| `@warnText` | `string` |  | Provide the text that is displayed when the control is in warning state. |
| `@disabled` | `boolean` |  | Specify whether the group, and so each checkbox in it, is disabled. |
| `@legendId` | `string` |  | The `id` of the fieldset's legend, which its `aria-labelledby` points at. |
| `@legendText` | `string` |  | Provide the text to be rendered inside of the fieldset legend. |
| `@orientation` | `"horizontal" \| "vertical"` | `'vertical'` | Provide the orientation for how the checkboxes should be displayed. |

## Blocks

- default block: The group's checkboxes. The yielded `Checkbox` gets the group's `@invalid`, `@readOnly`, `@warn` and `@disabled`; one it is given its own keeps it. A disabled group's fieldset disables its checkboxes whatever they are given.
  - yields `Checkbox` (component)
- `<:decorator>`: **Experimental:** an AI label, or any other decorator, shown after the legend. Yields an `AILabel` already set up for it.
  - yields `AILabel` (component)
- `<:legendText>`: The legend, in place of `@legendText`, when it's more than plain text, such as one with a required marker. An AI label goes in `<:decorator>`, where the group has one, so the group's name leaves it out.
- `<:invalidText>`: The text of the invalid state, in place of `@invalidText`, when it's more than plain text, such as one with a link.
- `<:warnText>`: The text of the warning state, in place of `@warnText`, when it's more than plain text, such as one with a link.
- `<:helperText>`: The helper text, in place of `@helperText`, when it's more than plain text, such as one with a link.

## Element

`...attributes` are applied to `HTMLFieldSetElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Invalid

```gts
import { CheckboxGroup } from 'carbon-components-ember/components';

<template>
  <CheckboxGroup
    @legendText="Group label"
    @orientation="vertical"
    @disabled={{false}}
    @helperText="Helper text goes here"
    @invalid={{true}}
    @invalidText="Invalid message goes here"
    @warn={{false}}
    @warnText="Warning message goes here"
    as |Checkbox|
  >
    <Checkbox @id="checkbox-label-1" @labelText="Checkbox label" />
    <Checkbox @id="checkbox-label-2" @labelText="Checkbox label" />
  </CheckboxGroup>
</template>
```
