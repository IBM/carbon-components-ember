# TextArea

TextArea allows the user to enter multiple lines of text.

Pass `@defaultValue` for an uncontrolled field, or `@value` and update it from `{{on "input"}}` to control it. Attributes go to the `<textarea>`, so the handler gets the `input` event and the value is `event.target.value`.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/text-area.gts) | [Usage guidelines](https://carbondesignsystem.com/components/text-input/usage/#text-area) | [Accessibility](https://www.carbondesignsystem.com/components/text-input/accessibility)

```js
import { TextArea } from 'carbon-components-ember/components';
```

## Translations

With `@maxCount`, TextArea tells screen reader users how much they have left as they near the limit, and with `@enableCounter` too, the limit describes the field. `@counterMode` picks the messages about characters or about words:

| Message id | English | `count` |
| --- | --- | --- |
| `carbon.text-area.counter.characters.remaining` | 1 character left. / 5 characters left. | What's left |
| `carbon.text-area.counter.characters.max-reached` | Maximum characters reached. | The limit |
| `carbon.text-area.counter.characters.limit` | Character limit 500 | The limit |
| `carbon.text-area.counter.words.remaining` | 1 word left. / 5 words left. | What's left |
| `carbon.text-area.counter.words.max-reached` | Maximum words reached. | The limit |
| `carbon.text-area.counter.words.limit` | Word limit 500 | The limit |

To translate them for the whole app, use the `carbon.i18n` service, as the [README](https://github.com/IBM/carbon-components-ember/blob/main/README.md#translations) shows. `@translateWithId` does it for one TextArea. It gets the id and an object with `count` and `maxCount`: pick the plural form by `count`.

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
| `@className` | `string` |  | Classes for the wrapper, as Carbon React's `className`. `class` and the other attributes go on the `<textarea>`. |
| `@id` | `string` |  | The `id` of the `<textarea>`. Defaults to a generated one. |
| `@value` | `string` |  | The value. The field goes back to it unless your `input` listener updates it. |
| `@defaultValue` | `string` |  | The initial value, when it isn't controlled by `@value`. |
| `@cols` | `number` |  | The number of visible columns, as the `<textarea>`'s `cols` attribute. |
| `@disabled` | `boolean` | `false` | `true` to disable the `<textarea>`. |
| `@enableCounter` | `boolean` | `false` | Shows the count against `@maxCount`. |
| `@maxCount` | `number` |  | The most characters or words, announced as the value nears it. |
| `@counterMode` | `"character" \| "word"` | `'character'` | What the counter counts against `@maxCount`: `'character'` or `'word'`, a run of letters. Typing stops at the limit, and a paste is cut to it, or with `'word'` and `@value`, ignored. |
| `@light` | `boolean` |  | `true` to use the light version. |
| `@translateWithId` | `(id: TextAreaTranslationId, args?: CounterTranslationArgs \| undefined) => string \| undefined` |  | Returns the text for each message: what the counter says and announces, or `undefined` for the app's translation (`carbon.i18n`), else Carbon's English. |

## Blocks

- `<:decorator>`: **Experimental:** an AI label, or any other decorator, shown in the field. Yields an `AILabel` already set up for it.
  - yields `AILabel` (component)
- `<:labelText>`: The label, in place of `@labelText`, when it's more than plain text, such as one with a required marker.
- `<:invalidText>`: The text of the invalid state, in place of `@invalidText`, when it's more than plain text, such as one with a link.
- `<:warnText>`: The text of the warning state, in place of `@warnText`, when it's more than plain text, such as one with a link.
- `<:helperText>`: The helper text, in place of `@helperText`, when it's more than plain text, such as one with a link.

## Element

`...attributes` are applied to `HTMLTextAreaElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

A multi-line field for free-form text. `@labelText` labels it, `{{on "input"}}` hears what is typed, and `@enableCounter` shows how many characters of `@maxCount` are used.

```gts
import { TextArea } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <TextArea
    @labelText="Text Area label"
    @helperText="TextArea helper text"
    @enableCounter={{true}}
    @maxCount={{500}}
    placeholder="Placeholder text"
    rows={{4}}
    {{on "input" onInput}}
  />
</template>
```

### With Layer

```gts
import { Layer, TextArea } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

const Story = <template>
  <TextArea
    @labelText="Text Area label"
    @helperText="Optional helper text"
    @maxCount={{500}}
    placeholder="Placeholder text"
    rows={{4}}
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

### With AI Label

**Experimental**: the `<:decorator>` block yields an `AILabel` already sized for the field.

```gts
import { TextArea } from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

<template>
  <TextArea
    @labelText="With an AI label"
    @helperText="Optional helper text"
    @maxCount={{500}}
  >
    <:decorator as |AILabel|>
      <AILabel @align="bottom-end" as |label|>
        <ExplainedLabel @label={{label}} />
      </AILabel>
    </:decorator>
  </TextArea>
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

`TextAreaSkeleton` stands in for the field while its content loads.

```gts
import { TextAreaSkeleton } from 'carbon-components-ember/components';

<template><TextAreaSkeleton /></template>
```

### Controlled

With `@value`, the field shows exactly that value; the story keeps it in tracked state and updates it from `{{on "input"}}`.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { TextArea } from 'carbon-components-ember/components';

const args = {
  onInput: (...values: unknown[]) => console.log('onInput', ...values),
};

const state = trackedObject({ value: '' });

const onInput = (event: Event) => {
  state.value = (event.target as HTMLTextAreaElement).value;
  args.onInput(event);
};

<template>
  <TextArea
    @labelText="Controlled"
    @helperText="TextArea helper text"
    rows={{4}}
    @value={{state.value}}
    {{on "input" onInput}}
  />
  <p>value: {{state.value}}</p>
</template>
```

### Word Counter

```gts
import { TextArea } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <TextArea
    @labelText="With a word counter"
    @helperText="Up to 20 words"
    @enableCounter={{true}}
    @maxCount={{20}}
    @counterMode="word"
    placeholder="Placeholder text"
    rows={{4}}
    {{on "input" onInput}}
  />
</template>
```

### Invalid

```gts
import { TextArea } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <TextArea
    @labelText="Invalid"
    @helperText="TextArea helper text"
    @invalid={{true}}
    @invalidText="A valid value is required"
    @maxCount={{500}}
    placeholder="Placeholder text"
    rows={{4}}
    {{on "input" onInput}}
  />
</template>
```

### Warning

```gts
import { TextArea } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <TextArea
    @labelText="Warning"
    @helperText="TextArea helper text"
    @warn={{true}}
    @warnText="This value may cause issues"
    @maxCount={{500}}
    placeholder="Placeholder text"
    rows={{4}}
    {{on "input" onInput}}
  />
</template>
```

### Disabled

```gts
import { TextArea } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <TextArea
    @labelText="Disabled"
    @helperText="TextArea helper text"
    @value="Can't touch this"
    @disabled={{true}}
    @maxCount={{500}}
    placeholder="Placeholder text"
    rows={{4}}
    {{on "input" onInput}}
  />
</template>
```

### Read Only

```gts
import { TextArea } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <TextArea
    @labelText="Read-only"
    @helperText="TextArea helper text"
    @value="Read-only value"
    @readOnly={{true}}
    @maxCount={{500}}
    placeholder="Placeholder text"
    rows={{4}}
    {{on "input" onInput}}
  />
</template>
```

### Fixed Size

```gts
import { TextArea } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <TextArea
    @labelText="Fixed size"
    @helperText="Not resizable"
    @cols={{50}}
    @maxCount={{500}}
    placeholder="Placeholder text"
    rows={{6}}
    {{on "input" onInput}}
  />
</template>
```
