# RadioButton/RadioButtonGroup

A `<fieldset>` that groups mutually exclusive `RadioButton`s, with `@helperText`, `@invalidText` or `@warnText` below it. It yields a `RadioButton` already wired to the group: the group owns the shared `name`, the selection (`@defaultSelected`, or `@valueSelected` to control it) and reports changes through `@onChange`; a `@readOnly` group keeps its selection. The legend is `@legendText`, or the `legendText` block for richer content. `@className` goes on the form item around the fieldset, and `class` and other attributes on the fieldset. See `RadioButton` for the buttons themselves.

```js
import { RadioButtonGroup } from 'carbon-components-ember/components';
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
| `@className` | `string` |  | Classes for the outer `<div>`, as Carbon React's `className`. `class` and the other attributes go on the `<fieldset>`. |
| `@orientation` | `"horizontal" \| "vertical"` | `'horizontal'` | Whether the buttons are in a row or a column. |
| `@labelPosition` | `"left" \| "right"` | `'right'` | The side of its button each label is on. |
| `@legendText` | `string` |  | The legend's text. |
| `@name` | `string` |  | The `name` of the group's radio buttons. Auto-generated when omitted. |
| `@disabled` | `boolean` |  | Disables the group, and so each radio button in it. |
| `@required` | `boolean` |  | Whether a choice is required, for each radio button in the group that doesn't say otherwise. |
| `@valueSelected` | `string \| number` |  | The selected value: pair it with `@onChange`. As in Carbon React, a choice still shows when this stays as it was, and a new one replaces it. |
| `@defaultSelected` | `string \| number` |  | The value selected at first, for the uncontrolled case. `@valueSelected` wins over it. |
| `@onChange` | `(value: Value, name: string \| undefined, event: Event) => void` |  | Called when a radio button is chosen, with its value, its name and the `change` event. |

## Blocks

- default block
  - yields `RadioButton` (component)
- `<:decorator>`: **Experimental:** an AI label, or any other decorator, shown after the legend. Yields an `AILabel` already set up for it; keep its default kind, as Carbon React does.
  - yields `AILabel` (component)
- `<:legendText>`: The legend, in place of `@legendText`, when it's more than plain text, such as one with a required marker. An AI label goes in `<:decorator>`, where the group has one, so the group's name leaves it out.
- `<:invalidText>`: The text of the invalid state, in place of `@invalidText`, when it's more than plain text, such as one with a link.
- `<:warnText>`: The text of the warning state, in place of `@warnText`, when it's more than plain text, such as one with a link.
- `<:helperText>`: The helper text, in place of `@helperText`, when it's more than plain text, such as one with a link.

## Element

`...attributes` are applied to `HTMLFieldSetElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { RadioButtonGroup } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <RadioButtonGroup
    @legendText="Radio Button group"
    @name="radio-button-group-default"
    @orientation="horizontal"
    @labelPosition="right"
    @defaultSelected="radio-2"
    @disabled={{false}}
    @readOnly={{false}}
    @required={{false}}
    @helperText="Helper text"
    @invalid={{false}}
    @invalidText="Invalid selection"
    @warn={{false}}
    @warnText="Please notice the warning"
    @onChange={{onChange}}
    as |Radio|
  >
    <Radio @labelText="Radio button label" @value="radio-1" />
    <Radio @labelText="Radio button label" @value="radio-2" />
    <Radio @labelText="Radio button label" @value="radio-3" />
  </RadioButtonGroup>
</template>
```

### Invalid

```gts
import { RadioButtonGroup } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <RadioButtonGroup
    @legendText="Radio Button group"
    @name="radio-button-group-default"
    @orientation="horizontal"
    @labelPosition="right"
    @defaultSelected="radio-2"
    @disabled={{false}}
    @readOnly={{false}}
    @required={{false}}
    @helperText="Helper text"
    @invalid={{true}}
    @invalidText="Invalid selection"
    @warn={{false}}
    @warnText="Please notice the warning"
    @onChange={{onChange}}
    as |Radio|
  >
    <Radio @labelText="Radio button label" @value="radio-1" />
    <Radio @labelText="Radio button label" @value="radio-2" />
    <Radio @labelText="Radio button label" @value="radio-3" />
  </RadioButtonGroup>
</template>
```

### Warning

```gts
import { RadioButtonGroup } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <RadioButtonGroup
    @legendText="Radio Button group"
    @name="radio-button-group-default"
    @orientation="horizontal"
    @labelPosition="right"
    @defaultSelected="radio-2"
    @disabled={{false}}
    @readOnly={{false}}
    @required={{false}}
    @helperText="Helper text"
    @invalid={{false}}
    @invalidText="Invalid selection"
    @warn={{true}}
    @warnText="Please notice the warning"
    @onChange={{onChange}}
    as |Radio|
  >
    <Radio @labelText="Radio button label" @value="radio-1" />
    <Radio @labelText="Radio button label" @value="radio-2" />
    <Radio @labelText="Radio button label" @value="radio-3" />
  </RadioButtonGroup>
</template>
```
