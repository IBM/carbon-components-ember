# Toggle

A toggle is used to quickly switch between two possible states.

`@labelText` labels it, and `@labelA` and `@labelB` name its off and on states. `@defaultToggled` sets its first state, and `@onToggle` is called with the new one; pass `@toggled` to control it instead.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/toggle.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/toggle/usage) | [Accessibility](https://www.carbondesignsystem.com/components/toggle/accessibility)

```js
import { Toggle } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@aria-labelledby` | `string` |  | The id of the element that labels the toggle, in place of its own label (`@labelText`), which then leaves out its `for`. |
| `@className` | `string` |  | Classes for the wrapper, as Carbon React's `className`. `class` and the other attributes go on the `<button>`. |
| `@defaultToggled` | `boolean` | `false` | Specify whether the toggle should be on by default |
| `@disabled` | `boolean` | `false` | Whether this control should be disabled |
| `@hideLabel` | `boolean` | `false` | If true, the side labels (props.labelA and props.labelB) will be replaced by props.labelText (if passed), so that the toggle doesn't render a top label. |
| `@id` | `string` |  | Provide an id that unique represents the underlying `<button>` |
| `@labelA` | `string` | `'Off'` | Specify the label for the "off" position |
| `@labelB` | `string` | `'On'` | Specify the label for the "on" position |
| `@labelText` | `string` |  | Provide the text that will be read by a screen reader when visiting this control. This should be provided unless 'aria-labelledby' is set instead or you use an external `<label>` element with its "for" attribute set to the toggle's id. |
| `@onToggle` | `(checked: boolean) => void` |  | Provide an event listener that is called when the control is toggled |
| `@readOnly` | `boolean` |  | Whether the toggle should be read-only |
| `@size` | `"sm" \| "md"` | `'md'` | Specify the size of the Toggle. |
| `@toggled` | `boolean` |  | Specify whether the control is toggled. When given, it wins over the user's clicks; pair it with `@onToggle` to follow them. |

## Element

`...attributes` are applied to `HTMLButtonElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`Toggle` is a switch between two states. `@labelA` and `@labelB` name its off and on states, `@defaultToggled` sets where it starts and `@onToggle` reports each change.

```gts
import { Toggle } from 'carbon-components-ember/components';

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

<template>
  <Toggle
    @labelText="Label"
    @labelA="Off"
    @labelB="On"
    @defaultToggled={{true}}
    @onToggle={{onToggle}}
  />
</template>
```

### Small Toggle

`@size="sm"` makes a smaller toggle, which shows a check mark while on.

```gts
import { Toggle } from 'carbon-components-ember/components';

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

<template>
  <Toggle
    @labelText="Label"
    @labelA="Off"
    @labelB="On"
    @defaultToggled={{true}}
    @size="sm"
    @onToggle={{onToggle}}
  />
</template>
```

### With Accessible Labels

A toggle is named by `@labelText` (hidden with `@hideLabel`), or by an element elsewhere through `@aria-labelledby`.

```gts
import { Stack, Toggle } from 'carbon-components-ember/components';

<template>
  <Stack @gap={{7}}>
    <Toggle @id="toggle-4" @labelText="Label" />
    <Toggle @id="toggle-5" @labelText="Label" @hideLabel={{true}} />
    <div>
      <div id="toggle-6-label" class="toggle-story__label">Internal aria-label
        toggle</div>
      <Toggle @id="toggle-6" @aria-labelledby="toggle-6-label" />
    </div>
    <div>
      <label
        id="toggle-7-label"
        for="toggle-7"
        class="toggle-story__label toggle-story__label--block"
      >External toggle label</label>
      <Toggle @id="toggle-7" @aria-labelledby="toggle-7-label" />
    </div>
  </Stack>
</template>
```

### Disabled

```gts
import { Toggle } from 'carbon-components-ember/components';

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

<template>
  <Toggle
    @labelText="toggle is disabled"
    @labelA="Off"
    @labelB="On"
    @defaultToggled={{false}}
    @disabled={{true}}
    @onToggle={{onToggle}}
  />
</template>
```

### Read Only

A read-only toggle ignores clicks and never calls `@onToggle`.

```gts
import { Toggle } from 'carbon-components-ember/components';

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

<template>
  <Toggle
    @labelText="toggle is read-only"
    @labelA="Off"
    @labelB="On"
    @defaultToggled={{false}}
    @readOnly={{true}}
    @onToggle={{onToggle}}
  />
</template>
```

### Skeleton

`ToggleSkeleton` stands in for the component while its content loads.

```gts
import { ToggleSkeleton } from 'carbon-components-ember/components';

<template><ToggleSkeleton /></template>
```
