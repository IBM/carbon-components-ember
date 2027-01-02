# Message item shell/Inline error

`InlineError` is an error row: an error icon followed by error text. The default block holds the text, as plain text or as a `Markdown` when it needs markdown. `@iconLabel` names the icon in the host's language; without it the icon is hidden from assistive technology.

```js
import { InlineError } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@iconLabel` | `string` |  | Accessible label for the error icon. Without one the icon is hidden from assistive technology. |

## Blocks

- default block: The error text, as plain text or a `Markdown`.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { InlineError, Markdown } from 'carbon-components-ember/ai-chat';

<template>
  <InlineError @iconLabel="Error">
    <Markdown
      @markdown="There was an error displaying this content"
      @removeHTML={{true}}
    />
  </InlineError>
</template>
```

### With Markdown

```gts
import { InlineError, Markdown } from 'carbon-components-ember/ai-chat';

<template>
  <InlineError @iconLabel="Error">
    <Markdown
      @markdown="Something went wrong. [Try again](https://www.carbondesignsystem.com/) or contact **support**."
      @removeHTML={{true}}
    />
  </InlineError>
</template>
```
