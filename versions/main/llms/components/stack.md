# Stack

The Stack component is a useful layout utility in a component-based model. This allows components to not use margin and instead delegate the responsibility of positioning and layout to parent components.

Stack uses the spacing scale from the Design Language in order to determine how much space there should be between items rendered by the Stack component. It also supports a custom `@gap` argument which will allow a user to provide a custom value for the gap of the layout (a number from 1 to 13 picks a step of the spacing scale; a string sets any CSS gap value). This component supports both horizontal and vertical orientations.

`HStack` and `VStack` are a horizontal and a vertical `Stack`, with its other arguments.

```js
import { Stack } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@as` | `keyof HTMLElementTagNameMap` | `'div'` | The element type to render the stack as. |
| `@gap` | `string \| number` |  | The spacing between items in the stack. Provide a number between 1 and 13 to use one of the steps in the spacing scale, or a string to set a custom CSS gap value. |
| `@orientation` | `"horizontal" \| "vertical"` | `'vertical'` | The direction items are stacked in. |

## Blocks

- default block

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Horizontal

```gts
import { Stack } from 'carbon-components-ember/components';

<template>
  <Stack @as="div" @gap={{6}} @orientation="horizontal">
    <div>Item 1</div>
    <div>Item 2</div>
    <div>Item 3</div>
  </Stack>
</template>
```

### Default

```gts
import { Stack } from 'carbon-components-ember/components';

<template>
  <Stack @as="div" @gap={{6}} @orientation="vertical">
    <div>Item 1</div>
    <div>Item 2</div>
    <div>Item 3</div>
  </Stack>
</template>
```
