# Breadcrumb/BreadcrumbSkeleton

A loading placeholder for a `Breadcrumb` trail of `@items` items.

```js
import { BreadcrumbSkeleton } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@items` | `number` | `3` | How many items to show. |
| `@noTrailingSlash` | `boolean` |  | Leaves out the slash after the last item. |
| `@size` | `"sm" \| "md"` | `'md'` | The size, `'sm'` or `'md'`. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { BreadcrumbSkeleton } from 'carbon-components-ember/components';

<template>
  <BreadcrumbSkeleton @items={{3}} @noTrailingSlash={{false}} @size="md" />
</template>
```
