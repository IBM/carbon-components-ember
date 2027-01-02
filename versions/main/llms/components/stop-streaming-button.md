# Prompt line/Stop streaming button

`StopStreamingButton` stops a response while it streams. `InputSendControl` renders it in place of its send button, so reach for that one first; use this one to put a stop button somewhere else. Listen for clicks with `{{on "click"}}`.

```js
import { StopStreamingButton } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@label` (required) | `string` |  | Names the button, in its tooltip. |
| `@tooltipAlignment` | `"top-left" \| "top-right" \| "bottom-left" \| "bottom-right" \| "left-bottom" \| "left-top" \| "right-bottom" \| "right-top" \| "top" \| "top-start" \| "top-end" \| "bottom" \| "bottom-start" \| "bottom-end" \| "left" \| "left-start" \| "left-end" \| "right" \| "right-start" \| "right-end"` | `'top'` | How the tooltip lines up with the button. |
| `@disabled` | `boolean` | `false` | `true` to disable the button. |

## Element

`...attributes` are applied to `HTMLButtonElement | HTMLAnchorElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { StopStreamingButton } from 'carbon-components-ember/ai-chat';

const onStop = (...values: unknown[]) => console.log('onStop', ...values);

<template>
  <StopStreamingButton
    @label="Stop response"
    @disabled={{false}}
    {{on "click" onStop}}
  />
</template>
```

### Disabled

```gts
import { StopStreamingButton } from 'carbon-components-ember/ai-chat';

const onStop = (...values: unknown[]) => console.log('onStop', ...values);

<template>
  <StopStreamingButton
    @label="Stop response"
    @disabled={{true}}
    {{on "click" onStop}}
  />
</template>
```
