# LayoutDirection

The `LayoutDirection` component sets the reading direction (`ltr` or `rtl`) for a part of the page. It renders a wrapper element with a `dir` attribute, which the browser natively cascades to descendant elements. `LayoutDirection` components can be nested to override the direction for a specific section of content.

The block receives `dir` and `isRTL` so nested content can react to the active direction, mirroring React's `useLayoutDirection` hook.

```js
import { LayoutDirection } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@as` | `keyof HTMLElementTagNameMap` | `'div'` | The element to render. |
| `@dir` (required) | `"ltr" \| "rtl"` |  | The direction of what's inside, `ltr` or `rtl`. |

## Blocks

- default block
  - yields a hash:
    - `dir`: `LayoutDirectionType`
    - `isRTL`: `boolean`

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { LayoutDirection } from 'carbon-components-ember/components';

<template>
  <LayoutDirection @dir="rtl">
    <p>مرحبا بالعالم</p>
  </LayoutDirection>
</template>
```

### Custom Element

Use `@as` to change the element type used to render the wrapper (defaults to `div`).

```gts
import { LayoutDirection } from 'carbon-components-ember/components';

<template>
  <LayoutDirection @dir="ltr" @as="span">
    Hello world
  </LayoutDirection>
</template>
```

### Nested

Nest `LayoutDirection` components to switch direction for part of a larger, oppositely-directioned block of content.

```gts
import { LayoutDirection } from 'carbon-components-ember/components';

<template>
  <LayoutDirection @dir="ltr">
    <p>
      Ipsum ipsa repellat doloribus magni architecto totam Laborum maxime
      ratione nobis voluptatibus facilis nostrum.
    </p>
    <LayoutDirection @dir="rtl">
      <p>
        المغلوطة حول استنكار النشوة وتمجيد الألم نشأت بالفعل، وسأعرض لك التفاصيل
        لتكتشف حقيقة وأساس تلك السعادة البشرية.
      </p>
    </LayoutDirection>
    <p>
      Ipsum ipsa repellat doloribus magni architecto totam Laborum maxime
      ratione nobis voluptatibus facilis nostrum.
    </p>
  </LayoutDirection>
</template>
```

### Reading The Current Direction

The block's `dir` and `isRTL` reflect the active direction, like React's `useLayoutDirection` hook.

```gts
import { LayoutDirection } from 'carbon-components-ember/components';

<template>
  <LayoutDirection @dir="rtl" as |ctx|>
    <p>Current direction: {{ctx.dir}} ({{if ctx.isRTL "RTL" "LTR"}})</p>
  </LayoutDirection>
</template>
```
