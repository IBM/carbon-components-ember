# Skeleton/AISkeleton

Skeletons for content that AI is generating: `AISkeletonText`, `AISkeletonPlaceholder` and `AISkeletonIcon` are `SkeletonText`, `SkeletonPlaceholder` and `SkeletonIcon` with the AI gradient. Size the placeholder and the icon with a `style` or `class` attribute.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/ai-skeleton-text.gts)

```js
import { AISkeletonText } from 'carbon-components-ember/components';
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

### AI Skeleton Icon

`AISkeletonIcon` is `SkeletonIcon` with the AI gradient. Size it with a `class` attribute.

```gts
import { AISkeletonIcon } from 'carbon-components-ember/components';

<template>
  <AISkeletonIcon class="ai-skeleton-story__icon" />
  <AISkeletonIcon class="ai-skeleton-story__icon-small" />
</template>
```

### AI Skeleton Placeholder

`AISkeletonPlaceholder` is `SkeletonPlaceholder` with the AI gradient. Size it with a `class` attribute.

```gts
import { AISkeletonPlaceholder } from 'carbon-components-ember/components';

<template><AISkeletonPlaceholder /></template>
```

### AI Skeleton Text

`AISkeletonText` is `SkeletonText` with the AI gradient, and takes its arguments.

```gts
import { AISkeletonText } from 'carbon-components-ember/components';

<template><AISkeletonText /></template>
```
