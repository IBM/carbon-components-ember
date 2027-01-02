# preview__DatePicker

PreviewDatePicker is Carbon React's `preview__DatePicker`: a text input paired with a calendar, for picking a date or a range of dates. It is built on Carbon's date picker state machine, not Flatpickr, so the calendar is rendered in place, next to the input, and `@onChange` and `@onClose` take what `preview__DatePicker`'s do: `@onChange` the selected `Date`s, and `@onClose` nothing.

The picker yields `PreviewDatePickerInput`, one for `simple` and `single`, two for `range`, start then end.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/preview-date-picker.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/date-picker/usage) | [Accessibility](https://www.carbondesignsystem.com/components/date-picker/accessibility)

```js
import { PreviewDatePicker } from 'carbon-components-ember/components';
```

## Keyboard navigation

| Key | What it does |
| --- | --- |
| <kbd>Tab</kbd> | In an input, opens the calendar, then moves into it. In the calendar, closes it and moves on. |
| <kbd>Shift</kbd> + <kbd>Tab</kbd> | In the calendar, goes back to the input |
| Arrow keys | Move by a day or a week |
| <kbd>Home</kbd>, <kbd>End</kbd> | Move to the start or the end of the week |
| <kbd>Page Up</kbd>, <kbd>Page Down</kbd> | Move by a month |
| <kbd>Enter</kbd> | Picks the focused day |
| <kbd>Escape</kbd> | Closes the calendar |

The calendar opens on the selected day, or on today when there is none.

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@datePickerType` | `"single" \| "simple" \| "range"` | `'single'` | `simple` renders a text field with no calendar. `single` opens a calendar for one date, and `range` takes two inputs, for the start and the end, and picks both from one calendar. |
| `@dateFormat` | `string` | `'m/d/Y'` | How a date shows in the input, in Flatpickr's format: `Y` and `y` for the year, `m` and `n` for the month, `d` and `j` for the day. Defaults to `m/d/Y`. A date typed into the input is read only in a format of `m`, `d` and `Y`. |
| `@minDate` | `string` |  | The earliest date that can be picked, as `mm/dd/yyyy` or an ISO date. Earlier days are disabled in the calendar. |
| `@maxDate` | `string` |  | The latest date that can be picked, as `mm/dd/yyyy` or an ISO date. Later days are disabled in the calendar. |
| `@locale` | `string` |  | A BCP 47 tag for the calendar's month, weekday and day names. Defaults to the app's locale (`carbon.i18n`), else `en`. |
| `@readOnly` | `boolean` | `false` | Whether the date can't be changed: the inputs are read-only, and the calendar doesn't open. |
| `@light` | `boolean` | `false` | `true` to use the light version. |
| `@short` | `boolean` | `false` | Renders the compact version. |
| `@allowInput` | `boolean` | `true` | Whether a date can be typed into the input, committed once the input loses focus or on Enter, as well as picked from the calendar. Defaults to `true`. |
| `@closeOnSelect` | `boolean` | `true` | Whether the calendar closes once a date is picked, or for a `range` its end. |
| `@value` | `string` |  | The date to start with: an ISO date such as `2026-01-05`, or `mm/dd/yyyy` as in `04/17/2025`, whatever the `@dateFormat`. A `range` takes two ISO dates joined by `/`, or one for its start. It's read once, and a `value` on an input shows over it. |
| `@onChange` | `(dates: Date[]) => void` |  | Called with the selected dates, one or in a `range` two, when the selection changes. |
| `@onClose` | `() => void` |  | Called when the calendar closes. |
| `@onOpen` | `() => void` |  | Called when the calendar opens. |

## Blocks

- default block: Yields `PreviewDatePickerInput`, pre-bound to this picker. Render one for `simple` and `single`, two (start, then end) for `range`.
  - yields `PreviewDatePickerInput` (component)

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { PreviewDatePicker } from 'carbon-components-ember/components';

const isRange = (type: string | undefined) => type === 'range';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onClose = (...values: unknown[]) => console.log('onClose', ...values);
const onOpen = (...values: unknown[]) => console.log('onOpen', ...values);

<template>
  <PreviewDatePicker
    @datePickerType="single"
    @onChange={{onChange}}
    @onClose={{onClose}}
    @onOpen={{onOpen}}
    as |Input|
  >
    <Input
      @labelText={{if (isRange "single") "Start date" "Date Picker label"}}
      placeholder="mm/dd/yyyy"
    />
    {{#if (isRange "single")}}
      <Input @labelText="End date" placeholder="mm/dd/yyyy" />
    {{/if}}
  </PreviewDatePicker>
</template>
```

### Range With Calendar

Use the range date picker when users need to choose a start and end date together. The first input is the start date and the second one the end date.

```gts
import { PreviewDatePicker } from 'carbon-components-ember/components';

const isRange = (type: string | undefined) => type === 'range';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onClose = (...values: unknown[]) => console.log('onClose', ...values);
const onOpen = (...values: unknown[]) => console.log('onOpen', ...values);

<template>
  <PreviewDatePicker
    @datePickerType="range"
    @onChange={{onChange}}
    @onClose={{onClose}}
    @onOpen={{onOpen}}
    as |Input|
  >
    <Input
      @labelText={{if (isRange "range") "Start date" "Date Picker label"}}
      placeholder="mm/dd/yyyy"
      @size="md"
    />
    {{#if (isRange "range")}}
      <Input @labelText="End date" placeholder="mm/dd/yyyy" @size="md" />
    {{/if}}
  </PreviewDatePicker>
</template>
```

### Range With Calendar With Layer

The inputs take their background from the layer they are on, so they stay visible inside nested layers.

```gts
import { Layer, PreviewDatePicker } from 'carbon-components-ember/components';

const isRange = (type: string | undefined) => type === 'range';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onClose = (...values: unknown[]) => console.log('onClose', ...values);
const onOpen = (...values: unknown[]) => console.log('onOpen', ...values);

const Story = <template>
  <PreviewDatePicker
    @datePickerType="range"
    @onChange={{onChange}}
    @onClose={{onClose}}
    @onOpen={{onOpen}}
    as |Input|
  >
    <Input
      @labelText={{if (isRange "range") "Start date" "Date Picker label"}}
      placeholder="mm/dd/yyyy"
      @size="md"
    />
    {{#if (isRange "range")}}
      <Input @labelText="End date" placeholder="mm/dd/yyyy" @size="md" />
    {{/if}}
  </PreviewDatePicker>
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

### Simple

The simple date input provides the user with only a text field in which they can manually input a date. It allows dates to be entered without adding unnecessary interactions that come with the calendar menu or a dropdown.

```gts
import { PreviewDatePicker } from 'carbon-components-ember/components';

const isRange = (type: string | undefined) => type === 'range';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onClose = (...values: unknown[]) => console.log('onClose', ...values);
const onOpen = (...values: unknown[]) => console.log('onOpen', ...values);

<template>
  <PreviewDatePicker
    @datePickerType="simple"
    @onChange={{onChange}}
    @onClose={{onClose}}
    @onOpen={{onOpen}}
    as |Input|
  >
    <Input
      @labelText={{if (isRange "simple") "Start date" "Date Picker label"}}
      placeholder="mm/dd/yyyy"
    />
    {{#if (isRange "simple")}}
      <Input @labelText="End date" placeholder="mm/dd/yyyy" />
    {{/if}}
  </PreviewDatePicker>
</template>
```

### Simple With Layer

The input takes its background from the layer it is on, so it stays visible inside nested layers.

```gts
import { Layer, PreviewDatePicker } from 'carbon-components-ember/components';

const isRange = (type: string | undefined) => type === 'range';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onClose = (...values: unknown[]) => console.log('onClose', ...values);
const onOpen = (...values: unknown[]) => console.log('onOpen', ...values);

const Story = <template>
  <PreviewDatePicker
    @datePickerType="simple"
    @onChange={{onChange}}
    @onClose={{onClose}}
    @onOpen={{onOpen}}
    as |Input|
  >
    <Input
      @labelText={{if (isRange "simple") "Start date" "Date Picker label"}}
      placeholder="mm/dd/yyyy"
    />
    {{#if (isRange "simple")}}
      <Input @labelText="End date" placeholder="mm/dd/yyyy" />
    {{/if}}
  </PreviewDatePicker>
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

### Single With Calendar

Use the single date picker when you want to pair a text input with a calendar popover. Users can type a date directly, or open the calendar and select one.

```gts
import { PreviewDatePicker } from 'carbon-components-ember/components';

const isRange = (type: string | undefined) => type === 'range';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onClose = (...values: unknown[]) => console.log('onClose', ...values);
const onOpen = (...values: unknown[]) => console.log('onOpen', ...values);

<template>
  <PreviewDatePicker
    @datePickerType="single"
    @onChange={{onChange}}
    @onClose={{onClose}}
    @onOpen={{onOpen}}
    as |Input|
  >
    <Input
      @labelText={{if (isRange "single") "Start date" "Date Picker label"}}
      placeholder="mm/dd/yyyy"
      @size="md"
    />
    {{#if (isRange "single")}}
      <Input @labelText="End date" placeholder="mm/dd/yyyy" @size="md" />
    {{/if}}
  </PreviewDatePicker>
</template>
```

### Single With Calendar With Layer

The input takes its background from the layer it is on, so it stays visible inside nested layers.

```gts
import { Layer, PreviewDatePicker } from 'carbon-components-ember/components';

const isRange = (type: string | undefined) => type === 'range';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onClose = (...values: unknown[]) => console.log('onClose', ...values);
const onOpen = (...values: unknown[]) => console.log('onOpen', ...values);

const Story = <template>
  <PreviewDatePicker
    @datePickerType="single"
    @onChange={{onChange}}
    @onClose={{onClose}}
    @onOpen={{onOpen}}
    as |Input|
  >
    <Input
      @labelText={{if (isRange "single") "Start date" "Date Picker label"}}
      placeholder="mm/dd/yyyy"
      @size="md"
    />
    {{#if (isRange "single")}}
      <Input @labelText="End date" placeholder="mm/dd/yyyy" @size="md" />
    {{/if}}
  </PreviewDatePicker>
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

### Skeleton

`PreviewDatePickerSkeleton` stands in for the date picker while it is loading or while dependent data is being fetched. `@range` shows two inputs.

```gts
import { PreviewDatePickerSkeleton } from 'carbon-components-ember/components';

<template><PreviewDatePickerSkeleton @range={{true}} /></template>
```

### With AI Label

The input supports Carbon's AI label: put an `AILabel` in its `<:decorator>` block.

```gts
import { PreviewDatePicker } from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onClose = (...values: unknown[]) => console.log('onClose', ...values);
const onOpen = (...values: unknown[]) => console.log('onOpen', ...values);

<template>
  <div class="preview-date-picker-story__ai-label">
    <PreviewDatePicker
      @datePickerType="single"
      @onChange={{onChange}}
      @onClose={{onClose}}
      @onOpen={{onOpen}}
      as |Input|
    >
      <Input @labelText="Date Picker label" placeholder="mm/dd/yyyy">
        <:decorator as |AILabel|>
          <AILabel @align="bottom-start" as |label|>
            <ExplainedLabel @label={{label}} />
          </AILabel>
        </:decorator>
      </Input>
    </PreviewDatePicker>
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
