# TextArea/TextAreaSkeleton

A loading placeholder for a `TextArea`. Use `@hideLabel` to leave out the label placeholder.

```js
import { TextAreaSkeleton } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@hideLabel` | `boolean` |  | Leaves out the label placeholder. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { TextAreaSkeleton } from 'carbon-components-ember/components';

<template><TextAreaSkeleton @hideLabel={{false}} /></template>
```
