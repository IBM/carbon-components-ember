# Popover/Feature Flag

With the `enable-v12-dynamic-floating-styles` flag, Floating UI positions a popover, so an ancestor doesn't clip it. The flag changes nothing with `@autoAlign` or the `enable-v12-autoalign` flag, which position it that way already and also move it to stay in the viewport. This page turns every flag on, as Carbon React's does. To turn on just this one:

```hbs
<FeatureFlags @enableV12DynamicFloatingStyles={{true}}>
  <Popover @open={{this.open}} as |PopoverContent trigger|>
    <button type="button" {{trigger}} {{on "click" this.toggle}}>Toggle</button>
    <PopoverContent>The content that is revealed by interacting with the Toggle button</PopoverContent>
  </Popover>
</FeatureFlags>
```

```js
import { Popover } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@align` | `"top-left" \| "top-right" \| "bottom-left" \| "bottom-right" \| "left-bottom" \| "left-top" \| "right-bottom" \| "right-top" \| "top" \| "top-start" \| "top-end" \| "bottom" \| "bottom-start" \| "bottom-end" \| "left" \| "left-start" \| "left-end" \| "right" \| "right-start" \| "right-end"` |  | Specify how the popover should align with the trigger element. |
| `@alignmentAxisOffset` | `number` |  | **Experimental:** Provide an offset value for alignment axis. Only takes effect when the content floats: with `autoAlign`, or Carbon's v12 floating flags. |
| `@as` | `keyof HTMLElementTagNameMap` | `'span'` | The element type to render the outermost node as. |
| `@autoAlign` | `boolean` |  | **Experimental:** Positions the content with Floating UI and keeps it within the viewport (or `autoAlignBoundary`, if provided), flipping it to another side when it doesn't fit. The content renders in the top layer, so overflowing ancestors don't clip it. Defaults to the `enable-v12-autoalign` feature flag. |
| `@autoAlignBoundary` | `Element \| "clippingAncestors" \| Element[] \| { x: number; y: number; width: number; height: number; }` |  | **Experimental:** Specify a bounding element to be used for autoAlign calculations. The viewport is used by default. |
| `@backgroundToken` | `"layer" \| "background"` | `'layer'` | Specify the background token to use. |
| `@border` | `boolean` | `false` | Specify whether a border should be rendered on the popover. |
| `@caret` | `boolean` |  | Specify whether a caret should be rendered. With the `enable-v12-release` feature flag, there's none. |
| `@dropShadow` | `boolean` | `true` | Specify whether a drop shadow should be rendered on the popover. |
| `@highContrast` | `boolean` | `false` | Render the component using the high-contrast variant. |
| `@isTabTip` | `boolean` |  | Render the component using the tab tip variant. |
| `@onRequestClose` | `() => void` |  | Specify a handler for closing the popover. The handler should take care of closing the popover, e.g. changing the `open` argument. Called when the user clicks outside of the popover, presses Escape while focus is inside the popover content, or moves focus out of the popover (and its content), as Carbon React's does. |
| `@open` (required) | `boolean` |  | Specify whether the component is currently open or closed. |

## Blocks

- default block: The trigger, with the yielded `trigger` modifier on it, then the yielded `PopoverContent`. Floating content positions against the element `trigger` marks (else the first other child, as in Carbon React), and `@isTabTip` styles it.
  - yields `PopoverContent` (component)
  - yields `trigger` (`ModifierLike<{ Element: HTMLElement; }>`)

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Floating Styles

```gts
import { trackedObject } from '@ember/reactive/collections';
import { FeatureFlags, Popover } from 'carbon-components-ember/components';
import CheckboxIcon from 'carbon-components-ember/components/icons/checkbox';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';

const onRequestClose = (...values: unknown[]) =>
  console.log('onRequestClose', ...values);

const state = trackedObject({ open: true });

const toggle = () => {
  state.open = !state.open;
};

const close = () => {
  state.open = false;
  onRequestClose?.();
};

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

        <div class="popover-feature-flag-story__centered">
          <Popover
            @open={{state.open}}
            @align="bottom"
            @alignmentAxisOffset={{0}}
            @backgroundToken="layer"
            @border={{false}}
            @dropShadow={{true}}
            @highContrast={{false}}
            @onRequestClose={{close}}
            as |PopoverContent trigger|
          >
            <button
              type="button"
              class="popover-feature-flag-story__trigger"
              aria-label="Checkbox"
              aria-expanded={{if state.open "true" "false"}}
              {{on "click" toggle}}
              {{trigger}}
            >
              <CheckboxIcon />
            </button>
            <PopoverContent class="popover-feature-flag-story__content">
              <p
                class="popover-feature-flag-story__title cds--type-heading-compact-01"
              >
                This popover uses autoAlign
              </p>
              <p class="cds--type-body-compact-01">
                Scroll the container up, down, left or right to observe how the
                popover will automatically change its position in attempt to
                stay within the viewport. This works on initial render in
                addition to on scroll.
              </p>
            </PopoverContent>
          </Popover>
        </div>

      </FeatureFlags>
    </div>
  </div>
</template>
```
