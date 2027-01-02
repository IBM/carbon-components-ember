# ComboButton/Feature Flag

With the `enable-v12-dynamic-floating-styles` flag, the ComboButton's menu stays on its `@menuAlignment` side rather than flipping when there's no room, and stays shown when the ComboButton is scrolled out of view inside its container. This page turns every flag on, as Carbon React's does.

```js
import { ComboButton } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@label` (required) | `string` |  | The primary action's text. |
| `@disabled` | `boolean` |  | Disables the primary action and the menu trigger. |
| `@onClick` | `(event: MouseEvent) => void` |  | Called when the primary action is clicked. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs"` | `'lg'` | The size of the buttons and the menu. |
| `@menuAlignment` | `"top" \| "top-start" \| "top-end" \| "bottom" \| "bottom-start" \| "bottom-end"` | `'bottom'` | Where the menu opens against the button. |
| `@tooltipAlignment` | `"top-left" \| "top-right" \| "bottom-left" \| "bottom-right" \| "left-bottom" \| "left-top" \| "right-bottom" \| "right-top" \| "top" \| "top-start" \| "top-end" \| "bottom" \| "bottom-start" \| "bottom-end" \| "left" \| "left-start" \| "left-end" \| "right" \| "right-start" \| "right-end"` |  | Where the menu trigger's tooltip goes. |
| `@translateWithId` | `(id: "carbon.combo-button.additional-actions") => string \| undefined` |  | The menu trigger's label, which also names the menu. Gets Carbon React's message id; `undefined` falls back to the app's translation (`carbon.i18n`), else `Additional actions`. |

## Blocks

- default block: The additional actions, as Menu yields them.
  - yields `MenuItem` (component)
  - yields `MenuItemSelectable` (component)
  - yields `MenuItemRadioGroup` (component)

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Floating Styles

With the `enable-v12-dynamic-floating-styles` flag, `@menuAlignment` (`top` or `bottom`) sets the side the menu opens on, and it stays there when there is no room.

```gts
import { ComboButton, FeatureFlags } from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';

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

        <ComboButton
          @label="Primary action"
          @menuAlignment="bottom"
          as |MenuItem|
        >
          <MenuItem @label="Second action with a long label description" />
          <MenuItem @label="Third action" />
          <MenuItem @label="Fourth action" @disabled={{true}} />
        </ComboButton>

      </FeatureFlags>
    </div>
  </div>
</template>
```
