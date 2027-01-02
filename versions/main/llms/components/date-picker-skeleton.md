# DatePicker/DatePickerSkeleton

A loading placeholder for a `DatePicker`; `@range` shows two inputs.

```js
import { DatePickerSkeleton } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@hideLabel` | `boolean` |  | Leaves out the label placeholder. |
| `@range` | `boolean` |  | Shows two inputs, for a date range. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { DatePickerSkeleton } from 'carbon-components-ember/components';

<template>
  <DatePickerSkeleton @range={{false}} @hideLabel={{false}} />
</template>
```
