# Grid/ColumnHang

Renders content that hangs into the gutter of the `Column` it’s in, so text stays aligned across grids that use different gutter modes. Render the `ColumnHang` yielded by `Grid` inside one of its columns. See the `MixedGutterModes` story of *Elements/Grid*.

```js
import { ColumnHang } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@as` | `keyof HTMLElementTagNameMap` | `'div'` | The element to render. |

## Blocks

- default block

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { ColumnHang, Grid } from 'carbon-components-ember/components';

<template>
  <div class="grid-story__container">

    <Grid as |g|>
      <g.Column @sm={{2}} @md={{4}} @lg={{8}}>
        <ColumnHang>Text</ColumnHang>
      </g.Column>
      <g.Column @sm={{2}} @md={{4}} @lg={{8}}>
        <ColumnHang>Text</ColumnHang>
      </g.Column>
    </Grid>

  </div>
</template>
```
