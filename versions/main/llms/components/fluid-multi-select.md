# Fluid Components/FluidMultiSelect

`FluidMultiSelect` is a `MultiSelect` in the fluid style, for fluid forms: it fills its container, puts its label inside the field, and shows the invalid or warning text below it, after a divider. With `@isFilterable` it is a `FilterableMultiSelect` instead, with a field to type into.

It takes the arguments of `MultiSelect`, and `@isCondensed` for the menu's condensed height.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/fluid-multi-select.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/Multiselect/usage) | [Accessibility](https://www.carbondesignsystem.com/components/Multiselect/accessibility)

```js
import { FluidMultiSelect } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@open` | `boolean` | `false` | Whether the menu is open. It seeds the menu's state, and opens or closes the menu whenever it changes. |
| `@disabled` | `boolean` | `false` | Specify if the control should be disabled, or not. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs"` |  | The field's height. Without it, the field follows an enclosing Layout's size. |
| `@id` | `string` |  | The id of the field. The label, button, menu and items derive theirs from it. Auto-generated when omitted. |
| `@label` (required) | `string` |  | The text in the field, whatever is selected. |
| `@autoAlign` | `boolean` |  | **Experimental:** position the menu with Floating UI, so it opens above the field when there's no room below, and hides when the field scrolls out of view. Without it, the `enable-v12-autoalign` flag decides. |
| `@helperText` | `string` |  | Provide text that is used alongside the control label for additional help. |
| `@readOnly` | `boolean` | `false` | Whether the control can be read and focused, but not changed. |
| `@invalid` | `boolean` | `false` | Specify whether the control is currently invalid. |
| `@invalidText` | `string` |  | Provide the text that is displayed when the control is in an invalid state. |
| `@warn` | `boolean` | `false` | Specify whether the control is currently in warning state. |
| `@warnText` | `string` |  | Provide the text that is displayed when the control is in warning state. |
| `@hideLabel` | `boolean` | `false` | Specify whether you want the label (`@labelText`, or a list box's `@titleText`) to be visually hidden. Assistive technology still reads it. |
| `@onChange` | `(data: MultiSelectChange<T>) => void` |  | Called with the new selection whenever it changes. |
| `@items` (required) | `T[]` |  | The items to choose from. They can be any value: `@itemToString` turns one into its text. An item with `disabled: true` can't be chosen, and one with `isSelectAll: true` selects or clears every other item. Object items with an `undefined` value aren't listed, as in Carbon React. |
| `@itemToString` | `(item: T) => string` |  | Turns an item into the text shown for it. Defaults to a string or number item itself, or an object's string `label`. |
| `@translateWithId` | `(id: MultiSelectTranslationId) => string \| undefined` |  | Returns the text for each message, or `undefined` for the app's translation (`carbon.i18n`), else Carbon's English. |
| `@direction` | `"top" \| "bottom"` | `'bottom'` | The side of the field the menu opens on. |
| `@titleText` | `string` |  | The field's label, above it. |
| `@locale` | `string` |  | The locale the default `@compareItems` sorts in. Defaults to the app's (`carbon.i18n`), else `en`. |
| `@type` | `"default" \| "inline"` | `'default'` | `inline` lays the field out next to its label. |
| `@selectedItems` | `T[]` |  | The selected items, for full control of the selection: pair it with `@onChange`. Wins over internal state whenever it's defined. |
| `@initialSelectedItems` | `T[]` |  | The items selected at first, for the uncontrolled case. Later changes are ignored. |
| `@onMenuChange` | `(open: boolean) => void` |  | Called with `true` when the menu opens and `false` when it closes. |
| `@selectionFeedback` | `"top" \| "fixed" \| "top-after-reopen"` | `'top-after-reopen'` | Where chosen items go in the list: `top` moves them to the top at once, `top-after-reopen` (the default) the next time the menu opens, and `fixed` leaves them in place. |
| `@sortItems` | `(items: readonly T[], options: SortItemsOptions<T>) => T[]` |  | Orders the items. The default puts a select-all option first, then the selected items (as `@selectionFeedback` says), then the rest by `@compareItems`. To only change how items compare, pass that instead. |
| `@compareItems` | `(itemA: string, itemB: string, options: { locale: string; }) => number` |  | Compares two items' texts for the default order. Defaults to `localeCompare` in `@locale`, with numbers compared by value. |
| `@clearSelectionDescription` | `string` | `'Total items selected: '` | Read to assistive technology before the number selected. |
| `@clearSelectionText` | `string` | `'To clear selection, press Delete or Backspace'` | Read to assistive technology after the items selected. |
| `@clearAnnouncement` | `string` | `'all items have been cleared'` | Announced when Delete clears the selection. |
| `@useTitleInItem` | `boolean` |  | Show each item's text as its checkbox's tooltip. |
| `@filterItems` | `(items: readonly T[], options: { inputValue: string; itemToString: (item: T) => string; }) => T[]` |  | Which items to list for the text typed. Defaults to those whose text contains it, ignoring case. To filter elsewhere (on the server, say), return `items` as they are and change them from `@onInputValueChange`. |
| `@inputProps` | `ElementAttributes` |  | Attributes for the filter `<input>`, such as `maxlength`. They win over the input's own, `aria-controls` and `aria-describedby` included, and a `class` is added to the input's. |
| `@onInputValueChange` | `(changes: { inputValue: string; }) => void` |  | Called with the text typed whenever it changes. |
| `@placeholder` | `string` |  | Text shown in the input while it's empty. |
| `@isCondensed` | `boolean` |  | Renders the menu's items in the condensed height. |
| `@isFilterable` | `boolean` |  | Renders a FilterableMultiSelect, with a field to type into. |

## Blocks

- default block: Renders each item's text in the menu. Defaults to `@itemToString`.
  - yields `item` (`T`)
- `<:decorator>`: **Experimental:** an AI label, or any other decorator, shown in the field. Yields an `AILabel` already set up for it.
  - yields `AILabel` (component)

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

A `FluidMultiSelect` with the arguments of `MultiSelect`. It stays open while items are selected, and `@onChange` receives the `selectedItems`.

```gts
import { FluidMultiSelect } from 'carbon-components-ember/components';
import { itemToString, items } from '../fixtures/fluid-list-box.ts';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onInputValueChange = (...values: unknown[]) =>
  console.log('onInputValueChange', ...values);

<template>
  <div class="fluid-multi-select-story__container">

    <FluidMultiSelect
      @titleText="Label"
      @label="Choose an option"
      @items={{items}}
      @itemToString={{itemToString}}
      @isCondensed={{false}}
      @direction="bottom"
      @clearSelectionDescription="Total items selected: "
      @clearSelectionText="To clear selection, press Delete or Backspace."
      @disabled={{false}}
      @readOnly={{false}}
      @invalid={{false}}
      @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
      @locale="en"
      @selectionFeedback="top-after-reopen"
      @useTitleInItem={{false}}
      @warn={{false}}
      @warnText="Warning message that is really long can wrap to more lines but should not be excessively long."
      @onChange={{onChange}}
      @onInputValueChange={{onInputValueChange}}
    />

  </div>
</template>

// app/fixtures/fluid-list-box.ts
export interface FluidListBoxItem {
  id: string;
  text: string;
  disabled?: boolean;
}

export const items: FluidListBoxItem[] = [
  {
    id: 'option-0',
    text: 'Lorem, ipsum dolor sit amet consectetur adipisicing elit.',
  },
  { id: 'option-1', text: 'Option 1' },
  { id: 'option-2', text: 'Option 2' },
  { id: 'option-3', text: 'Option 3 - a disabled item', disabled: true },
  { id: 'option-4', text: 'Option 4' },
  { id: 'option-5', text: 'Option 5' },
];

export const itemToString = (item: FluidListBoxItem) => item.text;
```

### Filterable

`@isFilterable` renders a `FilterableMultiSelect`, with a field to type into and filter the items. `@initialSelectedItems` selects items from the start.

```gts
// As in an example above: app/fixtures/fluid-list-box.ts.

import { FluidMultiSelect } from 'carbon-components-ember/components';
import { itemToString, items } from '../fixtures/fluid-list-box.ts';

const initialSelectedItems = [items[2]!];
const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onInputValueChange = (...values: unknown[]) =>
  console.log('onInputValueChange', ...values);

<template>
  <div class="fluid-multi-select-story__container">

    <FluidMultiSelect
      @titleText="Label"
      @label="Choose an option"
      @items={{items}}
      @itemToString={{itemToString}}
      @initialSelectedItems={{initialSelectedItems}}
      @isFilterable={{true}}
      @isCondensed={{false}}
      @direction="bottom"
      @clearSelectionDescription="Total items selected: "
      @clearSelectionText="To clear selection, press Delete or Backspace."
      @disabled={{false}}
      @readOnly={{false}}
      @invalid={{false}}
      @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
      @locale="en"
      @selectionFeedback="top-after-reopen"
      @useTitleInItem={{false}}
      @warn={{false}}
      @warnText="Warning message that is really long can wrap to more lines but should not be excessively long."
      @onChange={{onChange}}
      @onInputValueChange={{onInputValueChange}}
    />

  </div>
</template>
```

### Filterable With Layer

The filterable variant inside a `Layer`, which takes the next layer's background.

```gts
// As in an example above: app/fixtures/fluid-list-box.ts.

import { FluidMultiSelect, Layer } from 'carbon-components-ember/components';
import { itemToString, items } from '../fixtures/fluid-list-box.ts';

const initialSelectedItems = [];
const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onInputValueChange = (...values: unknown[]) =>
  console.log('onInputValueChange', ...values);

const Story = <template>
  <FluidMultiSelect
    @titleText="Multiselect title"
    @label=""
    @items={{items}}
    @itemToString={{itemToString}}
    @initialSelectedItems={{initialSelectedItems}}
    @isFilterable={{true}}
    @isCondensed={{false}}
    @direction="bottom"
    @clearSelectionDescription="Total items selected: "
    @clearSelectionText="To clear selection, press Delete or Backspace."
    @disabled={{false}}
    @readOnly={{false}}
    @invalid={{false}}
    @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
    @locale="en"
    @selectionFeedback="top-after-reopen"
    @useTitleInItem={{false}}
    @warn={{false}}
    @warnText="Warning message that is really long can wrap to more lines but should not be excessively long."
    @onChange={{onChange}}
    @onInputValueChange={{onInputValueChange}}
  />
</template>;

<template>
  <div class="fluid-multi-select-story__container">

    <div class="decorators-story__padded">
      <Story />
    </div>
    <Layer @withBackground={{true}} class="decorators-story__padded">
      <Story />
      <Layer @withBackground={{true}} class="decorators-story__next-layer">
        <Story />
      </Layer>
    </Layer>

  </div>
</template>
```

### Condensed

`@isCondensed` gives the menu its condensed height.

```gts
// As in an example above: app/fixtures/fluid-list-box.ts.

import { FluidMultiSelect } from 'carbon-components-ember/components';
import { itemToString, items } from '../fixtures/fluid-list-box.ts';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onInputValueChange = (...values: unknown[]) =>
  console.log('onInputValueChange', ...values);

<template>
  <div class="fluid-multi-select-story__container">

    <FluidMultiSelect
      @titleText="Label"
      @label="Choose an option"
      @items={{items}}
      @itemToString={{itemToString}}
      @isCondensed={{true}}
      @direction="bottom"
      @clearSelectionDescription="Total items selected: "
      @clearSelectionText="To clear selection, press Delete or Backspace."
      @disabled={{false}}
      @readOnly={{false}}
      @invalid={{false}}
      @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
      @locale="en"
      @selectionFeedback="top-after-reopen"
      @useTitleInItem={{false}}
      @warn={{false}}
      @warnText="Warning message that is really long can wrap to more lines but should not be excessively long."
      @onChange={{onChange}}
      @onInputValueChange={{onInputValueChange}}
    />

  </div>
</template>
```

### With AI Label

The `decorator` named block yields `AILabel`, which marks the field as AI-generated and opens its explanation.

```gts
// As in an example above: app/fixtures/fluid-list-box.ts.

import { FluidMultiSelect } from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';
import { itemToString, items } from '../fixtures/fluid-list-box.ts';

const initialSelectedItems = [items[2]!];
const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="fluid-multi-select-story__container">

    <FluidMultiSelect
      @titleText="Label"
      @label="Choose an option"
      @items={{items}}
      @itemToString={{itemToString}}
      @initialSelectedItems={{initialSelectedItems}}
      @onChange={{onChange}}
      @direction="bottom"
      @disabled={{false}}
      @invalid={{false}}
      @readOnly={{false}}
      @warn={{false}}
      @isCondensed={{false}}
    >
      <:decorator as |AILabel|>
        <AILabel @align="bottom-end" as |label|>
          <ExplainedLabel @label={{label}} />
        </AILabel>
      </:decorator>
    </FluidMultiSelect>

  </div>
</template>

// app/fixtures/ai-label.gts
import { Button } from 'carbon-components-ember/components';
import FolderOpen from 'carbon-components-ember/components/icons/folder-open';
import Folders from 'carbon-components-ember/components/icons/folders';
import View from 'carbon-components-ember/components/icons/view';

import type { TOC } from '@ember/component/template-only';
import type { AILabelSignature } from 'carbon-components-ember/components/ai-label';

export const AIExplanation: TOC<object> = <template>
  <div class="ai-label-explanation">
    <p class="secondary">AI Explained</p>
    <p class="heading">84%</p>
    <p class="secondary bold">Confidence score</p>
    <p class="secondary">
      Lorem ipsum dolor sit amet, di os consectetur adipiscing elit, sed do
      eiusmod tempor incididunt ut fsil labore et dolore magna aliqua.
    </p>
    <hr />
    <p class="secondary">Model type</p>
    <p class="bold">Foundation model</p>
  </div>
</template>;

export const ExplainedLabel: TOC<{
  Args: { label: AILabelSignature['Blocks']['default'][0] };
  Blocks: { default: [] };
}> = <template>
  <@label.Content>
    <AIExplanation />
    {{yield}}
    <@label.Actions>
      <Button @kind="ghost" @hasIconOnly={{true}} @iconDescription="View">
        <View />
      </Button>
      <Button
        @kind="ghost"
        @hasIconOnly={{true}}
        @iconDescription="Open Folder"
      >
        <FolderOpen />
      </Button>
      <Button @kind="ghost" @hasIconOnly={{true}} @iconDescription="Folders">
        <Folders />
      </Button>
      <Button>View details</Button>
    </@label.Actions>
  </@label.Content>
</template>;
```

### Skeleton

`FluidMultiSelectSkeleton` stands in for the component while its content loads.

```gts
import { FluidMultiSelectSkeleton } from 'carbon-components-ember/components';

<template>
  <div class="fluid-multi-select-story__container">
    <FluidMultiSelectSkeleton />
  </div>
</template>
```
