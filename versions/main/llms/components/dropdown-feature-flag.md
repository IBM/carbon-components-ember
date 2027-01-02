# Dropdown/Feature Flag

With the `enable-v12-dynamic-floating-styles` flag, Floating UI positions the Dropdown's menu on its `@direction` side, as wide as the field and no taller than the room there, so an ancestor doesn't clip it. With `@autoAlign` or the `enable-v12-autoalign` flag, it also flips to the side with room and hides when the field scrolls out of view. This page turns every flag on, as Carbon React's does, so it auto-aligns too: set `autoAlign` to false to see the floating flag alone. To turn on just this one:

```hbs
<FeatureFlags @enableV12DynamicFloatingStyles={{true}}>
  <Dropdown @titleText="Label" @label="Choose an option" @items={{this.items}} />
</FeatureFlags>
```

```js
import { Dropdown } from 'carbon-components-ember/components';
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
| `@id` | `string` |  | The list box's id, as in Carbon React. The ids of the label, the field button and the menu derive from it, or from a generated one without it. |
| `@items` (required) | `T[]` |  | The list of items to choose from. An item with `disabled: true` can't be chosen. |
| `@titleText` | `string` |  | The field's label, rendered above the control. |
| `@label` (required) | `string` |  | Placeholder text shown in the field when nothing is selected. |
| `@itemToString` | `(item: T) => string` |  | Convert an item to display text. Used for the field button's `title`, each item's title when its text is cut off and, when no item block is supplied, as the default rendering of each menu item. Defaults to reading a `label` property off the item, falling back to an empty string. |
| `@selectedItem` | `NonNullable<T>` |  | The currently selected item (controlled). Wins over internal state whenever it is defined. `null` selects none, which clears the field. |
| `@initialSelectedItem` | `NonNullable<T>` |  | Seeds the initially selected item for the uncontrolled case. |
| `@onChange` | `(data: { selectedItem: T \| null; }) => void` |  | Called whenever the selection changes, with the newly selected item. |
| `@disabled` | `boolean` | `false` | Specify if the control should be disabled, or not. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs"` |  | The field's height. Without it, the field follows an enclosing Layout's size. |
| `@type` | `"default" \| "inline"` | `'default'` | `default` renders the standalone field; `inline` lays the field out next to its label (via flex layout classes) and suppresses the helper text row. The label itself is always rendered - use `@hideLabel` to visually hide it. |
| `@translateWithId` | `(id: ListBoxMenuIconTranslationId) => string \| undefined` |  | Returns the text for each message, or `undefined` for the app's translation (`carbon.i18n`), else Carbon's English. |

## Blocks

- default block: Customize how each item renders in the menu. Falls back to `itemToString(item)` when no block is supplied. The field's own text uses `itemToString` unless a `selectedItem` block renders it.
  - yields `item` (`T`)
- `<:selectedItem>`: Customize how the selected item renders in the closed field, as Carbon React's `renderSelectedItem`. Falls back to `itemToString(item)`; the field button's `title` always uses it.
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

With `enable-v12-dynamic-floating-styles`, Floating UI positions the menu with fixed positioning, so an ancestor that clips its overflow doesn't clip it. Set `autoAlign` to false to see the flag alone.

```gts
import { Dropdown, FeatureFlags } from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';

interface Item {
  text: string;
  disabled?: boolean;
}

const items: Item[] = [
  { text: 'Lorem, ipsum dolor sit amet consectetur adipisicing elit.' },
  { text: 'Option 1' },
  { text: 'Option 2' },
  { text: 'Option 3', disabled: true },
  { text: 'Option 4' },
  { text: 'Option 5' },
  { text: 'Option 6' },
  { text: 'Option 7' },
  { text: 'Option 8' },
];

const itemToString = (item: Item) => item.text;

const initialSelectedItem = items[1];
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

        <div class="dropdown-feature-flag-story__container">
          <Dropdown
            @id="default"
            @items={{items}}
            @itemToString={{itemToString}}
            @initialSelectedItem={{initialSelectedItem}}
            @titleText="Label"
            @label="Option 1"
            @helperText="Helper text"
            @hideLabel={{false}}
            @size="md"
            @type="default"
            @direction="bottom"
            @disabled={{false}}
            @readOnly={{false}}
            @invalid={{false}}
            @invalidText="Error message goes here"
            @warn={{false}}
            @warnText="Warning message goes here"
            @onChange={{onChange}}
          />
        </div>

      </FeatureFlags>
    </div>
  </div>
</template>
```
