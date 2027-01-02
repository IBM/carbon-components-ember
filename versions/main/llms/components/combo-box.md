# ComboBox

`ComboBox` is a text input with a listbox of items: typing narrows the choice, or with `@allowCustomValue`, sets a value of its own. Like Carbon React's, it's built on the ListBox parts and follows downshift's keyboard model: focus stays in the input while the arrow keys move the highlight, and Enter or Tab chooses the highlighted item.

Items can be any value: `@itemToString` turns one into its text (by default, a string or number item itself, or an object's string `label`), and an item with `disabled: true` can't be chosen. Every item is listed whatever was typed, unless `@shouldFilterItem` or `@typeahead` filters them. Attributes on the component, such as `name`, `aria-label` or `class`, go to the input.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/combo-box.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/dropdown/usage#combo-box) | [Accessibility](https://www.carbondesignsystem.com/components/dropdown/accessibility)

```js
import { ComboBox } from 'carbon-components-ember/components';
```

## Disabled

Don't leave a disabled ComboBox as the only sign that something else has to come first. If an earlier field must be filled in, show that on the field, with its invalid state for example.

## Placeholders and Labeling

A placeholder doesn't replace a label, however little room there is: it's gone once there's text in the field. Always give `@titleText`, and use `placeholder` to add something to it, such as the format to type.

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

### Default

A text field with a menu of options below it. `@items` are the options and `@itemToString` gives their text. `@onChange` reports the selected item. The menu doesn't filter by what is typed unless `@shouldFilterItem` is given.

```gts
import { ComboBox } from 'carbon-components-ember/components';

interface Item {
  id: string;
  text: string;
  disabled?: boolean;
}

type StoryItem = Item | string;

const items: StoryItem[] = [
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

const itemToString = (item: StoryItem) =>
  typeof item === 'string' ? item : item.text;

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onToggleClick = (...values: unknown[]) =>
  console.log('onToggleClick', ...values);

<template>
  <div class="combo-box-story__container">

    <ComboBox
      @titleText="Label"
      @helperText="Helper text"
      @items={{items}}
      @itemToString={{itemToString}}
      @invalidText="Error message goes here"
      @warnText="Warning message goes here"
      @onChange={{onChange}}
      @onToggleClick={{onToggleClick}}
    />

  </div>
</template>
```

### Allow Custom Value

With `@allowCustomValue`, text that matches no item stays when the field loses focus, and `@onChange` reports it as the `selectedItem`. Here `@shouldFilterItem` lists only the items that contain the text.

```gts
import { ComboBox } from 'carbon-components-ember/components';

interface Item {
  id: string;
  text: string;
  disabled?: boolean;
}

type StoryItem = Item | string;

const itemToString = (item: StoryItem) =>
  typeof item === 'string' ? item : item.text;

const args = {
  items: ['Apple', 'Orange', 'Banana', 'Pineapple', 'Raspberry', 'Lime'],
};
const onChange = (...values: unknown[]) => console.log('onChange', ...values);

const shouldFilterItem = ({
  item,
  itemToString: toString,
  inputValue,
}: {
  item: StoryItem;
  itemToString: (item: StoryItem) => string;
  inputValue: string;
}) => toString(item).toLowerCase().includes(inputValue.toLowerCase());

<template>
  <div class="combo-box-story__container">

    <ComboBox
      @titleText="Label"
      @helperText="Helper text"
      @items={{args.items}}
      @itemToString={{itemToString}}
      @allowCustomValue={{true}}
      @shouldFilterItem={{shouldFilterItem}}
      @onChange={{onChange}}
    />

  </div>
</template>
```

### Autocomplete With Typeahead

**Experimental:** with `@typeahead`, the menu lists only the items starting with the text typed, and the first one completes it; Tab accepts the completion.

```gts
import { ComboBox } from 'carbon-components-ember/components';

interface Item {
  id: string;
  text: string;
  disabled?: boolean;
}

type StoryItem = Item | string;

const itemToString = (item: StoryItem) =>
  typeof item === 'string' ? item : item.text;

const args = {
  items: [
    'Apple',
    'Apricot',
    'Avocado',
    'Banana',
    'Blackberry',
    'Blueberry',
    'Cantaloupe',
  ],
};
const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onToggleClick = (...values: unknown[]) =>
  console.log('onToggleClick', ...values);

<template>
  <div class="combo-box-story__container">

    <ComboBox
      @titleText="Label"
      @helperText="Helper text"
      @items={{args.items}}
      @itemToString={{itemToString}}
      @typeahead={{true}}
      @invalidText="Error message goes here"
      @warnText="Warning message goes here"
      @onChange={{onChange}}
      @onToggleClick={{onToggleClick}}
    />

  </div>
</template>
```

### Experimental Auto Align

**Experimental:** with `@autoAlign`, Floating UI positions the menu: it opens above the field when there is no room below, and hides when the field scrolls out of view. Scroll the field towards the bottom of the viewport and open it.

```gts
// As in an example above: items.

import { ComboBox } from 'carbon-components-ember/components';

interface Item {
  id: string;
  text: string;
  disabled?: boolean;
}

type StoryItem = Item | string;

const itemToString = (item: StoryItem) =>
  typeof item === 'string' ? item : item.text;

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onToggleClick = (...values: unknown[]) =>
  console.log('onToggleClick', ...values);

<template>
  <div class="combo-box-story__container">

    <div class="combo-box-story__auto-align">
      <div class="combo-box-story__spacer-above"></div>

      <ComboBox
        @titleText="Label"
        @helperText="Helper text"
        @items={{items}}
        @itemToString={{itemToString}}
        @autoAlign={{true}}
        @invalidText="Error message goes here"
        @warnText="Warning message goes here"
        @onChange={{onChange}}
        @onToggleClick={{onToggleClick}}
      />

      <div class="combo-box-story__spacer-below"></div>
    </div>

  </div>
</template>
```

### With Layer

The field takes its background from the layer it is on, so it stays visible inside nested layers.

```gts
// As in an example above: items.

import { ComboBox, Layer } from 'carbon-components-ember/components';

interface Item {
  id: string;
  text: string;
  disabled?: boolean;
}

type StoryItem = Item | string;

const itemToString = (item: StoryItem) =>
  typeof item === 'string' ? item : item.text;

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onToggleClick = (...values: unknown[]) =>
  console.log('onToggleClick', ...values);

const Story = <template>
  <ComboBox
    @titleText="Label"
    @helperText="Helper text"
    @items={{items}}
    @itemToString={{itemToString}}
    @invalidText="Error message goes here"
    @warnText="Warning message goes here"
    @onChange={{onChange}}
    @onToggleClick={{onToggleClick}}
  />
</template>;

<template>
  <div class="combo-box-story__container">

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

### With AI Label

The `decorator` block yields an `AILabel` already set up for the field, which gets the AI styling.

```gts
// As in an example above: items.

import { ComboBox } from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

interface Item {
  id: string;
  text: string;
  disabled?: boolean;
}

type StoryItem = Item | string;

const itemToString = (item: StoryItem) =>
  typeof item === 'string' ? item : item.text;

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="combo-box-story__container">

    <ComboBox
      @titleText="Label"
      @helperText="Helper text"
      @items={{items}}
      @itemToString={{itemToString}}
      @onChange={{onChange}}
    >
      <:decorator as |AILabel|>
        <AILabel @align="bottom-end" as |label|>
          <ExplainedLabel @label={{label}} />
        </AILabel>
      </:decorator>
    </ComboBox>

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

### Controlled

Pass `@selectedItem` to control the selection yourself, and update it from `@onChange`. `@onChange` also reports a change you make from outside, as in Carbon React. `@initialSelectedItem` seeds the selection for the uncontrolled case instead.

```gts
import { tracked } from '@glimmer/tracking';
import { Button, ComboBox } from 'carbon-components-ember/components';

import type { ComboBoxChange } from 'carbon-components-ember/components/combo-box';

interface Item {
  id: string;
  text: string;
  disabled?: boolean;
}

type StoryItem = Item | string;

const itemToString = (item: StoryItem) =>
  typeof item === 'string' ? item : item.text;

const args = {
  items: [
    { id: 'option-1', text: 'Option 1' },
    { id: 'option-2', text: 'Option 2' },
    { id: 'option-3', text: 'Option 3' },
  ],
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const [first, second, third] = args.items;
const selected = tracked<StoryItem | null>(first ?? null);

const onChange = (data: ComboBoxChange<StoryItem>) => {
  selected.value = data.selectedItem;
  args.onChange?.(data);
};

const choose = (item: StoryItem | null | undefined) => () => {
  selected.value = item ?? null;
};

<template>
  <div class="combo-box-story__container">

    <ComboBox
      @titleText="Label"
      @helperText="Helper text"
      @items={{args.items}}
      @itemToString={{itemToString}}
      @selectedItem={{selected.value}}
      @onChange={{onChange}}
    />
    <div class="combo-box-story__controls">
      <Button {{on "click" (choose null)}}>Clear</Button>
      <Button {{on "click" (choose first)}}>Option 1</Button>
      <Button {{on "click" (choose second)}}>Option 2</Button>
      <Button {{on "click" (choose third)}}>Option 3</Button>
    </div>

  </div>
</template>
```
