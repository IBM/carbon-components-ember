# Copy

`Copy` is Carbon React's Copy: a button whose tooltip shows `@feedback` for `@feedbackTimeout` when it's clicked. `@ariaLabel` names it and is its tooltip until then. It copies nothing itself: copy with the `{{copyToClipboard}}` modifier or a click handler (`{{on "click"}}`). A click handler that prevents the default skips the feedback.

```js
import { Copy } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@align` | `"top-left" \| "top-right" \| "bottom-left" \| "bottom-right" \| "left-bottom" \| "left-top" \| "right-bottom" \| "right-top" \| "top" \| "top-start" \| "top-end" \| "bottom" \| "bottom-start" \| "bottom-end" \| "left" \| "left-start" \| "left-end" \| "right" \| "right-start" \| "right-end"` | `'bottom'` | How the tooltip aligns with the button. |
| `@autoAlign` | `boolean` |  | **Experimental**: keeps the tooltip in view. |
| `@ariaLabel` | `string` |  | Names the button, and is its tooltip until the feedback shows: Carbon React's `aria-label`. Without it, the button has no accessible name. |
| `@disabled` | `boolean` |  | Disables the button. |
| `@feedback` | `string` | `'Copied!'` | Shown in the tooltip once the button is clicked. |
| `@feedbackTimeout` | `number` | `2000` | How long the feedback shows, in milliseconds. |

## Blocks

- default block: The button's content, such as an icon.

## Element

`...attributes` are applied to `HTMLButtonElement | HTMLAnchorElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { Copy } from 'carbon-components-ember/components';
import CopyIcon from 'carbon-components-ember/components/icons/copy';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <div class="copy-story__padded">

    <Copy
      @ariaLabel="Copy to clipboard"
      @align="bottom"
      @autoAlign={{false}}
      @disabled={{false}}
      @feedback="Copied!"
      @feedbackTimeout={{2000}}
      {{on "click" onClick}}
    >
      <CopyIcon />
    </Copy>

  </div>
</template>
```
