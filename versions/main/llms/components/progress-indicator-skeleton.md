# ProgressIndicator/ProgressIndicatorSkeleton

A loading placeholder for a `ProgressIndicator` of four steps.

```js
import { ProgressIndicatorSkeleton } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@vertical` | `boolean` |  | Stacks the steps vertically. |

## Element

`...attributes` are applied to `HTMLUListElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { ProgressIndicatorSkeleton } from 'carbon-components-ember/components';

<template><ProgressIndicatorSkeleton @vertical={{false}} /></template>
```
