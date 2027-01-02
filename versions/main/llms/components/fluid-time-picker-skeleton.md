# Fluid Components/FluidTimePicker/FluidTimePickerSkeleton

A loading placeholder for a `FluidTimePicker`: the time field and two selects, or one with `@isOnlyTwo`. Any attributes are applied to its root `<div>`.

```js
import { FluidTimePickerSkeleton } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@isOnlyTwo` | `boolean` |  | Show one select beside the field instead of two. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { FluidTimePickerSkeleton } from 'carbon-components-ember/components';

<template><FluidTimePickerSkeleton @isOnlyTwo={{false}} /></template>
```

### Is Only Two

```gts
import { FluidTimePickerSkeleton } from 'carbon-components-ember/components';

<template><FluidTimePickerSkeleton @isOnlyTwo={{true}} /></template>
```
