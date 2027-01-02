# NumberInput/NumberInputSkeleton

A loading placeholder for a `NumberInput`.

```js
import { NumberInputSkeleton } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@hideLabel` | `boolean` |  | Leaves out the label placeholder. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs"` |  | The height of the `NumberInput` it stands in for. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { NumberInputSkeleton } from 'carbon-components-ember/components';

<template><NumberInputSkeleton @hideLabel={{false}} @size="md" /></template>
```
