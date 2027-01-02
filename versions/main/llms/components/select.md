# Select

`Select` is a native `<select>` styled as a Carbon field. Its options are the `SelectItem` it yields (`as |SelectItem|`), optionally grouped in `SelectItemGroup`s; the yielded one keeps `@value` selected as the options change. Attributes on the component, such as `name` or `required`, go to the `<select>`; `@className` styles the field's wrapper.

`@defaultValue` sets the option selected at first. Pass `@value` instead to control the selection: the select shows it, and goes back to it after a change that isn't passed back to `@value`.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/select.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/select/usage) | [Accessibility](https://www.carbondesignsystem.com/components/select/accessibility)

```js
import { Select } from 'carbon-components-ember/components';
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
| `@invalid` | `boolean` | `false` | Specify whether the control is currently invalid. |
| `@invalidText` | `string` |  | Provide the text that is displayed when the control is in an invalid state. |
| `@warn` | `boolean` | `false` | Specify whether the control is currently in warning state. |
| `@warnText` | `string` |  | Provide the text that is displayed when the control is in warning state. |
| `@helperText` | `string` |  | Provide text that is used alongside the control label for additional help. |
| `@readOnly` | `boolean` | `false` | Whether the control can be read and focused, but not changed. |
| `@labelText` | `string` | `'Select'` | The label's text, shown with the control and read by assistive technology.The field's label. |
| `@hideLabel` | `boolean` | `false` | Specify whether you want the label (`@labelText`, or a list box's `@titleText`) to be visually hidden. Assistive technology still reads it. |
| `@className` | `string` |  | Specify an optional className to be applied to the node containing the label and the select box. Attributes go to the `<select>`. |
| `@defaultValue` | `string \| number` |  | Optionally provide the default value of the `<select>` |
| `@disabled` | `boolean` | `false` | Specify whether the control is disabled |
| `@id` | `string` |  | Specify a custom `id` for the `<select>` |
| `@inline` | `boolean` | `false` | Specify whether you want the inline version of this control |
| `@noLabel` | `boolean` | `false` | Reserved for use with Pagination component. Will not render a label for the select since Pagination renders one for us. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs"` |  | Specify the size of the Select Input. |
| `@value` | `string \| number` |  | The value of the `<select>`. While it's set, the select shows it, and goes back to it after a change that isn't passed back to `@value`. |

## Blocks

- default block: The options: the yielded `SelectItem`, optionally grouped in `SelectItemGroup`s. It keeps `@value` selected as the options change.
  - yields `SelectItem` (component)
- `<:decorator>`: **Experimental:** an AI label, or any other decorator, shown in the field. Yields an `AILabel` already set up for it.
  - yields `AILabel` (component)
- `<:labelText>`: The label, in place of `@labelText`, when it's more than plain text, such as one with a required marker.
- `<:invalidText>`: The text of the invalid state, in place of `@invalidText`, when it's more than plain text, such as one with a link.
- `<:warnText>`: The text of the warning state, in place of `@warnText`, when it's more than plain text, such as one with a link.
- `<:helperText>`: The helper text, in place of `@helperText`, when it's more than plain text, such as one with a link.

## Element

`...attributes` are applied to `HTMLSelectElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

A `Select` renders a native select. Its `SelectItem`s are the options, and an empty first one leaves nothing chosen. `@defaultValue` picks another.

```gts
import { Select } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="select-story__container">

    <Select
      @labelText="Deployment region"
      @helperText="Select the region where your resources will be hosted."
      @disabled={{false}}
      @inline={{false}}
      @hideLabel={{false}}
      @invalid={{false}}
      @invalidText="Select a deployment region."
      @warn={{false}}
      @warnText="This region has limited availability."
      @readOnly={{false}}
      @size="md"
      {{on "change" onChange}}
      as |SelectItem|
    >
      <SelectItem @value="" @text="Choose a region" />
      <SelectItem @value="us-south" @text="Dallas (us-south)" />
      <SelectItem @value="us-east" @text="Washington, DC (us-east)" />
      <SelectItem @value="eu-de" @text="Frankfurt (eu-de)" />
      <SelectItem @value="au-syd" @text="Sydney (au-syd)" />
    </Select>

  </div>
</template>
```

### Inline

`@inline` places the label beside the field.

```gts
import { Select } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="select-story__container">

    <Select
      @labelText="Deployment region"
      @helperText="Select the region where your resources will be hosted."
      @disabled={{false}}
      @inline={{true}}
      @hideLabel={{false}}
      @invalid={{false}}
      @invalidText="Select a deployment region."
      @warn={{false}}
      @warnText="This region has limited availability."
      @readOnly={{false}}
      @size="md"
      {{on "change" onChange}}
      as |SelectItem|
    >
      <SelectItem @value="" @text="Choose a region" />
      <SelectItem @value="us-south" @text="Dallas (us-south)" />
      <SelectItem @value="us-east" @text="Washington, DC (us-east)" />
      <SelectItem @value="eu-de" @text="Frankfurt (eu-de)" />
      <SelectItem @value="au-syd" @text="Sydney (au-syd)" />
    </Select>

  </div>
</template>
```

### Skeleton

`SelectSkeleton` stands in for the component while its content loads.

```gts
import { SelectSkeleton } from 'carbon-components-ember/components';

<template>
  <div class="select-story__container">

    <SelectSkeleton @hideLabel={{false}} />

  </div>
</template>
```

### With Layer

The field takes its background from the layer it is on, so it stays visible inside nested layers.

```gts
import { Layer, Select } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

const Story = <template>
  <Select
    @labelText="Deployment region"
    @helperText="Select the region where your resources will be hosted."
    @disabled={{false}}
    @inline={{false}}
    @hideLabel={{false}}
    @invalid={{false}}
    @invalidText="Select a deployment region."
    @warn={{false}}
    @warnText="This region has limited availability."
    @readOnly={{false}}
    @size="md"
    {{on "change" onChange}}
    as |SelectItem|
  >
    <SelectItem @value="" @text="Choose a region" />
    <SelectItem @value="us-south" @text="Dallas (us-south)" />
    <SelectItem @value="us-east" @text="Washington, DC (us-east)" />
    <SelectItem @value="eu-de" @text="Frankfurt (eu-de)" />
    <SelectItem @value="au-syd" @text="Sydney (au-syd)" />
  </Select>
</template>;

<template>
  <div class="select-story__container">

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

An `AILabel` in the `<:decorator>` block marks the field as AI generated.

```gts
import { Select } from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="select-story__container">

    <Select
      @labelText="Deployment region"
      @helperText="Select the region where your resources will be hosted."
      @disabled={{false}}
      @inline={{false}}
      @hideLabel={{false}}
      @invalid={{false}}
      @invalidText="Select a deployment region."
      @warn={{false}}
      @warnText="This region has limited availability."
      @readOnly={{false}}
      @size="md"
      {{on "change" onChange}}
    >
      <:default as |SelectItem|>
        <SelectItem @value="" @text="Choose a region" />
        <SelectItem @value="us-south" @text="Dallas (us-south)" />
        <SelectItem @value="us-east" @text="Washington, DC (us-east)" />
        <SelectItem @value="eu-de" @text="Frankfurt (eu-de)" />
        <SelectItem @value="au-syd" @text="Sydney (au-syd)" />
      </:default>
      <:decorator as |AILabel|>
        <AILabel @align="bottom-end" as |label|>
          <ExplainedLabel @label={{label}} />
        </AILabel>
      </:decorator>
    </Select>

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
