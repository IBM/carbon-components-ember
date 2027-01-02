# Search/SearchSkeleton

A loading placeholder for a `Search` field.

```js
import { SearchSkeleton } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@size` | `"sm" \| "md" \| "lg" \| "xs"` | `'md'` | The placeholder's height. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { SearchSkeleton } from 'carbon-components-ember/components';

<template><SearchSkeleton @size="md" /></template>
```
