# Fluid Components/FluidComboBox

`FluidComboBox` is a `ComboBox` in the fluid style, for fluid forms: it fills its container, puts its label inside the field, and shows the invalid or warning text below it, after a divider. Like Carbon React's, it leaves out the helper text.

It takes the arguments of `ComboBox`, and `@isCondensed` for the menu's condensed height.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/fluid-combo-box.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/ComboBox/usage) | [Accessibility](https://www.carbondesignsystem.com/components/ComboBox/accessibility)

```js
import { FluidComboBox } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@disabled` | `boolean` | `false` | Specify if the control should be disabled, or not. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs"` |  | The field's height. Without it, the field follows an enclosing Layout's size. |
| `@id` | `string` |  | The id of the input. The label, menu and items derive theirs from it, so pass it as `@id`: an `id` attribute is ignored. Auto-generated when omitted. |
| `@autoAlign` | `boolean` |  | **Experimental:** position the menu with Floating UI, so it opens above the field when there's no room below, and hides when the field scrolls out of view. Without it, the `enable-v12-autoalign` flag decides. |
| `@helperText` | `string` |  | Provide text that is used alongside the control label for additional help. |
| `@readOnly` | `boolean` | `false` | Whether the control can be read and focused, but not changed. |
| `@invalid` | `boolean` | `false` | Specify whether the control is currently invalid. |
| `@invalidText` | `string` |  | Provide the text that is displayed when the control is in an invalid state. |
| `@warn` | `boolean` | `false` | Specify whether the control is currently in warning state. |
| `@warnText` | `string` |  | Provide the text that is displayed when the control is in warning state. |
| `@className` | `string` |  | Classes for the wrapper, as Carbon React's `className`. `class` and the other attributes go on the `<input>`. |
| `@onChange` | `(data: ComboBoxChange<T>) => void` |  | Called when the selection changes, whether the user changed it or `@selectedItem` did. |
| `@items` (required) | `T[]` |  | The items to choose from. They can be any value: `@itemToString` turns one into its text. |
| `@itemToString` | `(item: T) => string` |  | Turns an item into the text shown for it, in the input and the menu. Defaults to a string or number item itself, or an object's string `label`. Items with `disabled: true` can't be chosen. |
| `@selectedItem` | `NonNullable<T>` |  | The selected item, for full control of the selection: pair it with `@onChange`. Wins over internal state whenever it's defined. |
| `@translateWithId` | `(id: ComboBoxTranslationId) => string \| undefined` |  | Returns the text for each message, or `undefined` for the app's translation (`carbon.i18n`), else Carbon's English. |
| `@direction` | `"top" \| "bottom"` | `'bottom'` | The side of the field the menu opens on. |
| `@titleText` | `string` |  | The field's label. Without it, the input is labelled "Choose an item"; set `aria-label` on the component to change that. |
| `@initialSelectedItem` | `NonNullable<T>` |  | The item selected at first, for the uncontrolled case. Later changes are ignored. |
| `@onInputChange` | `(inputText: string) => void` |  | Called with the input's text whenever it changes, to load the items that match it, say. |
| `@onToggleClick` | `(event: MouseEvent) => void` |  | Called when the button that opens and closes the menu is clicked. |
| `@shouldFilterItem` | `(input: { item: T; itemToString: (item: T) => string; inputValue: string; }) => boolean` |  | Whether to list an item for the text typed. Defaults to listing every item. Ignored with `@typeahead`. |
| `@allowCustomValue` | `boolean` | `false` | Keep text that matches no item as the value, rather than clearing it when the field loses focus. |
| `@typeahead` | `boolean` | `false` | **Experimental:** list only the items that start with the text typed, and complete it with the first one; Tab accepts it. |
| `@isCondensed` | `boolean` |  | Renders the menu's items in the condensed height. |

## Blocks

- default block: Renders each item in the menu. Defaults to its text; the input always shows `@itemToString`'s.
  - yields `item` (`T`)
- `<:decorator>`: **Experimental:** an AI label, or any other decorator, shown in the field. Yields an `AILabel` already set up for it.
  - yields `AILabel` (component)

## Element

`...attributes` are applied to `HTMLInputElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

A `FluidComboBox` with the arguments of `ComboBox`, without its helper text. `@onChange` receives the `selectedItem`.

```gts
import { FluidComboBox } from 'carbon-components-ember/components';
import { itemToString, items } from '../fixtures/fluid-list-box.ts';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onInputChange = (...values: unknown[]) =>
  console.log('onInputChange', ...values);
const onToggleClick = (...values: unknown[]) =>
  console.log('onToggleClick', ...values);

<template>
  <div class="fluid-combo-box-story__container">

    <FluidComboBox
      @titleText="Label"
      @items={{items}}
      @itemToString={{itemToString}}
      @direction="bottom"
      @isCondensed={{false}}
      @disabled={{false}}
      @readOnly={{false}}
      @invalid={{false}}
      @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
      @warn={{false}}
      @warnText="Warning message that is really long can wrap to more lines but should not be excessively long."
      @onChange={{onChange}}
      @onInputChange={{onInputChange}}
      @onToggleClick={{onToggleClick}}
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

### Condensed

`@isCondensed` gives the menu its condensed height.

```gts
// As in an example above: app/fixtures/fluid-list-box.ts.

import { FluidComboBox } from 'carbon-components-ember/components';
import { itemToString, items } from '../fixtures/fluid-list-box.ts';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onInputChange = (...values: unknown[]) =>
  console.log('onInputChange', ...values);
const onToggleClick = (...values: unknown[]) =>
  console.log('onToggleClick', ...values);

<template>
  <div class="fluid-combo-box-story__container">

    <FluidComboBox
      @titleText="Label"
      @items={{items}}
      @itemToString={{itemToString}}
      @direction="bottom"
      @isCondensed={{true}}
      @disabled={{false}}
      @readOnly={{false}}
      @invalid={{false}}
      @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
      @warn={{false}}
      @warnText="Warning message that is really long can wrap to more lines but should not be excessively long."
      @onChange={{onChange}}
      @onInputChange={{onInputChange}}
      @onToggleClick={{onToggleClick}}
    />

  </div>
</template>
```

### With AI Label

The `decorator` named block yields `AILabel`, which marks the field as AI-generated and opens its explanation.

```gts
// As in an example above: app/fixtures/fluid-list-box.ts.

import { FluidComboBox } from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';
import { itemToString, items } from '../fixtures/fluid-list-box.ts';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="fluid-combo-box-story__container">

    <FluidComboBox
      @titleText="Label"
      @items={{items}}
      @itemToString={{itemToString}}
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
    </FluidComboBox>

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

`FluidComboBoxSkeleton` stands in for the component while its content loads.

```gts
import { FluidComboBoxSkeleton } from 'carbon-components-ember/components';

<template>
  <div class="fluid-combo-box-story__container">
    <FluidComboBoxSkeleton />
  </div>
</template>
```
