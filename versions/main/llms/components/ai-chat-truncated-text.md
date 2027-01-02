# Truncated text

`TruncatedText` clamps text (or arbitrary block content) to a maximum number of `@lines`, revealing the rest via a tooltip (`@type="tooltip"`, the default) or an inline expand/collapse toggle (`@type="expand"`).

Pass `@value` for plain text, or a block for rich content — the tooltip variant's label always uses `@value`, matching upstream.

```js
import { TruncatedText } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@align` | `"top-left" \| "top-right" \| "bottom-left" \| "bottom-right" \| "left-bottom" \| "left-top" \| "right-bottom" \| "right-top" \| "top" \| "top-start" \| "top-end" \| "bottom" \| "bottom-start" \| "bottom-end" \| "left" \| "left-start" \| "left-end" \| "right" \| "right-start" \| "right-end"` | `'top'` | Tooltip alignment when `@type` is `'tooltip'`. |
| `@autoalign` | `boolean` | `false` | Auto-align the tooltip so it stays within the viewport. |
| `@collapseLabel` | `string` |  | Label for the collapse ("show less") button in `'expand'` mode. |
| `@expandLabel` | `string` |  | Label for the expand ("show more") button in `'expand'` mode. |
| `@id` | `string` |  | The id of the text element, which the expand toggle controls. Defaults to a generated one. |
| `@lines` | `number` | `0` | Maximum number of lines to show before truncating. `0` is no limit. |
| `@type` | `"expand" \| "tooltip"` | `'tooltip'` | How the full text is revealed once truncated: a `'tooltip'` on hover/focus, or an inline `'expand'`/collapse toggle. |
| `@value` | `string` |  | The string to truncate. Ignored if a default block is passed. |

## Blocks

- default block: Alternative to `@value` for rich/slotted content.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { TruncatedText } from 'carbon-components-ember/ai-chat';

<template>
  <div class="ai-chat-truncated-text-story__container">

    <TruncatedText
      @align="top"
      @autoalign={{false}}
      @collapseLabel="Show less"
      @expandLabel="Show more"
      @id="truncated-text-default"
      @lines={{2}}
      @type="tooltip"
      @value="This is a long piece of text that demonstrates how truncated text reveals overflow content in a tooltip."
    />

  </div>
</template>
```

### Expand

```gts
import { TruncatedText } from 'carbon-components-ember/ai-chat';

<template>
  <div class="ai-chat-truncated-text-story__container">

    <TruncatedText
      @align="top"
      @autoalign={{false}}
      @collapseLabel="Show less"
      @expandLabel="Show more"
      @id="truncated-text-expand"
      @lines={{2}}
      @type="expand"
      @value="This is a long piece of text that demonstrates how truncated text reveals overflow content in a tooltip."
    />

  </div>
</template>
```
