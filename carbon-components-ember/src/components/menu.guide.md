# Menu

## Positioning

For a menu that a button opens, use `MenuButton`, `ComboButton` or `OverflowMenu`, which place it for you. A `Menu` of your own needs `@x` and `@y`.

Each takes one number, for a point, or two, for the edges of the element that opens the menu: its left and right in `@x`, its top and bottom in `@y`, from `getBoundingClientRect()`. The menu then opens below the element, from its left edge. Where it doesn't fit, it opens above, or ends at the right edge.

Set them each time the menu opens, since it doesn't follow the element when the page scrolls. Where the `@target` or an element around it has a `transform`, they count from that element's corner rather than the window's. [Opening from a trigger](#anchor--components-menu--opening-from-a-trigger) shows both.

## Items

A menu has only these components in it. It yields `MenuItem`, `MenuItemSelectable` and `MenuItemRadioGroup`, bound to it; you import `MenuItemGroup` and `MenuItemDivider`. [Default](#anchor--components-menu--default) has them all.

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

`ContextMenu` opens a `Menu` where the user right-clicks, and takes care of its position. See [useContextMenu](?path=/docs/hooks-usecontextmenu--docs).
