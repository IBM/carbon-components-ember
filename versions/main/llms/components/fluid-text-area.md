# Fluid Components/FluidTextArea

FluidTextArea is a TextArea in the fluid style, for fluid forms: it fills its container, and its label and any invalid or warning text sit inside the field. As in Carbon React, it shows no helper text, and `@hideLabel` leaves the label visible.

Pass `@defaultValue` for an uncontrolled field, or `@value` and update it from `{{on "input"}}` to control it. Attributes go to the `<textarea>`, so `{{on "input"}}` hears each change, and the text is `event.target.value`.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/fluid-text-area.gts)

```js
import { FluidTextArea } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@disabled` | `boolean` | `false` | `true` to disable the `<textarea>`. |
| `@id` | `string` |  | The `id` of the `<textarea>`. Defaults to a generated one. |
| `@helperText` | `string` |  | Provide text that is used alongside the control label for additional help. |
| `@readOnly` | `boolean` | `false` | Whether the control can be read and focused, but not changed. |
| `@invalid` | `boolean` | `false` | Specify whether the control is currently invalid. |
| `@invalidText` | `string` |  | Provide the text that is displayed when the control is in an invalid state. |
| `@warn` | `boolean` | `false` | Specify whether the control is currently in warning state. |
| `@warnText` | `string` |  | Provide the text that is displayed when the control is in warning state. |
| `@labelText` | `string` |  | The label's text, shown with the control and read by assistive technology. |
| `@hideLabel` | `boolean` | `false` | Specify whether you want the label (`@labelText`, or a list box's `@titleText`) to be visually hidden. Assistive technology still reads it. |
| `@translateWithId` | `(id: TextAreaTranslationId, args?: CounterTranslationArgs \| undefined) => string \| undefined` |  | Returns the text for each message: what the counter says and announces, or `undefined` for the app's translation (`carbon.i18n`), else Carbon's English. |
| `@value` | `string` |  | The value. The field goes back to it unless your `input` listener updates it. |
| `@defaultValue` | `string` |  | The initial value, when it isn't controlled by `@value`. |
| `@cols` | `number` |  | The number of visible columns, as the `<textarea>`'s `cols` attribute. |
| `@enableCounter` | `boolean` | `false` | Shows the count against `@maxCount`. |
| `@light` | `boolean` |  | `true` to use the light version. |
| `@maxCount` | `number` |  | The most characters or words, announced as the value nears it. |
| `@className` | `string` |  | Classes for the wrapper, after Carbon's `cds--text-area--fluid`. |

## Element

`...attributes` are applied to `HTMLTextAreaElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

A `FluidTextArea` takes the arguments of `TextArea`. Its label, and any invalid or warning text, sit inside the field.

```gts
import { FluidTextArea } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="fluid-text-area-story__container">

    <FluidTextArea
      @className="test-class"
      @labelText="Text Area label"
      @cols={{40}}
      @disabled={{false}}
      @readOnly={{false}}
      @invalid={{false}}
      @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
      @warn={{false}}
      @warnText="This is a warning message."
      @enableCounter={{false}}
      @maxCount={{500}}
      placeholder="Placeholder text"
      rows={{4}}
      {{on "input" onInput}}
    />

  </div>
</template>
```

### Default With Layers

`FluidTextArea` inside a `Layer`, which takes the next layer's background.

```gts
import { FluidTextArea, Layer } from 'carbon-components-ember/components';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

const Story2 = <template>
  <div class="fluid-text-area-story__container">

    <FluidTextArea
      @className="test-class"
      @labelText="Text Area label"
      @cols={{40}}
      @disabled={{false}}
      @readOnly={{false}}
      @invalid={{false}}
      @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
      @warn={{false}}
      @warnText="This is a warning message."
      @enableCounter={{false}}
      @maxCount={{500}}
      placeholder="Placeholder text"
      rows={{4}}
      {{on "input" onInput}}
    />

  </div>
</template>;

<template>
  <div class="decorators-story__padded">
    <Story2 />
  </div>
  <Layer @withBackground={{true}} class="decorators-story__padded">
    <Story2 />
    <Layer @withBackground={{true}} class="decorators-story__next-layer">
      <Story2 />
    </Layer>
  </Layer>
</template>
```

### Default With Toggletip

A `Toggletip` placed beside the label. It sits outside the `<label>`, since interactive content is invalid in one.

```gts
import { FluidTextArea, Toggletip } from 'carbon-components-ember/components';
import Information from 'carbon-components-ember/components/icons/information';

const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="fluid-text-area-story__container">

    {{! Outside the label: interactive content is invalid in labels. }}
    <span class="fluid-text-area-story__toggletip">
      <Toggletip @align="top-start" as |t|>
        <t.Button @label="Show information">
          <Information />
        </t.Button>
        <t.Content>
          <p>Additional field information here.</p>
        </t.Content>
      </Toggletip>
    </span>
    <FluidTextArea
      @className="test-class"
      @cols={{40}}
      @disabled={{false}}
      @enableCounter={{false}}
      @invalid={{false}}
      @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
      @labelText="Text Area label"
      @maxCount={{500}}
      placeholder="Placeholder text"
      @readOnly={{false}}
      rows={{4}}
      @warn={{false}}
      @warnText="This is a warning message."
      {{on "input" onInput}}
    />

  </div>
</template>
```

### Skeleton

`FluidTextAreaSkeleton` stands in for the component while its content loads.

```gts
import { FluidTextAreaSkeleton } from 'carbon-components-ember/components';

<template>
  <div class="fluid-text-area-story__container">
    <FluidTextAreaSkeleton />
  </div>
</template>
```
