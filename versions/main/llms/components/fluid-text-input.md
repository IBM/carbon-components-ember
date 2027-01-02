# Fluid Components/FluidTextInput

FluidTextInput is a text input variant with fluid styling - a full-width bottom divider and inline validation message, intended for use in fluid forms.

Pass `@defaultValue` for an uncontrolled field, or `@value` and update it from `{{on "input"}}` to control it. `@isPassword` masks the value and adds a visibility toggle. The `labelText` block replaces `@labelText` when the label needs markup.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/fluid-text-input.gts)

```js
import { FluidTextInput } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@invalid` | `boolean` | `false` | Specify whether the control is currently invalid. |
| `@invalidText` | `string` |  | Provide the text that is displayed when the control is in an invalid state. |
| `@warn` | `boolean` | `false` | Specify whether the control is currently in warning state. |
| `@warnText` | `string` |  | Provide the text that is displayed when the control is in warning state. |
| `@readOnly` | `boolean` | `false` | Whether the control can be read and focused, but not changed. |
| `@labelText` | `string` |  | The label's text, shown with the control and read by assistive technology. |
| `@className` | `string` |  | Classes for the wrapper, or for the `<input>` with `@isPassword`, as Carbon React's `className`. |
| `@id` | `string` |  | The `id` of the `<input>`. Defaults to a generated one. |
| `@value` | `string` |  | The value. The field goes back to it unless your `input` listener updates it. |
| `@defaultValue` | `string` |  | The initial value, when it isn't controlled by `@value`. |
| `@disabled` | `boolean` |  | `true` to disable the input. |
| `@enableCounter` | `boolean` |  | Shows the count against `@maxCount`, and stops typing at it. Not with `@isPassword`. |
| `@maxCount` | `number` |  | The most characters, announced as the value nears it. Not with `@isPassword`. |
| `@isPassword` | `boolean` |  | `true` to render a password input, with its show and hide toggle. |
| `@showPasswordLabel` | `string` | `'Show password'` | With `@isPassword`, the toggle button's tooltip while the password is hidden. |
| `@hidePasswordLabel` | `string` | `'Hide password'` | With `@isPassword`, the toggle button's tooltip while the password shows. |
| `@onTogglePasswordVisibility` | `(event: MouseEvent) => void` |  | With `@isPassword`, called with the click event when the toggle button shows or hides the password. |
| `@translateWithId` | `(id: TextInputTranslationId, args?: CounterTranslationArgs \| undefined) => string \| undefined` |  | Returns the text for each message: what the counter announces, or `undefined` for the app's translation (`carbon.i18n`), else Carbon's English. |

## Blocks

- `<:labelText>`: The label, in place of `@labelText`, when it's more than plain text, such as formatted text or a required marker.

## Element

`...attributes` are applied to `HTMLInputElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

A `FluidTextInput` fills its container, with its label inside the field.

```gts
import { FluidTextInput } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="fluid-text-input-story__container">

    <FluidTextInput
      @labelText="Label"
      @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
      @warnText="Warning message that is really long can wrap to more lines but should not be excessively long."
      @maxCount={{500}}
      placeholder="Placeholder text"
      {{on "input" onInput}}
    />

  </div>
</template>
```

### Default With Toggletip

A `Toggletip` puts interactive information next to the label. It sits beside the field, not in the `labelText` block, as a `<label>` mustn't hold interactive content.

```gts
import { FluidTextInput, Toggletip } from 'carbon-components-ember/components';
import Information from 'carbon-components-ember/components/icons/information';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="fluid-text-input-story__container">

    <div class="fluid-text-input-story">
      <span class="fluid-text-input-story__toggletip">
        <Toggletip @align="top-left" as |t|>
          <t.Button @label="Show information">
            <Information />
          </t.Button>
          <t.Content>
            <p>Additional field information here.</p>
          </t.Content>
        </Toggletip>
      </span>
      <FluidTextInput
        @labelText="Label"
        @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
        @warnText="Warning message that is really long can wrap to more lines but should not be excessively long."
        @maxCount={{500}}
        placeholder="Placeholder text"
        {{on "input" onInput}}
      />
    </div>

  </div>
</template>
```

### Controlled

With `@value`, the field shows exactly that value; the story keeps it in tracked state and updates it from `{{on "input"}}`.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { FluidTextInput } from 'carbon-components-ember/components';

const args = {
  onInput: (...values: unknown[]) => console.log('onInput', ...values),
};

const state = trackedObject({ value: '' });

const onInput = (event: Event) => {
  state.value = (event.target as HTMLInputElement).value;
  args.onInput(event);
};

<template>
  <div class="fluid-text-input-story__container">

    <FluidTextInput
      @labelText="Controlled"
      @value={{state.value}}
      {{on "input" onInput}}
    />
    <p>value: {{state.value}}</p>

  </div>
</template>
```

### With Counter

```gts
import { FluidTextInput } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="fluid-text-input-story__container">

    <FluidTextInput
      @labelText="With a counter"
      @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
      @warnText="Warning message that is really long can wrap to more lines but should not be excessively long."
      @enableCounter={{true}}
      @maxCount={{20}}
      placeholder="Placeholder text"
      {{on "input" onInput}}
    />

  </div>
</template>
```

### Invalid

```gts
import { FluidTextInput } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="fluid-text-input-story__container">

    <FluidTextInput
      @labelText="Invalid"
      @invalid={{true}}
      @invalidText="A valid value is required"
      @warnText="Warning message that is really long can wrap to more lines but should not be excessively long."
      @maxCount={{500}}
      placeholder="Placeholder text"
      {{on "input" onInput}}
    />

  </div>
</template>
```

### Warning

```gts
import { FluidTextInput } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="fluid-text-input-story__container">

    <FluidTextInput
      @labelText="Warning"
      @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
      @warn={{true}}
      @warnText="This value may cause issues"
      @maxCount={{500}}
      placeholder="Placeholder text"
      {{on "input" onInput}}
    />

  </div>
</template>
```

### Disabled

```gts
import { FluidTextInput } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="fluid-text-input-story__container">

    <FluidTextInput
      @labelText="Disabled"
      @value="Can't touch this"
      @disabled={{true}}
      @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
      @warnText="Warning message that is really long can wrap to more lines but should not be excessively long."
      @maxCount={{500}}
      placeholder="Placeholder text"
      {{on "input" onInput}}
    />

  </div>
</template>
```

### Read Only

```gts
import { FluidTextInput } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="fluid-text-input-story__container">

    <FluidTextInput
      @labelText="Read-only"
      @value="Read-only value"
      @readOnly={{true}}
      @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
      @warnText="Warning message that is really long can wrap to more lines but should not be excessively long."
      @maxCount={{500}}
      placeholder="Placeholder text"
      {{on "input" onInput}}
    />

  </div>
</template>
```

### Password

```gts
import { FluidTextInput } from 'carbon-components-ember/components';

const onTogglePasswordVisibility = (...values: unknown[]) =>
  console.log('onTogglePasswordVisibility', ...values);
const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="fluid-text-input-story__container">

    <FluidTextInput
      @labelText="Password"
      @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
      @warnText="Warning message that is really long can wrap to more lines but should not be excessively long."
      @maxCount={{500}}
      @isPassword={{true}}
      @onTogglePasswordVisibility={{onTogglePasswordVisibility}}
      placeholder="Enter your password"
      {{on "input" onInput}}
    />

  </div>
</template>
```

### Skeleton

`FluidTextInputSkeleton` stands in for the component while its content loads.

```gts
import { FluidTextInputSkeleton } from 'carbon-components-ember/components';

<template>
  <div class="fluid-text-input-story__container">
    <FluidTextInputSkeleton />
  </div>
</template>
```
