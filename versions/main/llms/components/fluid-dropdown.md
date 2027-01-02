# Fluid Components/FluidDropdown

`FluidDropdown` is a `Dropdown` in the fluid style, for fluid forms: it fills its container, puts its label inside the field, and shows the invalid or warning text below it, after a divider. Like Carbon React's, it leaves out the helper text.

It takes the arguments of `Dropdown`, and `@isCondensed` for the menu's condensed height.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/fluid-dropdown.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/Dropdown/usage) | [Accessibility](https://www.carbondesignsystem.com/components/Dropdown/accessibility)

```js
import { FluidDropdown } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@disabled` | `boolean` | `false` | Specify if the control should be disabled, or not. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs"` |  | The field's height. Without it, the field follows an enclosing Layout's size. |
| `@id` | `string` |  | The list box's id, as in Carbon React. The ids of the label, the field button and the menu derive from it, or from a generated one without it. |
| `@label` (required) | `string` |  | Placeholder text shown in the field when nothing is selected. |
| `@autoAlign` | `boolean` |  | **Experimental:** position the menu with Floating UI, so it opens above the field when there's no room below, and hides when the field scrolls out of view. Without it, the `enable-v12-autoalign` flag decides. |
| `@helperText` | `string` |  | Provide text that is used alongside the control label for additional help. |
| `@readOnly` | `boolean` | `false` | Whether the control can be read and focused, but not changed. |
| `@invalid` | `boolean` | `false` | Specify whether the control is currently invalid. |
| `@invalidText` | `string` |  | Provide the text that is displayed when the control is in an invalid state. |
| `@warn` | `boolean` | `false` | Specify whether the control is currently in warning state. |
| `@warnText` | `string` |  | Provide the text that is displayed when the control is in warning state. |
| `@hideLabel` | `boolean` | `false` | Specify whether you want the label (`@labelText`, or a list box's `@titleText`) to be visually hidden. Assistive technology still reads it. |
| `@onChange` | `(data: { selectedItem: T \| null; }) => void` |  | Called whenever the selection changes, with the newly selected item. |
| `@items` (required) | `T[]` |  | The list of items to choose from. An item with `disabled: true` can't be chosen. |
| `@itemToString` | `(item: T) => string` |  | Convert an item to display text. Used for the field button's `title`, each item's title when its text is cut off and, when no item block is supplied, as the default rendering of each menu item. Defaults to reading a `label` property off the item, falling back to an empty string. |
| `@selectedItem` | `NonNullable<T>` |  | The currently selected item (controlled). Wins over internal state whenever it is defined. `null` selects none, which clears the field. |
| `@translateWithId` | `(id: ListBoxMenuIconTranslationId) => string \| undefined` |  | Returns the text for each message, or `undefined` for the app's translation (`carbon.i18n`), else Carbon's English. |
| `@direction` | `"top" \| "bottom"` | `'bottom'` | The side of the field the menu opens on. |
| `@titleText` (required) | `string` |  | The field's label, rendered above the control.The field's label, inside the field. |
| `@initialSelectedItem` | `NonNullable<T>` |  | Seeds the initially selected item for the uncontrolled case. |
| `@type` | `"default" \| "inline"` | `'default'` | `default` renders the standalone field; `inline` lays the field out next to its label (via flex layout classes) and suppresses the helper text row. The label itself is always rendered - use `@hideLabel` to visually hide it. |
| `@isCondensed` | `boolean` |  | Renders the menu's items in the condensed height. |

## Blocks

- default block: Customize how each item renders in the menu. Falls back to `itemToString(item)` when no block is supplied. The field's own text uses `itemToString` unless a `selectedItem` block renders it.
  - yields `item` (`T`)
- `<:decorator>`: **Experimental:** an AI label, or any other decorator, shown in the field. Yields an `AILabel` already set up for it.
  - yields `AILabel` (component)
- `<:selectedItem>`: Customize how the selected item renders in the closed field, as Carbon React's `renderSelectedItem`. Falls back to `itemToString(item)`; the field button's `title` always uses it.
  - yields `item` (`T`)

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

A `FluidDropdown` fills its container, with its label inside the field.

```gts
import { FluidDropdown } from 'carbon-components-ember/components';
import { itemToString, items } from '../fixtures/fluid-list-box.ts';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="fluid-dropdown-story__container">

    <FluidDropdown
      @titleText="Label"
      @label="Choose an option"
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

import { FluidDropdown } from 'carbon-components-ember/components';
import { itemToString, items } from '../fixtures/fluid-list-box.ts';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="fluid-dropdown-story__container">

    <FluidDropdown
      @titleText="Label"
      @label="Choose an option"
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
    />

  </div>
</template>
```

### With AI Label

An `AILabel` in the `<:decorator>` block marks the field as AI generated.

```gts
// As in an example above: app/fixtures/fluid-list-box.ts.

import { FluidDropdown } from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';
import { itemToString, items } from '../fixtures/fluid-list-box.ts';

const initialSelectedItem = items[2];
const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="fluid-dropdown-story__container">

    <FluidDropdown
      @titleText="Label"
      @label="Choose an option"
      @items={{items}}
      @itemToString={{itemToString}}
      @initialSelectedItem={{initialSelectedItem}}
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
    </FluidDropdown>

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

`FluidDropdownSkeleton` stands in for the component while its content loads.

```gts
import { FluidDropdownSkeleton } from 'carbon-components-ember/components';

<template>
  <div class="fluid-dropdown-story__container">
    <FluidDropdownSkeleton />
  </div>
</template>
```
