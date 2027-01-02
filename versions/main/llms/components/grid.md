# Grid

The 2x Grid is a flexible, 16-column grid system that can be used to build custom layouts. Carbon ships two layout engines for it:

- **CSS Grid** (`Grid`, these stories) — there are no rows; columns are direct children of the `Grid`. It also supports subgrids, percentage spans, and explicit `start`/`end` placement.
- **Flexbox grid** (`FlexGrid`) — a `FlexGrid` renders one or more `Row`s, and each `Row` renders one or more `Column`s. See *Elements/FlexGrid*. `Grid` renders it too when the `enable-css-grid` feature flag is off, as in Carbon React.

`Grid` yields `Grid`, `Column`, `Row` and `ColumnHang` set up for it: its `Column` is a CSS Grid column, and its `Grid` a subgrid.

### Column span shorthand

`Column` accepts a value for each breakpoint (`sm`, `md`, `lg`, `xlg`, `max`):

- `true` — the column takes up an equal share of the remaining space
- a `number` — the column spans that many columns
- an object like `{{hash span=4 offset=2}}` — the column spans `span` columns and is offset by `offset` columns

In the CSS Grid a column also accepts a percentage (`'25%'`, `'50%'`, `'75%'`, `'100%'`) and `start`/`end` grid lines.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/grid.gts) | [Usage guidelines](https://carbondesignsystem.com/elements/2x-grid/overview/)

```js
import { Grid } from 'carbon-components-ember/components';
```

## Debugging

The browser's developer tools can draw a CSS Grid's columns and gaps over the page, which shows at once whether a column or a gutter is off: see the guides for [Chrome](https://developer.chrome.com/docs/devtools/css/grid/), [Firefox](https://firefox-source-docs.mozilla.org/devtools-user/page_inspector/how_to/examine_grid_layouts/index.html) and [Safari](https://webkit.org/blog/11588/introducing-css-grid-inspector/).

## Gutter modes

The [gutter](https://carbondesignsystem.com/elements/2x-grid/overview/#gutters) between columns is 32px wide by default, 16px with `@narrow={{true}}` and 1px with `@condensed={{true}}`. `@withRowGap={{true}}` puts the same gap between rows, where there is none otherwise.

## FAQ

### How can I hide columns at a certain breakpoint?

Give the `Column` a span of `0` there, such as `@sm={{0}}`.

### Can I nest grid components?

Yes: put the `Grid` that your grid yields in a `Column`. It's a subgrid, whose columns line up with the outer grid's. It has as many as the `Column` spans, and can have its own gutter mode. An imported `Grid` starts a new grid there instead. [Subgrid](#subgrid) shows it.

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@as` | `keyof HTMLElementTagNameMap` | `'div'` | The element to render. |
| `@align` | `"start" \| "end" \| "center"` | `'center'` | Specify grid alignment. |
| `@condensed` | `boolean` |  | Collapse the gutter to 1px. Useful for fluid layouts. Rows have 1px of margin between them to match gutter. |
| `@fullWidth` | `boolean` |  | Remove the default max width that the grid has set |
| `@narrow` | `boolean` |  | Container hangs 16px into the gutter. Useful for typographic alignment with and without containers. |
| `@subgrid` | `boolean` |  | Render as a subgrid of the surrounding CSS Grid. Set on the `Grid` a CSS Grid yields. |
| `@withRowGap` | `boolean` |  | Add a row gap to the grid that matches the current gutter size. This is useful when you want consistent vertical spacing between rows. |

## Blocks

- default block
  - yields `grid` (`GridBlock`)

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

Render the yielded `Column` directly — the CSS Grid has no row element.

```gts
import { Grid } from 'carbon-components-ember/components';

<template>
  <div class="grid-story__container">

    <Grid
      @align="center"
      @condensed={{false}}
      @fullWidth={{false}}
      @narrow={{false}}
      @withRowGap={{false}}
      as |g|
    >
      <g.Column @sm={{4}} />
      <g.Column @sm={{4}} />
      <g.Column @sm={{4}} />
      <g.Column @sm={{4}} />
    </Grid>

  </div>
</template>
```

### With Row Gap

Adds a row gap to the grid that matches the current gutter size, so columns that wrap onto a new row get consistent vertical spacing.

```gts
import { Grid } from 'carbon-components-ember/components';

<template>
  <div class="grid-story__container">

    <Grid
      @align="center"
      @condensed={{false}}
      @fullWidth={{false}}
      @narrow={{false}}
      @withRowGap={{true}}
      as |g|
    >
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
    </Grid>

  </div>
</template>
```

### Narrow

The container hangs 16px into the gutter, which is useful for typographic alignment with and without containers. It halves the gutter between columns, and lets the first and last column touch the edge of the grid.

```gts
import { Grid } from 'carbon-components-ember/components';

<template>
  <div class="grid-story__container">

    <Grid
      @align="center"
      @condensed={{false}}
      @fullWidth={{false}}
      @narrow={{true}}
      @withRowGap={{false}}
      as |g|
    >
      <g.Column @sm={{4}} />
      <g.Column @sm={{4}} />
      <g.Column @sm={{4}} />
      <g.Column @sm={{4}} />
    </Grid>

  </div>
</template>
```

### Condensed

Collapses the gutter to 1px, which is useful for fluid layouts.

```gts
import { Grid } from 'carbon-components-ember/components';

<template>
  <div class="grid-story__container">

    <Grid
      @align="center"
      @condensed={{true}}
      @fullWidth={{false}}
      @narrow={{false}}
      @withRowGap={{false}}
      as |g|
    >
      <g.Column @sm={{4}} />
      <g.Column @sm={{4}} />
      <g.Column @sm={{4}} />
      <g.Column @sm={{4}} />
    </Grid>

  </div>
</template>
```

### Full Width

Removes the default max width that the grid sets.

```gts
import { Grid } from 'carbon-components-ember/components';

<template>
  <div class="grid-story__container">

    <Grid
      @align="center"
      @condensed={{false}}
      @fullWidth={{true}}
      @narrow={{false}}
      @withRowGap={{false}}
      as |g|
    >
      <g.Column @sm={{4}} />
      <g.Column @sm={{4}} />
      <g.Column @sm={{4}} />
      <g.Column @sm={{4}} />
    </Grid>

  </div>
</template>
```

### Responsive

Each breakpoint can span a different number of columns, or a percentage of the grid. A span of `0` hides the column at that breakpoint.

```gts
import { Grid } from 'carbon-components-ember/components';

<template>
  <div class="grid-story__container">

    <Grid
      @align="center"
      @condensed={{false}}
      @fullWidth={{false}}
      @narrow={{false}}
      @withRowGap={{false}}
      as |g|
    >
      <g.Column @sm={{2}} @md={{4}} @lg={{6}}>
        <p>Small: Span 2 of 4</p>
        <p>Medium: Span 4 of 8</p>
        <p>Large: Span 6 of 16</p>
      </g.Column>
      <g.Column @sm={{2}} @md={{2}} @lg={{3}}>
        <p>Small: Span 2 of 4</p>
        <p>Medium: Span 2 of 8</p>
        <p>Large: Span 3 of 16</p>
      </g.Column>
      <g.Column @sm={{0}} @md={{2}} @lg={{3}}>
        <p>Small: Span 0 of 4</p>
        <p>Medium: Span 2 of 8</p>
        <p>Large: Span 3 of 16</p>
      </g.Column>
      <g.Column @sm={{0}} @md={{0}} @lg={{4}}>
        <p>Small: Span 0 of 4</p>
        <p>Medium: Span 0 of 8</p>
        <p>Large: Span 4 of 16</p>
      </g.Column>
      <g.Column @sm="25%" @md="50%" @lg="75%">
        <p>Small: Span 25%</p>
        <p>Medium: Span 50%</p>
        <p>Large: Span 75%</p>
      </g.Column>
    </Grid>

  </div>
</template>
```

### Subgrid

A `Grid` nested inside a CSS Grid renders as a subgrid, inheriting the column tracks of its parent instead of starting a new grid. It has its own gutter mode, from `@narrow` or `@condensed`.

```gts
import { Grid } from 'carbon-components-ember/components';

<template>
  <div class="grid-story__container">

    <Grid
      @align="center"
      @condensed={{false}}
      @fullWidth={{false}}
      @narrow={{false}}
      @withRowGap={{false}}
      as |g|
    >
      <g.Column @sm={{2}} @md={{4}} @lg={{3}}>
        <p>Small: Span 2 of 4</p>
        <p>Medium: Span 4 of 8</p>
        <p>Large: Span 3 of 16</p>
      </g.Column>
      <g.Column @sm={{2}} @md={{4}} @lg={{10}}>
        <p>Small: Span 2 of 4</p>
        <p>Medium: Span 4 of 8</p>
        <p>Large: Span 10 of 16</p>
        <g.Grid as |sub|>
          <sub.Column @sm={{1}} @md={{1}} @lg={{2}}>
            <p>sm=1</p><p>md=1</p><p>lg=2</p>
          </sub.Column>
          <sub.Column @sm={{1}} @md={{1}} @lg={{2}}>
            <p>sm=1</p><p>md=1</p><p>lg=2</p>
          </sub.Column>
          <sub.Column @sm={{0}} @md={{1}} @lg={{1}}>
            <p>sm=0</p><p>md=1</p><p>lg=1</p>
          </sub.Column>
          <sub.Column @sm={{0}} @md={{1}} @lg={{1}}>
            <p>sm=0</p><p>md=1</p><p>lg=1</p>
          </sub.Column>
          <sub.Column @sm={{0}} @md={{0}} @lg={{1}}>
            <p>sm=0</p><p>md=0</p><p>lg=1</p>
          </sub.Column>
          <sub.Column @sm={{0}} @md={{0}} @lg={{1}}>
            <p>sm=0</p><p>md=0</p><p>lg=1</p>
          </sub.Column>
          <sub.Column @sm={{0}} @md={{0}} @lg={{1}}>
            <p>sm=0</p><p>md=0</p><p>lg=1</p>
          </sub.Column>
          <sub.Column @sm={{0}} @md={{0}} @lg={{1}}>
            <p>sm=0</p><p>md=0</p><p>lg=1</p>
          </sub.Column>
        </g.Grid>
      </g.Column>
      <g.Column @sm={{0}} @md={{0}} @lg={{3}}>
        <p>Small: Span 0 of 4</p>
        <p>Medium: Span 0 of 8</p>
        <p>Large: Span 3 of 16</p>
      </g.Column>
    </Grid>

    <h2 class="cds--label grid-story__heading">Wide</h2>
    <Grid as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{8}} @lg={{16}}>
        <g.Grid as |sub|>
          <sub.Column @sm={{4}} @md={{4}} @lg={{4}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{4}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{4}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{4}} />
        </g.Grid>
      </g.Column>
    </Grid>

    <h2 class="cds--label grid-story__heading">Narrow</h2>
    <Grid @narrow={{true}} as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{8}} @lg={{16}}>
        <g.Grid @narrow={{true}} as |sub|>
          <sub.Column @sm={{4}} @md={{4}} @lg={{4}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{4}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{4}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{4}} />
        </g.Grid>
      </g.Column>
    </Grid>

    <h2 class="cds--label grid-story__heading">Condensed</h2>
    <Grid @condensed={{true}} as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{8}} @lg={{16}}>
        <g.Grid @condensed={{true}} as |sub|>
          <sub.Column @sm={{4}} @md={{4}} @lg={{4}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{4}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{4}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{4}} />
        </g.Grid>
      </g.Column>
    </Grid>

  </div>
</template>
```

### Subgrid With Row Gap

`@withRowGap` works on subgrids too, in each gutter mode: wide, narrow and condensed.

```gts
import { Grid } from 'carbon-components-ember/components';

<template>
  <div class="grid-story__container">

    <Grid
      @align="center"
      @condensed={{false}}
      @fullWidth={{false}}
      @narrow={{false}}
      @withRowGap={{true}}
      as |g|
    >
      <g.Column @sm={{4}} @md={{8}} @lg={{16}}>
        <g.Grid @withRowGap={{true}} as |sub|>
          <sub.Column @sm={{4}} @md={{4}} @lg={{8}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{8}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{8}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{8}} />
        </g.Grid>
      </g.Column>
      <g.Column @sm={{4}} @md={{8}} @lg={{16}}>
        <g.Grid @withRowGap={{true}} @narrow={{true}} as |sub|>
          <sub.Column @sm={{4}} @md={{4}} @lg={{8}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{8}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{8}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{8}} />
        </g.Grid>
      </g.Column>
      <g.Column @sm={{4}} @md={{8}} @lg={{16}}>
        <g.Grid @withRowGap={{true}} @condensed={{true}} as |sub|>
          <sub.Column @sm={{4}} @md={{4}} @lg={{8}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{8}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{8}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{8}} />
        </g.Grid>
      </g.Column>
    </Grid>

  </div>
</template>
```

### Mixed Gutter Modes

`ColumnHang` renders content that hangs into the gutter, so text stays aligned across grids that use different gutter modes: here "Text" starts at the same distance from its column in the narrow and condensed subgrids as in the wide ones.

```gts
import { Grid } from 'carbon-components-ember/components';

<template>
  <div class="grid-story__container">

    <Grid
      @align="center"
      @condensed={{false}}
      @fullWidth={{false}}
      @narrow={{false}}
      @withRowGap={{false}}
      as |g|
    >
      <g.Column @span={{8}}>
        <g.Grid as |wide|>
          <wide.Column @span={{8}}>
            <wide.Grid @narrow={{true}} as |narrow|>
              <narrow.Column><narrow.ColumnHang
                >Text</narrow.ColumnHang></narrow.Column>
              <narrow.Column><narrow.ColumnHang
                >Text</narrow.ColumnHang></narrow.Column>
              <narrow.Column><narrow.ColumnHang
                >Text</narrow.ColumnHang></narrow.Column>
              <narrow.Column><narrow.ColumnHang
                >Text</narrow.ColumnHang></narrow.Column>
              <narrow.Column @span={{4}}>
                <narrow.Grid as |inner|>
                  <inner.Column>Text</inner.Column>
                  <inner.Column>Text</inner.Column>
                  <inner.Column @span={{2}}>
                    <inner.Grid @condensed={{true}} as |condensed|>
                      <condensed.Column><condensed.ColumnHang
                        >Text</condensed.ColumnHang></condensed.Column>
                      <condensed.Column><condensed.ColumnHang
                        >Text</condensed.ColumnHang></condensed.Column>
                    </inner.Grid>
                  </inner.Column>
                </narrow.Grid>
              </narrow.Column>
            </wide.Grid>
          </wide.Column>
        </g.Grid>
      </g.Column>
    </Grid>
    <Grid
      @align="center"
      @fullWidth={{false}}
      @withRowGap={{false}}
      @narrow={{true}}
      as |g|
    >
      <g.Column @span={{8}}>
        <g.Grid as |wide|>
          <wide.Column @span={{4}} />
          <wide.Column @span={{4}}>
            <wide.Grid @narrow={{true}} as |narrow|>
              <narrow.Column><narrow.ColumnHang
                >Text</narrow.ColumnHang></narrow.Column>
              <narrow.Column><narrow.ColumnHang
                >Text</narrow.ColumnHang></narrow.Column>
              <narrow.Column><narrow.ColumnHang
                >Text</narrow.ColumnHang></narrow.Column>
              <narrow.Column><narrow.ColumnHang
                >Text</narrow.ColumnHang></narrow.Column>
            </wide.Grid>
          </wide.Column>
        </g.Grid>
      </g.Column>
    </Grid>

  </div>
</template>
```

### Grid Start End

Instead of an offset, a column can be placed on explicit grid lines with `start` and `end`.

```gts
import { Grid } from 'carbon-components-ember/components';

<template>
  <div class="grid-story__container">

    <Grid
      @align="center"
      @condensed={{false}}
      @fullWidth={{false}}
      @narrow={{false}}
      @withRowGap={{false}}
      as |g|
    >
      <g.Column
        @sm={{hash span=1 start=4}}
        @md={{hash span=2 start=7}}
        @lg={{hash span=4 start=13}}
      >
        span, start
      </g.Column>
      <g.Column
        @sm={{hash span=2 end=5}}
        @md={{hash span=4 end=9}}
        @lg={{hash span=8 end=17}}
      >
        span, end
      </g.Column>
      <g.Column
        @sm={{hash start=1 end=4}}
        @md={{hash start=3 end=9}}
        @lg={{hash start=5 end=17}}
      >
        start, end
      </g.Column>
    </Grid>

  </div>
</template>
```

### Offset

Pass an object with `span` and `offset` to push a column to the right.

```gts
import { Grid } from 'carbon-components-ember/components';

<template>
  <div class="grid-story__container">

    <Grid
      @align="center"
      @condensed={{false}}
      @fullWidth={{false}}
      @narrow={{false}}
      @withRowGap={{false}}
      as |g|
    >
      <g.Column
        @sm={{hash span=1 offset=3}}
        @md={{hash span=2 offset=6}}
        @lg={{hash span=4 offset=12}}
      >
        offset
      </g.Column>
      <g.Column
        @sm={{hash span=2 offset=2}}
        @md={{hash span=4 offset=4}}
        @lg={{hash span=8 offset=8}}
      >
        offset
      </g.Column>
      <g.Column
        @sm={{hash span=3 offset=1}}
        @md={{hash span=6 offset=2}}
        @lg={{hash span=12 offset=4}}
      >
        offset
      </g.Column>
      <g.Column @sm={{hash span=4}} @md={{hash span=8}} @lg={{hash span=16}}>
        no offset
      </g.Column>
      <g.Column
        @sm={{hash span="25%" offset=1}}
        @md={{hash span="50%" offset=2}}
        @lg={{hash span="75%" offset=4}}
      >
        percentage span
      </g.Column>
    </Grid>

  </div>
</template>
```

### Alignment

`@align` positions the grid within its container. It defaults to `center`. `@align` only has room to move the grid once its container is wider than the grid’s own max width, so these are in a container wider than that: scroll sideways to see all of it.

```gts
import { Grid } from 'carbon-components-ember/components';

<template>
  <div class="grid-story__container">

    <h2 class="cds--label grid-story__heading">start</h2>
    <div class="grid-story__wide">
      <Grid @align="start" as |g|>
        <g.Column @sm={{4}}>Column</g.Column>
      </Grid>
    </div>
    <h2 class="cds--label grid-story__heading">end</h2>
    <div class="grid-story__wide">
      <Grid @align="end" as |g|>
        <g.Column @sm={{4}}>Column</g.Column>
      </Grid>
    </div>

  </div>
</template>
```

### With Grid Settings

`GridSettings` renders no markup of its own. It yields `Grid`, `Column`, `Row` and `ColumnHang` as Carbon React’s `GridSettings` context sets them up: the `Column` for `@mode`’s grid, here the CSS Grid. Passing `@subgrid={{true}}` makes the yielded `Grid` render as a subgrid of a surrounding CSS Grid.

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
