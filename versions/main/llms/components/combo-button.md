# ComboButton

A primary action with a menu of additional actions. `@label` is the primary action, and `@onClick` gets its clicks. The block lists the other actions with the `MenuItem`, `MenuItemSelectable` and `MenuItemRadioGroup` it yields, as Menu does (`<ComboButton @label="Save" as |MenuItem|>`); separate them with `MenuItemDivider`, which you import. `@menuAlignment` places the menu against the ComboButton (`bottom` by default, as wide as it when it opens straight above or below), and `@tooltipAlignment` places the menu trigger's tooltip.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/combo-button.gts)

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

### Default

`ComboButton` pairs a primary action with a menu of secondary ones. `@label` and `@onClick` are the primary action, and the `MenuItem`s it yields are the others.

```gts
import {
  ComboButton,
  MenuItemDivider,
} from 'carbon-components-ember/components';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);
const onItemClick = (...values: unknown[]) =>
  console.log('onItemClick', ...values);

<template>
  <ComboButton
    @label="Primary action"
    @disabled={{false}}
    @menuAlignment="bottom"
    @size="lg"
    @tooltipAlignment="top"
    @onClick={{onClick}}
    as |MenuItem|
  >
    <MenuItem
      @label="Second action with a long label description"
      @onClick={{onItemClick}}
    />
    <MenuItem @label="Third action" @onClick={{onItemClick}} />
    <MenuItem
      @label="Fourth action"
      @disabled={{true}}
      @onClick={{onItemClick}}
    />
    <MenuItemDivider />
    <MenuItem @label="Danger action" @kind="danger" @onClick={{onItemClick}} />
  </ComboButton>
</template>
```

### Experimental Auto Align

The menu is positioned with Floating UI and flips above the button when there is no room below. The button sits near the bottom of a large scrolling area, so open it to see the flip.

```gts
import { ComboButton } from 'carbon-components-ember/components';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <div class="combo-button-story__auto-align">
    <div class="combo-button-story__auto-align-anchor">
      <ComboButton
        @label="Primary action"
        @disabled={{false}}
        @menuAlignment="bottom"
        @size="lg"
        @tooltipAlignment="top"
        @onClick={{onClick}}
        as |MenuItem|
      >
        <MenuItem @label="Second action with a long label description" />
        <MenuItem @label="Third action" />
        <MenuItem @label="Fourth action" @disabled={{true}} />
      </ComboButton>
    </div>
  </div>
</template>
```

### With Danger

A `MenuItem` with `@kind="danger"` marks a destructive action, set apart by a `MenuItemDivider`.

```gts
import {
  ComboButton,
  MenuItemDivider,
} from 'carbon-components-ember/components';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <ComboButton
    @label="Primary action"
    @disabled={{false}}
    @menuAlignment="bottom"
    @size="lg"
    @tooltipAlignment="top"
    @onClick={{onClick}}
    as |MenuItem|
  >
    <MenuItem @label="Second action with a long label description" />
    <MenuItem @label="Third action" />
    <MenuItem @label="Fourth action" />
    <MenuItemDivider />
    <MenuItem @label="Danger action" @kind="danger" />
  </ComboButton>
</template>
```

### With Icons

`@renderIcon` on a `MenuItem` shows an icon beside its label.

```gts
import { ComboButton } from 'carbon-components-ember/components';
import CopyFile from 'carbon-components-ember/components/icons/copy-file';
import Export from 'carbon-components-ember/components/icons/export';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <ComboButton
    @label="Save record"
    @disabled={{false}}
    @menuAlignment="bottom"
    @size="lg"
    @tooltipAlignment="top"
    @onClick={{onClick}}
    as |MenuItem|
  >
    <MenuItem @label="Save as a copy" @renderIcon={{CopyFile}} />
    <MenuItem @label="Export" @renderIcon={{Export}} />
  </ComboButton>
</template>
```
