# MenuButton

A button that opens a menu of actions. It yields `MenuItem`, `MenuItemSelectable` and `MenuItemRadioGroup`, as Menu does (`<MenuButton @label="Actions" as |MenuItem|>`); separate them with `MenuItemDivider`, which you import. `@menuAlignment` places the menu against the button (`bottom` by default, as wide as the button when it opens straight above or below), and it flips when there's no room. Choosing an item, pressing <kbd>Escape</kbd> or moving focus away closes the menu.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/menu-button.gts)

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

### Default

A `MenuButton` groups related actions. `@label` is the trigger's text, and the block yields the `MenuItem` to render each action with.

```gts
import { MenuButton } from 'carbon-components-ember/components';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <MenuButton
    @label="Actions"
    @kind="primary"
    @size="lg"
    @disabled={{false}}
    @menuAlignment="bottom"
    @menuBackgroundToken="layer"
    @menuBorder={{false}}
    @tabIndex={{0}}
    as |MenuItem|
  >
    <MenuItem
      @label="First action with a long label description"
      @onClick={{onClick}}
    />
    <MenuItem @label="Second action" @onClick={{onClick}} />
    <MenuItem @label="Third action" @onClick={{onClick}} @disabled={{true}} />
  </MenuButton>
</template>
```

### Experimental Auto Align

The button sits near the bottom edge of a large scrolling page. The menu opens on the side with room, so it flips above the button when there is none below, and follows as the page scrolls.

```gts
import { MenuButton } from 'carbon-components-ember/components';

<template>
  <div class="menu-button-story__auto-align">
    <div class="menu-button-story__auto-align-anchor">
      <MenuButton
        @label="Actions"
        @kind="primary"
        @size="lg"
        @disabled={{false}}
        @menuAlignment="bottom"
        @menuBackgroundToken="layer"
        @menuBorder={{false}}
        @tabIndex={{0}}
        as |MenuItem|
      >
        <MenuItem @label="First action" />
        <MenuItem
          @label="Second action that is a longer item to test overflow and title."
        />
        <MenuItem @label="Third action" @disabled={{true}} />
      </MenuButton>
    </div>
  </div>
</template>
```

### With Danger

`@kind="danger"` on a `MenuItem` marks a destructive action. Put a `MenuItemDivider` before it to set it apart.

```gts
import {
  MenuButton,
  MenuItemDivider,
} from 'carbon-components-ember/components';

<template>
  <MenuButton
    @label="Actions"
    @kind="primary"
    @size="lg"
    @disabled={{false}}
    @menuAlignment="bottom"
    @menuBackgroundToken="layer"
    @menuBorder={{false}}
    @tabIndex={{0}}
    as |MenuItem|
  >
    <MenuItem @label="First action" />
    <MenuItem @label="Second action" />
    <MenuItem @label="Third action" />
    <MenuItemDivider />
    <MenuItem @label="Danger action" @kind="danger" />
  </MenuButton>
</template>
```

### With Dividers

`MenuItemDivider` separates groups of related items.

```gts
import {
  MenuButton,
  MenuItemDivider,
} from 'carbon-components-ember/components';

<template>
  <MenuButton
    @label="Actions"
    @kind="primary"
    @size="lg"
    @disabled={{false}}
    @menuAlignment="bottom"
    @menuBackgroundToken="layer"
    @menuBorder={{false}}
    @tabIndex={{0}}
    as |MenuItem|
  >
    <MenuItem @label="Create service request" />
    <MenuItem @label="Create work order" />
    <MenuItemDivider />
    <MenuItem @label="Add plan" />
    <MenuItem @label="Add flag" />
    <MenuItemDivider />
    <MenuItem @label="Edit source location" />
    <MenuItem @label="Recalculate source" />
  </MenuButton>
</template>
```

### With Icons

`@renderIcon` on a `MenuItem` shows an icon before its label.

```gts
import { MenuButton } from 'carbon-components-ember/components';
import Asset from 'carbon-components-ember/components/icons/asset';
import Group from 'carbon-components-ember/components/icons/group';
import User from 'carbon-components-ember/components/icons/user';

<template>
  <MenuButton
    @label="Add"
    @kind="primary"
    @size="lg"
    @disabled={{false}}
    @menuAlignment="bottom"
    @menuBackgroundToken="layer"
    @menuBorder={{false}}
    @tabIndex={{0}}
    as |MenuItem|
  >
    <MenuItem @label="Asset" @renderIcon={{Asset}} />
    <MenuItem @label="User" @renderIcon={{User}} />
    <MenuItem @label="User group" @renderIcon={{Group}} />
  </MenuButton>
</template>
```

### With Nested Menu

```gts
import {
  MenuButton,
  MenuItemDivider,
} from 'carbon-components-ember/components';

<template>
  <MenuButton
    @label="Actions"
    @kind="primary"
    @size="lg"
    @disabled={{false}}
    @menuAlignment="bottom"
    @menuBackgroundToken="layer"
    @menuBorder={{false}}
    @tabIndex={{0}}
    as |MenuItem|
  >
    <MenuItem @label="Save" @shortcut="⌘S" />
    <MenuItem @label="Save as" @shortcut="⌥⌘S" />
    <MenuItem @label="Export as" as |SubmenuItem|>
      <SubmenuItem @label="PDF" />
      <SubmenuItem @label="JPG" />
      <SubmenuItem @label="PNG" />
    </MenuItem>
    <MenuItemDivider />
    <MenuItem @label="Delete" @kind="danger" />
  </MenuButton>
</template>
```

### With Menu Alignment

`@menuAlignment` places the menu relative to the button: `bottom`, `bottom-start`, `bottom-end`, `top`, `top-start` or `top-end`. The menu moves to the side with room when the requested one would hide it.

```gts
import { MenuButton } from 'carbon-components-ember/components';

import type { MenuButtonSignature } from 'carbon-components-ember/components/menu-button';

type Alignment = {
  label: string;
  value: NonNullable<MenuButtonSignature['Args']['menuAlignment']>;
};

const BOTTOM: Alignment[] = [
  { label: 'Bottom', value: 'bottom' },
  { label: 'Bottom start', value: 'bottom-start' },
  { label: 'Bottom end', value: 'bottom-end' },
];

const TOP: Alignment[] = [
  { label: 'Top', value: 'top' },
  { label: 'Top start', value: 'top-start' },
  { label: 'Top end', value: 'top-end' },
];

<template>
  <div class="menu-button-story__row">
    {{#each BOTTOM as |alignment|}}
      <MenuButton
        @label={{alignment.label}}
        @menuAlignment={{alignment.value}}
        @kind="primary"
        @size="lg"
        @disabled={{false}}
        @menuBackgroundToken="layer"
        @menuBorder={{false}}
        @tabIndex={{0}}
        as |MenuItem|
      >
        <MenuItem @label="First action" />
        <MenuItem
          @label="Second action that is a longer item to test overflow and title."
        />
        <MenuItem @label="Third action" @disabled={{true}} />
      </MenuButton>
    {{/each}}
  </div>
  <div class="menu-button-story__row menu-button-story__row--top">
    {{#each TOP as |alignment|}}
      <MenuButton
        @label={{alignment.label}}
        @menuAlignment={{alignment.value}}
        @kind="primary"
        @size="lg"
        @disabled={{false}}
        @menuBackgroundToken="layer"
        @menuBorder={{false}}
        @tabIndex={{0}}
        as |MenuItem|
      >
        <MenuItem @label="First action" />
        <MenuItem
          @label="Second action that is a longer item to test overflow and title."
        />
        <MenuItem @label="Third action" @disabled={{true}} />
      </MenuButton>
    {{/each}}
  </div>
</template>
```
