# useContextMenu

`ContextMenu` opens a `Menu` where the user right-clicks, instead of the browser's, as Carbon React's `useContextMenu` hook does. It yields the `Menu` and a `trigger` modifier for the elements that open it: `<ContextMenu as |Menu trigger|>`. It sets the Menu's `@open`, `@x`, `@y` and `@onClose`, and calls its own `@onClose` when the menu closes. The Menu's `@label`, `@size`, `@target` and `class` are yours to set.

React's hook listens on the whole document unless it's given an element. Pass `@page={{true}}` for that.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/context-menu.gts)

```js
import { ContextMenu } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@page` | `boolean` |  | Open the menu wherever the user right-clicks the page, as `useContextMenu()` does without a trigger. Otherwise it opens only where the user right-clicks an element with `trigger` on it. |
| `@onClose` | `() => void` |  | Called when the menu closes: on Escape, when it loses focus, or when an item is chosen. The `Menu` takes no `@onClose` of its own. |

## Blocks

- default block: The `Menu`, then the modifier for the elements that open it. The `Menu`'s `@open`, `@x`, `@y` and `@onClose` are `ContextMenu`'s.
  - yields `Menu` (`ComponentLike<{ Element: HTMLUListElement; Args: Omit<{ label: string; open?: boolean \| undefined; backgroundToken?: "layer" \| "background" \| undefined; border?: boolean \| undefined; ... 11 more ...; viewportCoordinates?: boolean \| undefined; }, "open" \| ... 3 more ... \| "viewportCoordinates">; Blocks: { ...; }; }>`)
  - yields `trigger` (`ModifierLike<{ Element: Element; }>`)

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Use Context Menu

`ContextMenu` opens the `Menu` it yields at the pointer when the page is right-clicked, and an item closes it.

```gts
import {
  CodeSnippet,
  ContextMenu,
  ListItem,
  MenuItemDivider,
  UnorderedList,
} from 'carbon-components-ember/components';

const SHARE_WITH = ['None', 'Product team', 'Organization', 'Company'];

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <div class="context-menu-story__text">
    <h2>Right click anywhere in the story frame</h2>
    <br />
    <p>
      The
      <CodeSnippet @type="inline">&lt;Menu&gt;</CodeSnippet>
      arguments are set by the
      <CodeSnippet @type="inline">&lt;ContextMenu&gt;</CodeSnippet>
      that yields it. This determines the position the menu should have on right
      click and handles opening. Arguments that
      <CodeSnippet @type="inline">&lt;ContextMenu&gt;</CodeSnippet>
      does not set and can be configured by the user are:
    </p>
    <UnorderedList class="context-menu-story__list">
      <ListItem>class</ListItem>
      <ListItem>@label</ListItem>
      <ListItem>@size</ListItem>
      <ListItem>@target</ListItem>
    </UnorderedList>
    <p>
      The
      <CodeSnippet @type="inline">&lt;MenuItem&gt;</CodeSnippet>
      component takes items in its block for a nested menu, although it can also
      be used as a stand alone item, and the
      <CodeSnippet @type="inline">&lt;MenuItemGroup&gt;</CodeSnippet>
      component takes items in its block to group them under a label. The other
      types of menu items (<CodeSnippet
        @type="inline"
      >&lt;MenuItemDivider&gt;</CodeSnippet>,
      <CodeSnippet @type="inline">&lt;MenuItemSelectable&gt;</CodeSnippet>,
      <CodeSnippet @type="inline">&lt;MenuItemRadioGroup&gt;</CodeSnippet>)
      don't take a block. The
      <CodeSnippet @type="inline">&lt;MenuItemRadioGroup&gt;</CodeSnippet>
      accepts an array of items to display as a group of single choice
      selection.
    </p>
  </div>
  <ContextMenu @page={{true}} as |Menu|>
    <Menu @label="Context menu" as |MenuItem|>
      <MenuItem
        @label="Share with"
        as |MenuItem MenuItemSelectable MenuItemRadioGroup|
      >
        <MenuItemRadioGroup
          @label="Share with"
          @items={{SHARE_WITH}}
          @defaultSelectedItem="Product team"
          @onChange={{onChange}}
        />
      </MenuItem>
      <MenuItemDivider />
      <MenuItem @label="Cut" @shortcut="⌘X" @onClick={{onClick}} />
      <MenuItem @label="Copy" @shortcut="⌘C" @onClick={{onClick}} />
      <MenuItem @label="Copy path" @shortcut="⌥⌘C" @onClick={{onClick}} />
      <MenuItem
        @label="Paste"
        @disabled={{true}}
        @shortcut="⌘V"
        @onClick={{onClick}}
      />
      <MenuItem @label="Duplicate" @onClick={{onClick}} />
      <MenuItemDivider />
      <MenuItem @label="Rename" @onClick={{onClick}} />
      <MenuItem
        @label="Delete"
        @shortcut="⌫"
        @kind="danger"
        @onClick={{onClick}}
      />
    </Menu>
  </ContextMenu>
</template>
```

### Specific Element

The yielded `trigger` modifier limits the menu to the element it goes on. A right click elsewhere gets the browser's own menu.

```gts
import { ContextMenu } from 'carbon-components-ember/components';

<template>
  <ContextMenu as |Menu trigger|>
    <div class="context-menu-story__element" {{trigger}}>
      Right click this element
    </div>
    <Menu @label="Context menu" as |MenuItem|>
      <MenuItem @label="Edit" />
      <MenuItem @label="Delete" @kind="danger" />
    </Menu>
  </ContextMenu>
</template>
```
