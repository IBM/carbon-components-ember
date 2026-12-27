import { RenderStory } from 'ember-storybook';
import style from 'ember-style-modifier';
import { expect, fn } from 'storybook/test';

import preview from '#storybook/preview.ts';
import FluidDatePicker from './fluid-date-picker.gts';
import FluidDatePickerSkeleton from './fluid-date-picker-skeleton.gts';
import FluidDatePickerInput from './fluid-date-picker-input.gts';
import Information from './icons/information.ts';
import Toggletip from './toggletip.gts';

import '#storybook/styles/fluid-date-picker.css';

import type { FluidDatePickerSignature } from './fluid-date-picker.gts';
import type { FluidDatePickerInputSignature } from './fluid-date-picker-input.gts';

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

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Components/Fluid Components/FluidDatePicker',
  component: FluidDatePicker,
  subcomponents: { FluidDatePickerInput, FluidDatePickerSkeleton },
  parameters: {
    docs: {
      description: {
        component:
          'FluidDatePicker is a DatePicker in the fluid style, for fluid forms: the field fills its container and the invalid or warning text sits inside it. It takes the arguments of `DatePicker` plus `@invalid`, `@invalidText`, `@warn` and `@warnText`, and yields `FluidDatePickerInput`, already set up for it, to render the field(s) - one for `simple` and `single`, two (start, then end) for `range`.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/fluid-date-picker.gts)',
      },
    },
  },
  argTypes: {
    datePickerType: {
      control: 'inline-radio',
      options: ['simple', 'single', 'range'],
    },
    size: { control: 'inline-radio', options: ['sm', 'md', 'lg'] },
    defaultWidth: { control: { type: 'range', min: 240, max: 640, step: 16 } },
  },
  args: {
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
    onChange: fn(),
  },
  decorators: [
    (Story, context) => <template>
      <div
        class="fluid-date-picker-story"
        {{style (widthStyle context.args.defaultWidth)}}
      >
        {{#unless context.parameters.withoutToggletip}}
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
        {{/unless}}
        <RenderStory @story={{Story}} @args={{context.args}} />
      </div>
    </template>,
  ],
  render: (args: StoryArgs) => <template>
    <FluidDatePicker
      @datePickerType={{args.datePickerType}}
      @allowInput={{args.allowInput}}
      @closeOnSelect={{args.closeOnSelect}}
      @dateFormat={{args.dateFormat}}
      @value={{args.value}}
      @minDate={{args.minDate}}
      @maxDate={{args.maxDate}}
      @readOnly={{args.readOnly}}
      @short={{args.short}}
      @invalid={{args.invalid}}
      @invalidText={{args.invalidText}}
      @warn={{args.warn}}
      @warnText={{args.warnText}}
      @onChange={{args.onChange}}
      @onOpen={{args.onOpen}}
      @onClose={{args.onClose}}
      as |Input|
    >
      <Input
        @labelText={{args.labelText}}
        placeholder={{args.placeholder}}
        @size={{args.size}}
        @disabled={{args.disabled}}
        @helperText={{args.helperText}}
        {{style (inputStyle args)}}
      />
      {{#if (isRange args.datePickerType)}}
        <Input
          @labelText="End date"
          placeholder={{args.placeholder}}
          @size={{args.size}}
          @disabled={{args.disabled}}
          @helperText={{args.helperText}}
        />
      {{/if}}
    </FluidDatePicker>
  </template>,
});

export const Simple = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`@datePickerType="simple"` is a text input for a date, with no calendar.',
      },
    },
  },
  args: { datePickerType: 'simple' },
});

export const Single = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`@datePickerType="single"` adds a calendar, opened from the input, to pick one date.',
      },
    },
  },
  args: { datePickerType: 'single' },
});

Single.test(
  'picks a date from the calendar',
  async ({ canvas, canvasElement, userEvent, args }) => {
    const input = canvas.getByLabelText('Label');

    await userEvent.click(input);

    // It opens in the document's body, as in Carbon React.
    const calendar = canvasElement.ownerDocument.querySelector(
      '.flatpickr-calendar',
    )!;

    await expect(calendar).toHaveClass('open');
    await expect(calendar).toHaveClass('cds--date-picker__calendar--fluid');

    await userEvent.click(
      calendar.querySelector<HTMLElement>(
        '.flatpickr-day:not(.prevMonthDay):not(.nextMonthDay)',
      )!,
    );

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
          '`@datePickerType="range"` has two inputs, for the start and end of a range, and one calendar to pick both.',
      },
    },
  },
  args: { datePickerType: 'range' },
});

export const Invalid = meta.story({
  args: { invalid: true, value: new Date(2024, 0, 15) },
});

export const Warning = meta.story({
  args: { warn: true, value: new Date(2024, 0, 15) },
});

export const ReadOnly = meta.story({
  args: { readOnly: true, value: new Date(2024, 0, 15) },
});

ReadOnly.test('shows the value read-only', async ({ canvas }) => {
  const input = canvas.getByLabelText('Label');

  await expect(input).toHaveValue('01/15/2024');
  await expect(input).toHaveAttribute('readonly');
});

export const Skeleton = meta.story({
  args: { defaultWidth: 300 },
  parameters: {
    controls: { disable: true },
    // The meta decorator's toggletip belongs to the field, not its skeleton.
    withoutToggletip: true,
    docs: {
      description: {
        story:
          '`FluidDatePickerSkeleton` stands in for the component while its content loads, in the variant `@datePickerType` names: `simple`, `single` or `range`.',
      },
    },
  },
  render: () => <template>
    <FluidDatePickerSkeleton @datePickerType="simple" id="input-1" />
    <br />
    <br />
    <FluidDatePickerSkeleton @datePickerType="single" id="input-2" />
    <br />
    <br />
    <FluidDatePickerSkeleton @datePickerType="range" id="input-3" />
  </template>,
});
