# Tooltip/Feature Flag

With the `enable-v12-dynamic-floating-styles` flag, Floating UI positions a tooltip, so an ancestor doesn't clip it. The flag changes nothing with `@autoAlign` or the `enable-v12-autoalign` flag, which position it that way already and also move it to stay in the viewport. This page turns every flag on, as Carbon React's does.

```js
import { Tooltip } from 'carbon-components-ember/components';
```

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

### Floating Styles

```gts
import { FeatureFlags, Tooltip } from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';
import OverflowMenuVertical from 'carbon-components-ember/components/icons/overflow-menu-vertical';

<template>
  <div class="decorators-story__annotation">
    <div class="decorators-story__annotation-label cds--type-code-01">
      <Chemistry />
      <span>
        This story is rendered with
        <a
          href="./?path=/docs/getting-started-feature-flags--docs"
          target="_top"
        >all available feature flags</a>
        enabled
      </span>
    </div>
    <div class="decorators-story__annotation-content">
      <FeatureFlags
        @enableV12Release={{true}}
        @enableTreeviewControllable={{true}}
        @enableDialogElement={{true}}
        @enableEnhancedFileUploader={{true}}
        @enablePresence={{true}}
      >

        <div class="tooltip-feature-flag-story__centered">
          <Tooltip @label="Options" @align="bottom" as |trigger|>
            <button
              {{trigger}}
              class="cds--btn cds--btn--ghost cds--btn--icon-only"
              type="button"
            >
              <OverflowMenuVertical @size="16" @svgClass="cds--btn__icon" />
            </button>
          </Tooltip>
        </div>

      </FeatureFlags>
    </div>
  </div>
</template>
```
