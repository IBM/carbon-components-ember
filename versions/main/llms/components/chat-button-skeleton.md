# Chat button/Skeleton

Loading placeholder for `ChatButton`.

```js
import { ChatButtonSkeleton } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@size` | `"sm" \| "md" \| "lg"` | `'lg'` | Button size. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Skeleton

```gts
import { ChatButtonSkeleton } from 'carbon-components-ember/ai-chat';

<template><ChatButtonSkeleton @size="md" /></template>
```

### Sizes

The default (`lg`), `md` and `sm` sizes side by side.

```gts
import { ChatButtonSkeleton } from 'carbon-components-ember/ai-chat';

<template>
  <div class="ai-chat-chat-button-skeleton-story__row">
    <ChatButtonSkeleton />
    <ChatButtonSkeleton @size="md" />
    <ChatButtonSkeleton @size="sm" />
  </div>
</template>
```
