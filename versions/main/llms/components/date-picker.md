# DatePicker

DatePicker lets a user pick a date, or a range of dates, from a calendar dropdown, or type one into a plain field. It wraps [flatpickr](https://flatpickr.js.org/) for the calendar and composes one or two `DatePickerInput` fields, yielded from the block, to render the field(s) themselves.

The calendar opens in `document.body`, as in Carbon React, so no `overflow: hidden` ancestor clips it, or in the Modal or open popover the picker is in. Pass an element as `@appendTo` to put it somewhere else.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/date-picker.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/date-picker/usage) | [Accessibility](https://www.carbondesignsystem.com/components/date-picker/accessibility)

```js
import { DatePicker } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@datePickerType` | `"single" \| "simple" \| "range"` | `'simple'` | `simple` renders a plain text field with no calendar. `single` and `range` render a calendar dropdown (backed by flatpickr), for one date or two (start/end) respectively. |
| `@dateFormat` | `string` | `'m/d/Y'` | A flatpickr format string controlling how dates are displayed and parsed. |
| `@value` | `DateOption \| DateOption[]` |  | The date (or, for `range`, the `[start, end]` dates) to seed the field(s) with. Controlled: later changes to `@value` are re-synced onto the field(s) (via the live flatpickr instance for `single`/`range`, or written directly to the input for `simple`) - see `syncValue`. Accepts anything flatpickr's own `defaultDate`/`setDate` accept (a `Date`, a date string, a timestamp, or - for `range` - an array of two). |
| `@locale` | `key \| (Partial<CustomLocale> & { locale?: key \| undefined; })` |  | The calendar's language: its month and weekday names, and whether the month comes before the year. Defaults to the app's locale (`carbon.i18n`) where flatpickr has it, else `'en'`. |
| `@minDate` | `string \| number \| Date` |  | The minimum selectable date. |
| `@maxDate` | `string \| number \| Date` |  | The maximum selectable date. |
| `@allowInput` | `boolean` | `true` | Flatpickr prop passthrough: whether the field(s) can be edited by typing directly, in addition to picking from the calendar. As in Carbon React, `false` doesn't make them read-only: `@readOnly` does. |
| `@closeOnSelect` | `boolean` | `true` | Whether the calendar dropdown closes as soon as a date is picked. |
| `@appendTo` | `HTMLElement` |  | The element the calendar is appended to. By default it's `document.body`, as in Carbon React, so no `overflow: hidden` ancestor clips it, or the Modal or open popover the picker is in. |
| `@readOnly` | `boolean` | `false` | Whether the field(s) are read-only. A read-only picker has no calendar and cannot be typed into. |
| `@invalid` | `boolean` |  | Whether the inputs are invalid. It wins over an input's own `@invalid`. |
| `@warn` | `boolean` |  | Whether the inputs show a warning. It wins over an input's own `@warn`, and an invalid input doesn't show it. |
| `@short` | `boolean` | `false` | Renders the compact/short variant. |
| `@light` | `boolean` | `false` | `true` to use the light version. |
| `@nextMonthAriaLabel` | `string` | `'Next month'` | The calendar's next month button's label. |
| `@prevMonthAriaLabel` | `string` | `'Previous month'` | The calendar's previous month button's label. |
| `@onChange` | `(selectedDates: Date[], dateStr: string, instance: Instance) => void` |  | Called whenever the selection changes. |
| `@onOpen` | `(selectedDates: Date[], dateStr: string, instance: Instance) => void` |  | Called when the calendar dropdown opens. |
| `@onClose` | `(selectedDates: Date[], dateStr: string, instance: Instance) => void` |  | Called when the calendar dropdown closes. |

## Blocks

- default block: Yields `DatePickerInput`, pre-bound to this picker's `@datePickerType`, `@readOnly`, `@invalid` and `@warn`. Render one for `simple`/`single`, two (start, then end) for `range`.
  - yields `DatePickerInput` (component)

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

A `DatePicker` with `@datePickerType="single"` takes one `Input` and opens a calendar to pick a date.

```gts
import { DatePicker } from 'carbon-components-ember/components';

const isRange = (type: string | undefined) => type === 'range';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="date-picker-story__container">

    <DatePicker @datePickerType="single" @onChange={{onChange}} as |Input|>
      <Input
        @labelText={{if (isRange "single") "Start date" "Date Picker label"}}
        placeholder="mm/dd/yyyy"
      />
      {{#if (isRange "single")}}
        <Input @labelText="End date" placeholder="mm/dd/yyyy" />
      {{/if}}
    </DatePicker>

  </div>
</template>
```

### Simple

A plain text field with no calendar.

```gts
import { DatePicker } from 'carbon-components-ember/components';

const isRange = (type: string | undefined) => type === 'range';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="date-picker-story__container">

    <DatePicker @datePickerType="simple" @onChange={{onChange}} as |Input|>
      <Input
        @labelText={{if (isRange "simple") "Start date" "Date Picker label"}}
        placeholder="mm/dd/yyyy"
      />
      {{#if (isRange "simple")}}
        <Input @labelText="End date" placeholder="mm/dd/yyyy" />
      {{/if}}
    </DatePicker>

  </div>
</template>
```

### Single With Calendar

`@datePickerType="single"` opens a calendar from its one input. It shows the current date, a month at a time, and the user can move through months and years.

```gts
import { DatePicker } from 'carbon-components-ember/components';

const isRange = (type: string | undefined) => type === 'range';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="date-picker-story__container">

    <DatePicker @datePickerType="single" @onChange={{onChange}} as |Input|>
      <Input
        @labelText={{if (isRange "single") "Start date" "Date Picker label"}}
        placeholder="mm/dd/yyyy"
        @size="md"
      />
      {{#if (isRange "single")}}
        <Input @labelText="End date" placeholder="mm/dd/yyyy" @size="md" />
      {{/if}}
    </DatePicker>

  </div>
</template>
```

### Range With Calendar

`@datePickerType="range"` takes two `Input`s, for the start and the end date, and picks both from one calendar.

```gts
import { DatePicker } from 'carbon-components-ember/components';

const isRange = (type: string | undefined) => type === 'range';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="date-picker-story__container">

    <DatePicker @datePickerType="range" @onChange={{onChange}} as |Input|>
      <Input
        @labelText={{if (isRange "range") "Start date" "Date Picker label"}}
        placeholder="mm/dd/yyyy"
        @size="md"
      />
      {{#if (isRange "range")}}
        <Input @labelText="End date" placeholder="mm/dd/yyyy" @size="md" />
      {{/if}}
    </DatePicker>

  </div>
</template>
```

### Simple With Layer

The field takes its background from the layer it is on, so it stays visible inside nested layers.

```gts
import { DatePicker, Layer } from 'carbon-components-ember/components';

const isRange = (type: string | undefined) => type === 'range';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

const Story = <template>
  <DatePicker @datePickerType="simple" @onChange={{onChange}} as |Input|>
    <Input
      @labelText={{if (isRange "simple") "Start date" "Date Picker label"}}
      placeholder="mm/dd/yyyy"
    />
    {{#if (isRange "simple")}}
      <Input @labelText="End date" placeholder="mm/dd/yyyy" />
    {{/if}}
  </DatePicker>
</template>;

<template>
  <div class="date-picker-story__container">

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

### Single With Calendar With Layer

The field takes its background from the layer it is on, so it stays visible inside nested layers.

```gts
import { DatePicker, Layer } from 'carbon-components-ember/components';

const isRange = (type: string | undefined) => type === 'range';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

const Story = <template>
  <DatePicker @datePickerType="single" @onChange={{onChange}} as |Input|>
    <Input
      @labelText={{if (isRange "single") "Start date" "Date Picker label"}}
      placeholder="mm/dd/yyyy"
      @size="md"
    />
    {{#if (isRange "single")}}
      <Input @labelText="End date" placeholder="mm/dd/yyyy" @size="md" />
    {{/if}}
  </DatePicker>
</template>;

<template>
  <div class="date-picker-story__container">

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

### Range With Calendar With Layer

The field takes its background from the layer it is on, so it stays visible inside nested layers.

```gts
import { DatePicker, Layer } from 'carbon-components-ember/components';

const isRange = (type: string | undefined) => type === 'range';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

const Story = <template>
  <DatePicker @datePickerType="range" @onChange={{onChange}} as |Input|>
    <Input
      @labelText={{if (isRange "range") "Start date" "Date Picker label"}}
      placeholder="mm/dd/yyyy"
      @size="md"
    />
    {{#if (isRange "range")}}
      <Input @labelText="End date" placeholder="mm/dd/yyyy" @size="md" />
    {{/if}}
  </DatePicker>
</template>;

<template>
  <div class="date-picker-story__container">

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

### Custom Format

`@dateFormat` takes a flatpickr format string.

```gts
import { DatePicker } from 'carbon-components-ember/components';

const isRange = (type: string | undefined) => type === 'range';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="date-picker-story__container">

    <DatePicker
      @datePickerType="single"
      @dateFormat="Y-m-d"
      @onChange={{onChange}}
      as |Input|
    >
      <Input
        @labelText={{if
          (isRange "single")
          "Start date"
          "Custom format (Y-m-d)"
        }}
        placeholder="yyyy-mm-dd"
      />
      {{#if (isRange "single")}}
        <Input @labelText="End date" placeholder="yyyy-mm-dd" />
      {{/if}}
    </DatePicker>

  </div>
</template>
```

### Min Max Date

Dates outside `@minDate`..`@maxDate` (here January 10-20, 2024) are disabled in the calendar.

```gts
import { DatePicker } from 'carbon-components-ember/components';

const isRange = (type: string | undefined) => type === 'range';

const minDate = new Date(2024, 0, 10);
const maxDate = new Date(2024, 0, 20);
const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="date-picker-story__container">

    <DatePicker
      @datePickerType="single"
      @minDate={{minDate}}
      @maxDate={{maxDate}}
      @onChange={{onChange}}
      as |Input|
    >
      <Input
        @labelText={{if (isRange "single") "Start date" "Min/max date"}}
        placeholder="mm/dd/yyyy"
      />
      {{#if (isRange "single")}}
        <Input @labelText="End date" placeholder="mm/dd/yyyy" />
      {{/if}}
    </DatePicker>

  </div>
</template>
```

### Read Only

```gts
import { DatePicker } from 'carbon-components-ember/components';

const isRange = (type: string | undefined) => type === 'range';

const value = new Date(2024, 0, 15);
const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="date-picker-story__container">

    <DatePicker
      @datePickerType="single"
      @value={{value}}
      @readOnly={{true}}
      @onChange={{onChange}}
      as |Input|
    >
      <Input
        @labelText={{if (isRange "single") "Start date" "Read-only"}}
        placeholder="mm/dd/yyyy"
      />
      {{#if (isRange "single")}}
        <Input @labelText="End date" placeholder="mm/dd/yyyy" />
      {{/if}}
    </DatePicker>

  </div>
</template>
```

### Invalid

```gts
import { DatePicker } from 'carbon-components-ember/components';

const isRange = (type: string | undefined) => type === 'range';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="date-picker-story__container">

    <DatePicker @datePickerType="single" @onChange={{onChange}} as |Input|>
      <Input
        @labelText={{if (isRange "single") "Start date" "Invalid"}}
        placeholder="mm/dd/yyyy"
        @invalid={{true}}
        @invalidText="A valid date is required"
      />
      {{#if (isRange "single")}}
        <Input
          @labelText="End date"
          placeholder="mm/dd/yyyy"
          @invalid={{true}}
          @invalidText="A valid date is required"
        />
      {{/if}}
    </DatePicker>

  </div>
</template>
```

### Warning

```gts
import { DatePicker } from 'carbon-components-ember/components';

const isRange = (type: string | undefined) => type === 'range';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="date-picker-story__container">

    <DatePicker @datePickerType="single" @onChange={{onChange}} as |Input|>
      <Input
        @labelText={{if (isRange "single") "Start date" "Warning"}}
        placeholder="mm/dd/yyyy"
        @warn={{true}}
        @warnText="Double check this date"
      />
      {{#if (isRange "single")}}
        <Input
          @labelText="End date"
          placeholder="mm/dd/yyyy"
          @warn={{true}}
          @warnText="Double check this date"
        />
      {{/if}}
    </DatePicker>

  </div>
</template>
```

### With AI Label

An `AILabel` in the `Input`'s `<:decorator>` block marks the date as AI generated.

```gts
import { DatePicker } from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="date-picker-story__container">

    <DatePicker @datePickerType="single" @onChange={{onChange}} as |Input|>
      <Input @labelText="Date Picker label" placeholder="mm/dd/yyyy">
        <:decorator as |AILabel|>
          <AILabel @align="bottom-start" as |label|>
            <ExplainedLabel @label={{label}} />
          </AILabel>
        </:decorator>
      </Input>
    </DatePicker>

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

`DatePickerSkeleton` stands in for the component while its content loads. Its own page has controls for its arguments.

```gts
import { DatePickerSkeleton } from 'carbon-components-ember/components';

<template>
  <div class="date-picker-story__container">
    <DatePickerSkeleton @range={{true}} />
  </div>
</template>
```
