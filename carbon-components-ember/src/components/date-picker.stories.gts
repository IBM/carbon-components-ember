import { RenderStory } from 'ember-storybook';
import { expect, fn } from 'storybook/test';

import { withLayer } from '#storybook/decorators.gts';
import { ExplainedLabel } from '#storybook/fixtures/ai-label.gts';
import preview from '#storybook/preview.ts';
import DatePicker from './date-picker.gts';
import DatePickerSkeleton from './date-picker-skeleton.gts';
import DatePickerInput from './date-picker-input.gts';

import '#storybook/styles/date-picker.css';

import type { DatePickerSignature } from './date-picker.gts';
import type { DatePickerInputSignature } from './date-picker-input.gts';

type InputArgs = DatePickerInputSignature['Args'];

// The DatePickerInput args (label, placeholder, validation states, ...)
// are story-only: they're passed to the input(s) yielded by DatePicker.
// `render` is annotated so they are part of the inferred args.
type StoryArgs = DatePickerSignature['Args'] &
  Pick<
    InputArgs,
    | 'labelText'
    | 'size'
    | 'disabled'
    | 'invalid'
    | 'invalidText'
    | 'warn'
    | 'warnText'
    | 'helperText'
  > & {
    /** Story-only: the `<input>`'s `placeholder` attribute. */
    placeholder?: string;
  };

const isRange = (type: string | undefined) => type === 'range';

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Components/DatePicker',
  component: DatePicker,
  subcomponents: { DatePickerInput },
  parameters: {
    docs: {
      description: {
        component:
          'DatePicker lets a user pick a date, or a range of dates, from a calendar dropdown, or type one into a plain field. It wraps [flatpickr](https://flatpickr.js.org/) for the calendar and composes one or two `DatePickerInput` fields, yielded from the block, to render the field(s) themselves.\n\nThe calendar opens in `document.body`, as in Carbon React, so no `overflow: hidden` ancestor clips it, or in the Modal or open popover the picker is in. Pass an element as `@appendTo` to put it somewhere else.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/date-picker.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/date-picker/usage) | [Accessibility](https://www.carbondesignsystem.com/components/date-picker/accessibility)',
      },
    },
  },
  argTypes: {
    datePickerType: {
      control: 'inline-radio',
      options: ['simple', 'single', 'range'],
    },
    size: { control: 'inline-radio', options: ['sm', 'md', 'lg'] },
  },
  args: {
    datePickerType: 'single',
    labelText: 'Date Picker label',
    placeholder: 'mm/dd/yyyy',
    onChange: fn(),
  },
  // Leave room for the calendar dropdown.
  decorators: [
    (Story, context) => <template>
      <div class="date-picker-story__container">
        <RenderStory @story={{Story}} @args={{context.args}} />
      </div>
    </template>,
  ],
  render: (args: StoryArgs) => <template>
    <DatePicker
      @datePickerType={{args.datePickerType}}
      @dateFormat={{args.dateFormat}}
      @locale={{args.locale}}
      @value={{args.value}}
      @minDate={{args.minDate}}
      @maxDate={{args.maxDate}}
      @allowInput={{args.allowInput}}
      @closeOnSelect={{args.closeOnSelect}}
      @readOnly={{args.readOnly}}
      @short={{args.short}}
      @onChange={{args.onChange}}
      @onOpen={{args.onOpen}}
      @onClose={{args.onClose}}
      as |Input|
    >
      <Input
        @labelText={{if
          (isRange args.datePickerType)
          "Start date"
          args.labelText
        }}
        placeholder={{args.placeholder}}
        @size={{args.size}}
        @disabled={{args.disabled}}
        @invalid={{args.invalid}}
        @invalidText={{args.invalidText}}
        @warn={{args.warn}}
        @warnText={{args.warnText}}
        @helperText={{args.helperText}}
      />
      {{#if (isRange args.datePickerType)}}
        <Input
          @labelText="End date"
          placeholder={{args.placeholder}}
          @size={{args.size}}
          @disabled={{args.disabled}}
          @invalid={{args.invalid}}
          @invalidText={{args.invalidText}}
          @warn={{args.warn}}
          @warnText={{args.warnText}}
          @helperText={{args.helperText}}
        />
      {{/if}}
    </DatePicker>
  </template>,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'A `DatePicker` with `@datePickerType="single"` takes one `Input` and opens a calendar to pick a date.',
      },
    },
  },
});

export const Simple = meta.story({
  args: {
    datePickerType: 'simple',
  },
  parameters: {
    docs: {
      description: {
        story: 'A plain text field with no calendar.',
      },
    },
  },
});

Simple.test('accepts typed dates', async ({ canvas, userEvent }) => {
  const input = canvas.getByLabelText('Date Picker label');

  await userEvent.type(input, '01/15/2024');
  await expect(input).toHaveValue('01/15/2024');
});

export const SingleWithCalendar = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`@datePickerType="single"` opens a calendar from its one input. It shows the current date, a month at a time, and the user can move through months and years.',
      },
    },
  },
  args: {
    datePickerType: 'single',
    size: 'md',
  },
});

SingleWithCalendar.test(
  'picks a date from the calendar',
  async ({ canvas, canvasElement, userEvent, args }) => {
    const input = canvas.getByLabelText('Date Picker label');

    await userEvent.click(input);

    // It opens in the document's body, as in Carbon React.
    const calendar = canvasElement.ownerDocument.querySelector(
      '.flatpickr-calendar',
    )!;

    await expect(calendar).toHaveClass('open');

    const day = calendar.querySelector<HTMLElement>(
      '.flatpickr-day:not(.prevMonthDay):not(.nextMonthDay)',
    )!;

    await userEvent.click(day);

    await expect(args.onChange).toHaveBeenCalled();
    await expect((input as HTMLInputElement).value).toMatch(
      /^\d\d\/01\/\d{4}$/,
    );
  },
);

export const RangeWithCalendar = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`@datePickerType="range"` takes two `Input`s, for the start and the end date, and picks both from one calendar.',
      },
    },
  },
  args: {
    datePickerType: 'range',
    size: 'md',
  },
});

RangeWithCalendar.test(
  'picks a start and an end date',
  async ({ canvas, canvasElement, userEvent, args }) => {
    const start = canvas.getByLabelText('Start date');
    const end = canvas.getByLabelText('End date');

    await userEvent.click(start);

    // flatpickr redraws the days after each pick, so query them every time.
    const day = (n: number) =>
      canvasElement.ownerDocument.querySelectorAll<HTMLElement>(
        '.flatpickr-day:not(.prevMonthDay):not(.nextMonthDay)',
      )[n - 1]!;

    await userEvent.click(day(3));
    await userEvent.click(day(6));

    await expect(args.onChange).toHaveBeenLastCalledWith(
      [expect.any(Date), expect.any(Date)],
      expect.any(String),
      expect.anything(),
    );
    await expect((start as HTMLInputElement).value).toMatch(
      /^\d\d\/03\/\d{4}$/,
    );
    await expect((end as HTMLInputElement).value).toMatch(/^\d\d\/06\/\d{4}$/);
  },
);

export const SimpleWithLayer = Simple.extend({
  decorators: [withLayer],
  parameters: {
    docs: {
      description: {
        story:
          'The field takes its background from the layer it is on, so it stays visible inside nested layers.',
      },
    },
  },
});

export const SingleWithCalendarWithLayer = SingleWithCalendar.extend({
  decorators: [withLayer],
  parameters: {
    docs: {
      description: {
        story:
          'The field takes its background from the layer it is on, so it stays visible inside nested layers.',
      },
    },
  },
});

export const RangeWithCalendarWithLayer = RangeWithCalendar.extend({
  decorators: [withLayer],
  parameters: {
    docs: {
      description: {
        story:
          'The field takes its background from the layer it is on, so it stays visible inside nested layers.',
      },
    },
  },
});

export const CustomFormat = meta.story({
  args: {
    dateFormat: 'Y-m-d',
    labelText: 'Custom format (Y-m-d)',
    placeholder: 'yyyy-mm-dd',
  },
  parameters: {
    docs: {
      description: {
        story: '`@dateFormat` takes a flatpickr format string.',
      },
    },
  },
});

export const MinMaxDate = meta.story({
  args: {
    labelText: 'Min/max date',
    minDate: new Date(2024, 0, 10),
    maxDate: new Date(2024, 0, 20),
  },
  parameters: {
    docs: {
      description: {
        story:
          'Dates outside `@minDate`..`@maxDate` (here January 10-20, 2024) are disabled in the calendar.',
      },
    },
  },
});

export const ReadOnly = meta.story({
  args: {
    labelText: 'Read-only',
    readOnly: true,
    value: new Date(2024, 0, 15),
  },
});

ReadOnly.test('shows the value read-only', async ({ canvas }) => {
  const input = canvas.getByLabelText('Read-only');

  await expect(input).toHaveValue('01/15/2024');
  await expect(input).toHaveAttribute('readonly');
});

export const Invalid = meta.story({
  args: {
    labelText: 'Invalid',
    invalid: true,
    invalidText: 'A valid date is required',
  },
});

export const Warning = meta.story({
  args: {
    labelText: 'Warning',
    warn: true,
    warnText: 'Double check this date',
  },
});

export const WithAILabel = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          "An `AILabel` in the `Input`'s `<:decorator>` block marks the date as AI generated.",
      },
    },
  },
  render: (args: StoryArgs) => <template>
    <DatePicker
      @datePickerType={{args.datePickerType}}
      @onChange={{args.onChange}}
      @readOnly={{args.readOnly}}
      @invalid={{args.invalid}}
      @warn={{args.warn}}
      @short={{args.short}}
      as |Input|
    >
      <Input
        @labelText={{args.labelText}}
        placeholder={{args.placeholder}}
        @size={{args.size}}
      >
        <:decorator as |AILabel|>
          <AILabel @align="bottom-start" as |label|>
            <ExplainedLabel @label={{label}} />
          </AILabel>
        </:decorator>
      </Input>
    </DatePicker>
  </template>,
});

export const Skeleton = meta.story({
  parameters: {
    controls: { disable: true },
    docs: {
      description: {
        story:
          '`DatePickerSkeleton` stands in for the component while its content loads. Its own page has controls for its arguments.',
      },
    },
  },
  render: () => <template><DatePickerSkeleton @range={{true}} /></template>,
});
