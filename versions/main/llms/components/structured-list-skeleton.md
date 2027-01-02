# StructuredList/StructuredListSkeleton

A loading placeholder for a `StructuredListWrapper`, with a header row and `@rowCount` rows.

```js
import { StructuredListSkeleton } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@rowCount` | `number` | `5` | How many rows to draw. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { StructuredListSkeleton } from 'carbon-components-ember/components';

<template>
  <div class="structured-list-skeleton-story__container">
    <StructuredListSkeleton @rowCount={{5}} />
  </div>
</template>
```
