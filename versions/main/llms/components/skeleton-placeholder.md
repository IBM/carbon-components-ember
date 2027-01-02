# Skeleton/SkeletonPlaceholder

A generic placeholder block shown while content is loading. Size it with a `class`, or with the `{{style}}` modifier for a computed size.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/skeleton-placeholder.gts) | [Usage guidelines](https://www.carbondesignsystem.com/patterns/loading-pattern/#skeleton-states)

```js
import { SkeletonPlaceholder } from 'carbon-components-ember/components';
```

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`SkeletonPlaceholder` stands in for an image or other block while it loads. Give it a size with a class or the `{{style}}` modifier, as this story does from its `width` and `height` controls.

```gts
import style from 'ember-style-modifier';
import { SkeletonPlaceholder } from 'carbon-components-ember/components';

const sizeStyle = (width: number, height: number) => ({
  width: `${width}px`,
  height: `${height}px`,
});

<template><SkeletonPlaceholder {{style (sizeStyle 100 100)}} /></template>
```
