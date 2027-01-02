# Grid/Column

A column of the 2x Grid. Render the `Column` yielded by `Grid`, `FlexGrid` or `GridSettings`, which is set up for its grid: in the CSS Grid it's a direct child of the `Grid`, in the flexbox grid it goes inside a `Row`.

Each breakpoint arg (`@sm`, `@md`, `@lg`, `@xlg`, `@max`) takes `true` (an equal share of the remaining space), a number of columns, or an object like `{{hash span=4 offset=2}}`. In the CSS Grid a column also takes a percentage (`'25%'` ... `'100%'`), `start`/`end` grid lines, and a breakpoint-independent `@span`. See *Elements/Grid* for examples.

```js
import { Column } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@as` | `keyof HTMLElementTagNameMap` | `'div'` | The element to render. |
| `@mode` | `"flexbox" \| "css-grid"` | `'flexbox'` | Which grid the column is in. The `Column` a `Grid`, `FlexGrid` or `GridSettings` yields has it set. |
| `@sm` | `ColumnSpanSimple \| ColumnSpanObject` |  | Specify column span for the `sm` breakpoint (up to 671px). This breakpoint supports 4 columns by default. |
| `@md` | `ColumnSpanSimple \| ColumnSpanObject` |  | Specify column span for the `md` breakpoint (up to 1055px). This breakpoint supports 8 columns by default. |
| `@lg` | `ColumnSpanSimple \| ColumnSpanObject` |  | Specify column span for the `lg` breakpoint (up to 1311px). This breakpoint supports 16 columns by default. |
| `@xlg` | `ColumnSpanSimple \| ColumnSpanObject` |  | Specify column span for the `xlg` breakpoint (up to 1583px). This breakpoint supports 16 columns by default. |
| `@max` | `ColumnSpanSimple \| ColumnSpanObject` |  | Specify column span for the `max` breakpoint. This breakpoint supports 16 columns by default. |
| `@span` | `ColumnSpanSimple \| ColumnSpanObject` |  | Specify a constant column span, start, or end value that does not change based on breakpoint. Only applies in `css-grid` mode. |

## Blocks

- default block

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { Column, FlexGrid, Grid } from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';
import type { ColumnSignature } from 'carbon-components-ember/components/grid/column';

const Columns: TOC<{ Args: { args: ColumnSignature['Args'] } }> = <template>
  <Column
    @as={{@args.as}}
    @mode={{@args.mode}}
    @sm={{@args.sm}}
    @md={{@args.md}}
    @lg={{@args.lg}}
    @xlg={{@args.xlg}}
    @max={{@args.max}}
    @span={{@args.span}}
    class="grid-column-story__focus-outline"
  >Column</Column>
  <Column @mode={{@args.mode}} @sm={{1}} @md={{2}} @lg={{4}}>Sibling</Column>
  <Column @mode={{@args.mode}} @sm={{1}} @md={{2}} @lg={{4}}>Sibling</Column>
</template>;

const isFlexbox = (mode: string | undefined) => mode === 'flexbox';

const args = { mode: 'css-grid', sm: 2, md: 4, lg: 8 };

<template>
  <div class="grid-story__container grid-flex-grid-story__container">

    {{#if (isFlexbox "css-grid")}}
      <FlexGrid as |g|>
        <g.Row><Columns @args={{args}} /></g.Row>
      </FlexGrid>
    {{else}}
      <Grid><Columns @args={{args}} /></Grid>
    {{/if}}

  </div>
</template>
```
