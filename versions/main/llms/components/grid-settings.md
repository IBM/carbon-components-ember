# Grid/GridSettings

`GridSettings` renders no markup of its own. It yields `Grid`, `Column`, `Row` and `ColumnHang` as Carbon React’s `GridSettings` context sets them up: the `Column` for `@mode`’s grid. `@subgrid={{true}}` makes the yielded `Grid` render as a subgrid of a surrounding CSS Grid. See *Elements/Grid*.

```js
import { GridSettings } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@mode` | `"flexbox" \| "css-grid"` | `'flexbox'` | Which grid the yielded `Column` is for. |
| `@subgrid` | `boolean` | `false` | Specify whether the yielded `Grid` should render as a subgrid. |

## Blocks

- default block
  - yields `grid` (`GridBlock`)

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { GridSettings } from 'carbon-components-ember/components';

<template>
  <div class="grid-story__container">

    <GridSettings @mode="css-grid" @subgrid={{false}} as |g|>
      <g.Grid>
        <g.Column @sm={{4}} @md={{4}} @lg={{4}}><p>Column 1</p></g.Column>
        <g.Column @sm={{4}} @md={{4}} @lg={{4}}><p>Column 2</p></g.Column>
        <g.Column @sm={{4}} @md={{4}} @lg={{4}}><p>Column 3</p></g.Column>
        <g.Column @sm={{4}} @md={{4}} @lg={{4}}><p>Column 4</p></g.Column>
      </g.Grid>
    </GridSettings>

  </div>
</template>
```
