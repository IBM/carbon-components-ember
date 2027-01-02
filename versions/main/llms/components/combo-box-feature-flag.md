# ComboBox/Feature Flag

With the `enable-v12-dynamic-floating-styles` flag, Floating UI positions the ComboBox's menu on its `@direction` side, as wide as the field, so an ancestor doesn't clip it. With `@autoAlign` or the `enable-v12-autoalign` flag, it also flips to the side with room and hides when the field scrolls out of view. This page turns every flag on, as Carbon React's does, so it auto-aligns too: set `autoAlign` to false to see the floating flag alone. To turn on just this one:

```hbs
<FeatureFlags @enableV12DynamicFloatingStyles={{true}}>
  <ComboBox @titleText="Label" @items={{this.items}} />
</FeatureFlags>
```

```js
import { ComboBox } from 'carbon-components-ember/components';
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
| `@className` | `string` |  | Classes for the wrapper, as Carbon React's `className`. `class` and the other attributes go on the `<input>`. |
| `@id` | `string` |  | The id of the input. The label, menu and items derive theirs from it, so pass it as `@id`: an `id` attribute is ignored. Auto-generated when omitted. |
| `@items` (required) | `T[]` |  | The items to choose from. They can be any value: `@itemToString` turns one into its text. |
| `@itemToString` | `(item: T) => string` |  | Turns an item into the text shown for it, in the input and the menu. Defaults to a string or number item itself, or an object's string `label`. Items with `disabled: true` can't be chosen. |
| `@titleText` | `string` |  | The field's label. Without it, the input is labelled "Choose an item"; set `aria-label` on the component to change that. |
| `@selectedItem` | `NonNullable<T>` |  | The selected item, for full control of the selection: pair it with `@onChange`. Wins over internal state whenever it's defined. |
| `@initialSelectedItem` | `NonNullable<T>` |  | The item selected at first, for the uncontrolled case. Later changes are ignored. |
| `@onChange` | `(data: ComboBoxChange<T>) => void` |  | Called when the selection changes, whether the user changed it or `@selectedItem` did. |
| `@onInputChange` | `(inputText: string) => void` |  | Called with the input's text whenever it changes, to load the items that match it, say. |
| `@onToggleClick` | `(event: MouseEvent) => void` |  | Called when the button that opens and closes the menu is clicked. |
| `@shouldFilterItem` | `(input: { item: T; itemToString: (item: T) => string; inputValue: string; }) => boolean` |  | Whether to list an item for the text typed. Defaults to listing every item. Ignored with `@typeahead`. |
| `@allowCustomValue` | `boolean` | `false` | Keep text that matches no item as the value, rather than clearing it when the field loses focus. |
| `@typeahead` | `boolean` | `false` | **Experimental:** list only the items that start with the text typed, and complete it with the first one; Tab accepts it. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs"` |  | The field's height. Without it, the field follows an enclosing Layout's size. |
| `@disabled` | `boolean` | `false` | Specify if the control should be disabled, or not. |
| `@translateWithId` | `(id: ComboBoxTranslationId) => string \| undefined` |  | Returns the text for each message, or `undefined` for the app's translation (`carbon.i18n`), else Carbon's English. |

## Blocks

- default block: Renders each item in the menu. Defaults to its text; the input always shows `@itemToString`'s.
  - yields `item` (`T`)
- `<:decorator>`: **Experimental:** an AI label, or any other decorator, shown in the field. Yields an `AILabel` already set up for it.
  - yields `AILabel` (component)
- `<:titleText>`: The label, in place of `@titleText`, when it's more than plain text, such as one with a required marker.
- `<:invalidText>`: The text of the invalid state, in place of `@invalidText`, when it's more than plain text, such as one with a link.
- `<:warnText>`: The text of the warning state, in place of `@warnText`, when it's more than plain text, such as one with a link.
- `<:helperText>`: The helper text, in place of `@helperText`, when it's more than plain text, such as one with a link.

## Element

`...attributes` are applied to `HTMLInputElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Floating Styles

With `enable-v12-dynamic-floating-styles` on, Floating UI positions the menu on the `@direction` side, as wide as the field, so an ancestor doesn't clip it. This page turns every flag on, so `@autoAlign` is on too: set it to false to see the floating flag alone.

```gts
import { ComboBox, FeatureFlags } from 'carbon-components-ember/components';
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
  { id: 'option-3', text: 'Option 3', disabled: true },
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

        <div class="combo-box-feature-flag-story__container">
          <ComboBox
            @id="carbon-combobox"
            @items={{items}}
            @itemToString={{itemToString}}
            @titleText="Label"
            @helperText="Helper text"
            @invalidText="Error message goes here"
            @warnText="Warning message goes here"
            @direction="bottom"
            @onChange={{onChange}}
          />
        </div>

      </FeatureFlags>
    </div>
  </div>
</template>
```
