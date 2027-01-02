# TruncatedText

Text cut off after a number of lines, as Carbon React's `TruncatedText`, which it exports from v12. Import it from `carbon-components-ember/components`. Give it the text as `@value` and the lines to show as `@lines` (2 by default). Once the text is cut off, the `tooltip` type, the default, shows all of it in a tooltip, and the `expand` type adds a toggle labelled `@expandLabel` and `@collapseLabel` that shows all of it in place.

```js
import { TruncatedText } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@align` | `"top-left" \| "top-right" \| "bottom-left" \| "bottom-right" \| "left-bottom" \| "left-top" \| "right-bottom" \| "right-top" \| "top" \| "top-start" \| "top-end" \| "bottom" \| "bottom-start" \| "bottom-end" \| "left" \| "left-start" \| "left-end" \| "right" \| "right-start" \| "right-end"` | `'top'` | Where the tooltip variant's tooltip sits. |
| `@autoAlign` | `boolean` |  | Whether the tooltip variant's tooltip moves to stay in view. |
| `@collapseLabel` | `string` |  | The expand variant's toggle label once the text is expanded. |
| `@expandLabel` | `string` |  | The expand variant's toggle label while the text is truncated. |
| `@id` | `string` |  | The text's id. Defaults to `cds--truncated-text-default-id-` and a unique suffix. |
| `@lines` | `number` | `2` | The lines to show before truncating. |
| `@type` | `"expand" \| "tooltip"` | `'tooltip'` | How to show all of the text once it's truncated: in a `tooltip`, or with a toggle that expands it. |
| `@value` | `string` |  | The text. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### With Tooltip

With `@type="tooltip"`, the default, text cut off after `@lines` lines shows all of it in a tooltip.

```gts
import { TruncatedText } from 'carbon-components-ember/components';

<template>
  <div class="truncated-text-story__viewport">
    <TruncatedText
      @align="top"
      @autoAlign={{false}}
      @collapseLabel="View less"
      @expandLabel="View more"
      @id="example-id"
      @lines={{3}}
      @type="tooltip"
      @value="Buttons are used to initialize an action, either in the background or foreground of an experience. There are several kinds of buttons. Primary buttons should be used for the principle call to action on the page. Secondary buttons should be used for secondary actions on each page. Danger buttons should be used for a negative action (such as Delete) on the page. Modify the behavior of the button by changing its event properties. Small buttons may be used when there is not enough space for a regular sized button. This issue is most found in tables. Small button should have three words or less. When words are not enough, icons can be used in buttons to better communicate what the button does. Icons are always paired with text."
    />
  </div>
</template>
```

### With Expand

```gts
import { TruncatedText } from 'carbon-components-ember/components';

<template>
  <div class="truncated-text-story__viewport">
    <TruncatedText
      @align="top"
      @autoAlign={{false}}
      @collapseLabel="View less"
      @expandLabel="View more"
      @id="example-id"
      @lines={{3}}
      @type="expand"
      @value="Buttons are used to initialize an action, either in the background or foreground of an experience. There are several kinds of buttons. Primary buttons should be used for the principle call to action on the page. Secondary buttons should be used for secondary actions on each page. Danger buttons should be used for a negative action (such as Delete) on the page. Modify the behavior of the button by changing its event properties. Small buttons may be used when there is not enough space for a regular sized button. This issue is most found in tables. Small button should have three words or less. When words are not enough, icons can be used in buttons to better communicate what the button does. Icons are always paired with text."
    />
  </div>
</template>
```
