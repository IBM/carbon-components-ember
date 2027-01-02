# Fluid Components/FluidSearch

FluidSearch is a Search in the fluid style, for fluid forms: it fills its container and puts its label inside the field.

Attributes go to the `<input>`, so `{{on "input"}}` hears every change, and the term is `event.target.value`. Clearing the field with its close button or Escape fires one more `input` event with the empty value, then calls `@onClear`. Pass `@defaultValue` for an uncontrolled field, or `@value` and update it from `{{on "input"}}` to control it.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/fluid-search.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/Search/usage) | [Accessibility](https://www.carbondesignsystem.com/components/Search/accessibility)

```js
import { FluidSearch } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@disabled` | `boolean` |  | `true` to disable the field. |
| `@id` | `string` |  | The `id` of the `<input>`. Defaults to a generated one. |
| `@className` | `string` |  | Classes for the wrapper, as Carbon React's `className`. `class` and the other attributes go on the `<input>`. |
| `@value` | `string` |  | The field's value. It goes back to this unless you update it as the user types. |
| `@defaultValue` | `string` |  | The field's initial value, when it isn't controlled by `@value`. |
| `@closeButtonLabelText` | `string` | `'Clear search input'` | The clear button's label. |
| `@onClear` | `() => void` |  | Called once the field is cleared, with its close button or Escape. |
| `@labelText` | `string` |  | The field's label, shown inside it. |

## Element

`...attributes` are applied to `HTMLInputElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Skeleton

`FluidSearchSkeleton` stands in for the component while its content loads.

```gts
import { FluidSearchSkeleton } from 'carbon-components-ember/components';

<template>
  <div class="fluid-search-story__container">
    <FluidSearchSkeleton />
  </div>
</template>
```

### Default

`FluidSearch` puts its label inside the field. `{{on "input"}}` hears every change, and `@onClear` runs when the field is cleared with its close button or Escape.

```gts
import { FluidSearch } from 'carbon-components-ember/components';

const onClear = (...values: unknown[]) => console.log('onClear', ...values);
const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="fluid-search-story__container">

    <FluidSearch
      @labelText="Search"
      @disabled={{false}}
      @closeButtonLabelText="Clear search input"
      @onClear={{onClear}}
      autocomplete="off"
      placeholder="Prompt text"
      type="search"
      {{on "input" onInput}}
    />

  </div>
</template>
```
