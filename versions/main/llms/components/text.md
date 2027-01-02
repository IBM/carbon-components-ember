# preview_Text

`Text` renders content wrapped in an element with the appropriate `dir` attribute set (`auto` by default), so that bidirectional text (mixing left-to-right and right-to-left scripts) is displayed and aligned correctly. Use `@as` to change the element (defaults to `span`).

`TextDirection` sets the text direction in part of the page, and its `@getTextDirection` decides the direction of each text inside. Components render their own labels and other text arguments with a `dir` too, so they follow it. What you pass to a component in a block may not have one: use `Text` there.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/text.gts)

```js
import { Text } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@as` | `keyof HTMLElementTagNameMap` | `'span'` | The element to render. |
| `@dir` | `"auto" \| "ltr" \| "rtl"` | `'auto'` | The text direction: `'ltr'`, `'rtl'` or `'auto'`, which follows the text. The `@getTextDirection` of a `TextDirection` around it decides instead, if it has one. |

## Blocks

- default block

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`Text` sets the `dir` attribute on its content, `auto` unless `@dir` says otherwise, so right-to-left text lines up on its own.

```gts
import { Text } from 'carbon-components-ember/components';

<template>
  <p>
    <Text>Hello world</Text>
  </p>
  <p>
    <Text>لكن لا بد أن أوضح لك أن كل</Text>
  </p>
</template>
```

### Layout And Text

`LayoutDirection` sets the layout direction of what it wraps, independently of the text direction: a right-to-left `LayoutDirection` inside a left-to-right one.

```gts
import { LayoutDirection, Text } from 'carbon-components-ember/components';

<template>
  <LayoutDirection @dir="ltr">
    <p>
      Ipsum ipsa repellat doloribus magni architecto totam Laborum maxime
      ratione nobis voluptatibus facilis nostrum, necessitatibus magnam Maxime
      esse consequatur nemo sit repellat Dignissimos rem nobis hic reprehenderit
      ducimus? Fuga voluptatem?
    </p>
    <LayoutDirection @dir="rtl">
      <Text @as="p">
        المغلوطة حول استنكار النشوة وتمجيد الألم نشأت بالفعل، وسأعرض لك التفاصيل
        لتكتشف حقيقة وأساس تلك السعادة البشرية، فلا أحد يرفض أو يكره أو يتجنب
        الشعور بالسعادة، ولكن بفضل هؤ.
      </Text>
    </LayoutDirection>
    <p>
      Ipsum ipsa repellat doloribus magni architecto totam Laborum maxime
      ratione nobis voluptatibus facilis nostrum, necessitatibus magnam Maxime
      esse consequatur nemo sit repellat Dignissimos rem nobis hic reprehenderit
      ducimus? Fuga voluptatem?
    </p>
  </LayoutDirection>
</template>
```

### Set Text Direction

`TextDirection` sets the text direction in part of the page. Its `@getTextDirection` gets each text inside, the components' own labels too, and returns its direction: here `ltr` for the legend.

```gts
import {
  RadioButtonGroup,
  TextDirection,
} from 'carbon-components-ember/components';

import type { GetTextDirection } from 'carbon-components-ember/components/text-direction';

const legendText = 'הכותרת שלי!';

const legendLeftToRight: GetTextDirection = (text) =>
  text === legendText ? 'ltr' : 'auto';

<template>
  <TextDirection @getTextDirection={{legendLeftToRight}}>
    <RadioButtonGroup
      class="text-story__group"
      @legendText={{legendText}}
      @name="radio-button-group"
      @defaultSelected="radio-1"
      as |Radio|
    >
      <Radio @labelText="שלום עולם Option 1" @value="radio-1" />
      <Radio @labelText="שלום עולם Option 2" @value="radio-2" />
      <Radio @labelText="שלום עולם Option 3" @value="radio-3" />
    </RadioButtonGroup>
  </TextDirection>
</template>
```
