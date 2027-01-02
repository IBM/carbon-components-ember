# MenuButton/Feature Flag

With the `enable-v12-dynamic-floating-styles` flag, the MenuButton's menu stays on its `@menuAlignment` side rather than flipping when there's no room. This page turns every flag on, as Carbon React's does.

```js
import { MenuButton } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@label` (required) | `string` |  | The button's text, and the menu's accessible name. |
| `@kind` | `"primary" \| "tertiary" \| "ghost"` | `'primary'` | The button's style. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs"` | `'lg'` | The size of the button and the menu's items. |
| `@disabled` | `boolean` |  | Disables the button. |
| `@menuAlignment` | `"top" \| "top-start" \| "top-end" \| "bottom" \| "bottom-start" \| "bottom-end"` | `'bottom'` | Where the menu opens against the button. |
| `@menuBackgroundToken` | `"layer" \| "background"` | `'layer'` | The menu's background token. |
| `@menuBorder` | `boolean` | `false` | Draws a border around the menu. |
| `@menuTarget` | `Element` |  | The element the menu renders in, as Menu's `@target`. By default that's the topmost open `Modal`, so the menu can be used over it, else the page. |
| `@tabIndex` | `number` | `0` | The button's `tabindex`. |

## Blocks

- default block: The menu's items, as Menu yields them.
  - yields `MenuItem` (component)
  - yields `MenuItemSelectable` (component)
  - yields `MenuItemRadioGroup` (component)

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Floating Styles

```gts
import { FeatureFlags, MenuButton } from 'carbon-components-ember/components';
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

        <MenuButton @label="Actions" @menuAlignment="bottom" as |MenuItem|>
          <MenuItem @label="First action" />
          <MenuItem
            @label="Second action that is a longer item to test overflow and title."
          />
          <MenuItem @label="Third action" @disabled={{true}} />
        </MenuButton>

      </FeatureFlags>
    </div>
  </div>
</template>
```
