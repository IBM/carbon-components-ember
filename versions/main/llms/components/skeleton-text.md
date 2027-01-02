# Skeleton/SkeletonText

A placeholder for text while content is loading. Use `@heading` for a larger line, or `@paragraph` with `@lineCount` for several lines of varying width.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/skeleton-text.gts) | [Usage guidelines](https://www.carbondesignsystem.com/patterns/loading-pattern/#skeleton-states)

```js
import { SkeletonText } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@heading` | `boolean` | `false` | Generates skeleton text at a larger size. |
| `@lineCount` | `number` | `3` | The number of lines shown if paragraph is true. |
| `@paragraph` | `boolean` | `false` | Set this to true to generate multiple lines of text. |
| `@width` | `string` | `'100%'` | Width (in px or %) of single line of text or max-width of paragraph lines. |

## Element

`...attributes` are applied to `HTMLParagraphElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`SkeletonText` stands in for a line of text while it loads, `@width` wide. `@heading` and `@paragraph` (with `@lineCount`) shape it into a heading or a paragraph.

```gts
import { SkeletonText } from 'carbon-components-ember/components';

<template>
  <SkeletonText
    @heading={{false}}
    @paragraph={{false}}
    @width="100%"
    @lineCount={{3}}
  />
</template>
```

### Heading

```gts
import { SkeletonText } from 'carbon-components-ember/components';

<template><SkeletonText @heading={{true}} /></template>
```

### Paragraph

```gts
import { SkeletonText } from 'carbon-components-ember/components';

<template><SkeletonText @paragraph={{true}} @lineCount={{3}} /></template>
```
