# Layer/CurrentLayer

Yields the `level` of the layer it's on, as Carbon React's `useLayer` hook returns it: what a `Layer` in its place would have. Use it in a component that has to differ from layer to layer in more than Carbon's layer tokens, which already follow the `Layer`. It renders no element.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/current-layer.gts)

```js
import { CurrentLayer } from 'carbon-components-ember/components';
```

## Blocks

- default block: Yields the level a `Layer` here would have: `1` or `2`.
  - yields a hash:
    - `level`: `LayerLevel`

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

Inside a `Layer`, the level is `2`. Outside every one it is `1`, and it stops at `2`.

```gts
import { CurrentLayer, Layer } from 'carbon-components-ember/components';

<template>
  <Layer>
    <CurrentLayer as |layer|>
      <p>Level {{layer.level}}</p>
    </CurrentLayer>
  </Layer>
</template>
```
