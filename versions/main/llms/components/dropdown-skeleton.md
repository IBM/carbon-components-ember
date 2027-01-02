# Dropdown/DropdownSkeleton

A loading placeholder for a `Dropdown`.

```js
import { DropdownSkeleton } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@hideLabel` | `boolean` |  | Leaves out the label placeholder. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs"` |  | The field's height. Without it, no size class is applied. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { DropdownSkeleton } from 'carbon-components-ember/components';

<template>
  <div class="dropdown-skeleton-story__container">
    <DropdownSkeleton @hideLabel={{false}} @size="md" />
  </div>
</template>
```
