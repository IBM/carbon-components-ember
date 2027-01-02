# Layer

The `Layer` component renders content on a specific Carbon layer. Each layer has a set of token values associated with it, which other components (like `Tile`) key off of to determine their own background. You can use these tokens directly, or use contextual tokens from Carbon's styles package like `$layer` or `$field`.

A `Layer` inside another is one level up, to three levels deep; past that, the level stays at the third. A `Theme` starts again from the page's level. `CurrentLayer` tells a component which level it's on, as Carbon React's `useLayer` hook does.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/layer.gts)

```js
import { Layer } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@as` | `keyof HTMLElementTagNameMap` | `'div'` | Specify the element type to render. |
| `@level` | `0 \| 2 \| 1` |  | Specify the layer level and override any existing level based on hierarchy. Defaults to one more than the `Layer` around it, or `1` outside one, since the page is the first layer (`<Theme>` applies `cds--layer-one`). |
| `@withBackground` | `boolean` | `false` | Applies a background color set to the layer's `$layer-background` token |

## Blocks

- default block: Yields a `Layer` pre-bound to the next level, as a nested `<Layer>` is. It also works with server-side rendering, where a nested `<Layer>` can't find the one around it.
  - yields `Layer` (component)

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

Each `Layer` renders what it holds on the next layer, so nested `Layer`s step through the layer tokens. The first box is outside any `Layer`.

```gts
import { Layer } from 'carbon-components-ember/components';

<template>
  <div class="layer-story__box">Workspace settings</div>
  <Layer>
    <div class="layer-story__box">Workspace settings</div>
    <Layer>
      <div class="layer-story__box">Workspace settings</div>
    </Layer>
  </Layer>
</template>
```

### With Background

Passing `@withBackground` applies a background color using the layer's background token, so you don't need to set one manually.

```gts
import { Layer } from 'carbon-components-ember/components';

<template>
  <div class="layer-story__box-no-background">Workspace settings</div>
  <Layer @withBackground={{true}}>
    <div class="layer-story__box-no-background">Workspace settings</div>
    <Layer @withBackground={{true}}>
      <div class="layer-story__box-no-background">Workspace settings</div>
    </Layer>
  </Layer>
</template>
```

### Custom Level

Override the rendered level with `@level` (`0`, `1`, or `2`).

```gts
import { Layer } from 'carbon-components-ember/components';

<template>
  <Layer @level={{2}}>
    <div class="layer-story__box">Workspace settings</div>
  </Layer>
</template>
```

### Reset Level

A nested `Layer` can use `@level` to reset back to the first layer regardless of nesting.

```gts
import { Layer } from 'carbon-components-ember/components';

<template>
  <Layer>
    <div class="layer-story__box">Workspace settings (layer two)</div>
    <Layer @level={{0}}>
      <div class="layer-story__box">Workspace settings (reset to layer one)</div>
    </Layer>
  </Layer>
</template>
```

### useLayer

`CurrentLayer` yields the `level` of the layer it's on, like React's `useLayer` hook, however deep inside the `Layer` it is.

```gts
import { CurrentLayer, Layer } from 'carbon-components-ember/components';

<template>
  <CurrentLayer as |layer|>
    <div class="layer-story__box">Current layer level: {{layer.level}}</div>
  </CurrentLayer>
  <Layer>
    <CurrentLayer as |layer|>
      <div class="layer-story__box">Current layer level: {{layer.level}}</div>
    </CurrentLayer>
  </Layer>
</template>
```
