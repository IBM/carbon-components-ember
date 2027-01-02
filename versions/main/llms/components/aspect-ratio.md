# AspectRatio

Keeps its content at a fixed width to height ratio, whatever its width. Set the ratio with `@ratio` (`1x1` by default) and the element with `@as`. In a `Grid` column, the ratio follows the column's width.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/aspect-ratio.gts) | [Usage guidelines](https://carbondesignsystem.com/elements/2x-grid/overview/#aspect-ratio)

```js
import { AspectRatio } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@as` | `keyof HTMLElementTagNameMap` | `'div'` | The element to render. |
| `@ratio` | `"1x1" \| "2x3" \| "3x2" \| "3x4" \| "4x3" \| "1x2" \| "2x1" \| "9x16" \| "16x9"` | `'1x1'` | The width to height ratio. |

## Blocks

- default block

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`@ratio` sets the proportion between the width and the height. The width spans the space the layout gives it, here a grid column, and the height follows from the ratio.

```gts
import { AspectRatio, Grid } from 'carbon-components-ember/components';

<template>
  <div class="aspect-ratio-story__frame">
    <Grid as |g|>
      <g.Column @sm={{1}} @md={{2}} @lg={{4}}>
        <AspectRatio @ratio="1x1">Content</AspectRatio>
      </g.Column>
      <g.Column @sm={{1}} @md={{2}} @lg={{4}}>
        <AspectRatio @ratio="1x1">Content</AspectRatio>
      </g.Column>
      <g.Column @sm={{1}} @md={{2}} @lg={{4}}>
        <AspectRatio @ratio="1x1">Content</AspectRatio>
      </g.Column>
      <g.Column @sm={{1}} @md={{2}} @lg={{4}}>
        <AspectRatio @ratio="1x1">Content</AspectRatio>
      </g.Column>
    </Grid>
  </div>
</template>
```
