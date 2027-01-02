# TextInput/TextInputSkeleton

A loading placeholder for a `TextInput`.

```js
import { TextInputSkeleton } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@hideLabel` | `boolean` |  | Leaves out the label placeholder. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs"` | `'md'` | The placeholder's height. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { TextInputSkeleton } from 'carbon-components-ember/components';

<template><TextInputSkeleton @hideLabel={{false}} @size="md" /></template>
```
