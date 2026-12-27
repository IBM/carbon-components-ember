import { expect, fn } from 'storybook/test';

import { withLayer } from '#storybook/decorators.gts';
import { ExplainedLabel } from '#storybook/fixtures/ai-label.gts';
import preview from '#storybook/preview.ts';
import PreviewDatePicker from './preview-date-picker.gts';
import PreviewDatePickerInput from './preview-date-picker-input.gts';
import PreviewDatePickerSkeleton from './preview-date-picker-skeleton.gts';
import guide from './preview-date-picker.guide.md?raw';

import '#storybook/styles/preview-date-picker.css';

import type { PreviewDatePickerSignature } from './preview-date-picker.gts';
import type { PreviewDatePickerInputSignature } from './preview-date-picker-input.gts';

// The calendar stays closed in every story, as it shows the current month, so
// its tests open it themselves.

type InputArgs = PreviewDatePickerInputSignature['Args'];

// The PreviewDatePickerInput args (label, size, validation states, ...) are
// story-only: they're passed to the input(s) the picker yields.
type StoryArgs = PreviewDatePickerSignature['Args'] &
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
  title: 'Preview/preview__DatePicker',
  component: PreviewDatePicker,
  subcomponents: { PreviewDatePickerInput },
  parameters: {
    guide,
    docs: {
      description: {
        component:
          "PreviewDatePicker is Carbon React's `preview__DatePicker`: a text input paired with a calendar, for picking a date or a range of dates. It is built on Carbon's date picker state machine, not Flatpickr, so the calendar is rendered in place, next to the input, and `@onChange` and `@onClose` take what `preview__DatePicker`'s do: `@onChange` the selected `Date`s, and `@onClose` nothing.\n\nThe picker yields `PreviewDatePickerInput`, one for `simple` and `single`, two for `range`, start then end.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/preview-date-picker.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/date-picker/usage) | [Accessibility](https://www.carbondesignsystem.com/components/date-picker/accessibility)",
      },
    },
  },
  argTypes: {
    datePickerType: {
      control: 'inline-radio',
      options: ['simple', 'single', 'range'],
    },
    size: { control: 'inline-radio', options: ['sm', 'md', 'lg'] },
    light: { table: { disable: true } },
  },
  args: {
    datePickerType: 'single',
    labelText: 'Date Picker label',
    placeholder: 'mm/dd/yyyy',
    onChange: fn(),
    onClose: fn(),
    onOpen: fn(),
  },
  render: (args: StoryArgs) => <template>
    <PreviewDatePicker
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
      @onClose={{args.onClose}}
      @onOpen={{args.onOpen}}
      @light={{args.light}}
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
    </PreviewDatePicker>
  </template>,
});

// The days of the month in view, without the neighbouring months' days.
const days = (root: HTMLElement) =>
  root.querySelectorAll<HTMLElement>(
    '.cds--date-picker__days button:not(.prevMonthDay):not(.nextMonthDay)',
  );

export const Default = meta.story({});

export const RangeWithCalendar = meta.story({
  args: {
    datePickerType: 'range',
    size: 'md',
  },
  parameters: {
    docs: {
      description: {
        story:
          'Use the range date picker when users need to choose a start and end date together. The first input is the start date and the second one the end date.',
      },
    },
  },
});

RangeWithCalendar.test(
  'picks a start and an end date',
  async ({ canvas, canvasElement, userEvent, args }) => {
    const start = canvas.getByLabelText('Start date');
    const end = canvas.getByLabelText('End date');

    await userEvent.click(start);
    await userEvent.click(days(canvasElement)[2]!);
    await userEvent.click(days(canvasElement)[5]!);

    await expect(args.onChange).toHaveBeenLastCalledWith([
      expect.any(Date),
      expect.any(Date),
    ]);
    await expect((start as HTMLInputElement).value).toMatch(
      /^\d\d\/03\/\d{4}$/,
    );
    await expect((end as HTMLInputElement).value).toMatch(/^\d\d\/06\/\d{4}$/);
    await expect(args.onClose).toHaveBeenCalled();
  },
);

export const RangeWithCalendarWithLayer = RangeWithCalendar.extend({
  decorators: [withLayer],
  parameters: {
    docs: {
      description: {
        story:
          'The inputs take their background from the layer they are on, so they stay visible inside nested layers.',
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
        story:
          'The simple date input provides the user with only a text field in which they can manually input a date. It allows dates to be entered without adding unnecessary interactions that come with the calendar menu or a dropdown.',
      },
    },
  },
});

Simple.test('types a date', async ({ canvas, userEvent, args }) => {
  const input = canvas.getByLabelText('Date Picker label');

  await userEvent.type(input, '01/15/2024');
  await userEvent.tab();

  await expect(input).toHaveValue('01/15/2024');
  await expect(args.onChange).toHaveBeenCalledWith([expect.any(Date)]);
  await expect(canvas.queryByRole('grid')).toBeNull();
});

export const SimpleWithLayer = Simple.extend({
  decorators: [withLayer],
  parameters: {
    docs: {
      description: {
        story:
          'The input takes its background from the layer it is on, so it stays visible inside nested layers.',
      },
    },
  },
});

export const SingleWithCalendar = meta.story({
  args: {
    datePickerType: 'single',
    size: 'md',
  },
  parameters: {
    docs: {
      description: {
        story:
          'Use the single date picker when you want to pair a text input with a calendar popover. Users can type a date directly, or open the calendar and select one.',
      },
    },
  },
});

SingleWithCalendar.test(
  'picks a date from the calendar',
  async ({ canvas, canvasElement, userEvent, args }) => {
    const input = canvas.getByLabelText('Date Picker label');

    await userEvent.click(input);

    await expect(canvas.getByRole('grid', { name: 'Calendar' })).toBeVisible();
    await expect(args.onOpen).toHaveBeenCalledTimes(1);

    await userEvent.click(days(canvasElement)[14]!);

    await expect(args.onChange).toHaveBeenCalledWith([expect.any(Date)]);
    await expect((input as HTMLInputElement).value).toMatch(
      /^\d\d\/15\/\d{4}$/,
    );
    await expect(canvas.queryByRole('grid')).toBeNull();
    await expect(args.onClose).toHaveBeenCalledTimes(1);
  },
);

export const SingleWithCalendarWithLayer = SingleWithCalendar.extend({
  decorators: [withLayer],
  parameters: {
    docs: {
      description: {
        story:
          'The input takes its background from the layer it is on, so it stays visible inside nested layers.',
      },
    },
  },
});

export const Skeleton = meta.story({
  parameters: {
    controls: { disable: true },
    docs: {
      description: {
        story:
          '`PreviewDatePickerSkeleton` stands in for the date picker while it is loading or while dependent data is being fetched. `@range` shows two inputs.',
      },
    },
  },
  render: () => <template>
    <PreviewDatePickerSkeleton @range={{true}} />
  </template>,
});

export const WithAILabel = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          "The input supports Carbon's AI label: put an `AILabel` in its `<:decorator>` block.",
      },
    },
  },
  render: (args: StoryArgs) => <template>
    <div class="preview-date-picker-story__ai-label">
      <PreviewDatePicker
        @datePickerType={{args.datePickerType}}
        @onChange={{args.onChange}}
        @onClose={{args.onClose}}
        @onOpen={{args.onOpen}}
        @light={{args.light}}
        @readOnly={{args.readOnly}}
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
      </PreviewDatePicker>
    </div>
  </template>,
});
