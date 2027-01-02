# Slider/SliderSkeleton

A loading placeholder for a `Slider`. Use `@twoHandles` for the placeholder of a two-handle (range) slider, whose handle icons `@ariaLabel` and `@unstable_ariaLabelHandleUpper` label, and `@hideLabel` to leave out the label placeholder.

```js
import { SliderSkeleton } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@ariaLabel` | `string` | `'slider handle'` | Labels the lower handle's icon. |
| `@unstable_ariaLabelHandleUpper` | `string` | `'upper slider handle'` | Labels the upper handle's icon with two handles. |
| `@hideLabel` | `boolean` |  | Leaves out the label placeholder. |
| `@twoHandles` | `boolean` |  | `true` to show two handles, for a range. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { SliderSkeleton } from 'carbon-components-ember/components';

<template>
  <SliderSkeleton @hideLabel={{false}} @twoHandles={{false}} />
</template>
```
