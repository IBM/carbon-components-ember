# Tag/TagSkeleton

A loading placeholder for a `Tag`.

```js
import { TagSkeleton } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@size` | `"sm" \| "md" \| "lg"` |  | The tag's size. Without it, no size class is applied. |

## Element

`...attributes` are applied to `HTMLSpanElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { TagSkeleton } from 'carbon-components-ember/components';

<template><TagSkeleton /></template>
```
