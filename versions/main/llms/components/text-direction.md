# preview_Text/TextDirection

Tells the `Text`s inside the direction around them, so one with the same `@dir` has no `dir` of its own, or decides the direction of each with `@getTextDirection`. It renders no element: for the direction of the layout, use `LayoutDirection`.

```js
import { TextDirection } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@dir` | `"auto" \| "ltr" \| "rtl"` | `'auto'` | The direction of what's around the `Text`s inside: `'ltr'`, `'rtl'` or `'auto'`. One with the same `@dir` needs no `dir` of its own, and has none. |
| `@getTextDirection` | `(text: string \| string[]) => TextDir` |  | Returns the direction of each `Text` inside, instead of its own `@dir`, and of the labels and other texts that components inside render. It gets the text, or a list where elements divide it: the texts between them. |

## Blocks

- default block

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

The page around the texts is right to left. The first one is too, so it has no `dir`. The second one follows its own text.

```gts
import {
  LayoutDirection,
  Text,
  TextDirection,
} from 'carbon-components-ember/components';

<template>
  <LayoutDirection @dir="rtl">
    <TextDirection @dir="rtl">
      <Text @as="p" @dir="rtl">
        المغلوطة حول استنكار النشوة وتمجيد الألم نشأت بالفعل، وسأعرض لك التفاصيل
        لتكتشف حقيقة وأساس تلك السعادة البشرية.
      </Text>
      <Text @as="p">Hello world</Text>
    </TextDirection>
  </LayoutDirection>
</template>
```
