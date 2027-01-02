# Fluid Components/FluidNumberInput

FluidNumberInput is a NumberInput in the fluid style, for fluid forms: it fills its container and puts its label inside the field.

`@onChange` is called with the event and `{ value, direction }`, whether typing or stepping. Pass `@defaultValue` for an uncontrolled field, or `@value` with `@onChange` to control it. `@type="text"` formats and parses the value with `@locale`, as NumberInput does.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/fluid-number-input.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/NumberInput/usage) | [Accessibility](https://www.carbondesignsystem.com/components/NumberInput/accessibility)

```js
import { FluidNumberInput } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@disabled` | `boolean` | `false` | `true` to disable the input and its steppers. |
| `@id` | `string` |  | The `id` of the `<input>`. Defaults to a generated one. |
| `@label` | `string` |  | The label's text. Use `@hideLabel` to hide it visually. |
| `@iconDescription` | `string` |  | The steppers' label, used only when their translation is empty, as in Carbon React. |
| `@readOnly` | `boolean` | `false` | Whether the control can be read and focused, but not changed. |
| `@invalid` | `boolean` | `false` | Specify whether the control is currently invalid. |
| `@invalidText` | `string` |  | Provide the text that is displayed when the control is in an invalid state. |
| `@warn` | `boolean` | `false` | Specify whether the control is currently in warning state. |
| `@warnText` | `string` |  | Provide the text that is displayed when the control is in warning state. |
| `@onChange` | `(event: Event, state: NumberInputChange) => void` |  | Called on each change, as Carbon React's `onChange`: with the `input` event when typing, or the stepper's `click` event, and the new value and the direction it moved in. With `type="text"`, only on blur, after the text is parsed and formatted, and on a step. |
| `@onClick` | `(event: MouseEvent, state?: NumberInputChange \| undefined) => void` |  | Called when the input or a stepper is clicked. A stepper's click also passes the new value and the direction it moved in, as in Carbon React. |
| `@translateWithId` | `(id: NumberInputTranslationId) => string \| undefined` |  | Returns the text for each message: the steppers' labels, or `undefined` for the app's translation (`carbon.i18n`), else Carbon's English. |
| `@locale` | `string` |  | **Experimental:** a BCP 47 language tag for parsing and formatting with `type="text"`. Defaults to the app's locale (`carbon.i18n`), else `en-US`. Has no effect with `type="number"`. |
| `@value` | `string \| number` |  | The value (controlled): the field goes back to it unless `@onChange` updates it. With `type="text"`, a string is parsed with `@locale` and `@formatOptions`, and an empty one is `NaN`. |
| `@type` | `"number" \| "text"` | `'number'` | **Experimental:** `'text'` parses and formats the value with `@locale` and `@formatOptions`, and `@onChange` is called on blur and on steps, not on each keystroke. Guide input with `inputmode` and your own `pattern`: it has none by default, as formatted text wouldn't match. |
| `@allowEmpty` | `boolean` | `false` | `true` to let the field be empty, rather than invalid. `@onChange` then gets `''` when the user clears it, and `0` without this. With `type="text"`, it gets `NaN` either way. |
| `@defaultValue` | `string \| number` |  | The starting value of an uncontrolled input: 0, or `NaN` when `type="text"`. |
| `@disableWheel` | `boolean` | `false` | Stops the mouse wheel changing the value while the input has focus. |
| `@formatOptions` | `NumberFormatOptions` |  | **Experimental:** `Intl.NumberFormat` options for parsing and formatting with `type="text"`. Has no effect with `type="number"`. |
| `@max` | `number` |  | The largest value; the increment stepper stops at it, and a higher value is invalid. |
| `@min` | `number` |  | The smallest value; the decrement stepper stops at it, and a lower value is invalid. |
| `@step` | `number` | `1` | How much a stepper changes the value. |
| `@validate` | `(value: string, locale: string) => boolean \| undefined` |  | Checks the text with `type="text"`, before the other checks: `false` is invalid, and `true` or `undefined` leaves it to `@min`, `@max` and `@allowEmpty`. On blur, as in Carbon React, only `true` formats the text and calls `@onChange`. Pass `validateNumberSeparators` for the locale's separators. |
| `@className` | `string` |  | Classes for the wrapper, after Carbon's `cds--number-input--fluid`. |

## Element

`...attributes` are applied to `HTMLInputElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

A number field that fills its container, with its label inside the field. `@min`, `@max` and `@step` set the range and the steppers' increment.

```gts
import {
  FluidNumberInput,
  Toggletip,
} from 'carbon-components-ember/components';
import Information from 'carbon-components-ember/components/icons/information';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="fluid-number-input-story__container">

    {{! Outside the label: interactive content is invalid in labels. }}
    <span class="fluid-number-input-story__toggletip">
      <Toggletip @align="top-start" as |t|>
        <t.Button @label="Show information">
          <Information />
        </t.Button>
        <t.Content>
          <p>Additional field information here.</p>
        </t.Content>
      </Toggletip>
    </span>
    <FluidNumberInput
      @allowEmpty={{false}}
      @className=""
      @defaultValue={{50}}
      @disabled={{false}}
      @disableWheel={{false}}
      @iconDescription="Adjust number"
      @id="input-default"
      @invalid={{false}}
      @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
      @label="Label"
      @locale="en-US"
      @max={{100}}
      @min={{0}}
      @readOnly={{false}}
      @step={{10}}
      @type="number"
      @warn={{false}}
      @warnText="Warning message that is really long can wrap to more lines but should not be excessively long."
      @onChange={{onChange}}
      inputmode="decimal"
      placeholder="Placeholder text"
    />

  </div>
</template>
```

### Skeleton

`FluidNumberInputSkeleton` stands in for the component while its content loads.

```gts
import { FluidNumberInputSkeleton } from 'carbon-components-ember/components';

<template>
  <div class="fluid-number-input-story__container">
    <FluidNumberInputSkeleton />
  </div>
</template>
```
