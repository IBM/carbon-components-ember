# Grid/Row

A row of the flexbox grid: render it (the `Row` yielded by `FlexGrid`) inside a `FlexGrid`, and the columns inside it. The CSS Grid has no rows. `@condensed` and `@narrow` change the gutter of a single row. See *Elements/FlexGrid* for examples.

```js
import { Row } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@as` | `keyof HTMLElementTagNameMap` | `'div'` | The element to render. |
| `@condensed` | `boolean` | `false` | Specify a single row as condensed. Rows that are adjacent and are condensed will have 2px of margin between them to match gutter. |
| `@narrow` | `boolean` | `false` | Specify a single row as narrow. The container will hang 16px into the gutter. |

## Blocks

- default block

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { FlexGrid, Row } from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';

const DemoContent: TOC<{ Blocks: { default: [] } }> = <template>
  <div class="grid-flex-grid-story__cell">
    {{yield}}
  </div>
</template>;

<template>
  <div class="grid-flex-grid-story__container">

    <FlexGrid as |g|>
      <Row @condensed={{false}} @narrow={{false}}>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
      </Row>
      <Row @condensed={{false}} @narrow={{false}}>
        <g.Column><DemoContent>1/2</DemoContent></g.Column>
        <g.Column><DemoContent>1/2</DemoContent></g.Column>
      </Row>
    </FlexGrid>

  </div>
</template>
```
