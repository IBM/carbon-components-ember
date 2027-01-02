# Dropdown

`Dropdown` is a single-select field that opens a listbox of items on click. Like Carbon React's, it's built on the ListBox parts: the menu is a plain descendant of the field, positioned with Carbon's own CSS or, with `@autoAlign` or the `enable-v12-dynamic-floating-styles` flag, with Floating UI, and focus stays on the field while the arrow keys move the highlight.

Items can be any value: `@itemToString` turns one into its label (by default, a string or number item itself, or an object's string `label`), or a block can render each item, and a `<:selectedItem>` block the selection in the closed field. An item with `disabled: true` can't be chosen.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/dropdown.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/dropdown/usage) | [Accessibility](https://www.carbondesignsystem.com/components/dropdown/accessibility)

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

### Default

A `Dropdown` presents `@items` to choose one from. `@titleText` is its label, `@label` the text before a choice, and `@onChange` gets the selected item.

```gts
import { Dropdown } from 'carbon-components-ember/components';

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

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="dropdown-story__container">

    <Dropdown
      @titleText="Label"
      @label="Choose an option"
      @items={{items}}
      @itemToString={{itemToString}}
      @helperText="Helper text"
      @onChange={{onChange}}
    />

  </div>
</template>
```

### Experimental Auto Align

**Experimental:** with `@autoAlign`, Floating UI positions the menu: it opens on the other side of the field when there is no room on its own, is no taller than the room it has, and hides when the field scrolls out of view. Scroll the field towards the top of the viewport and open it.

```gts
// As in an example above: items.

import { Dropdown } from 'carbon-components-ember/components';

interface Item {
  text: string;
  disabled?: boolean;
}

const itemToString = (item: Item) => item.text;

const initialSelectedItem = items[1];
const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="dropdown-story__container">

    <div class="dropdown-story__spacer-above"></div>

    <Dropdown
      @titleText="Label"
      @label="Option 1"
      @items={{items}}
      @itemToString={{itemToString}}
      @initialSelectedItem={{initialSelectedItem}}
      @helperText="Helper text"
      @direction="top"
      @autoAlign={{true}}
      @onChange={{onChange}}
    />

    <div class="dropdown-story__spacer-below"></div>

  </div>
</template>
```

### Inline

`@type="inline"` places the `Dropdown` inline with other content, its label beside the field.

```gts
// As in an example above: items.

import { Dropdown } from 'carbon-components-ember/components';

interface Item {
  text: string;
  disabled?: boolean;
}

const itemToString = (item: Item) => item.text;

const initialSelectedItem = items[1];
const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="dropdown-story__container">

    <Dropdown
      @titleText="Label"
      @label="Option 1"
      @items={{items}}
      @itemToString={{itemToString}}
      @initialSelectedItem={{initialSelectedItem}}
      @helperText=""
      @type="inline"
      @onChange={{onChange}}
    />

  </div>
</template>
```

### Inline With Layer

The field takes its background from the layer it is on, so it stays visible inside nested layers.

```gts
// As in an example above: items.

import { Dropdown, Layer } from 'carbon-components-ember/components';

interface Item {
  text: string;
  disabled?: boolean;
}

const itemToString = (item: Item) => item.text;

const initialSelectedItem = items[1];
const onChange = (...values: unknown[]) => console.log('onChange', ...values);

const Story = <template>
  <Dropdown
    @titleText="Label"
    @label="Option 1"
    @items={{items}}
    @itemToString={{itemToString}}
    @initialSelectedItem={{initialSelectedItem}}
    @helperText=""
    @type="inline"
    @onChange={{onChange}}
  />
</template>;

<template>
  <div class="dropdown-story__container">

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

Pass `@selectedItem` to control the selection yourself; pair it with `@onChange` to react to the user picking a new item. `@initialSelectedItem` seeds the selection for the uncontrolled case instead.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Dropdown } from 'carbon-components-ember/components';

interface Item {
  text: string;
  disabled?: boolean;
}

const itemToString = (item: Item) => item.text;

const args = {
  items: [{ text: 'Option 1' }, { text: 'Option 2' }, { text: 'Option 3' }],
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject<{ selected: Item | null }>({
  selected: args.items[1] ?? null,
});

const onChange = (data: { selectedItem: Item | null }) => {
  state.selected = data.selectedItem;
  args.onChange?.(data);
};

<template>
  <div class="dropdown-story__container">

    <Dropdown
      @titleText="Label"
      @label="Choose an option"
      @items={{args.items}}
      @itemToString={{itemToString}}
      @selectedItem={{state.selected}}
      @onChange={{onChange}}
    />
    <p class="dropdown-story__selected">Selected: {{state.selected.text}}</p>

  </div>
</template>
```

### Initial Selected Item

```gts
// As in an example above: items.

import { Dropdown } from 'carbon-components-ember/components';

interface Item {
  text: string;
  disabled?: boolean;
}

const itemToString = (item: Item) => item.text;

const initialSelectedItem = items[1];
const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="dropdown-story__container">

    <Dropdown
      @titleText="Label"
      @label="Choose an option"
      @items={{items}}
      @itemToString={{itemToString}}
      @initialSelectedItem={{initialSelectedItem}}
      @helperText="Helper text"
      @onChange={{onChange}}
    />

  </div>
</template>
```

### Invalid

```gts
// As in an example above: items.

import { Dropdown } from 'carbon-components-ember/components';

interface Item {
  text: string;
  disabled?: boolean;
}

const itemToString = (item: Item) => item.text;

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="dropdown-story__container">

    <Dropdown
      @titleText="Label"
      @label="Choose an option"
      @items={{items}}
      @itemToString={{itemToString}}
      @helperText="Helper text"
      @invalid={{true}}
      @invalidText="This field requires a selection"
      @onChange={{onChange}}
    />

  </div>
</template>
```

### Warning

```gts
// As in an example above: items.

import { Dropdown } from 'carbon-components-ember/components';

interface Item {
  text: string;
  disabled?: boolean;
}

const itemToString = (item: Item) => item.text;

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="dropdown-story__container">

    <Dropdown
      @titleText="Label"
      @label="Choose an option"
      @items={{items}}
      @itemToString={{itemToString}}
      @helperText="Helper text"
      @warn={{true}}
      @warnText="This selection may need review"
      @onChange={{onChange}}
    />

  </div>
</template>
```

### Disabled

```gts
// As in an example above: items.

import { Dropdown } from 'carbon-components-ember/components';

interface Item {
  text: string;
  disabled?: boolean;
}

const itemToString = (item: Item) => item.text;

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="dropdown-story__container">

    <Dropdown
      @titleText="Label"
      @label="Choose an option"
      @items={{items}}
      @itemToString={{itemToString}}
      @helperText="Helper text"
      @disabled={{true}}
      @onChange={{onChange}}
    />

  </div>
</template>
```

### With AI Label

An `AILabel` in the `<:decorator>` block marks the field as AI generated.

```gts
// As in an example above: items.

import { Dropdown } from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

interface Item {
  text: string;
  disabled?: boolean;
}

const itemToString = (item: Item) => item.text;

const initialSelectedItem = items[1];
const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="dropdown-story__container">

    <Dropdown
      @titleText="Label"
      @label="Choose an option"
      @items={{items}}
      @itemToString={{itemToString}}
      @initialSelectedItem={{initialSelectedItem}}
      @onChange={{onChange}}
    >
      <:decorator as |AILabel|>
        <AILabel @align="bottom-end" as |label|>
          <ExplainedLabel @label={{label}} />
        </AILabel>
      </:decorator>
    </Dropdown>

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

### With Layer

The field takes its background from the layer it is on, so it stays visible inside nested layers.

```gts
// As in an example above: items.

import { Dropdown, Layer } from 'carbon-components-ember/components';

interface Item {
  text: string;
  disabled?: boolean;
}

const itemToString = (item: Item) => item.text;

const initialSelectedItem = items[1];
const onChange = (...values: unknown[]) => console.log('onChange', ...values);

const Story = <template>
  <Dropdown
    @titleText="Label"
    @label="Choose an option"
    @items={{items}}
    @itemToString={{itemToString}}
    @initialSelectedItem={{initialSelectedItem}}
    @helperText="Helper text"
    @onChange={{onChange}}
  />
</template>;

<template>
  <div class="dropdown-story__container">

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

### Skeleton

`DropdownSkeleton` stands in for the component while its content loads. Its own page has controls for its arguments.

```gts
import { DropdownSkeleton } from 'carbon-components-ember/components';

<template>
  <div class="dropdown-story__container">

    <div class="dropdown-story__skeleton">
      <DropdownSkeleton />
    </div>

  </div>
</template>
```
