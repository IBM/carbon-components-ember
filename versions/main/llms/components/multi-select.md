# MultiSelect

`MultiSelect` is a field that opens a listbox of checkable items, for choosing any number of them. Like Carbon React's, it's built on the ListBox parts and follows downshift's keyboard model: focus stays on the field while the arrow keys move the highlight, Space or Enter checks the highlighted item, and the menu stays open until Escape, Tab or a click elsewhere. A tag in the field counts the items chosen and clears them; so do Delete and Escape on the closed field.

Items can be any value: `@itemToString` turns one into its text (by default, a string or number item itself, or an object's string `label`). An item with `disabled: true` can't be chosen, and one with `isSelectAll: true` checks or clears every other item. The menu lists items by text, with the selection first once it reopens; `@selectionFeedback`, `@sortItems` and `@compareItems` change that.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/multi-select.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/dropdown/usage#multiselect) | [Accessibility](https://www.carbondesignsystem.com/components/dropdown/accessibility)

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

### Default

`MultiSelect` is a `Dropdown` that allows several items to be selected, and it stays open while they are. `@onChange` receives the `selectedItems`.

```gts
import { MultiSelect } from 'carbon-components-ember/components';

interface Item {
  id: string;
  text: string;
  disabled?: boolean;
  isSelectAll?: boolean;
  searchTerms?: string[];
}

const items: Item[] = [
  { id: 'downshift-1-item-0', text: 'Option 1' },
  { id: 'downshift-1-item-1', text: 'Option 2' },
  {
    id: 'downshift-1-item-2',
    text: 'Option 3 - a disabled item',
    disabled: true,
  },
  { id: 'downshift-1-item-3', text: 'Option 4' },
  {
    id: 'downshift-1-item-4',
    text: 'An example option that is really long to show what should be done to handle long text',
  },
  { id: 'downshift-1-item-5', text: 'Option 5' },
];

const itemToString = (item: Item) => item.text;

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onMenuChange = (...values: unknown[]) =>
  console.log('onMenuChange', ...values);

<template>
  <div class="multi-select-story__container">

    <MultiSelect
      @titleText="Label"
      @label="This is a label"
      @helperText="This is helper text"
      @items={{items}}
      @itemToString={{itemToString}}
      @selectionFeedback="top-after-reopen"
      @invalidText="Error message goes here"
      @warnText="Warning message goes here"
      @onChange={{onChange}}
      @onMenuChange={{onMenuChange}}
    />

  </div>
</template>
```

### With Initial Selected Items

`@initialSelectedItems` selects items from the start.

```gts
// As in an example above: items.

import { MultiSelect } from 'carbon-components-ember/components';

interface Item {
  id: string;
  text: string;
  disabled?: boolean;
  isSelectAll?: boolean;
  searchTerms?: string[];
}

const itemToString = (item: Item) => item.text;

const initialSelectedItems = [items[0]!, items[1]!];
const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onMenuChange = (...values: unknown[]) =>
  console.log('onMenuChange', ...values);

<template>
  <div class="multi-select-story__container">

    <MultiSelect
      @titleText="Label"
      @label="This is a label"
      @helperText="This is helper text"
      @items={{items}}
      @itemToString={{itemToString}}
      @initialSelectedItems={{initialSelectedItems}}
      @selectionFeedback="top-after-reopen"
      @invalidText="Error message goes here"
      @warnText="Warning message goes here"
      @onChange={{onChange}}
      @onMenuChange={{onMenuChange}}
    />

  </div>
</template>
```

### With Layer Multi Select

`MultiSelect` inside a `Layer`, which takes the next layer's background.

```gts
// As in an example above: items.

import { Layer, MultiSelect } from 'carbon-components-ember/components';

interface Item {
  id: string;
  text: string;
  disabled?: boolean;
  isSelectAll?: boolean;
  searchTerms?: string[];
}

const itemToString = (item: Item) => item.text;

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onMenuChange = (...values: unknown[]) =>
  console.log('onMenuChange', ...values);

const Story = <template>
  <MultiSelect
    @titleText="Label"
    @label="This is a label"
    @helperText="This is helper text"
    @items={{items}}
    @itemToString={{itemToString}}
    @selectionFeedback="top-after-reopen"
    @invalidText="Error message goes here"
    @warnText="Warning message goes here"
    @onChange={{onChange}}
    @onMenuChange={{onMenuChange}}
  />
</template>;

<template>
  <div class="multi-select-story__container">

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

### Controlled

Pass `@selectedItems` to control the selection yourself, and update it from `@onChange`. `@initialSelectedItems` seeds the selection for the uncontrolled case instead.

```gts
// As in an example above: items.

import { tracked } from '@glimmer/tracking';
import { Button, MultiSelect } from 'carbon-components-ember/components';

import type { MultiSelectChange } from 'carbon-components-ember/components/multi-select';

interface Item {
  id: string;
  text: string;
  disabled?: boolean;
  isSelectAll?: boolean;
  searchTerms?: string[];
}

const itemToString = (item: Item) => item.text;

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const selected = tracked<Item[]>(
  items.filter((item) => item.id === 'downshift-1-item-0'),
);

const onChange = (data: MultiSelectChange<Item>) => {
  selected.value = data.selectedItems;
  args.onChange?.(data);
};

const selectAll = () => {
  selected.value = items.filter((item) => !item.disabled);
};

const clear = () => {
  selected.value = [];
};

<template>
  <div class="multi-select-story__container">

    <MultiSelect
      @titleText="Label"
      @label="This is a label"
      @items={{items}}
      @itemToString={{itemToString}}
      @selectedItems={{selected.value}}
      @selectionFeedback="top-after-reopen"
      @onChange={{onChange}}
    />
    <div class="cds--btn-set multi-select-story__controls">
      <Button {{on "click" selectAll}}>Select all</Button>
      <Button @kind="secondary" {{on "click" clear}}>Clear</Button>
    </div>

  </div>
</template>
```

### Select All

An item with `isSelectAll: true` checks every enabled item, or clears the selection, and shows a partial selection as indeterminate. `@onChange` never includes it.

```gts
import { tracked } from '@glimmer/tracking';
import { MultiSelect } from 'carbon-components-ember/components';

import type { MultiSelectChange } from 'carbon-components-ember/components/multi-select';

interface Item {
  id: string;
  text: string;
  disabled?: boolean;
  isSelectAll?: boolean;
  searchTerms?: string[];
}

const itemsWithSelectAll: Item[] = [
  { id: 'downshift-1-item-0', text: 'Editor' },
  { id: 'downshift-1-item-1', text: 'Owner' },
  { id: 'downshift-1-item-2', text: 'Uploader' },
  {
    id: 'downshift-1-item-3',
    text: 'Reader - a disabled item',
    disabled: true,
  },
  { id: 'select-all', text: 'All roles', isSelectAll: true },
];

const itemToString = (item: Item) => item.text;

const labelFor = ({ selectedItems }: MultiSelectChange<Item>) =>
  selectedItems.length === 1
    ? 'Option selected'
    : selectedItems.length > 1
      ? 'Options selected'
      : 'Choose options';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const label = tracked('Choose options');

const onChange = (data: MultiSelectChange<Item>) => {
  label.value = labelFor(data);
  args.onChange?.(data);
};

<template>
  <div class="multi-select-story__container">

    <MultiSelect
      @titleText="Label"
      @label={{label.value}}
      @helperText="This is helper text"
      @items={{itemsWithSelectAll}}
      @itemToString={{itemToString}}
      @selectionFeedback="top-after-reopen"
      @onChange={{onChange}}
    />

  </div>
</template>
```

### Select All With Dynamic Items

```gts
// As in an example above: itemsWithSelectAll.

import { tracked } from '@glimmer/tracking';
import { Button, MultiSelect } from 'carbon-components-ember/components';

import type { MultiSelectChange } from 'carbon-components-ember/components/multi-select';

interface Item {
  id: string;
  text: string;
  disabled?: boolean;
  isSelectAll?: boolean;
  searchTerms?: string[];
}

const itemToString = (item: Item) => item.text;

const labelFor = ({ selectedItems }: MultiSelectChange<Item>) =>
  selectedItems.length === 1
    ? 'Option selected'
    : selectedItems.length > 1
      ? 'Options selected'
      : 'Choose options';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const label = tracked('Choose options');
const list = tracked(itemsWithSelectAll);

const onChange = (data: MultiSelectChange<Item>) => {
  label.value = labelFor(data);
  args.onChange?.(data);
};

let added = 0;

const addItems = () => {
  added += 2;
  list.value = [
    ...list.value,
    { id: `added-${added - 1}`, text: `Item added ${added - 1}` },
    { id: `added-${added}`, text: `Item added ${added}` },
  ];
};

<template>
  <div class="multi-select-story__container">

    <MultiSelect
      @titleText="Label"
      @label={{label.value}}
      @helperText="This is helper text"
      @items={{list.value}}
      @itemToString={{itemToString}}
      @selectionFeedback="top-after-reopen"
      @onChange={{onChange}}
    />
    <Button {{on "click" addItems}}>Add 2 items to the list</Button>

  </div>
</template>
```

### With AI Label

```gts
// As in an example above: items.

import { MultiSelect } from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

interface Item {
  id: string;
  text: string;
  disabled?: boolean;
  isSelectAll?: boolean;
  searchTerms?: string[];
}

const itemToString = (item: Item) => item.text;

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="multi-select-story__container">

    <MultiSelect
      @titleText="Label"
      @label="This is a label"
      @helperText="This is helper text"
      @items={{items}}
      @itemToString={{itemToString}}
      @onChange={{onChange}}
    >
      <:decorator as |AILabel|>
        <AILabel @align="bottom-end" as |label|>
          <ExplainedLabel @label={{label}} />
        </AILabel>
      </:decorator>
    </MultiSelect>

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

### Experimental Auto Align

**Experimental:** with `@autoAlign`, Floating UI positions the menu: it opens above the field when there is no room below, and hides when the field scrolls out of view. Scroll the field towards the bottom of the viewport and open it.

```gts
// As in an example above: items.

import { MultiSelect } from 'carbon-components-ember/components';

interface Item {
  id: string;
  text: string;
  disabled?: boolean;
  isSelectAll?: boolean;
  searchTerms?: string[];
}

const itemToString = (item: Item) => item.text;

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onMenuChange = (...values: unknown[]) =>
  console.log('onMenuChange', ...values);

<template>
  <div class="multi-select-story__container">

    <div class="multi-select-story__auto-align">
      <div class="multi-select-story__spacer-above"></div>

      <MultiSelect
        @titleText="Label"
        @label="This is a label"
        @helperText="This is helper text"
        @items={{items}}
        @itemToString={{itemToString}}
        @selectionFeedback="top-after-reopen"
        @autoAlign={{true}}
        @invalidText="Error message goes here"
        @warnText="Warning message goes here"
        @onChange={{onChange}}
        @onMenuChange={{onMenuChange}}
      />

      <div class="multi-select-story__spacer-below"></div>
    </div>

  </div>
</template>
```

### Filterable

`FilterableMultiSelect` adds a text input that narrows the items: by default to those whose text contains what was typed, or as `@filterItems` says. Focus stays in the input, so typing filters while the arrow keys and Enter choose items. Delete, Escape, or Backspace in the empty input clear the closed field.

```gts
// As in an example above: items.

import { FilterableMultiSelect } from 'carbon-components-ember/components';

interface Item {
  id: string;
  text: string;
  disabled?: boolean;
  isSelectAll?: boolean;
  searchTerms?: string[];
}

const itemToString = (item: Item) => item.text;

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onMenuChange = (...values: unknown[]) =>
  console.log('onMenuChange', ...values);

<template>
  <div class="multi-select-story__container">

    <FilterableMultiSelect
      @titleText="Label"
      @helperText="This is helper text"
      @items={{items}}
      @itemToString={{itemToString}}
      @selectionFeedback="top-after-reopen"
      @invalidText="Error message goes here"
      @warnText="Warning message goes here"
      @onChange={{onChange}}
      @onMenuChange={{onMenuChange}}
    />

  </div>
</template>
```

### Filterable With Select All

With a select-all item, `FilterableMultiSelect` checks or clears the items the text typed lists, and keeps the rest of the selection.

```gts
// As in an example above: itemsWithSelectAll.

import { FilterableMultiSelect } from 'carbon-components-ember/components';

interface Item {
  id: string;
  text: string;
  disabled?: boolean;
  isSelectAll?: boolean;
  searchTerms?: string[];
}

const itemToString = (item: Item) => item.text;

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onMenuChange = (...values: unknown[]) =>
  console.log('onMenuChange', ...values);

<template>
  <div class="multi-select-story__container">

    <FilterableMultiSelect
      @titleText="Label"
      @helperText="This is helper text"
      @items={{itemsWithSelectAll}}
      @itemToString={{itemToString}}
      @selectionFeedback="top-after-reopen"
      @invalidText="Error message goes here"
      @warnText="Warning message goes here"
      @onChange={{onChange}}
      @onMenuChange={{onMenuChange}}
    />

  </div>
</template>
```

### Filterable With Custom Search

To search elsewhere, here on terms the items carry, pass a `@filterItems` that keeps the items as they are, and change `@items` from `@onInputValueChange`.

```gts
import { tracked } from '@glimmer/tracking';
import { FilterableMultiSelect } from 'carbon-components-ember/components';

interface Item {
  id: string;
  text: string;
  disabled?: boolean;
  isSelectAll?: boolean;
  searchTerms?: string[];
}

const itemToString = (item: Item) => item.text;

const customSearchItems: Item[] = [
  { id: 'custom-search-item-0', text: 'Apple', searchTerms: ['fruit', 'red'] },
  {
    id: 'custom-search-item-1',
    text: 'Orange',
    searchTerms: ['fruit', 'orange'],
  },
  {
    id: 'custom-search-item-2',
    text: 'Broccoli',
    searchTerms: ['vegetable', 'green'],
  },
];

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

const results = tracked(customSearchItems);
const keepItems = (list: readonly Item[]) => [...list];

const search = ({ inputValue }: { inputValue: string }) => {
  const query = inputValue.trim().toLocaleLowerCase();

  results.value = query
    ? customSearchItems.filter((item) =>
        item.searchTerms?.some((term) => term.includes(query)),
      )
    : customSearchItems;
};

<template>
  <div class="multi-select-story__container">

    <FilterableMultiSelect
      @titleText="Filter by category or color"
      @helperText='Try searching for "fruit" or "green"'
      @items={{results.value}}
      @itemToString={{itemToString}}
      @filterItems={{keepItems}}
      @onInputValueChange={{search}}
      @onChange={{onChange}}
    />

  </div>
</template>
```

### Filterable With Layer

The field takes its background from the layer it is on, so it stays visible inside nested layers.

```gts
// As in an example above: items.

import {
  FilterableMultiSelect,
  Layer,
} from 'carbon-components-ember/components';

interface Item {
  id: string;
  text: string;
  disabled?: boolean;
  isSelectAll?: boolean;
  searchTerms?: string[];
}

const itemToString = (item: Item) => item.text;

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onMenuChange = (...values: unknown[]) =>
  console.log('onMenuChange', ...values);

const Story = <template>
  <FilterableMultiSelect
    @titleText="Label"
    @helperText="This is helper text"
    @items={{items}}
    @itemToString={{itemToString}}
    @selectionFeedback="top-after-reopen"
    @invalidText="Error message goes here"
    @warnText="Warning message goes here"
    @onChange={{onChange}}
    @onMenuChange={{onMenuChange}}
  />
</template>;

<template>
  <div class="multi-select-story__container">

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

### Filterable With AI Label

```gts
// As in an example above: items, app/fixtures/ai-label.gts.

import { FilterableMultiSelect } from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

interface Item {
  id: string;
  text: string;
  disabled?: boolean;
  isSelectAll?: boolean;
  searchTerms?: string[];
}

const itemToString = (item: Item) => item.text;

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="multi-select-story__container">

    <FilterableMultiSelect
      @titleText="Label"
      @helperText="This is helper text"
      @items={{items}}
      @itemToString={{itemToString}}
      @onChange={{onChange}}
    >
      <:decorator as |AILabel|>
        <AILabel @align="bottom-end" as |label|>
          <ExplainedLabel @label={{label}} />
        </AILabel>
      </:decorator>
    </FilterableMultiSelect>

  </div>
</template>
```
