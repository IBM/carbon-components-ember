# preview__Layout/LayoutConstraint

Applies layout constraints to its children that might differ from their own preference or from the surrounding `Layout` context. The constraints for each group (`@size` and `@density`) are passed as an object with any of the keys `min`, `default` and `max`, e.g. `{{hash default="sm" min="sm" max="lg"}}`.

```js
import { LayoutConstraint } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@as` | `keyof HTMLElementTagNameMap` | `'div'` | The element type to render LayoutConstraint as. |
| `@density` | `LayoutConstraintValue` |  | Specify the desired layout density constraints of this element's children. |
| `@size` | `LayoutConstraintValue` |  | Specify the desired layout size constraints of this element's children. |

## Blocks

- default block

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import {
  Layout,
  LayoutConstraint,
  TextInput,
} from 'carbon-components-ember/components';

const size = { default: 'sm', min: 'sm', max: 'lg' };

<template>
  <Layout @size="xl">
    <TextInput @labelText="Outside of LayoutConstraint" placeholder="xl" />
    <br />
    <LayoutConstraint @size={{size}}>
      <TextInput
        @labelText="Inside of LayoutConstraint"
        placeholder="Placeholder"
      />
    </LayoutConstraint>
  </Layout>
</template>
```
