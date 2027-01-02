# TextInput

TextInput allows the user to enter a single line of text.

Pass `@defaultValue` for an uncontrolled field, or `@value` and update it from `{{on "input"}}` to control it. Attributes go to the `<input>`, so the handler gets the `input` event and the value is `event.target.value`.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/text-input.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/text-input/usage) | [Accessibility](https://www.carbondesignsystem.com/components/text-input/accessibility)

```js
import { TextInput } from 'carbon-components-ember/components';
```

## Password Input

For a password or another secret, use `PasswordInput`, which hides what's typed and has a button that shows it. List what the value must have, such as its length and the characters allowed, in its helper text.

## Translations

With `@maxCount`, TextInput tells screen reader users how much they have left as they near the limit:

| Message id | English | `count` |
| --- | --- | --- |
| `carbon.text-input.counter.characters.remaining` | 1 character left. / 5 characters left. | What's left |
| `carbon.text-input.counter.characters.max-reached` | Maximum characters reached. | The limit |

To translate them for the whole app, use the `carbon.i18n` service, as the [README](https://github.com/IBM/carbon-components-ember/blob/main/README.md#translations) shows. `@translateWithId` does it for one TextInput. It gets the id and an object with `count` and `maxCount`: pick the plural form by `count`.

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@invalid` | `boolean` | `false` | Specify whether the control is currently invalid. |
| `@invalidText` | `string` |  | Provide the text that is displayed when the control is in an invalid state. |
| `@warn` | `boolean` | `false` | Specify whether the control is currently in warning state. |
| `@warnText` | `string` |  | Provide the text that is displayed when the control is in warning state. |
| `@helperText` | `string` |  | Provide text that is used alongside the control label for additional help. |
| `@readOnly` | `boolean` | `false` | Whether the control can be read and focused, but not changed. |
| `@labelText` | `string` |  | The label's text, shown with the control and read by assistive technology. |
| `@hideLabel` | `boolean` | `false` | Specify whether you want the label (`@labelText`, or a list box's `@titleText`) to be visually hidden. Assistive technology still reads it. |
| `@className` | `string` |  | Classes for the wrapper, as Carbon React's `className`. `class` and the other attributes go on the `<input>`. |
| `@id` | `string` |  | The `id` of the `<input>`. Defaults to a generated one. |
| `@value` | `string` |  | The value. The field goes back to it unless your `input` listener updates it. |
| `@defaultValue` | `string` |  | The initial value, when it isn't controlled by `@value`. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs"` | `'md'` | The input's height. |
| `@inline` | `boolean` | `false` | `true` to use the inline version. |
| `@disabled` | `boolean` | `false` | `true` to disable the input. |
| `@enableCounter` | `boolean` | `false` | Shows the count against `@maxCount`, and stops typing at it. |
| `@maxCount` | `number` |  | The most characters, announced as the value nears it. |
| `@light` | `boolean` |  | `true` to use the light version. |
| `@translateWithId` | `(id: TextInputTranslationId, args?: CounterTranslationArgs \| undefined) => string \| undefined` |  | Returns the text for each message: what the counter announces, or `undefined` for the app's translation (`carbon.i18n`), else Carbon's English. |

## Blocks

- `<:decorator>`: **Experimental:** an AI label, or any other decorator, shown in the field. Yields an `AILabel` already set up for it.
  - yields `AILabel` (component)
- `<:labelText>`: The label, in place of `@labelText`, when it's more than plain text, such as one with a required marker.
- `<:invalidText>`: The text of the invalid state, in place of `@invalidText`, when it's more than plain text, such as one with a link.
- `<:warnText>`: The text of the warning state, in place of `@warnText`, when it's more than plain text, such as one with a link.
- `<:helperText>`: The helper text, in place of `@helperText`, when it's more than plain text, such as one with a link.

## Element

`...attributes` are applied to `HTMLInputElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

A single-line field for free-form text. `@labelText` labels it, and `{{on "input"}}` hears what is typed.

```gts
import { TextInput } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <TextInput
    @labelText="Label"
    @maxCount={{10}}
    placeholder="Placeholder text"
    {{on "input" onInput}}
  />
</template>
```

### Inline

```gts
import { TextInput } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <TextInput
    @labelText="Label"
    @helperText="Helper text"
    @inline={{true}}
    @maxCount={{10}}
    placeholder="Placeholder text"
    {{on "input" onInput}}
  />
</template>
```

### Read Only

`@readOnly` shows the value, which can be focused and selected but not changed.

```gts
import { TextInput } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <TextInput
    @labelText="Label"
    @defaultValue="This is read only, you can't type more."
    @readOnly={{true}}
    @maxCount={{10}}
    placeholder="Placeholder text"
    {{on "input" onInput}}
  />
</template>
```

### With Layer

The field takes its background from the layer it is on, so it stays visible inside nested layers.

```gts
import { Layer, TextInput } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

const Story = <template>
  <TextInput
    @labelText="Label"
    @helperText="Optional helper text"
    @maxCount={{10}}
    placeholder="Placeholder text"
    {{on "input" onInput}}
  />
</template>;

<template>
  <div class="decorators-story__padded">
    <Story />
  </div>
  <Layer @withBackground={{true}} class="decorators-story__padded">
    <Story />
    <Layer @withBackground={{true}} class="decorators-story__next-layer">
      <Story />
    </Layer>
  </Layer>
</template>
```

### Controlled

With `@value`, the field shows exactly that value; the story keeps it in tracked state and updates it from `{{on "input"}}`.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { TextInput } from 'carbon-components-ember/components';

const args = {
  onInput: (...values: unknown[]) => console.log('onInput', ...values),
};

const state = trackedObject({ value: '' });

const onInput = (event: Event) => {
  state.value = (event.target as HTMLInputElement).value;
  args.onInput(event);
};

<template>
  <TextInput
    @labelText="Controlled"
    placeholder="Placeholder text"
    @value={{state.value}}
    {{on "input" onInput}}
  />
  <p>value: {{state.value}}</p>
</template>
```

### Small

```gts
import { TextInput } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <TextInput
    @labelText="Small"
    @size="sm"
    @maxCount={{10}}
    placeholder="Placeholder text"
    {{on "input" onInput}}
  />
</template>
```

### Large

```gts
import { TextInput } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <TextInput
    @labelText="Large"
    @size="lg"
    @maxCount={{10}}
    placeholder="Placeholder text"
    {{on "input" onInput}}
  />
</template>
```

### With Helper Text

```gts
import { TextInput } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <TextInput
    @labelText="Label"
    @helperText="Optional helper text"
    @maxCount={{10}}
    placeholder="Placeholder text"
    {{on "input" onInput}}
  />
</template>
```

### Counter

```gts
import { TextInput } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <TextInput
    @labelText="Label"
    @defaultValue="Hi"
    @enableCounter={{true}}
    @maxCount={{20}}
    placeholder="Placeholder text"
    {{on "input" onInput}}
  />
</template>
```

### Invalid

```gts
import { TextInput } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <TextInput
    @labelText="Label"
    @invalid={{true}}
    @invalidText="Error message goes here"
    @maxCount={{10}}
    placeholder="Placeholder text"
    {{on "input" onInput}}
  />
</template>
```

### Warning

```gts
import { TextInput } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <TextInput
    @labelText="Label"
    @warn={{true}}
    @warnText="Warning message goes here"
    @maxCount={{10}}
    placeholder="Placeholder text"
    {{on "input" onInput}}
  />
</template>
```

### Disabled

```gts
import { TextInput } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <TextInput
    @labelText="Label"
    @disabled={{true}}
    @maxCount={{10}}
    placeholder="Placeholder text"
    {{on "input" onInput}}
  />
</template>
```

### With AI Label

The `decorator` block yields an `AILabel` already set up for the field, which gets the AI styling.

```gts
import { TextInput } from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <TextInput
    @labelText="Label"
    placeholder="Placeholder text"
    @maxCount={{10}}
    {{on "input" onInput}}
  >
    <:decorator as |AILabel|>
      <AILabel @align="bottom-end" as |label|>
        <ExplainedLabel @label={{label}} />
      </AILabel>
    </:decorator>
  </TextInput>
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

`TextInputSkeleton` stands in for the component while its content loads. Its own page has controls for its arguments.

```gts
import { TextInputSkeleton } from 'carbon-components-ember/components';

<template><TextInputSkeleton /></template>
```
