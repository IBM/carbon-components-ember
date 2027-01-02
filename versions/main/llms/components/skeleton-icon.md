# Skeleton/SkeletonIcon

A placeholder for an icon while content is loading. It renders a 16px square by default; size it with a `class`, or with the `{{style}}` modifier for a computed size.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/skeleton-icon.gts) | [Usage guidelines](https://www.carbondesignsystem.com/patterns/loading-pattern/#skeleton-states)

```js
import { SkeletonIcon } from 'carbon-components-ember/components';
```

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`SkeletonIcon` stands in for an icon while its content loads.

```gts
import style from 'ember-style-modifier';
import { SkeletonIcon } from 'carbon-components-ember/components';

const sizeStyle = (size: number) => ({
  margin: '50px',
  width: `${size}px`,
  height: `${size}px`,
});

<template><SkeletonIcon {{style (sizeStyle 16)}} /></template>
```
