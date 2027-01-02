# RadioButton

Radio buttons are used when there is a list of two or more options that are mutually exclusive and the user must select exactly one choice.

Render them through a `RadioButtonGroup`, which yields a `RadioButton` already wired to the group: the group owns the shared `name`, the selection (`@defaultSelected`, or `@valueSelected` to control it) and reports changes through `@onChange`. A RadioButton can also be used on its own with `@checked`/`@defaultChecked`.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/radio-button.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/radio-button/usage) | [Accessibility](https://www.carbondesignsystem.com/components/radio-button/accessibility)

```js
import { RadioButton } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@readOnly` | `boolean` | `false` | Whether the control can be read and focused, but not changed. |
| `@labelText` | `string` |  | The label's text, shown with the control and read by assistive technology. |
| `@hideLabel` | `boolean` | `false` | Specify whether you want the label (`@labelText`, or a list box's `@titleText`) to be visually hidden. Assistive technology still reads it. |
| `@invalid` | `boolean` | `false` | Specify whether the control is currently invalid. |
| `@invalidText` | `string` |  | Provide the text that is displayed when the control is in an invalid state. |
| `@warn` | `boolean` | `false` | Specify whether the control is currently in warning state. |
| `@warnText` | `string` |  | Provide the text that is displayed when the control is in warning state. |
| `@className` | `string` |  | Classes for the wrapper, as Carbon React's `className`. `class` and the other attributes go on the `<input>`. |
| `@id` | `string` |  | The `id` of the `<input>`, which its label points at. Auto-generated when omitted. |
| `@value` | `string \| number` |  | Defaults to an empty string, as in Carbon React. |
| `@name` | `string` |  | The `name` of the `<input>`. Defaults to the group's, else one shared by radio buttons of the same group. |
| `@checked` | `boolean` |  | In a group, it counts only while the group has no selection. |
| `@defaultChecked` | `boolean` |  | Whether it is checked at first, for the uncontrolled case, when `@checked` isn't set. |
| `@disabled` | `boolean` | `false` | Disables the radio button. A disabled group's fieldset disables it too. |
| `@labelPosition` | `"left" \| "right"` | `'right'` | Which side of the control the label goes on, `'left'` or `'right'`. |
| `@required` | `boolean` |  | Whether a choice is required. Defaults to the group's `@required`. |
| `@group` | `RadioButtonGroup` |  | The `RadioButtonGroup` it belongs to. The group's yielded `RadioButton` has it set. |
| `@onChange` | `(value: Value, name: string \| undefined, event: Event) => void` |  | Called when it is chosen, with its value, its name and the `change` event. In a group, the group's `@onChange` is called too. |

## Blocks

- default block: The label's content. Keep it text: put an AI label or other controls in `<:decorator>`.
- `<:decorator>`: **Experimental:** an AI label, or any other decorator, shown after the label. Yields an `AILabel` already set up for it; with `@kind="inline"`, also pass `@size="md"`.
  - yields `AILabel` (component)
- `<:invalidText>`: The text of the invalid state, in place of `@invalidText`, when it's more than plain text, such as one with a link.
- `<:warnText>`: The text of the warning state, in place of `@warnText`, when it's more than plain text, such as one with a link.

## Element

`...attributes` are applied to `HTMLInputElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`RadioButtonGroup` yields `Radio`s of which one can be selected at a time. `@defaultSelected` is the value selected at first, and `@onChange` reports the selected value.

```gts
import { RadioButtonGroup } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <RadioButtonGroup
    @legendText="Radio Button group"
    @name="radio-button-default-group"
    @defaultSelected="radio-2"
    @helperText="Helper text"
    @invalid={{false}}
    @invalidText="Invalid selection"
    @warn={{false}}
    @warnText="Please notice the warning"
    @onChange={{onChange}}
    as |Radio|
  >
    <Radio
      @labelText="Radio button label"
      @value="radio-1"
      @hideLabel={{false}}
    />
    <Radio
      @labelText="Radio button label"
      @value="radio-2"
      @hideLabel={{false}}
    />
    <Radio
      @labelText="Radio button label"
      @value="radio-3"
      @hideLabel={{false}}
    />
  </RadioButtonGroup>
</template>
```

### Vertical

`@orientation="vertical"` stacks the radio buttons. A `Radio` takes `@disabled`.

```gts
import { RadioButtonGroup } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <RadioButtonGroup
    @legendText="Group label"
    @name="radio-button-vertical-group"
    @defaultSelected="radio-1"
    @orientation="vertical"
    @onChange={{onChange}}
    as |Radio|
  >
    <Radio @labelText="Radio button label" @value="radio-1" />
    <Radio @labelText="Radio button label" @value="radio-2" />
    <Radio
      @labelText="Radio button label"
      @value="radio-3"
      @disabled={{true}}
    />
  </RadioButtonGroup>
</template>
```

### Default Checked

`@defaultChecked` on a yielded RadioButton seeds the group selection too.

```gts
import { RadioButtonGroup } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <RadioButtonGroup
    @legendText="Radio button group"
    @onChange={{onChange}}
    as |Radio|
  >
    <Radio
      @value="option-1"
      @defaultChecked={{true}}
      @labelText="Option 1 is default"
    />
    <Radio @value="option-2" @labelText="Option 2" />
  </RadioButtonGroup>
  <br />
  <RadioButtonGroup
    @legendText="Vertical group"
    @orientation="vertical"
    @onChange={{onChange}}
    as |Radio|
  >
    <Radio
      @value="option-1"
      @defaultChecked={{true}}
      @labelText="Vertical option 1 is default"
    />
    <Radio @value="option-2" @labelText="Option 2" />
  </RadioButtonGroup>
</template>
```

### Custom Heading

The `legendText` block replaces `@legendText` when the legend needs markup.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { RadioButtonGroup } from 'carbon-components-ember/components';

import type { Value } from 'carbon-components-ember/components/radio-button';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject<{ selected?: Value }>({});

const onChange = (value: Value, name: string | undefined, event: Event) => {
  state.selected = value;
  args.onChange?.(value, name, event);
};

<template>
  <RadioButtonGroup @onChange={{onChange}} @orientation="vertical">
    <:legendText>Radio button group with a
      <em>custom</em>
      heading</:legendText>
    <:default as |Radio|>
      <Radio @value="a" @labelText="Option A" />
      <Radio @value="b" @labelText="Option B" />
    </:default>
  </RadioButtonGroup>
  <p>selected: {{state.selected}}</p>
</template>
```

### Standalone

A RadioButton outside a group: `@checked` controls it and `@onChange` fires when it gets selected.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { RadioButton } from 'carbon-components-ember/components';

const state = trackedObject({ checked: false });

const onChange = () => {
  state.checked = true;
};

<template>
  <RadioButton @checked={{false}} @labelText="radio" />
  <br />
  <RadioButton @checked={{true}} @labelText="radio is checked" />
  <br />
  <RadioButton
    @checked={{state.checked}}
    @onChange={{onChange}}
    @labelText="click me"
  />
  <br />
  is checked:
  {{state.checked}}
  <br />
  <RadioButton @disabled={{true}} @labelText="disabled" />
</template>
```

### With AI Label

The group's `decorator` block yields an `AILabel` already set up for it. An individual `Radio` has its own `decorator` block.

```gts
import { RadioButtonGroup } from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

<template>
  <div class="radio-button-story__stack">
    <RadioButtonGroup
      @legendText="Group label"
      @name="radio-button-ai-label-group"
      @orientation="vertical"
      @defaultSelected="radio-1"
    >
      <:decorator as |AILabel|>
        <AILabel @align="bottom-start" as |label|>
          <ExplainedLabel @label={{label}} />
        </AILabel>
      </:decorator>
      <:default as |Radio|>
        <Radio @labelText="Radio button label" @value="radio-1" />
        <Radio @labelText="Radio button label" @value="radio-2" />
        <Radio @labelText="Radio button label" @value="radio-3" />
      </:default>
    </RadioButtonGroup>
    <RadioButtonGroup
      @legendText="Group label"
      @name="radio-button-ai-label-items"
      @orientation="vertical"
      @defaultSelected="radio-1"
      as |Radio|
    >
      <Radio @labelText="Radio button label" @value="radio-1">
        <:decorator as |AILabel|>
          <AILabel @align="bottom-start" as |label|>
            <ExplainedLabel @label={{label}} />
          </AILabel>
        </:decorator>
      </Radio>
      <Radio @labelText="Radio button label" @value="radio-2">
        <:decorator as |AILabel|>
          <AILabel @align="bottom-start" as |label|>
            <ExplainedLabel @label={{label}} />
          </AILabel>
        </:decorator>
      </Radio>
      <Radio @labelText="Radio button label" @value="radio-3" />
    </RadioButtonGroup>
    <RadioButtonGroup
      @legendText="Group label"
      @name="radio-button-ai-label-inline"
      @orientation="vertical"
      @defaultSelected="radio-1"
      as |Radio|
    >
      <Radio @labelText="Radio button label" @value="radio-1">
        <:decorator as |AILabel|>
          <AILabel @kind="inline" @size="md" @align="bottom-start" as |label|>
            <ExplainedLabel @label={{label}} />
          </AILabel>
        </:decorator>
      </Radio>
      <Radio @labelText="Radio button label" @value="radio-2">
        <:decorator as |AILabel|>
          <AILabel @kind="inline" @size="md" @align="bottom-start" as |label|>
            <ExplainedLabel @label={{label}} />
          </AILabel>
        </:decorator>
      </Radio>
      <Radio @labelText="Radio button label" @value="radio-3" />
    </RadioButtonGroup>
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

`RadioButtonSkeleton` stands in for the component while its content loads.

```gts
import { RadioButtonSkeleton } from 'carbon-components-ember/components';

<template><RadioButtonSkeleton /></template>
```
