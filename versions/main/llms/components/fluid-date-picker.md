# Fluid Components/FluidDatePicker

FluidDatePicker is a DatePicker in the fluid style, for fluid forms: the field fills its container and the invalid or warning text sits inside it. It takes the arguments of `DatePicker` plus `@invalid`, `@invalidText`, `@warn` and `@warnText`, and yields `FluidDatePickerInput`, already set up for it, to render the field(s) - one for `simple` and `single`, two (start, then end) for `range`.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/fluid-date-picker.gts)

```js
import { FluidDatePicker } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@readOnly` | `boolean` | `false` | Whether the field(s) are read-only. A read-only picker has no calendar and cannot be typed into. |
| `@invalid` | `boolean` |  | Whether the inputs are invalid. It wins over an input's own `@invalid`. |
| `@warn` | `boolean` |  | Whether the inputs show a warning. It wins over an input's own `@warn`, and an invalid input doesn't show it. |
| `@onChange` | `(selectedDates: Date[], dateStr: string, instance: Instance) => void` |  | Called whenever the selection changes. |
| `@datePickerType` | `"single" \| "simple" \| "range"` | `'simple'` | `simple` renders a plain text field with no calendar. `single` and `range` render a calendar dropdown (backed by flatpickr), for one date or two (start/end) respectively. |
| `@allowInput` | `boolean` | `true` | Flatpickr prop passthrough: whether the field(s) can be edited by typing directly, in addition to picking from the calendar. As in Carbon React, `false` doesn't make them read-only: `@readOnly` does. |
| `@appendTo` | `HTMLElement` |  | The element the calendar is appended to. By default it's `document.body`, as in Carbon React, so no `overflow: hidden` ancestor clips it, or the Modal or open popover the picker is in. |
| `@closeOnSelect` | `boolean` | `true` | Whether the calendar dropdown closes as soon as a date is picked. |
| `@dateFormat` | `string` | `'m/d/Y'` | A flatpickr format string controlling how dates are displayed and parsed. |
| `@locale` | `key \| (Partial<CustomLocale> & { locale?: key \| undefined; })` |  | The calendar's language: its month and weekday names, and whether the month comes before the year. Defaults to the app's locale (`carbon.i18n`) where flatpickr has it, else `'en'`. |
| `@maxDate` | `string \| number \| Date` |  | The maximum selectable date. |
| `@minDate` | `string \| number \| Date` |  | The minimum selectable date. |
| `@nextMonthAriaLabel` | `string` | `'Next month'` | The calendar's next month button's label. |
| `@onClose` | `(selectedDates: Date[], dateStr: string, instance: Instance) => void` |  | Called when the calendar dropdown closes. |
| `@onOpen` | `(selectedDates: Date[], dateStr: string, instance: Instance) => void` |  | Called when the calendar dropdown opens. |
| `@prevMonthAriaLabel` | `string` | `'Previous month'` | The calendar's previous month button's label. |
| `@short` | `boolean` | `false` | Renders the compact/short variant. |
| `@value` | `DateOption \| DateOption[]` |  | The date (or, for `range`, the `[start, end]` dates) to seed the field(s) with. Controlled: later changes to `@value` are re-synced onto the field(s) (via the live flatpickr instance for `single`/`range`, or written directly to the input for `simple`) - see `syncValue`. Accepts anything flatpickr's own `defaultDate`/`setDate` accept (a `Date`, a date string, a timestamp, or - for `range` - an array of two). |
| `@invalidText` | `string` |  | The text shown when the control is invalid, on the fields it yields. |
| `@warnText` | `string` |  | The text shown when the control is in warning state, on the fields it yields. |

## Blocks

- default block: Yields `FluidDatePickerInput`, pre-bound to this picker's `@datePickerType`. As in Carbon React, the picker's `@invalid`, `@warn` and `@readOnly` win over the input's; its texts fill in for the input's. Render one for `simple`/`single`, two (start, then end) for `range`.
  - yields `FluidDatePickerInput` (component)

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Simple

`@datePickerType="simple"` is a text input for a date, with no calendar.

```gts
import style from 'ember-style-modifier';
import { FluidDatePicker, Toggletip } from 'carbon-components-ember/components';
import Information from 'carbon-components-ember/components/icons/information';

import type { FluidDatePickerSignature } from 'carbon-components-ember/components/fluid-date-picker';
import type { FluidDatePickerInputSignature } from 'carbon-components-ember/components/fluid-date-picker-input';

type InputArgs = FluidDatePickerInputSignature['Args'];

// The input args are story-only: they go to the inputs the picker yields.
type StoryArgs = FluidDatePickerSignature['Args'] &
  Pick<InputArgs, 'labelText' | 'size' | 'disabled' | 'helperText'> & {
    defaultWidth: number;
    /** Story-only: the `<input>`'s `placeholder` attribute. */
    placeholder?: string;
  };

const widthStyle = (width: number) => ({ 'inline-size': `${width}px` });

// A single date's input doesn't fill the picker by itself.
const inputStyle = (args: StoryArgs) =>
  args.datePickerType === 'single' ? widthStyle(args.defaultWidth) : {};

const isRange = (type: string | undefined) => type === 'range';

const args: StoryArgs = {
  datePickerType: 'simple',
  allowInput: true,
  closeOnSelect: true,
  dateFormat: 'm/d/Y',
  labelText: 'Label',
  placeholder: 'mm/dd/yyyy',
  helperText: '',
  invalidText:
    'Error message that is really long can wrap to more lines but should not be excessively long.',
  warnText:
    'Warning message that is really long can wrap to more lines but should not be excessively long.',
  defaultWidth: 288,
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};
const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="fluid-date-picker-story" {{style (widthStyle 288)}}>
    {{! Interactive content is invalid in a label, so the toggletip sits next to it. }}
    <span class="fluid-date-picker-story__toggletip">
      <Toggletip @align="top-start" as |t|>
        <t.Button @label="Show information">
          <Information />
        </t.Button>
        <t.Content>
          <p>Additional field information here.</p>
        </t.Content>
      </Toggletip>
    </span>
    <FluidDatePicker
      @datePickerType="simple"
      @allowInput={{true}}
      @closeOnSelect={{true}}
      @dateFormat="m/d/Y"
      @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
      @warnText="Warning message that is really long can wrap to more lines but should not be excessively long."
      @onChange={{onChange}}
      as |Input|
    >
      <Input
        @labelText="Label"
        placeholder="mm/dd/yyyy"
        @helperText=""
        {{style (inputStyle args)}}
      />
      {{#if (isRange "simple")}}
        <Input @labelText="End date" placeholder="mm/dd/yyyy" @helperText="" />
      {{/if}}
    </FluidDatePicker>

  </div>
</template>
```

### Single

`@datePickerType="single"` adds a calendar, opened from the input, to pick one date.

```gts
import style from 'ember-style-modifier';
import { FluidDatePicker, Toggletip } from 'carbon-components-ember/components';
import Information from 'carbon-components-ember/components/icons/information';

import type { FluidDatePickerSignature } from 'carbon-components-ember/components/fluid-date-picker';
import type { FluidDatePickerInputSignature } from 'carbon-components-ember/components/fluid-date-picker-input';

type InputArgs = FluidDatePickerInputSignature['Args'];

// The input args are story-only: they go to the inputs the picker yields.
type StoryArgs = FluidDatePickerSignature['Args'] &
  Pick<InputArgs, 'labelText' | 'size' | 'disabled' | 'helperText'> & {
    defaultWidth: number;
    /** Story-only: the `<input>`'s `placeholder` attribute. */
    placeholder?: string;
  };

const widthStyle = (width: number) => ({ 'inline-size': `${width}px` });

// A single date's input doesn't fill the picker by itself.
const inputStyle = (args: StoryArgs) =>
  args.datePickerType === 'single' ? widthStyle(args.defaultWidth) : {};

const isRange = (type: string | undefined) => type === 'range';

const args: StoryArgs = {
  datePickerType: 'single',
  allowInput: true,
  closeOnSelect: true,
  dateFormat: 'm/d/Y',
  labelText: 'Label',
  placeholder: 'mm/dd/yyyy',
  helperText: '',
  invalidText:
    'Error message that is really long can wrap to more lines but should not be excessively long.',
  warnText:
    'Warning message that is really long can wrap to more lines but should not be excessively long.',
  defaultWidth: 288,
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};
const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="fluid-date-picker-story" {{style (widthStyle 288)}}>
    {{! Interactive content is invalid in a label, so the toggletip sits next to it. }}
    <span class="fluid-date-picker-story__toggletip">
      <Toggletip @align="top-start" as |t|>
        <t.Button @label="Show information">
          <Information />
        </t.Button>
        <t.Content>
          <p>Additional field information here.</p>
        </t.Content>
      </Toggletip>
    </span>
    <FluidDatePicker
      @datePickerType="single"
      @allowInput={{true}}
      @closeOnSelect={{true}}
      @dateFormat="m/d/Y"
      @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
      @warnText="Warning message that is really long can wrap to more lines but should not be excessively long."
      @onChange={{onChange}}
      as |Input|
    >
      <Input
        @labelText="Label"
        placeholder="mm/dd/yyyy"
        @helperText=""
        {{style (inputStyle args)}}
      />
      {{#if (isRange "single")}}
        <Input @labelText="End date" placeholder="mm/dd/yyyy" @helperText="" />
      {{/if}}
    </FluidDatePicker>

  </div>
</template>
```

### Range With Calendar

`@datePickerType="range"` has two inputs, for the start and end of a range, and one calendar to pick both.

```gts
import style from 'ember-style-modifier';
import { FluidDatePicker, Toggletip } from 'carbon-components-ember/components';
import Information from 'carbon-components-ember/components/icons/information';

import type { FluidDatePickerSignature } from 'carbon-components-ember/components/fluid-date-picker';
import type { FluidDatePickerInputSignature } from 'carbon-components-ember/components/fluid-date-picker-input';

type InputArgs = FluidDatePickerInputSignature['Args'];

// The input args are story-only: they go to the inputs the picker yields.
type StoryArgs = FluidDatePickerSignature['Args'] &
  Pick<InputArgs, 'labelText' | 'size' | 'disabled' | 'helperText'> & {
    defaultWidth: number;
    /** Story-only: the `<input>`'s `placeholder` attribute. */
    placeholder?: string;
  };

const widthStyle = (width: number) => ({ 'inline-size': `${width}px` });

// A single date's input doesn't fill the picker by itself.
const inputStyle = (args: StoryArgs) =>
  args.datePickerType === 'single' ? widthStyle(args.defaultWidth) : {};

const isRange = (type: string | undefined) => type === 'range';

const args: StoryArgs = {
  datePickerType: 'range',
  allowInput: true,
  closeOnSelect: true,
  dateFormat: 'm/d/Y',
  labelText: 'Label',
  placeholder: 'mm/dd/yyyy',
  helperText: '',
  invalidText:
    'Error message that is really long can wrap to more lines but should not be excessively long.',
  warnText:
    'Warning message that is really long can wrap to more lines but should not be excessively long.',
  defaultWidth: 288,
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};
const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="fluid-date-picker-story" {{style (widthStyle 288)}}>
    {{! Interactive content is invalid in a label, so the toggletip sits next to it. }}
    <span class="fluid-date-picker-story__toggletip">
      <Toggletip @align="top-start" as |t|>
        <t.Button @label="Show information">
          <Information />
        </t.Button>
        <t.Content>
          <p>Additional field information here.</p>
        </t.Content>
      </Toggletip>
    </span>
    <FluidDatePicker
      @datePickerType="range"
      @allowInput={{true}}
      @closeOnSelect={{true}}
      @dateFormat="m/d/Y"
      @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
      @warnText="Warning message that is really long can wrap to more lines but should not be excessively long."
      @onChange={{onChange}}
      as |Input|
    >
      <Input
        @labelText="Label"
        placeholder="mm/dd/yyyy"
        @helperText=""
        {{style (inputStyle args)}}
      />
      {{#if (isRange "range")}}
        <Input @labelText="End date" placeholder="mm/dd/yyyy" @helperText="" />
      {{/if}}
    </FluidDatePicker>

  </div>
</template>
```

### Invalid

```gts
import style from 'ember-style-modifier';
import { FluidDatePicker, Toggletip } from 'carbon-components-ember/components';
import Information from 'carbon-components-ember/components/icons/information';

import type { FluidDatePickerSignature } from 'carbon-components-ember/components/fluid-date-picker';
import type { FluidDatePickerInputSignature } from 'carbon-components-ember/components/fluid-date-picker-input';

type InputArgs = FluidDatePickerInputSignature['Args'];

// The input args are story-only: they go to the inputs the picker yields.
type StoryArgs = FluidDatePickerSignature['Args'] &
  Pick<InputArgs, 'labelText' | 'size' | 'disabled' | 'helperText'> & {
    defaultWidth: number;
    /** Story-only: the `<input>`'s `placeholder` attribute. */
    placeholder?: string;
  };

const widthStyle = (width: number) => ({ 'inline-size': `${width}px` });

// A single date's input doesn't fill the picker by itself.
const inputStyle = (args: StoryArgs) =>
  args.datePickerType === 'single' ? widthStyle(args.defaultWidth) : {};

const isRange = (type: string | undefined) => type === 'range';

const args: StoryArgs = {
  datePickerType: 'single',
  allowInput: true,
  closeOnSelect: true,
  dateFormat: 'm/d/Y',
  labelText: 'Label',
  placeholder: 'mm/dd/yyyy',
  helperText: '',
  invalidText:
    'Error message that is really long can wrap to more lines but should not be excessively long.',
  warnText:
    'Warning message that is really long can wrap to more lines but should not be excessively long.',
  defaultWidth: 288,
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
  invalid: true,
  value: new Date(2024, 0, 15),
};
const value = new Date(2024, 0, 15);
const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="fluid-date-picker-story" {{style (widthStyle 288)}}>
    {{! Interactive content is invalid in a label, so the toggletip sits next to it. }}
    <span class="fluid-date-picker-story__toggletip">
      <Toggletip @align="top-start" as |t|>
        <t.Button @label="Show information">
          <Information />
        </t.Button>
        <t.Content>
          <p>Additional field information here.</p>
        </t.Content>
      </Toggletip>
    </span>
    <FluidDatePicker
      @datePickerType="single"
      @allowInput={{true}}
      @closeOnSelect={{true}}
      @dateFormat="m/d/Y"
      @value={{value}}
      @invalid={{true}}
      @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
      @warnText="Warning message that is really long can wrap to more lines but should not be excessively long."
      @onChange={{onChange}}
      as |Input|
    >
      <Input
        @labelText="Label"
        placeholder="mm/dd/yyyy"
        @helperText=""
        {{style (inputStyle args)}}
      />
      {{#if (isRange "single")}}
        <Input @labelText="End date" placeholder="mm/dd/yyyy" @helperText="" />
      {{/if}}
    </FluidDatePicker>

  </div>
</template>
```

### Warning

```gts
import style from 'ember-style-modifier';
import { FluidDatePicker, Toggletip } from 'carbon-components-ember/components';
import Information from 'carbon-components-ember/components/icons/information';

import type { FluidDatePickerSignature } from 'carbon-components-ember/components/fluid-date-picker';
import type { FluidDatePickerInputSignature } from 'carbon-components-ember/components/fluid-date-picker-input';

type InputArgs = FluidDatePickerInputSignature['Args'];

// The input args are story-only: they go to the inputs the picker yields.
type StoryArgs = FluidDatePickerSignature['Args'] &
  Pick<InputArgs, 'labelText' | 'size' | 'disabled' | 'helperText'> & {
    defaultWidth: number;
    /** Story-only: the `<input>`'s `placeholder` attribute. */
    placeholder?: string;
  };

const widthStyle = (width: number) => ({ 'inline-size': `${width}px` });

// A single date's input doesn't fill the picker by itself.
const inputStyle = (args: StoryArgs) =>
  args.datePickerType === 'single' ? widthStyle(args.defaultWidth) : {};

const isRange = (type: string | undefined) => type === 'range';

const args: StoryArgs = {
  datePickerType: 'single',
  allowInput: true,
  closeOnSelect: true,
  dateFormat: 'm/d/Y',
  labelText: 'Label',
  placeholder: 'mm/dd/yyyy',
  helperText: '',
  invalidText:
    'Error message that is really long can wrap to more lines but should not be excessively long.',
  warnText:
    'Warning message that is really long can wrap to more lines but should not be excessively long.',
  defaultWidth: 288,
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
  warn: true,
  value: new Date(2024, 0, 15),
};
const value = new Date(2024, 0, 15);
const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="fluid-date-picker-story" {{style (widthStyle 288)}}>
    {{! Interactive content is invalid in a label, so the toggletip sits next to it. }}
    <span class="fluid-date-picker-story__toggletip">
      <Toggletip @align="top-start" as |t|>
        <t.Button @label="Show information">
          <Information />
        </t.Button>
        <t.Content>
          <p>Additional field information here.</p>
        </t.Content>
      </Toggletip>
    </span>
    <FluidDatePicker
      @datePickerType="single"
      @allowInput={{true}}
      @closeOnSelect={{true}}
      @dateFormat="m/d/Y"
      @value={{value}}
      @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
      @warn={{true}}
      @warnText="Warning message that is really long can wrap to more lines but should not be excessively long."
      @onChange={{onChange}}
      as |Input|
    >
      <Input
        @labelText="Label"
        placeholder="mm/dd/yyyy"
        @helperText=""
        {{style (inputStyle args)}}
      />
      {{#if (isRange "single")}}
        <Input @labelText="End date" placeholder="mm/dd/yyyy" @helperText="" />
      {{/if}}
    </FluidDatePicker>

  </div>
</template>
```

### Read Only

```gts
import style from 'ember-style-modifier';
import { FluidDatePicker, Toggletip } from 'carbon-components-ember/components';
import Information from 'carbon-components-ember/components/icons/information';

import type { FluidDatePickerSignature } from 'carbon-components-ember/components/fluid-date-picker';
import type { FluidDatePickerInputSignature } from 'carbon-components-ember/components/fluid-date-picker-input';

type InputArgs = FluidDatePickerInputSignature['Args'];

// The input args are story-only: they go to the inputs the picker yields.
type StoryArgs = FluidDatePickerSignature['Args'] &
  Pick<InputArgs, 'labelText' | 'size' | 'disabled' | 'helperText'> & {
    defaultWidth: number;
    /** Story-only: the `<input>`'s `placeholder` attribute. */
    placeholder?: string;
  };

const widthStyle = (width: number) => ({ 'inline-size': `${width}px` });

// A single date's input doesn't fill the picker by itself.
const inputStyle = (args: StoryArgs) =>
  args.datePickerType === 'single' ? widthStyle(args.defaultWidth) : {};

const isRange = (type: string | undefined) => type === 'range';

const args: StoryArgs = {
  datePickerType: 'single',
  allowInput: true,
  closeOnSelect: true,
  dateFormat: 'm/d/Y',
  labelText: 'Label',
  placeholder: 'mm/dd/yyyy',
  helperText: '',
  invalidText:
    'Error message that is really long can wrap to more lines but should not be excessively long.',
  warnText:
    'Warning message that is really long can wrap to more lines but should not be excessively long.',
  defaultWidth: 288,
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
  readOnly: true,
  value: new Date(2024, 0, 15),
};
const value = new Date(2024, 0, 15);
const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="fluid-date-picker-story" {{style (widthStyle 288)}}>
    {{! Interactive content is invalid in a label, so the toggletip sits next to it. }}
    <span class="fluid-date-picker-story__toggletip">
      <Toggletip @align="top-start" as |t|>
        <t.Button @label="Show information">
          <Information />
        </t.Button>
        <t.Content>
          <p>Additional field information here.</p>
        </t.Content>
      </Toggletip>
    </span>
    <FluidDatePicker
      @datePickerType="single"
      @allowInput={{true}}
      @closeOnSelect={{true}}
      @dateFormat="m/d/Y"
      @value={{value}}
      @readOnly={{true}}
      @invalidText="Error message that is really long can wrap to more lines but should not be excessively long."
      @warnText="Warning message that is really long can wrap to more lines but should not be excessively long."
      @onChange={{onChange}}
      as |Input|
    >
      <Input
        @labelText="Label"
        placeholder="mm/dd/yyyy"
        @helperText=""
        {{style (inputStyle args)}}
      />
      {{#if (isRange "single")}}
        <Input @labelText="End date" placeholder="mm/dd/yyyy" @helperText="" />
      {{/if}}
    </FluidDatePicker>

  </div>
</template>
```

### Skeleton

`FluidDatePickerSkeleton` stands in for the component while its content loads, in the variant `@datePickerType` names: `simple`, `single` or `range`.

```gts
import style from 'ember-style-modifier';
import { FluidDatePickerSkeleton } from 'carbon-components-ember/components';

const widthStyle = (width: number) => ({ 'inline-size': `${width}px` });

<template>
  <div class="fluid-date-picker-story" {{style (widthStyle 300)}}>

    <FluidDatePickerSkeleton @datePickerType="simple" id="input-1" />
    <br />
    <br />
    <FluidDatePickerSkeleton @datePickerType="single" id="input-2" />
    <br />
    <br />
    <FluidDatePickerSkeleton @datePickerType="range" id="input-3" />

  </div>
</template>
```
