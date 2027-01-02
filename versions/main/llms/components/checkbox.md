# Checkbox

Checkboxes are used when there are multiple items to select in a list. Users can select zero, one, or any number of items.

A `CheckboxGroup` groups them under a legend (`@legendText`), with `@helperText`, or `@invalidText` and `@warnText` for `@invalid` and `@warn`. It yields a `Checkbox` already given the group's `@invalid`, `@readOnly`, `@warn` and `@disabled`; a `Checkbox` that is passed its own keeps it, except that a disabled group's fieldset disables them all. `@orientation` is `vertical` or `horizontal`.

`@onChange` receives the `change` event and `{ checked, id }`, as in Carbon React. Pass `@checked` and update it from there, or `@defaultChecked` to leave the state to the checkbox. `@helperText`, `@invalid` and `@warn` show a message under it.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/checkbox.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/checkbox/usage) | [Accessibility](https://www.carbondesignsystem.com/components/checkbox/accessibility)

```js
import { Checkbox } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@labelText` | `string` |  | The label's text, shown with the control and read by assistive technology. |
| `@hideLabel` | `boolean` | `false` | Specify whether you want the label (`@labelText`, or a list box's `@titleText`) to be visually hidden. Assistive technology still reads it. |
| `@helperText` | `string` |  | Provide text that is used alongside the control label for additional help. |
| `@readOnly` | `boolean` | `false` | Whether the control can be read and focused, but not changed. |
| `@invalid` | `boolean` | `false` | Specify whether the control is currently invalid. |
| `@invalidText` | `string` |  | Provide the text that is displayed when the control is in an invalid state. |
| `@warn` | `boolean` | `false` | Specify whether the control is currently in warning state. |
| `@warnText` | `string` |  | Provide the text that is displayed when the control is in warning state. |
| `@className` | `string` |  | Classes for the wrapper, as Carbon React's `className`. `class` and the other attributes go on the `<input>`. |
| `@checked` | `boolean` |  | Whether the checkbox is checked. It goes back to this unless `@onChange` updates it. |
| `@defaultChecked` | `boolean` |  | Specify whether the checkbox is checked when first rendered, leaving the state to it afterwards. |
| `@disabled` | `boolean` |  | Specify whether the Checkbox should be disabled |
| `@group` | `CheckboxGroup` |  | The `CheckboxGroup` it belongs to. The group's yielded `Checkbox` has it set. |
| `@id` | `string` |  | Provide an `id` to uniquely identify the Checkbox input |
| `@indeterminate` | `boolean` | `false` | Specify whether the Checkbox is in an indeterminate state |
| `@onChange` | `(event: Event & { target: HTMLInputElement; }, data: { checked: boolean; id: string; }) => void` |  | Called with the `change` event, as Carbon React's `onChange`, and the new checked state and the `<input>`'s id. A read-only checkbox doesn't call it. |
| `@title` | `string` |  | The label's tooltip. |

## Blocks

- default block: The label's content, in place of `@labelText`.
- `<:decorator>`: **Experimental:** an AI label, or any other decorator, shown after the label. Yields an `AILabel` already set up for it; with `@kind="inline"`, also pass `@size="md"`.
  - yields `AILabel` (component)
- `<:invalidText>`: The text of the invalid state, in place of `@invalidText`, when it's more than plain text, such as one with a link.
- `<:warnText>`: The text of the warning state, in place of `@warnText`, when it's more than plain text, such as one with a link.
- `<:helperText>`: The helper text, in place of `@helperText`, when it's more than plain text, such as one with a link.

## Element

`...attributes` are applied to `HTMLInputElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`CheckboxGroup` groups checkboxes in a `<fieldset>`, with `@legendText` as its `<legend>`. It yields `Checkbox` for each control.

```gts
import { CheckboxGroup } from 'carbon-components-ember/components';

import type { CheckboxSignature } from 'carbon-components-ember/components/checkbox';
import type { CheckboxGroupSignature } from 'carbon-components-ember/components/checkbox-group';

// The group stories take CheckboxGroup's args, the others Checkbox's.
type StoryArgs = CheckboxSignature['Args'] &
  Partial<CheckboxGroupSignature['Args']>;

// The legend is the group's only required argument, which the Checkbox stories don't set.
const legend = (args: StoryArgs) => args.legendText ?? '';

const args: StoryArgs = {
  labelText: 'Checkbox label',
  helperText: 'Helper text goes here',
  invalidText: 'Invalid message goes here',
  warnText: 'Warning message goes here',
  checked: false,
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
  disabled: false,
  invalid: false,
  legendText: 'Group label',
  orientation: 'vertical',
  readOnly: false,
  warn: false,
};

<template>
  <CheckboxGroup
    @legendText={{legend args}}
    @orientation="vertical"
    @disabled={{false}}
    {{! React sets aria-readonly on the fieldset, which axe rejects: pass it only when on. }}
    @helperText="Helper text goes here"
    @invalid={{false}}
    @invalidText="Invalid message goes here"
    @warn={{false}}
    @warnText="Warning message goes here"
    as |Checkbox|
  >
    <Checkbox @id="checkbox-label-1" @labelText="Checkbox label" />
    <Checkbox @id="checkbox-label-2" @labelText="Checkbox label" />
  </CheckboxGroup>
</template>
```

### Horizontal

`@orientation="horizontal"` on `CheckboxGroup` lays the checkboxes out in a row.

```gts
import { CheckboxGroup } from 'carbon-components-ember/components';

import type { CheckboxSignature } from 'carbon-components-ember/components/checkbox';
import type { CheckboxGroupSignature } from 'carbon-components-ember/components/checkbox-group';

// The group stories take CheckboxGroup's args, the others Checkbox's.
type StoryArgs = CheckboxSignature['Args'] &
  Partial<CheckboxGroupSignature['Args']>;

// The legend is the group's only required argument, which the Checkbox stories don't set.
const legend = (args: StoryArgs) => args.legendText ?? '';

const args: StoryArgs = {
  labelText: 'Checkbox label',
  helperText: 'Helper text goes here',
  invalidText: 'Invalid message goes here',
  warnText: 'Warning message goes here',
  checked: false,
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
  disabled: false,
  invalid: false,
  legendText: 'Group label',
  orientation: 'horizontal',
  readOnly: false,
  warn: false,
};

<template>
  <CheckboxGroup
    @legendText={{legend args}}
    @orientation="horizontal"
    @disabled={{false}}
    @helperText="Helper text goes here"
    @invalid={{false}}
    @invalidText="Invalid message goes here"
    @warn={{false}}
    @warnText="Warning message goes here"
    as |Checkbox|
  >
    <Checkbox @id="checkbox-label-1" @labelText="Checkbox label" />
    <Checkbox @id="checkbox-label-2" @labelText="Checkbox label" />
    <Checkbox @id="checkbox-label-3" @labelText="Checkbox label" />
  </CheckboxGroup>
</template>
```

### Single

A single `Checkbox`, with `@id` and `@labelText`. `@onChange` receives the event and the new `checked` state.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Checkbox } from 'carbon-components-ember/components';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject({ checked: false });

const onChange = (
  event: Event & { target: HTMLInputElement },
  change: { checked: boolean; id: string },
) => {
  state.checked = change.checked;
  args.onChange?.(event, change);
};

<template>
  <Checkbox
    @labelText="Checkbox label"
    @checked={{state.checked}}
    @helperText="Helper text"
    @invalidText="Invalid message goes here"
    @warnText="Warning message goes here"
    @onChange={{onChange}}
  />
</template>
```

### Indeterminate

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Checkbox } from 'carbon-components-ember/components';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject({ checked: false });

const onChange = (
  event: Event & { target: HTMLInputElement },
  change: { checked: boolean; id: string },
) => {
  state.checked = change.checked;
  args.onChange?.(event, change);
};

<template>
  <Checkbox
    @labelText="Checkbox label"
    @checked={{state.checked}}
    @indeterminate={{true}}
    @helperText="Helper text"
    @invalidText="Invalid message goes here"
    @warnText="Warning message goes here"
    @onChange={{onChange}}
  />
</template>
```

### Disabled

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Checkbox } from 'carbon-components-ember/components';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject({ checked: true });

const onChange = (
  event: Event & { target: HTMLInputElement },
  change: { checked: boolean; id: string },
) => {
  state.checked = change.checked;
  args.onChange?.(event, change);
};

<template>
  <Checkbox
    @labelText="disabled"
    @checked={{state.checked}}
    @disabled={{true}}
    @helperText="Helper text"
    @invalidText="Invalid message goes here"
    @warnText="Warning message goes here"
    @onChange={{onChange}}
  />
</template>
```

### Disabled Unchecked

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Checkbox } from 'carbon-components-ember/components';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject({ checked: false });

const onChange = (
  event: Event & { target: HTMLInputElement },
  change: { checked: boolean; id: string },
) => {
  state.checked = change.checked;
  args.onChange?.(event, change);
};

<template>
  <Checkbox
    @labelText="disabled and not checked"
    @checked={{state.checked}}
    @disabled={{true}}
    @helperText="Helper text"
    @invalidText="Invalid message goes here"
    @warnText="Warning message goes here"
    @onChange={{onChange}}
  />
</template>
```

### Label In Block

Instead of `@labelText`, the label can be passed as the block, which allows markup.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Checkbox } from 'carbon-components-ember/components';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject({ checked: false });

const onChange = (
  event: Event & { target: HTMLInputElement },
  change: { checked: boolean; id: string },
) => {
  state.checked = change.checked;
  args.onChange?.(event, change);
};

<template>
  <Checkbox @checked={{state.checked}} @onChange={{onChange}}>
    Label in
    <strong>block</strong>
  </Checkbox>
  <p>checked: {{state.checked}}</p>
</template>
```

### With AI Label

The `decorator` block of `CheckboxGroup` yields `AILabel`, which marks the group as AI-generated.

```gts
import { CheckboxGroup } from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

import type { CheckboxSignature } from 'carbon-components-ember/components/checkbox';
import type { CheckboxGroupSignature } from 'carbon-components-ember/components/checkbox-group';

// The group stories take CheckboxGroup's args, the others Checkbox's.
type StoryArgs = CheckboxSignature['Args'] &
  Partial<CheckboxGroupSignature['Args']>;

// The legend is the group's only required argument, which the Checkbox stories don't set.
const legend = (args: StoryArgs) => args.legendText ?? '';

const args: StoryArgs = {
  labelText: 'Checkbox label',
  helperText: '',
  invalidText: 'Invalid message goes here',
  warnText: 'Warning message goes here',
  checked: false,
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
  disabled: false,
  invalid: false,
  legendText: 'Group Label',
  orientation: 'vertical',
  readOnly: false,
  warn: false,
};

<template>
  <div class="checkbox-story__stack">
    <CheckboxGroup
      @legendText={{legend args}}
      @orientation="vertical"
      @disabled={{false}}
      @helperText=""
      @invalid={{false}}
      @invalidText="Invalid message goes here"
      @warn={{false}}
      @warnText="Warning message goes here"
    >
      <:decorator as |AILabel|>
        <AILabel @align="bottom-start" as |label|>
          <ExplainedLabel @label={{label}} />
        </AILabel>
      </:decorator>
      <:default as |Checkbox|>
        <Checkbox @id="checkbox-label-1" @labelText="Checkbox label" />
        <Checkbox @id="checkbox-label-2" @labelText="Checkbox label" />
        <Checkbox @id="checkbox-label-3" @labelText="Checkbox label" />
      </:default>
    </CheckboxGroup>
    <CheckboxGroup
      @legendText={{legend args}}
      @orientation="vertical"
      @disabled={{false}}
      @helperText=""
      @invalid={{false}}
      @invalidText="Invalid message goes here"
      @warn={{false}}
      @warnText="Warning message goes here"
      as |Checkbox|
    >
      <Checkbox @id="checkbox-label-4" @labelText="Checkbox label">
        <:decorator as |AILabel|>
          <AILabel @align="bottom-start" as |label|>
            <ExplainedLabel @label={{label}} />
          </AILabel>
        </:decorator>
      </Checkbox>
      <Checkbox @id="checkbox-label-5" @labelText="Checkbox label">
        <:decorator as |AILabel|>
          <AILabel @align="bottom-start" as |label|>
            <ExplainedLabel @label={{label}} />
          </AILabel>
        </:decorator>
      </Checkbox>
      <Checkbox @id="checkbox-label-6" @labelText="Checkbox label" />
    </CheckboxGroup>
    <CheckboxGroup
      @legendText={{legend args}}
      @orientation="vertical"
      @disabled={{false}}
      @helperText=""
      @invalid={{false}}
      @invalidText="Invalid message goes here"
      @warn={{false}}
      @warnText="Warning message goes here"
      as |Checkbox|
    >
      <Checkbox @id="checkbox-label-7" @labelText="Checkbox label">
        <:decorator as |AILabel|>
          <AILabel @kind="inline" @size="md" @align="bottom-start" as |label|>
            <ExplainedLabel @label={{label}} />
          </AILabel>
        </:decorator>
      </Checkbox>
      <Checkbox @id="checkbox-label-8" @labelText="Checkbox label">
        <:decorator as |AILabel|>
          <AILabel @kind="inline" @size="md" @align="bottom-start" as |label|>
            <ExplainedLabel @label={{label}} />
          </AILabel>
        </:decorator>
      </Checkbox>
      <Checkbox @id="checkbox-label-9" @labelText="Checkbox label" />
    </CheckboxGroup>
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

`CheckboxSkeleton` stands in for the component while its content loads.

```gts
import { CheckboxSkeleton } from 'carbon-components-ember/components';

<template><CheckboxSkeleton /></template>
```
