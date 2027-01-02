# Fluid Components/FluidPasswordInput

FluidPasswordInput is a PasswordInput in the fluid style, for fluid forms: it fills its container, puts its label inside the field, and masks the value behind a show/hide toggle. `FluidTextInput` renders it with `@isPassword`.

Pass `@defaultValue` for an uncontrolled field, or `@value` and update it from `{{on "input"}}` to control it.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/fluid-password-input.gts)

```js
import { FluidPasswordInput } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@disabled` | `boolean` | `false` | `true` to disable the input and its toggle. |
| `@id` | `string` |  | The `id` of the `<input>`. Defaults to a generated one. |
| `@readOnly` | `boolean` | `false` | Whether the control can be read and focused, but not changed. |
| `@invalid` | `boolean` | `false` | Specify whether the control is currently invalid. |
| `@invalidText` | `string` |  | Provide the text that is displayed when the control is in an invalid state. |
| `@warn` | `boolean` | `false` | Specify whether the control is currently in warning state. |
| `@warnText` | `string` |  | Provide the text that is displayed when the control is in warning state. |
| `@labelText` | `string` |  | The label's text, shown with the control and read by assistive technology. |
| `@value` | `string` |  | The value. The field goes back to it unless your `input` listener updates it. |
| `@defaultValue` | `string` |  | The initial value, when it isn't controlled by `@value`. |
| `@hidePasswordLabel` | `string` | `'Hide password'` | The toggle button's tooltip while the password shows. |
| `@onTogglePasswordVisibility` | `(event: MouseEvent) => void` |  | Called with the click event when the toggle button shows or hides the password. |
| `@showPasswordLabel` | `string` | `'Show password'` | The toggle button's tooltip while the password is hidden. |
| `@className` | `string` |  | Classes for the `<input>`, as Carbon React's `className`. |

## Blocks

- `<:labelText>`: The label, in place of `@labelText`, when it's more than plain text, such as one with a required marker.

## Element

`...attributes` are applied to `HTMLInputElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

A `FluidPasswordInput` fills its container, with its label inside the field and a button that shows or hides the password.

```gts
import { FluidPasswordInput } from 'carbon-components-ember/components';

const onTogglePasswordVisibility = (...values: unknown[]) =>
  console.log('onTogglePasswordVisibility', ...values);
const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="fluid-password-input-story__container">

    <FluidPasswordInput
      @id="input-1"
      @className="test-class"
      @labelText="Label"
      @defaultValue=""
      @disabled={{false}}
      @readOnly={{false}}
      @invalid={{false}}
      @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
      @warn={{false}}
      @warnText="Warning message that is really long can wrap to more lines but should not be excessively long."
      @hidePasswordLabel="Hide password"
      @showPasswordLabel="Show password"
      @onTogglePasswordVisibility={{onTogglePasswordVisibility}}
      placeholder="Placeholder text"
      {{on "input" onInput}}
    />

  </div>
</template>
```
