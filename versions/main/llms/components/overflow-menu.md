# OverflowMenu

A button that opens a menu of actions for the thing it sits next to. It yields `OverflowMenuItem` bound to the menu: an item closes the menu once its `{{on "click"}}` has run, and the arrow keys move between enabled items. The menu renders in place, in the top layer, so containers like DataTable cells don't clip it and it stays usable inside a Modal. `@iconDescription` names the trigger and is its tooltip; `@ariaLabel` names the menu.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/overflow-menu.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/overflow-menu/usage) | [Accessibility](https://www.carbondesignsystem.com/components/overflow-menu/accessibility)

```js
import { OverflowMenu } from 'carbon-components-ember/components';
```

## Customizing the tooltip

The trigger is an `IconButton` and takes its tooltip arguments. `@iconDescription` is the text, and `@align` places it: use `bottom`, for example, where a tooltip above the trigger would cover something. `@enterDelayMs` and `@leaveDelayMs` set how long it waits to show and to hide.

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@align` | `"top-left" \| "top-right" \| "bottom-left" \| "bottom-right" \| "left-bottom" \| "left-top" \| "right-bottom" \| "right-top" \| "top" \| "top-start" \| "top-end" \| "bottom" \| "bottom-start" \| "bottom-end" \| "left" \| "left-start" \| "left-end" \| "right" \| "right-start" \| "right-end"` | `'top'` | How the trigger's tooltip is aligned. |
| `@ariaLabel` | `string` |  | Names the menu for assistive technology, as Carbon React's `aria-label`, which labels the menu rather than the trigger. |
| `@autoAlign` | `boolean` |  | Aligns the trigger's tooltip to stay in view. |
| `@badgeCount` | `number` |  | IconButton's `@badgeCount`, for the trigger. |
| `@closeOnActivation` | `boolean` | `true` | Hides the trigger's tooltip when the trigger is pressed. |
| `@dangerDescription` | `string` |  | IconButton's `@dangerDescription`, for the trigger. |
| `@defaultOpen` | `boolean` |  | Shows the trigger's tooltip on the first render. |
| `@direction` | `"top" \| "bottom"` | `'bottom'` | The side of the trigger the menu opens on, when there's room for it there; otherwise it opens on the other side. |
| `@disabled` | `boolean` |  | Disables the trigger. |
| `@dropShadow` | `boolean` |  | Gives the trigger's tooltip a drop shadow. |
| `@enterDelayMs` | `number` | `100` | Milliseconds before the trigger's tooltip shows. |
| `@flipped` | `boolean` |  | Lines the menu's end edge up with the trigger's, instead of its start edge. |
| `@highContrast` | `boolean` | `true` | Gives the trigger's tooltip high contrast. |
| `@iconClass` | `string` |  | Classes for the trigger's icon. |
| `@iconDescription` | `string` | `'Options'` | Names the trigger, and is its tooltip. |
| `@isSelected` | `boolean` |  | Marks the trigger as selected, with `aria-pressed`. |
| `@leaveDelayMs` | `number` | `100` | Milliseconds before the trigger's tooltip hides. |
| `@menuOffset` | `OverflowMenuOffset \| OverflowMenuOffsetFunction` |  | Moves the menu from where it would sit centered on the trigger: `top` away from it, `left` to the right, as Carbon React's. Without it, the menu lines up with the trigger's start edge. |
| `@menuOffsetFlip` | `OverflowMenuOffset \| OverflowMenuOffsetFunction` |  | `@menuOffset` for a `@flipped` menu, lined up with the end edge without it. |
| `@menuOptionsClass` | `string` |  | Classes for the menu. |
| `@onClose` | `() => void` |  | Called when the menu closes. |
| `@onOpen` | `() => void` |  | Called when the menu opens. |
| `@open` | `boolean` |  | Opens or closes the menu when it changes. |
| `@renderIcon` | `IconComponent` |  | The trigger's icon. Defaults to OverflowMenuVertical. It gets no `@size`, as in Carbon React, so Carbon's icons draw at their default 16px. |
| `@selectorPrimaryFocus` | `string` | `'[data-floating-menu-primary-focus]'` | The element to focus when the menu opens, in it. Without one there, it's the first item. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs"` |  | The trigger's size. |
| `@wrapperClasses` | `string` |  | Classes for the trigger's tooltip. |

## Blocks

- default block
  - yields `OverflowMenuItem` (component)

## Element

`...attributes` are applied to `HTMLButtonElement | HTMLAnchorElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`OverflowMenu` holds the actions that don't fit in the space available. It yields `Item`, which takes `@itemText`, `@disabled`, `@hasDivider` and `@isDelete`.

```gts
import { OverflowMenu } from 'carbon-components-ember/components';

const onItemClick = (...values: unknown[]) =>
  console.log('onItemClick', ...values);

<template>
  <OverflowMenu
    @ariaLabel="overflow-menu"
    @flipped={{false}}
    @iconDescription="Options"
    @open={{false}}
    @size="md"
    as |Item|
  >
    <Item @itemText="Stop app" {{on "click" onItemClick}} />
    <Item @itemText="Restart app" />
    <Item @itemText="Rename app" />
    <Item
      @itemText="Clone and move app"
      @disabled={{true}}
      @requireTitle={{true}}
    />
    <Item @itemText="Edit routes and access" @requireTitle={{true}} />
    <Item @hasDivider={{true}} @isDelete={{true}} @itemText="Delete app" />
  </OverflowMenu>
</template>
```

### Render Custom Icon

`@renderIcon` replaces the default overflow icon on the trigger.

```gts
import { OverflowMenu } from 'carbon-components-ember/components';
import Filter from 'carbon-components-ember/components/icons/filter';

<template>
  <OverflowMenu
    @flipped={{false}}
    @iconDescription="Options"
    @open={{false}}
    @renderIcon={{Filter}}
    @size="md"
    as |Item|
  >
    <Item @itemText="Filter A" />
    <Item @itemText="Filter B" />
  </OverflowMenu>
</template>
```

### Item Variants

```gts
import { OverflowMenu } from 'carbon-components-ember/components';

const onItemClick = (...values: unknown[]) =>
  console.log('onItemClick', ...values);

<template>
  <OverflowMenu
    @ariaLabel="overflow-menu"
    @flipped={{false}}
    @iconDescription="Options"
    @size="md"
    as |Item|
  >
    <Item @itemText="option 1" />
    <Item
      @itemText="Option 2 is an example of a really long string and how we recommend handling this"
      @requireTitle={{true}}
    />
    <Item @itemText="option 3" {{on "click" onItemClick}} />
    <Item
      @itemText="delete"
      @isDelete={{true}}
      @dangerDescription="delete this item"
    />
    <Item @itemText="disabled" @disabled={{true}} />
    <Item @itemText="option 4" @hasDivider={{true}} />
    <Item @itemText="link item" @href="https://carbondesignsystem.com" />
  </OverflowMenu>
</template>
```
