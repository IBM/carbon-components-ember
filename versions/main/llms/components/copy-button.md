# CopyButton

`CopyButton` is an icon-only button that shows a "Copied!" tooltip when it's clicked. It copies nothing itself, as in Carbon React: copy with the `copyToClipboard` modifier (`text` or `target`), imported from `carbon-components-ember/modifiers/copy-to-clipboard`, or in an `{{on "click"}}` handler. A click handler that prevents the default skips the feedback, and the copy too when it comes before the modifier. `@size` sizes the button. `CodeSnippet` uses it for its copy button.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/copy-button.gts) | [Usage guidelines](https://www.carbondesignsystem.com/patterns/common-actions/#copy)

```js
import { CopyButton } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@align` | `"top-left" \| "top-right" \| "bottom-left" \| "bottom-right" \| "left-bottom" \| "left-top" \| "right-bottom" \| "right-top" \| "top" \| "top-start" \| "top-end" \| "bottom" \| "bottom-start" \| "bottom-end" \| "left" \| "left-start" \| "left-end" \| "right" \| "right-start" \| "right-end"` | `'bottom'` | How the tooltip aligns with the button. |
| `@as` | `keyof HTMLElementTagNameMap` |  | Button's `@as`, which Carbon React's CopyButton passes on. |
| `@autoAlign` | `boolean` |  | **Experimental**: keeps the tooltip in view. |
| `@badgeCount` | `number` |  | IconButton's `@badgeCount`. |
| `@dangerDescription` | `string` |  | Describes what a danger button does, for assistive technology. |
| `@disabled` | `boolean` |  | Disables the button. |
| `@feedback` | `string` | `'Copied!'` | Shown in the tooltip once the button is clicked. |
| `@feedbackTimeout` | `number` | `2000` | How long the feedback shows, in milliseconds. |
| `@href` | `string` |  | Renders a link to this URL, styled as the button. |
| `@iconDescription` | `string` | `'Copy to clipboard'` | Names the button, and is its tooltip until the feedback shows. Defaults to `'Copy to clipboard'`. |
| `@isExpressive` | `boolean` |  | Button's `@isExpressive`, which Carbon React's CopyButton passes on. |
| `@isSelected` | `boolean` |  | Marks a ghost button as selected, with `aria-pressed`. |
| `@kind` | `"primary" \| "secondary" \| "tertiary" \| "ghost" \| "danger" \| "danger--primary" \| "danger--tertiary" \| "danger--ghost"` |  | The button's kind. Without one it has no kind class and keeps the copy button's own colors, as in Carbon React. |
| `@renderIcon` | `IconComponent` |  | An icon to render in the button, as Button's `@renderIcon`. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs" \| "xl" \| "2xl"` |  | The button's size. |

## Element

`...attributes` are applied to `HTMLButtonElement | HTMLAnchorElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

The `copyToClipboard` modifier on it copies the text, and the button then shows `@feedback`, "Copied!" by default, in its tooltip.

```gts
import { CopyButton } from 'carbon-components-ember/components';
import copyToClipboard from 'carbon-components-ember/modifiers/copy-to-clipboard';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <div class="copy-button-story__padded">

    <CopyButton
      {{on "click" onClick}}
      {{copyToClipboard text="console.log('hello world');"}}
    />

  </div>
</template>
```

### Custom Feedback

`@iconDescription` sets the accessible name and tooltip label shown before a copy, defaulting to `'Copy to clipboard'`. `@feedback` sets the tooltip label shown after a copy, defaulting to `'Copied!'`, and `@feedbackTimeout` controls how long (in ms) it stays visible before reverting, defaulting to `2000`.

```gts
import { CopyButton } from 'carbon-components-ember/components';
import copyToClipboard from 'carbon-components-ember/modifiers/copy-to-clipboard';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <div class="copy-button-story__padded">

    <CopyButton
      @feedback="Duplicated!"
      @feedbackTimeout={{1000}}
      @iconDescription="Duplicate"
      {{on "click" onClick}}
      {{copyToClipboard text="console.log('hello world');"}}
    />

  </div>
</template>
```

### Align Top

`@align` and `@autoAlign` behave the same as on `Popover`/`Tooltip`.

```gts
import { CopyButton } from 'carbon-components-ember/components';
import copyToClipboard from 'carbon-components-ember/modifiers/copy-to-clipboard';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <div class="copy-button-story__padded">

    <CopyButton
      @align="top"
      {{on "click" onClick}}
      {{copyToClipboard text="console.log('hello world');"}}
    />

  </div>
</template>
```

### Disabled

```gts
import { CopyButton } from 'carbon-components-ember/components';
import copyToClipboard from 'carbon-components-ember/modifiers/copy-to-clipboard';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <div class="copy-button-story__padded">

    <CopyButton
      @disabled={{true}}
      {{on "click" onClick}}
      {{copyToClipboard text="console.log('hello world');"}}
    />

  </div>
</template>
```
