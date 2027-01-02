# Tabs/TabsSkeleton

A loading placeholder for `Tabs`: render it in place of `Tabs` while the tabs load.

```js
import { TabsSkeleton } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@contained` | `boolean` |  | Shows contained tabs. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { TabsSkeleton } from 'carbon-components-ember/components';

<template><TabsSkeleton @contained={{false}} /></template>
```
