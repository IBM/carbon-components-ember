# Toggletip/Feature Flag

With the `enable-v12-dynamic-floating-styles` flag, Floating UI positions a toggletip, so an ancestor doesn't clip it. The flag changes nothing with `@autoAlign` or the `enable-v12-autoalign` flag, which position it that way already and also move it to stay in the viewport. This page turns every flag on, as Carbon React's does.

```js
import { Toggletip } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@align` | `"top-left" \| "top-right" \| "bottom-left" \| "bottom-right" \| "left-bottom" \| "left-top" \| "right-bottom" \| "right-top" \| "top" \| "top-start" \| "top-end" \| "bottom" \| "bottom-start" \| "bottom-end" \| "left" \| "left-start" \| "left-end" \| "right" \| "right-start" \| "right-end"` | `'bottom'` | Specify how the toggletip should align with its trigger button. |
| `@alignmentAxisOffset` | `number` |  | **Experimental:** Offsets the toggletip along its alignment axis, as `Popover`'s does, when it floats. |
| `@autoAlign` | `boolean` |  | **Experimental:** Keeps the toggletip within the viewport, as `Popover`'s `autoAlign` does. Defaults to the `enable-v12-autoalign` feature flag. |
| `@as` | `keyof HTMLElementTagNameMap` | `'span'` | The element type to render the outermost node as. |
| `@autoAlignBoundary` | `Element \| "clippingAncestors" \| Element[] \| { x: number; y: number; width: number; height: number; }` |  | **Experimental:** The element `autoAlign` keeps the toggletip within. Defaults to the viewport. |
| `@defaultOpen` | `boolean` | `false` | Specify if the toggletip should be open by default. |
| `@backgroundToken` | `"layer" \| "background"` | `'layer'` | Specify the background token to use. |
| `@border` | `boolean` |  | Specify whether a border should be rendered on the toggletip. |
| `@dropShadow` | `boolean` | `false` | Specify whether a drop shadow should be rendered on the toggletip. |
| `@highContrast` | `boolean` | `true` | Render the toggletip using the high-contrast variant. |
| `@isTabTip` | `boolean` |  | Render the toggletip using the tab tip variant. |
| `@onRequestClose` | `() => void` |  | Called when focus leaves the toggletip, as `Popover`'s `onRequestClose` is. The toggletip closes itself when focus moves to an element outside it. |

## Blocks

- default block
  - yields a hash:
    - `Button`: component
    - `Content`: component

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Floating Styles

```gts
import {
  Button,
  FeatureFlags,
  Link,
  Toggletip,
  ToggletipActions,
  ToggletipLabel,
} from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';
import Information from 'carbon-components-ember/components/icons/information';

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

        <div>
          <ToggletipLabel>Toggletip label</ToggletipLabel>
          <Toggletip @align="bottom" @defaultOpen={{true}} as |t|>
            <t.Button @label="Show information">
              <Information />
            </t.Button>
            <t.Content>
              <p>Scroll the container up, down, left or right to observe how the
                Toggletip will automatically change its position in attempt to
                stay within the viewport. This works on initial render in
                addition to on scroll.</p>
              <ToggletipActions>
                <Link @href="#">Link action</Link>
                <Button @size="sm">Button</Button>
              </ToggletipActions>
            </t.Content>
          </Toggletip>
        </div>

      </FeatureFlags>
    </div>
  </div>
</template>
```
