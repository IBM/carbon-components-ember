# PasswordInput

PasswordInput allows the user to enter a single line of text that is masked by default, with a toggle button to reveal or hide the value.

Pass `@defaultValue` for an uncontrolled field, or `@value` and update it from `{{on "input"}}` to control it. `@type="text"` starts with the value shown.

```js
import { PasswordInput } from 'carbon-components-ember/components';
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
| `@id` | `string` |  | The `id` of the `<input>`. Defaults to a generated one. |
| `@value` | `string` |  | The value. The field goes back to it unless your `input` listener updates it. |
| `@defaultValue` | `string` |  | The initial value, when it isn't controlled by `@value`. |
| `@type` | `"text" \| "password"` | `'password'` | `'text'` shows the password, and `'password'` hides it, until the toggle button switches it. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs"` | `'md'` | The input's height. |
| `@disabled` | `boolean` | `false` | `true` to disable the input and its toggle. |
| `@inline` | `boolean` |  | `true` to use the inline version. |
| `@light` | `boolean` |  | `true` to use the light version. |
| `@hidePasswordLabel` | `string` | `'Hide password'` | The toggle button's tooltip while the password shows. |
| `@showPasswordLabel` | `string` | `'Show password'` | The toggle button's tooltip while the password is hidden. |
| `@tooltipPosition` | `"top" \| "bottom" \| "left" \| "right"` | `'bottom'` | Where the toggle button's tooltip opens. |
| `@tooltipAlignment` | `"start" \| "end" \| "center"` | `'end'` | How the toggle button's tooltip aligns to it. |
| `@onTogglePasswordVisibility` | `(event: MouseEvent) => void` |  | Called with the click event when the toggle button shows or hides the password. |

## Blocks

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
import { PasswordInput } from 'carbon-components-ember/components';

const onTogglePasswordVisibility = (...values: unknown[]) =>
  console.log('onTogglePasswordVisibility', ...values);
const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="password-input-story__container">

    <PasswordInput
      @labelText="Password"
      @helperText="Use at least 8 characters"
      @size="md"
      @hidePasswordLabel="Hide password"
      @showPasswordLabel="Show password"
      @onTogglePasswordVisibility={{onTogglePasswordVisibility}}
      placeholder="Enter your password"
      {{on "input" onInput}}
    />

  </div>
</template>
```

### Controlled

With `@value`, the field shows exactly that value; the story keeps it in tracked state and updates it from `{{on "input"}}`.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { PasswordInput } from 'carbon-components-ember/components';

const args = {
  onInput: (...values: unknown[]) => console.log('onInput', ...values),
};

const state = trackedObject({ value: '' });

const onInput = (event: Event) => {
  state.value = (event.target as HTMLInputElement).value;
  args.onInput(event);
};

<template>
  <div class="password-input-story__container">

    <PasswordInput
      @labelText="Controlled"
      @value={{state.value}}
      {{on "input" onInput}}
    />
    <p>value: {{state.value}}</p>

  </div>
</template>
```

### Extra Small

```gts
import { PasswordInput } from 'carbon-components-ember/components';

const onTogglePasswordVisibility = (...values: unknown[]) =>
  console.log('onTogglePasswordVisibility', ...values);
const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="password-input-story__container">

    <PasswordInput
      @labelText="Extra small"
      @helperText="Use at least 8 characters"
      @size="xs"
      @hidePasswordLabel="Hide password"
      @showPasswordLabel="Show password"
      @onTogglePasswordVisibility={{onTogglePasswordVisibility}}
      placeholder="Enter your password"
      {{on "input" onInput}}
    />

  </div>
</template>
```

### Small

```gts
import { PasswordInput } from 'carbon-components-ember/components';

const onTogglePasswordVisibility = (...values: unknown[]) =>
  console.log('onTogglePasswordVisibility', ...values);
const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="password-input-story__container">

    <PasswordInput
      @labelText="Small"
      @helperText="Use at least 8 characters"
      @size="sm"
      @hidePasswordLabel="Hide password"
      @showPasswordLabel="Show password"
      @onTogglePasswordVisibility={{onTogglePasswordVisibility}}
      placeholder="Enter your password"
      {{on "input" onInput}}
    />

  </div>
</template>
```

### Large

```gts
import { PasswordInput } from 'carbon-components-ember/components';

const onTogglePasswordVisibility = (...values: unknown[]) =>
  console.log('onTogglePasswordVisibility', ...values);
const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="password-input-story__container">

    <PasswordInput
      @labelText="Large"
      @helperText="Use at least 8 characters"
      @size="lg"
      @hidePasswordLabel="Hide password"
      @showPasswordLabel="Show password"
      @onTogglePasswordVisibility={{onTogglePasswordVisibility}}
      placeholder="Enter your password"
      {{on "input" onInput}}
    />

  </div>
</template>
```

### Invalid

```gts
import { PasswordInput } from 'carbon-components-ember/components';

const onTogglePasswordVisibility = (...values: unknown[]) =>
  console.log('onTogglePasswordVisibility', ...values);
const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="password-input-story__container">

    <PasswordInput
      @labelText="Invalid"
      @helperText="Use at least 8 characters"
      @size="md"
      @invalid={{true}}
      @invalidText="A valid password is required"
      @hidePasswordLabel="Hide password"
      @showPasswordLabel="Show password"
      @onTogglePasswordVisibility={{onTogglePasswordVisibility}}
      placeholder="Enter your password"
      {{on "input" onInput}}
    />

  </div>
</template>
```

### Warning

```gts
import { PasswordInput } from 'carbon-components-ember/components';

const onTogglePasswordVisibility = (...values: unknown[]) =>
  console.log('onTogglePasswordVisibility', ...values);
const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="password-input-story__container">

    <PasswordInput
      @labelText="Warning"
      @helperText="Use at least 8 characters"
      @size="md"
      @warn={{true}}
      @warnText="This password may cause issues"
      @hidePasswordLabel="Hide password"
      @showPasswordLabel="Show password"
      @onTogglePasswordVisibility={{onTogglePasswordVisibility}}
      placeholder="Enter your password"
      {{on "input" onInput}}
    />

  </div>
</template>
```

### Disabled

```gts
import { PasswordInput } from 'carbon-components-ember/components';

const onTogglePasswordVisibility = (...values: unknown[]) =>
  console.log('onTogglePasswordVisibility', ...values);
const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="password-input-story__container">

    <PasswordInput
      @labelText="Disabled"
      @helperText="Use at least 8 characters"
      @value="Can't touch this"
      @size="md"
      @disabled={{true}}
      @hidePasswordLabel="Hide password"
      @showPasswordLabel="Show password"
      @onTogglePasswordVisibility={{onTogglePasswordVisibility}}
      placeholder="Enter your password"
      {{on "input" onInput}}
    />

  </div>
</template>
```

### Read Only

```gts
import { PasswordInput } from 'carbon-components-ember/components';

const onTogglePasswordVisibility = (...values: unknown[]) =>
  console.log('onTogglePasswordVisibility', ...values);
const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="password-input-story__container">

    <PasswordInput
      @labelText="Read-only"
      @helperText="Use at least 8 characters"
      @value="Read-only value"
      @size="md"
      @readOnly={{true}}
      @hidePasswordLabel="Hide password"
      @showPasswordLabel="Show password"
      @onTogglePasswordVisibility={{onTogglePasswordVisibility}}
      placeholder="Enter your password"
      {{on "input" onInput}}
    />

  </div>
</template>
```

### Inline

```gts
import { PasswordInput } from 'carbon-components-ember/components';

const onTogglePasswordVisibility = (...values: unknown[]) =>
  console.log('onTogglePasswordVisibility', ...values);
const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="password-input-story__container">

    <PasswordInput
      @labelText="Inline"
      @helperText="Optional help text"
      @size="md"
      @inline={{true}}
      @hidePasswordLabel="Hide password"
      @showPasswordLabel="Show password"
      @onTogglePasswordVisibility={{onTogglePasswordVisibility}}
      placeholder="Enter your password"
      {{on "input" onInput}}
    />

  </div>
</template>
```

### Custom Toggle Labels

```gts
import { PasswordInput } from 'carbon-components-ember/components';

const onTogglePasswordVisibility = (...values: unknown[]) =>
  console.log('onTogglePasswordVisibility', ...values);
const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="password-input-story__container">

    <PasswordInput
      @labelText="Custom toggle labels"
      @helperText="Use at least 8 characters"
      @size="md"
      @hidePasswordLabel="Conceal password"
      @showPasswordLabel="Reveal password"
      @onTogglePasswordVisibility={{onTogglePasswordVisibility}}
      placeholder="Enter your password"
      {{on "input" onInput}}
    />

  </div>
</template>
```

### Visible By Default

```gts
import { PasswordInput } from 'carbon-components-ember/components';

const onTogglePasswordVisibility = (...values: unknown[]) =>
  console.log('onTogglePasswordVisibility', ...values);
const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="password-input-story__container">

    <PasswordInput
      @labelText="Visible by default"
      @helperText="Starts with the value shown"
      @type="text"
      @size="md"
      @hidePasswordLabel="Hide password"
      @showPasswordLabel="Show password"
      @onTogglePasswordVisibility={{onTogglePasswordVisibility}}
      placeholder="Enter your password"
      {{on "input" onInput}}
    />

  </div>
</template>
```
