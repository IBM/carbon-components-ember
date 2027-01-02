# Menu

Menu is a low-level building block for rendering a floating list of actions, such as a context menu. It's a controlled component: pass `@open` and toggle it from `@onClose`/your own trigger. It yields `MenuItem`, `MenuItemSelectable` and `MenuItemRadioGroup` bound to it (`<Menu as |MenuItem MenuItemSelectable MenuItemRadioGroup|>`); group them in `MenuItemGroup` and separate them with `MenuItemDivider`, which you import. A `MenuItem` with a submenu yields the same three, bound to the submenu.

By default the Menu renders into `document.body`; `@target` renders it into another element. `@x`/`@y` position it; passing both edges of a trigger (`[x1, x2]`/`[y1, y2]`) lets it flip to the other side when it doesn't fit. Clicking a leaf item, pressing <kbd>Escape</kbd>, or moving focus outside the menu all call `@onClose`.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/menu.gts)

```js
import { Menu } from 'carbon-components-ember/components';
```

## Positioning

For a menu that a button opens, use `MenuButton`, `ComboButton` or `OverflowMenu`, which place it for you. A `Menu` of your own needs `@x` and `@y`.

Each takes one number, for a point, or two, for the edges of the element that opens the menu: its left and right in `@x`, its top and bottom in `@y`, from `getBoundingClientRect()`. The menu then opens below the element, from its left edge. Where it doesn't fit, it opens above, or ends at the right edge.

Set them each time the menu opens, since it doesn't follow the element when the page scrolls. Where the `@target` or an element around it has a `transform`, they count from that element's corner rather than the window's. [Opening from a trigger](#opening-from-a-trigger) shows both.

## Items

A menu has only these components in it. It yields `MenuItem`, `MenuItemSelectable` and `MenuItemRadioGroup`, bound to it; you import `MenuItemGroup` and `MenuItemDivider`. [Default](#default) has them all.

Choosing any item calls the menu's `@onClose`, checkboxes and radio buttons included.

### MenuItem

An action, which `@onClick` runs. `@shortcut` only shows a hint, so listen for the keys yourself. Give an action that destroys something `@kind="danger"`, and a `@dangerDescription` that tells screen reader users so.

An item with a block has a submenu, and does nothing else: its `@onClick`, `@shortcut` and `@kind` don't apply. The block gets the same three components, bound to the submenu. Use those in it rather than the outer menu's:

```gts
<Menu
  @label="File"
  @open={{this.isOpen}}
  @x={{this.x}}
  @y={{this.y}}
  @onClose={{this.close}}
  as |MenuItem|
>
  <MenuItem @label="Save" @shortcut="⌘S" @onClick={{this.save}} />
  <MenuItem @label="Import" as |MenuItem|>
    <MenuItem @label="Image" @onClick={{this.importImage}} />
    <MenuItem @label="Text" @onClick={{this.importText}} />
  </MenuItem>
</Menu>
```

### MenuItemDivider

A thin line, to set groups of items apart, or a destructive action from the rest.

### MenuItemGroup

Nothing shows it, but screen readers announce its `@label` for the items in it. Always put `MenuItemSelectable`s that belong together in one.

### MenuItemSelectable

A checkbox in a menu, checked or not whatever the others are. Closing the menu removes its items, so one that keeps its own state starts from `@defaultSelected` again the next time. To remember it, keep it in your component: pass `@selected`, and set it in `@onChange`.

### MenuItemRadioGroup

Radio buttons in a menu, for one choice out of `@items`. It's a group already, so it needs no `MenuItemGroup` around it. To remember the choice, pass `@selectedItem` and set it in `@onChange`, as with `MenuItemSelectable`.

The items can be of any type. For objects, `@itemToString` returns the text to show, and `@selectedItem` has to be one of the `@items` itself, not a copy:

```gts
<MenuItemRadioGroup
  @label="Font weight"
  @items={{this.weights}}
  @itemToString={{this.nameOf}}
  @selectedItem={{this.weight}}
  @onChange={{this.setWeight}}
/>
```

## Context menu (right-click menu)

`ContextMenu` opens a `Menu` where the user right-clicks, and takes care of its position. See [useContextMenu](context-menu.md).

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@label` (required) | `string` |  | A required label describing the Menu (used as `aria-label`). |
| `@open` | `boolean` |  | Whether the Menu is open or not. |
| `@backgroundToken` | `"layer" \| "background"` | `'layer'` | Specify the background token to use. |
| `@border` | `boolean` | `false` | Specify whether a border should be rendered on the menu. With the `enable-v12-release` feature flag, it always is. |
| `@menuAlignment` | `string` |  | Specify how the menu should align with the button element. Only `top`/`top-start`/`top-end` affect rendering (adds a top box-shadow). |
| `@size` | `"sm" \| "md" \| "lg" \| "xs"` | `'sm'` | Specify the size of the Menu. Only respected on the top-level Menu; submenus always inherit the size of their root Menu. |
| `@target` | `Element` |  | Specify a DOM node where the Menu should be rendered in. Defaults to the topmost open `Modal`, so the Menu can be used over it, else the `carbon.layers` service's `root`, else `document.body`. Pass a node inside your own root when the Menu is rendered in a shadow root, otherwise it escapes into the light DOM where your styles don't reach it. Submenus aren't portaled - they inherit this as their positioning origin instead. |
| `@legacyAutoalign` | `boolean` | `true` | Whether the Menu positions itself from `@x` and `@y`. Pass `false` when the caller positions it, as MenuButton does. |
| `@x` | `number \| [number, number]` | `0` | Specify the x position of the Menu. Either pass a single number or an array with two numbers describing your activator's boundaries ([x1, x2]). |
| `@y` | `number \| [number, number]` | `0` | Specify the y position of the Menu. Either pass a single number or an array with two numbers describing your activator's boundaries ([y1, y2]). |
| `@onOpen` | `() => void` |  | Provide an optional function to be called when the Menu is opened. |
| `@onClose` | `() => void` |  | Provide an optional function to be called when the Menu should be closed, including if the Menu is blurred, the user presses escape, or the Menu is a submenu and the user presses ArrowLeft. |

## Blocks

- default block: The items: the yielded `MenuItem`, `MenuItemSelectable` and `MenuItemRadioGroup`, bound to the menu, with `MenuItemGroup` and `MenuItemDivider` around and between them.
  - yields `MenuItem` (component)
  - yields `MenuItemSelectable` (component)
  - yields `MenuItemRadioGroup` (component)

## Element

`...attributes` are applied to `HTMLUListElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { trackedObject } from '@ember/reactive/collections';
import { modifier } from 'ember-modifier';
import {
  Menu,
  MenuItemDivider,
  MenuItemGroup,
} from 'carbon-components-ember/components';
import Copy from 'carbon-components-ember/components/icons/copy';
import Cut from 'carbon-components-ember/components/icons/cut';
import FolderShared from 'carbon-components-ember/components/icons/folder-shared';
import Paste from 'carbon-components-ember/components/icons/paste';
import TextBold from 'carbon-components-ember/components/icons/text-bold';
import TextItalic from 'carbon-components-ember/components/icons/text-italic';
import TrashCan from 'carbon-components-ember/components/icons/trash-can';

const SHARE_WITH = ['None', 'Product team', 'Organization', 'Company'];

const DECORATIONS = ['None', 'Overline', 'Line-through', 'Underline'];

function targetBox() {
  const state = trackedObject<{ target?: HTMLElement }>({});
  const setTarget = modifier((element: HTMLElement) => {
    state.target = element;
  });

  return { state, setTarget };
}

const onClose = (...values: unknown[]) => console.log('onClose', ...values);
const onRadioChange = (...values: unknown[]) =>
  console.log('onRadioChange', ...values);
const onItemClick = (...values: unknown[]) =>
  console.log('onItemClick', ...values);
const onSelectableChange = (...values: unknown[]) =>
  console.log('onSelectableChange', ...values);

const { state, setTarget } = targetBox();

<template>
  <div class="menu-story__frame" {{setTarget}}>
    {{#if state.target}}
      <Menu
        @label="Menu"
        @open={{true}}
        @size="sm"
        @target={{state.target}}
        @x={{0}}
        @y={{0}}
        @onClose={{onClose}}
        as |MenuItem MenuItemSelectable MenuItemRadioGroup|
      >
        <MenuItem
          @label="Share with"
          @renderIcon={{FolderShared}}
          as |MenuItem MenuItemSelectable MenuItemRadioGroup|
        >
          <MenuItemRadioGroup
            @label="Share with"
            @items={{SHARE_WITH}}
            @defaultSelectedItem="Product team"
            @onChange={{onRadioChange}}
          />
        </MenuItem>
        <MenuItemDivider />
        <MenuItem
          @label="Cut"
          @shortcut="⌘X"
          @renderIcon={{Cut}}
          @onClick={{onItemClick}}
        />
        <MenuItem
          @label="Copy"
          @shortcut="⌘C"
          @renderIcon={{Copy}}
          @onClick={{onItemClick}}
        />
        <MenuItem
          @label="Paste"
          @shortcut="⌘V"
          @disabled={{true}}
          @renderIcon={{Paste}}
          @onClick={{onItemClick}}
        />
        <MenuItemDivider />
        <MenuItemGroup @label="Font style">
          <MenuItemSelectable
            @label="Bold"
            @shortcut="⌘B"
            @defaultSelected={{true}}
            @renderIcon={{TextBold}}
            @onChange={{onSelectableChange}}
          />
          <MenuItemSelectable
            @label="Italic"
            @shortcut="⌘I"
            @renderIcon={{TextItalic}}
            @onChange={{onSelectableChange}}
          />
        </MenuItemGroup>
        <MenuItemDivider />
        <MenuItemRadioGroup
          @label="Text decoration"
          @items={{DECORATIONS}}
          @defaultSelectedItem="None"
          @onChange={{onRadioChange}}
        />
        <MenuItemDivider />
        <MenuItem
          @label="Delete"
          @shortcut="⌫"
          @kind="danger"
          @renderIcon={{TrashCan}}
          @onClick={{onItemClick}}
        />
      </Menu>
    {{/if}}
  </div>
</template>
```

### Opening from a trigger

```gts
import { trackedObject } from '@ember/reactive/collections';
import { modifier } from 'ember-modifier';
import {
  Button,
  Menu,
  MenuItemDivider,
} from 'carbon-components-ember/components';

const onItemClick = (...values: unknown[]) =>
  console.log('onItemClick', ...values);
const onClose = (...values: unknown[]) => console.log('onClose', ...values);

const state = trackedObject<{
  open: boolean;
  target?: HTMLElement;
  x?: [number, number];
  y?: [number, number];
}>({ open: false });
const setTarget = modifier((element: HTMLElement) => {
  state.target = element;
});

const openMenu = (event: MouseEvent) => {
  const trigger = (event.currentTarget as HTMLElement).getBoundingClientRect();
  const box = state.target!.getBoundingClientRect();

  // Subtracting the box is only needed because it is the menu's
  // containing block. Rendering into `document.body`, you would pass the
  // trigger's viewport coordinates as they are.
  state.x = [trigger.left - box.left, trigger.right - box.left];
  state.y = [trigger.top - box.top, trigger.bottom - box.top];
  state.open = true;
};

const closeMenu = () => {
  state.open = false;
  onClose?.();
};

<template>
  <div class="menu-story__frame-padded" {{setTarget}}>
    <Button {{on "click" openMenu}}>Open menu</Button>

    {{#if state.target}}
      <Menu
        @label="Menu"
        @open={{state.open}}
        @size="sm"
        @target={{state.target}}
        @x={{state.x}}
        @y={{state.y}}
        @onClose={{closeMenu}}
        as |MenuItem|
      >
        <MenuItem @label="Cut" @shortcut="⌘X" @onClick={{onItemClick}} />
        <MenuItem @label="Copy" @shortcut="⌘C" @onClick={{onItemClick}} />
        <MenuItemDivider />
        <MenuItem
          @label="Delete"
          @shortcut="⌫"
          @kind="danger"
          @onClick={{onItemClick}}
        />
      </Menu>
    {{/if}}
  </div>
</template>
```
