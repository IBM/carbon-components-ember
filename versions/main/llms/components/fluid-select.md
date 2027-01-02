# Fluid Components/FluidSelect

FluidSelect is a Select in the fluid style, for fluid forms: it fills its container, and its label and any invalid or warning text sit inside the field.

It yields `SelectItem` for the options. Attributes go to the `<select>`, so `{{on "change"}}` hears each change, and the value is `event.target.value`. The `decorator` block takes an AI label.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/fluid-select.gts)

```js
import { FluidSelect } from 'carbon-components-ember/components';
```

## Default state

Carbon recommends a select that starts empty. If one option is a sensible default, start with that one instead: the first in the list, or the one people choose most.

### Empty default option

Make the first `SelectItem` an empty one, with `@value=""` and `@text=""`.

### First option default

Without an empty option, the first one is selected. Carbon's guidance is to list options in alphabetical order, so that's rarely the best default.

### Custom option default

To start with another option, set `@defaultValue` to its value.

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@disabled` | `boolean` | `false` | Specify whether the control is disabled |
| `@id` | `string` |  | Specify a custom `id` for the `<select>` |
| `@readOnly` | `boolean` | `false` | Whether the control can be read and focused, but not changed. |
| `@invalid` | `boolean` | `false` | Specify whether the control is currently invalid. |
| `@invalidText` | `string` |  | Provide the text that is displayed when the control is in an invalid state. |
| `@warn` | `boolean` | `false` | Specify whether the control is currently in warning state. |
| `@warnText` | `string` |  | Provide the text that is displayed when the control is in warning state. |
| `@labelText` | `string` | `'Select'` | The label's text, shown with the control and read by assistive technology.The field's label. |
| `@defaultValue` | `string \| number` |  | Optionally provide the default value of the `<select>` |
| `@className` | `string` |  | Classes for the wrapper, after Carbon's `cds--select--fluid`. |

## Blocks

- default block: The options: the yielded `SelectItem`, optionally grouped in `SelectItemGroup`s. It keeps `@value` selected as the options change.
  - yields `SelectItem` (component)
- `<:decorator>`: **Experimental:** an AI label, or any other decorator, shown in the field. Yields an `AILabel` already set up for it.
  - yields `AILabel` (component)

## Element

`...attributes` are applied to `HTMLSelectElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

A select that fills its container, with its label inside the field. `@labelText` labels it and the `SelectItem`s it yields are its options.

```gts
import { FluidSelect, Toggletip } from 'carbon-components-ember/components';
import Information from 'carbon-components-ember/components/icons/information';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="fluid-select-story__container">

    {{! Outside the label: interactive content is invalid in labels. }}
    <span class="fluid-select-story__toggletip">
      <Toggletip @align="top-start" as |t|>
        <t.Button @label="Show information">
          <Information />
        </t.Button>
        <t.Content>
          <p>Additional field information here.</p>
        </t.Content>
      </Toggletip>
    </span>
    <FluidSelect
      @id="select-1"
      @className="test-class"
      @disabled={{false}}
      @invalid={{false}}
      @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
      @labelText="Select an option"
      @readOnly={{false}}
      @warn={{false}}
      @warnText="Warning message that is really long can wrap to more lines but should not be excessively long."
      {{on "change" onChange}}
      as |SelectItem|
    >
      <SelectItem @value="" @text="" />
      <SelectItem @value="option-1" @text="Option 1" />
      <SelectItem @value="option-2" @text="Option 2" />
      <SelectItem @value="option-3" @text="Option 3" />
      <SelectItem @value="option-4" @text="Option 4" />
    </FluidSelect>

  </div>
</template>
```

### With AI Label

The `decorator` block yields an `AILabel` already set up for the field, which gets the AI styling.

```gts
import { FluidSelect } from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="fluid-select-story__container">

    <FluidSelect
      @id="select-1"
      @className="test-class"
      @disabled={{false}}
      @invalid={{false}}
      @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
      @labelText="Select an option"
      @readOnly={{false}}
      @warn={{false}}
      @warnText="Warning message that is really long can wrap to more lines but should not be excessively long."
      {{on "change" onChange}}
    >
      <:default as |SelectItem|>
        <SelectItem @value="" @text="" />
        <SelectItem
          @value="An example option that is really long to show what should be done to handle long text"
          @text="An example option that is really long to show what should be done to handle long text"
        />
        <SelectItem @value="Option 2" @text="Option 2" />
        <SelectItem @value="Option 3" @text="Option 3" />
        <SelectItem @value="Option 4" @text="Option 4" />
      </:default>
      <:decorator as |AILabel|>
        <AILabel @align="bottom-end" as |label|>
          <ExplainedLabel @label={{label}} />
        </AILabel>
      </:decorator>
    </FluidSelect>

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

`FluidSelectSkeleton` stands in for the component while its content loads.

```gts
import { FluidSelectSkeleton } from 'carbon-components-ember/components';

<template>
  <div class="fluid-select-story__container">
    <FluidSelectSkeleton />
  </div>
</template>
```
