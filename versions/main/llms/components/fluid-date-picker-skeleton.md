# Fluid Components/FluidDatePicker/FluidDatePickerSkeleton

A loading placeholder for a `FluidDatePicker`. `@datePickerType` picks the variant it mimics: `simple` has no calendar icon, `range` has two fields. Any attributes are applied to its root `<div>`.

```js
import { FluidDatePickerSkeleton } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@datePickerType` | `"single" \| "simple" \| "range"` | `'single'` | The variant of the DatePicker the skeleton mimics. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { FluidDatePickerSkeleton } from 'carbon-components-ember/components';

<template><FluidDatePickerSkeleton /></template>
```

### Simple

```gts
import { FluidDatePickerSkeleton } from 'carbon-components-ember/components';

<template><FluidDatePickerSkeleton @datePickerType="simple" /></template>
```

### Range

```gts
import { FluidDatePickerSkeleton } from 'carbon-components-ember/components';

<template><FluidDatePickerSkeleton @datePickerType="range" /></template>
```
