# MultiSelect/Feature Flag

With the `enable-v12-dynamic-floating-styles` flag, Floating UI positions the MultiSelect's menu on its `@direction` side, as wide as the field and no taller than the room there, so an ancestor doesn't clip it. With `@autoAlign` or the `enable-v12-autoalign` flag, it also flips to the side with room and hides when the field scrolls out of view. This page turns every flag on, as Carbon React's does, so it auto-aligns too: set `autoAlign` to false to see the floating flag alone. To turn on just this one:

```hbs
<FeatureFlags @enableV12DynamicFloatingStyles={{true}}>
  <MultiSelect @titleText="Label" @label="Choose options" @items={{this.items}} />
</FeatureFlags>
```

```js
import { MultiSelect } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@autoAlign` | `boolean` |  | **Experimental:** position the menu with Floating UI, so it opens above the field when there's no room below, and hides when the field scrolls out of view. Without it, the `enable-v12-autoalign` flag decides. |
| `@direction` | `"top" \| "bottom"` | `'bottom'` | The side of the field the menu opens on. |
| `@invalid` | `boolean` | `false` | Specify whether the control is currently invalid. |
| `@invalidText` | `string` |  | Provide the text that is displayed when the control is in an invalid state. |
| `@warn` | `boolean` | `false` | Specify whether the control is currently in warning state. |
| `@warnText` | `string` |  | Provide the text that is displayed when the control is in warning state. |
| `@helperText` | `string` |  | Provide text that is used alongside the control label for additional help. |
| `@readOnly` | `boolean` | `false` | Whether the control can be read and focused, but not changed. |
| `@hideLabel` | `boolean` | `false` | Specify whether you want the label (`@labelText`, or a list box's `@titleText`) to be visually hidden. Assistive technology still reads it. |
| `@id` | `string` |  | The id of the field. The label, button, menu and items derive theirs from it. Auto-generated when omitted. |
| `@items` (required) | `T[]` |  | The items to choose from. They can be any value: `@itemToString` turns one into its text. An item with `disabled: true` can't be chosen, and one with `isSelectAll: true` selects or clears every other item. Object items with an `undefined` value aren't listed, as in Carbon React. |
| `@itemToString` | `(item: T) => string` |  | Turns an item into the text shown for it. Defaults to a string or number item itself, or an object's string `label`. |
| `@label` (required) | `string` |  | The text in the field, whatever is selected. |
| `@titleText` | `string` |  | The field's label, above it. |
| `@selectedItems` | `T[]` |  | The selected items, for full control of the selection: pair it with `@onChange`. Wins over internal state whenever it's defined. |
| `@initialSelectedItems` | `T[]` |  | The items selected at first, for the uncontrolled case. Later changes are ignored. |
| `@onChange` | `(data: MultiSelectChange<T>) => void` |  | Called with the new selection whenever it changes. |
| `@onMenuChange` | `(open: boolean) => void` |  | Called with `true` when the menu opens and `false` when it closes. |
| `@open` | `boolean` | `false` | Whether the menu is open. It seeds the menu's state, and opens or closes the menu whenever it changes. |
| `@selectionFeedback` | `"top" \| "fixed" \| "top-after-reopen"` | `'top-after-reopen'` | Where chosen items go in the list: `top` moves them to the top at once, `top-after-reopen` (the default) the next time the menu opens, and `fixed` leaves them in place. |
| `@sortItems` | `(items: readonly T[], options: SortItemsOptions<T>) => T[]` |  | Orders the items. The default puts a select-all option first, then the selected items (as `@selectionFeedback` says), then the rest by `@compareItems`. To only change how items compare, pass that instead. |
| `@compareItems` | `(itemA: string, itemB: string, options: { locale: string; }) => number` |  | Compares two items' texts for the default order. Defaults to `localeCompare` in `@locale`, with numbers compared by value. |
| `@locale` | `string` |  | The locale the default `@compareItems` sorts in. Defaults to the app's (`carbon.i18n`), else `en`. |
| `@clearSelectionDescription` | `string` | `'Total items selected: '` | Read to assistive technology before the number selected. |
| `@clearSelectionText` | `string` | `'To clear selection, press Delete or Backspace'` | Read to assistive technology after the items selected. |
| `@clearAnnouncement` | `string` | `'all items have been cleared'` | Announced when Delete clears the selection. |
| `@useTitleInItem` | `boolean` |  | Show each item's text as its checkbox's tooltip. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs"` |  | The field's height. Without it, the field follows an enclosing Layout's size. |
| `@disabled` | `boolean` | `false` | Specify if the control should be disabled, or not. |
| `@translateWithId` | `(id: MultiSelectTranslationId) => string \| undefined` |  | Returns the text for each message, or `undefined` for the app's translation (`carbon.i18n`), else Carbon's English. |
| `@type` | `"default" \| "inline"` | `'default'` | `inline` lays the field out next to its label. |

## Blocks

- default block: Renders each item's text in the menu. Defaults to `@itemToString`.
  - yields `item` (`T`)
- `<:decorator>`: **Experimental:** an AI label, or any other decorator, shown in the field. Yields an `AILabel` already set up for it.
  - yields `AILabel` (component)
- `<:titleText>`: The label, in place of `@titleText`, when it's more than plain text, such as one with a required marker.
- `<:invalidText>`: The text of the invalid state, in place of `@invalidText`, when it's more than plain text, such as one with a link.
- `<:warnText>`: The text of the warning state, in place of `@warnText`, when it's more than plain text, such as one with a link.
- `<:helperText>`: The helper text, in place of `@helperText`, when it's more than plain text, such as one with a link.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Floating Styles

```gts
import { FeatureFlags, MultiSelect } from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';

interface Item {
  id: string;
  text: string;
  disabled?: boolean;
}

const items: Item[] = [
  {
    id: 'option-0',
    text: 'An example option that is really long to show what should be done to handle long text',
  },
  { id: 'option-1', text: 'Option 1' },
  { id: 'option-2', text: 'Option 2' },
  { id: 'option-3', text: 'Option 3 - a disabled item', disabled: true },
  { id: 'option-4', text: 'Option 4' },
  { id: 'option-5', text: 'Option 5' },
];

const itemToString = (item: Item) => item.text;

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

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

        <MultiSelect
          @id="carbon-multiselect-example"
          @items={{items}}
          @itemToString={{itemToString}}
          @selectionFeedback="top-after-reopen"
          @titleText="Multiselect title"
          @label="Multiselect Label"
          @helperText="This is helper text"
          @size="md"
          @type="default"
          @direction="bottom"
          @hideLabel={{false}}
          @useTitleInItem={{false}}
          @clearSelectionDescription="Total items selected: "
          @clearSelectionText="To clear selection, press Delete or Backspace,"
          @disabled={{false}}
          @invalid={{false}}
          @invalidText="Error message goes here"
          @warn={{false}}
          @warnText="Warning message goes here"
          @onChange={{onChange}}
        />

      </FeatureFlags>
    </div>
  </div>
</template>
```
