# Tooltip

Tooltips display additional information upon hover or focus. The information should be contextual, useful, and nonessential. A tooltip is attached to the element yielded in its default block and shows after a short delay on hover, or immediately on keyboard focus. Pressing `Escape` dismisses it.

Use `@label` when the tooltip names the trigger (exposed as `aria-labelledby`), or `@description` when it adds extra information (exposed as `aria-describedby`). Put the block's `trigger` modifier on the trigger, so the name follows it if the element is replaced; without it, the first element in the block gets it. For rich content, use the `:content` block instead. Placement is controlled with `@align`.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/tooltip.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/tooltip/usage) | [Accessibility](https://www.carbondesignsystem.com/components/tooltip/accessibility)

```js
import { Tooltip } from 'carbon-components-ember/components';
```

## Toggletips vs Tooltips

They look alike, but open and close differently. A tooltip shows on hover or focus, for a short hint with nothing in it to interact with. A `Toggletip` opens on a click, or <kbd>Enter</kbd>, and stays open, so its content can have links and buttons.

## Customizing the content of a tooltip

Pick between `@label` and `@description` by what else names the trigger. When the tooltip is all there is, as for a button with only an icon, use `@label`. When the trigger has a name of its own and the tooltip adds to it, use `@description`.

The `<:content>` block takes markup, but nothing to interact with: the tooltip is read as the trigger's name or description, so screen reader users couldn't get to it.

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@align` | `"top-left" \| "top-right" \| "bottom-left" \| "bottom-right" \| "left-bottom" \| "left-top" \| "right-bottom" \| "right-top" \| "top" \| "top-start" \| "top-end" \| "bottom" \| "bottom-start" \| "bottom-end" \| "left" \| "left-start" \| "left-end" \| "right" \| "right-start" \| "right-end"` | `'top'` | Where the tooltip is placed relative to the trigger |
| `@label` | `string` |  | Label text identifying the trigger. It names the trigger element through `aria-labelledby` (use it for icon-only triggers). |
| `@description` | `string` |  | Description text for the trigger, linked through `aria-describedby` |
| `@alignmentAxisOffset` | `number` |  | **Experimental:** Offsets the tooltip along its alignment axis, as `Popover`'s `alignmentAxisOffset` does. |
| `@as` | `keyof HTMLElementTagNameMap` | `'span'` | The element type to render the outermost node as. |
| `@autoAlign` | `boolean` |  | **Experimental:** Keeps the tooltip within the viewport (or `autoAlignBoundary`, if provided), as `Popover`'s `autoAlign` does. Defaults to the `enable-v12-autoalign` feature flag. |
| `@autoAlignBoundary` | `Element \| "clippingAncestors" \| Element[] \| { x: number; y: number; width: number; height: number; }` |  | **Experimental:** Specify a bounding element to be used for autoAlign calculations. The viewport is used by default. |
| `@backgroundToken` | `"layer" \| "background"` |  | Specify the background token to use, as `Popover`'s does. |
| `@border` | `boolean` |  | Render a border on the tooltip. |
| `@caret` | `boolean` |  | Render a caret, as `Popover`'s `caret` does. |
| `@closeOnActivation` | `boolean` | `false` | Close the tooltip when the trigger is activated (click, Enter, Space) |
| `@defaultOpen` | `boolean` | `false` | Render the tooltip open on initial render |
| `@dropShadow` | `boolean` | `false` | Render a drop shadow on the tooltip |
| `@enterDelayMs` | `number` | `100` | Delay in ms before the tooltip shows on hover |
| `@highContrast` | `boolean` | `true` | Render with the high contrast theme |
| `@isTabTip` | `boolean` |  | Render the tab tip variant, as `Popover`'s `isTabTip` does. |
| `@leaveDelayMs` | `number` | `300` | Delay in ms before the tooltip hides after the pointer leaves |
| `@onRequestClose` | `() => void` |  | Called when focus leaves the tooltip, or on a click outside it while it's open, as `Popover`'s `onRequestClose` is. The tooltip closes itself either way. |

## Blocks

- default block: The trigger element the tooltip is attached to. Put `trigger` on it to name or describe it, as a trigger that comes, goes or changes needs; without it, the tooltip does that to the first element in the block.
  - yields `trigger` (`ModifierLike<{ Element: Element; }>`)
- `<:content>`: Custom tooltip content, used instead of `@label` or `@description`.

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`Tooltip` shows brief, non-interactive information for the interactive element it yields `trigger` to. `@label` names the trigger, and `@description` adds secondary information to it. For interactive content, use `Toggletip`.

```gts
import { Tooltip } from 'carbon-components-ember/components';
import OverflowMenuVertical from 'carbon-components-ember/components/icons/overflow-menu-vertical';

<template>
  <div class="tooltip-story__padded">

    <Tooltip
      @label="Options"
      @align="top"
      @closeOnActivation={{false}}
      as |trigger|
    >
      <button
        {{trigger}}
        class="cds--btn cds--btn--ghost cds--btn--icon-only"
        type="button"
      >
        <OverflowMenuVertical @size="16" @svgClass="cds--btn__icon" />
      </button>
    </Tooltip>

  </div>
</template>
```

### Open

```gts
import { Tooltip } from 'carbon-components-ember/components';
import OverflowMenuVertical from 'carbon-components-ember/components/icons/overflow-menu-vertical';

<template>
  <div class="tooltip-story__padded">

    <Tooltip
      @label="Options"
      @align="bottom"
      @defaultOpen={{true}}
      as |trigger|
    >
      <button
        {{trigger}}
        class="cds--btn cds--btn--ghost cds--btn--icon-only"
        type="button"
      >
        <OverflowMenuVertical @size="16" @svgClass="cds--btn__icon" />
      </button>
    </Tooltip>

  </div>
</template>
```

### Align Top

```gts
import { Tooltip } from 'carbon-components-ember/components';
import OverflowMenuVertical from 'carbon-components-ember/components/icons/overflow-menu-vertical';

<template>
  <div class="tooltip-story__padded">

    <Tooltip @label="Options" @align="top" @defaultOpen={{true}} as |trigger|>
      <button
        {{trigger}}
        class="cds--btn cds--btn--ghost cds--btn--icon-only"
        type="button"
      >
        <OverflowMenuVertical @size="16" @svgClass="cds--btn__icon" />
      </button>
    </Tooltip>

  </div>
</template>
```

### Alignment

`@align` places the tooltip relative to its trigger, such as `top` or `bottom`, and `-left` or `-right` moves the caret towards that edge.

```gts
import { Button, Tooltip } from 'carbon-components-ember/components';

<template>
  <div class="tooltip-story__padded">

    <Tooltip @label="Tooltip alignment" @align="bottom-left" as |trigger|>
      <Button {{trigger}}>This button has a tooltip</Button>
    </Tooltip>

  </div>
</template>
```

### Description

```gts
import { Button, Tooltip } from 'carbon-components-ember/components';

<template>
  <div class="tooltip-story__padded">

    <Tooltip
      @description="Occasionally, services are updated in a specified time window to ensure no down time for customers."
      @align="top"
      as |trigger|
    >
      <Button {{trigger}}>Large text</Button>
    </Tooltip>

  </div>
</template>
```

### Custom Content

```gts
import { Button, Tooltip } from 'carbon-components-ember/components';

<template>
  <div class="tooltip-story__padded">

    <Tooltip @align="right" @dropShadow={{true}} @highContrast={{false}}>
      <:default as |trigger|><Button {{trigger}}>Low contrast</Button></:default>
      <:content><strong>Custom</strong> content</:content>
    </Tooltip>

  </div>
</template>
```

### Experimental Auto Align

```gts
import { modifier } from 'ember-modifier';
import { Button, Tooltip } from 'carbon-components-ember/components';

const scrollIntoView = modifier((element: HTMLElement) => {
  element.scrollIntoView({ block: 'center', inline: 'center' });
});

<template>
  <div class="tooltip-story__padded">

    <div class="tooltip-story__scroll-area">
      <Tooltip
        @label="Scroll the container up, down, left or right to observe how the tooltip will automatically change its position in attempt to stay within the viewport. This works on initial render in addition to on scroll."
        @align="top"
        @autoAlign={{true}}
        as |trigger|
      >
        <Button {{trigger}} {{scrollIntoView}}>This button has a tooltip</Button>
      </Tooltip>
    </div>

  </div>
</template>
```

### Duration

`@enterDelayMs` is how long the tooltip waits before it shows, `@leaveDelayMs` before it hides. They default to 100ms and 300ms.

```gts
import { Button, Tooltip } from 'carbon-components-ember/components';

<template>
  <div class="tooltip-story__padded">

    <Tooltip
      @label="Label one"
      @align="top"
      @enterDelayMs={{0}}
      @leaveDelayMs={{300}}
      as |trigger|
    >
      <Button {{trigger}}>This button has a tooltip</Button>
    </Tooltip>

  </div>
</template>
```
