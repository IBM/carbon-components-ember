# FlexGrid

The Flexbox flavour of the 2x Grid: a grid renders one or more `Row`s, and each `Row` renders one or more `Column`s. `Grid` renders it too when the `enable-css-grid` feature flag is off, as in Carbon React. See *Elements/Grid* for the column span shorthand and the CSS Grid.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/grid/flex-grid.gts) | [Usage guidelines](https://carbondesignsystem.com/elements/2x-grid/overview/)

```js
import { FlexGrid } from 'carbon-components-ember/components';
```

## Gutter modes

The [gutter](https://carbondesignsystem.com/elements/2x-grid/overview/#gutters) between columns is 32px wide by default. With `@narrow={{true}}`, columns hang 16px into it, which lines their text up with the text of components such as tiles. With `@condensed={{true}}`, it's 1px wide. The same arguments on a `Row` change that row only, so one grid can mix them, as [Mixed Gutter Modes](#mixed-gutter-modes) does.

## FAQ

### How can I hide columns at a certain breakpoint?

Give the `Column` a span of `0` there, such as `@sm={{0}}`.

### Can I nest FlexGrid components?

No. Use the CSS `Grid`, which has subgrids.

### Why are the FlexGrid styles not working?

Carbon's compiled stylesheet leaves them out, so they're in this package's: check that the app imports `carbon-components-ember/styles.css` too.

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@as` | `keyof HTMLElementTagNameMap` | `'div'` | The element to render. |
| `@align` | `"start" \| "end" \| "center"` |  | Taken for parity with Carbon React; alignment only applies to the CSS Grid, so it has no effect here. |
| `@condensed` | `boolean` | `false` | Collapse the gutter to 1px. Useful for fluid layouts. Rows have 1px of margin between them to match gutter. |
| `@fullWidth` | `boolean` | `false` | Remove the default max width that the grid has set |
| `@narrow` | `boolean` | `false` | Container hangs 16px into the gutter. Useful for typographic alignment with and without containers. |
| `@withRowGap` | `boolean` | `false` | Add a row gap to the grid that matches the current gutter size. This is useful when you want consistent vertical spacing between rows. |

## Blocks

- default block
  - yields `grid` (`GridBlock`)

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Auto Columns

A `Column` with no span arguments is an auto column: the columns of a `Row` share its width equally, so four of them take 25% each.

```gts
import { FlexGrid } from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';

const DemoContent: TOC<{ Blocks: { default: [] } }> = <template>
  <div class="grid-flex-grid-story__cell">
    {{yield}}
  </div>
</template>;

<template>
  <div class="grid-flex-grid-story__container">

    <FlexGrid
      @condensed={{false}}
      @fullWidth={{false}}
      @narrow={{false}}
      @withRowGap={{false}}
      as |g|
    >
      <g.Row>
        <g.Column><DemoContent>Span 25%</DemoContent></g.Column>
        <g.Column><DemoContent>Span 25%</DemoContent></g.Column>
        <g.Column><DemoContent>Span 25%</DemoContent></g.Column>
        <g.Column><DemoContent>Span 25%</DemoContent></g.Column>
      </g.Row>
    </FlexGrid>

  </div>
</template>
```

### Responsive Grid

`@sm`, `@md` and `@lg` set how many columns a `Column` spans at each breakpoint. A span of `0` hides the column at that breakpoint.

```gts
import { FlexGrid } from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';

const DemoContent: TOC<{ Blocks: { default: [] } }> = <template>
  <div class="grid-flex-grid-story__cell">
    {{yield}}
  </div>
</template>;

<template>
  <div class="grid-flex-grid-story__container">

    <FlexGrid
      @condensed={{false}}
      @fullWidth={{false}}
      @narrow={{false}}
      @withRowGap={{false}}
      as |g|
    >
      <g.Row>
        <g.Column @sm={{2}} @md={{4}} @lg={{6}}>
          <DemoContent>
            <p>Small: Span 2 of 4</p>
            <p>Medium: Span 4 of 8</p>
            <p>Large: Span 6 of 16</p>
          </DemoContent>
        </g.Column>
        <g.Column @sm={{2}} @md={{2}} @lg={{3}}>
          <DemoContent>
            <p>Small: Span 2 of 4</p>
            <p>Medium: Span 2 of 8</p>
            <p>Large: Span 3 of 16</p>
          </DemoContent>
        </g.Column>
        <g.Column @sm={{0}} @md={{2}} @lg={{3}}>
          <DemoContent>
            <p>Small: Span 0 of 4</p>
            <p>Medium: Span 2 of 8</p>
            <p>Large: Span 3 of 16</p>
          </DemoContent>
        </g.Column>
      </g.Row>
    </FlexGrid>

  </div>
</template>
```

### Offset

A breakpoint argument also takes `(hash span=… offset=…)` to offset a `Column` by some columns, here at `@sm`.

```gts
import { FlexGrid } from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';

const DemoContent: TOC<{ Blocks: { default: [] } }> = <template>
  <div class="grid-flex-grid-story__cell">
    {{yield}}
  </div>
</template>;

<template>
  <div class="grid-flex-grid-story__container">

    <FlexGrid
      @condensed={{false}}
      @fullWidth={{false}}
      @narrow={{false}}
      @withRowGap={{false}}
      as |g|
    >
      <g.Row>
        <g.Column @sm={{hash span=1 offset=3}}>
          <DemoContent>Small: offset 3</DemoContent>
        </g.Column>
        <g.Column @sm={{hash span=2 offset=2}}>
          <DemoContent>Small: offset 2</DemoContent>
        </g.Column>
        <g.Column @sm={{hash span=3 offset=1}}>
          <DemoContent>Small: offset 1</DemoContent>
        </g.Column>
        <g.Column @sm={{hash span=4 offset=0}}>
          <DemoContent>Small: offset 0</DemoContent>
        </g.Column>
      </g.Row>
    </FlexGrid>

  </div>
</template>
```

### Condensed

`@condensed` turns the gutter into 1px. A `Row` takes `@condensed` too, to condense only that row.

```gts
import { FlexGrid } from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';

const DemoContent: TOC<{ Blocks: { default: [] } }> = <template>
  <div class="grid-flex-grid-story__cell">
    {{yield}}
  </div>
</template>;

<template>
  <div class="grid-flex-grid-story__container">

    <FlexGrid
      @condensed={{true}}
      @fullWidth={{false}}
      @narrow={{false}}
      @withRowGap={{false}}
      as |g|
    >
      <g.Row>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
      </g.Row>
    </FlexGrid>

  </div>
</template>
```

### Condensed Columns

```gts
import { FlexGrid } from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';

const DemoContent: TOC<{ Blocks: { default: [] } }> = <template>
  <div class="grid-flex-grid-story__cell">
    {{yield}}
  </div>
</template>;

<template>
  <div class="grid-flex-grid-story__container">

    <FlexGrid @fullWidth={{false}} @withRowGap={{false}} as |g|>
      <g.Row>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
      </g.Row>
      <g.Row @condensed={{true}}>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
      </g.Row>
      <g.Row>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
      </g.Row>
    </FlexGrid>

  </div>
</template>
```

### Narrow

`@narrow` hangs the grid 16px into the gutter. A `Row` takes `@narrow` too, to narrow only that row.

```gts
import { FlexGrid } from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';

const DemoContent: TOC<{ Blocks: { default: [] } }> = <template>
  <div class="grid-flex-grid-story__cell">
    {{yield}}
  </div>
</template>;

<template>
  <div class="grid-flex-grid-story__container">

    <FlexGrid
      @condensed={{false}}
      @fullWidth={{false}}
      @narrow={{true}}
      @withRowGap={{false}}
      as |g|
    >
      <g.Row>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
      </g.Row>
    </FlexGrid>

  </div>
</template>
```

### Narrow Columns

```gts
import { FlexGrid } from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';

const DemoContent: TOC<{ Blocks: { default: [] } }> = <template>
  <div class="grid-flex-grid-story__cell">
    {{yield}}
  </div>
</template>;

<template>
  <div class="grid-flex-grid-story__container">

    <FlexGrid @fullWidth={{false}} @withRowGap={{false}} as |g|>
      <g.Row>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
      </g.Row>
      <g.Row @narrow={{true}}>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
      </g.Row>
      <g.Row>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
      </g.Row>
    </FlexGrid>

  </div>
</template>
```

### Full Width

`@fullWidth` removes the grid's maximum width, so it spans its container.

```gts
import { FlexGrid } from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';

const DemoContent: TOC<{ Blocks: { default: [] } }> = <template>
  <div class="grid-flex-grid-story__cell">
    {{yield}}
  </div>
</template>;

<template>
  <div class="grid-flex-grid-story__container">

    <FlexGrid
      @condensed={{false}}
      @fullWidth={{true}}
      @narrow={{false}}
      @withRowGap={{false}}
      as |g|
    >
      <g.Row>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
      </g.Row>
    </FlexGrid>

  </div>
</template>
```

### Mixed Gutter Modes

`@narrow` and `@condensed` on a `Row` set the gutter mode of that row alone: a wide, a narrow and a condensed row in one `FlexGrid`.

```gts
import { FlexGrid } from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';

const DemoContent: TOC<{ Blocks: { default: [] } }> = <template>
  <div class="grid-flex-grid-story__cell">
    {{yield}}
  </div>
</template>;

<template>
  <div class="grid-flex-grid-story__container">

    <FlexGrid @fullWidth={{false}} @withRowGap={{false}} as |g|>
      <g.Row>
        <g.Column><DemoContent>Wide</DemoContent></g.Column>
        <g.Column><DemoContent>Wide</DemoContent></g.Column>
        <g.Column><DemoContent>Wide</DemoContent></g.Column>
        <g.Column><DemoContent>Wide</DemoContent></g.Column>
      </g.Row>
      <g.Row @narrow={{true}}>
        <g.Column><DemoContent>Narrow</DemoContent></g.Column>
        <g.Column><DemoContent>Narrow</DemoContent></g.Column>
        <g.Column><DemoContent>Narrow</DemoContent></g.Column>
        <g.Column><DemoContent>Narrow</DemoContent></g.Column>
      </g.Row>
      <g.Row @condensed={{true}}>
        <g.Column><DemoContent>Condensed</DemoContent></g.Column>
        <g.Column><DemoContent>Condensed</DemoContent></g.Column>
        <g.Column><DemoContent>Condensed</DemoContent></g.Column>
        <g.Column><DemoContent>Condensed</DemoContent></g.Column>
      </g.Row>
    </FlexGrid>

  </div>
</template>
```

### Default

The first docs-app example: a `FlexGrid` with one `Row` of auto columns, and one with responsive spans.

```gts
import { FlexGrid } from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';

const DemoContent: TOC<{ Blocks: { default: [] } }> = <template>
  <div class="grid-flex-grid-story__cell">
    {{yield}}
  </div>
</template>;

<template>
  <div class="grid-flex-grid-story__container">

    <FlexGrid
      @condensed={{false}}
      @fullWidth={{false}}
      @narrow={{false}}
      @withRowGap={{false}}
      as |g|
    >
      <g.Row>
        <g.Column><DemoContent>Column 1</DemoContent></g.Column>
        <g.Column><DemoContent>Column 2</DemoContent></g.Column>
        <g.Column><DemoContent>Column 3</DemoContent></g.Column>
        <g.Column><DemoContent>Column 4</DemoContent></g.Column>
      </g.Row>
    </FlexGrid>
    <br />
    <FlexGrid
      @condensed={{false}}
      @fullWidth={{false}}
      @narrow={{false}}
      @withRowGap={{false}}
      as |g|
    >
      <g.Row>
        <g.Column @sm={{2}} @md={{4}} @lg={{6}}>
          <DemoContent>Span 2 of 4 / 4 of 8 / 6 of 16</DemoContent>
        </g.Column>
        <g.Column @sm={{2}} @md={{4}} @lg={{10}}>
          <DemoContent>Span 2 of 4 / 4 of 8 / 10 of 16</DemoContent>
        </g.Column>
      </g.Row>
    </FlexGrid>

  </div>
</template>
```

### With Row Gap

`@withRowGap` adds vertical space between the `Row`s that matches the gutter: 32px wide, 16px narrow, 1px condensed.

```gts
import { FlexGrid } from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';

const DemoContent: TOC<{ Blocks: { default: [] } }> = <template>
  <div class="grid-flex-grid-story__cell">
    {{yield}}
  </div>
</template>;

<template>
  <div class="grid-flex-grid-story__container">

    <FlexGrid
      @condensed={{false}}
      @fullWidth={{false}}
      @narrow={{false}}
      @withRowGap={{true}}
      as |g|
    >
      <g.Row>
        <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
          <DemoContent>Row 1, Col 1</DemoContent>
        </g.Column>
        <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
          <DemoContent>Row 1, Col 2</DemoContent>
        </g.Column>
        <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
          <DemoContent>Row 1, Col 3</DemoContent>
        </g.Column>
        <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
          <DemoContent>Row 1, Col 4</DemoContent>
        </g.Column>
      </g.Row>
      <g.Row>
        <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
          <DemoContent>Row 2, Col 1</DemoContent>
        </g.Column>
        <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
          <DemoContent>Row 2, Col 2</DemoContent>
        </g.Column>
        <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
          <DemoContent>Row 2, Col 3</DemoContent>
        </g.Column>
        <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
          <DemoContent>Row 2, Col 4</DemoContent>
        </g.Column>
      </g.Row>
    </FlexGrid>

  </div>
</template>
```
