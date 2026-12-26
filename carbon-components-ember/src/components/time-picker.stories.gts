import { trackedObject } from '@ember/reactive/collections';
import { expect, fn } from 'storybook/test';

import { withLayer } from '#storybook/decorators.gts';
import preview from '#storybook/preview.ts';
import TimePicker from './time-picker.gts';
import TimePickerSelect from './time-picker/time-picker-select.gts';

import type { TimePickerSignature } from './time-picker.gts';

type Args = TimePickerSignature['Args'] & {
  /** Story-only: called on each `input`, through `{{on "input"}}`. */
  onInput: (event: Event) => void;
};

// Carbon React parity: Components/TimePicker only has a `Default` story,
// mirrored here. No gaps in the story's args.

const meta = preview.type<{ args: Args }>().meta({
  title: 'Components/TimePicker',
  component: TimePicker,
  subcomponents: { TimePickerSelect },
  parameters: {
    docs: {
      description: {
        component:
          '`TimePicker` renders a text `<input>` for entering a time, optionally paired with one or more `TimePickerSelect` components (e.g. for AM/PM and time zone) rendered next to it: the block yields one that takes `@disabled` and `@readOnly` from the picker.\n\nPass `@defaultValue` for an uncontrolled field, or `@value` and update it from `{{on "input"}}` to make the `<input>` fully controlled.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/time-picker.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/date-picker/usage#time-picker) | [Accessibility](https://www.carbondesignsystem.com/components/date-picker/accessibility)',
      },
    },
  },
  argTypes: {
    size: { control: 'inline-radio', options: ['sm', 'md', 'lg'] },
  },
  args: {
    labelText: 'Select a time',
    disabled: false,
    hideLabel: false,
    invalid: false,
    warning: false,
    onInput: fn(),
  },
  render: (args: Args) => <template>
    <TimePicker
      @labelText={{args.labelText}}
      @hideLabel={{args.hideLabel}}
      @value={{args.value}}
      @defaultValue={{args.defaultValue}}
      @size={{args.size}}
      @disabled={{args.disabled}}
      @readOnly={{args.readOnly}}
      @invalid={{args.invalid}}
      @invalidText={{args.invalidText}}
      @warning={{args.warning}}
      @warningText={{args.warningText}}
      {{on "input" args.onInput}}
      as |TimePickerSelect|
    >
      <TimePickerSelect as |SelectItem|>
        <SelectItem @value="AM" @text="AM" />
        <SelectItem @value="PM" @text="PM" />
      </TimePickerSelect>
      <TimePickerSelect as |SelectItem|>
        <SelectItem @value="Time zone 1" @text="Time zone 1" />
        <SelectItem @value="Time zone 2" @text="Time zone 2" />
      </TimePickerSelect>
    </TimePicker>
  </template>,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`TimePicker` is a text input for a time, with the `TimePickerSelect`s it yields beside it, here for AM or PM and a time zone.',
      },
    },
  },
});

Default.test(
  'accepts a typed time and a period',
  async ({ canvas, userEvent, args }) => {
    const input = canvas.getByRole('textbox', { name: 'Select a time' });

    await userEvent.type(input, '11:30');
    await expect(input).toHaveValue('11:30');
    await expect(args.onInput).toHaveBeenLastCalledWith(
      expect.objectContaining({ target: input }),
    );

    const [period] = canvas.getAllByRole('combobox');

    await userEvent.selectOptions(period!, 'PM');
    await expect(period).toHaveValue('PM');
  },
);

export const Controlled = meta.story({
  args: {
    value: '11:00',
  },
  parameters: {
    docs: {
      description: {
        story:
          'Passing `@value` and updating it from `{{on "input"}}` makes the `<input>` fully controlled.',
      },
    },
  },
  render: (args: Args) => {
    const state = trackedObject({ value: args.value });

    const onInput = (event: Event) => {
      state.value = (event.target as HTMLInputElement).value;
      args.onInput(event);
    };

    return <template>
      <TimePicker
        @labelText={{args.labelText}}
        @value={{state.value}}
        {{on "input" onInput}}
      />
      <p>value: {{state.value}}</p>
    </template>;
  },
});

Controlled.test('reflects the typed value', async ({ canvas, userEvent }) => {
  const input = canvas.getByRole('textbox', { name: 'Select a time' });

  await userEvent.clear(input);
  await userEvent.type(input, '09:15');
  await expect(canvas.getByText('value: 09:15')).toBeInTheDocument();
});

export const Sizes = meta.story({
  parameters: {
    docs: {
      description: {
        story: '`@size` accepts `sm`, `md` (the default), or `lg`.',
      },
    },
  },
  render: () => <template>
    <TimePicker @labelText="Small" @size="sm" />
    <br />
    <TimePicker @labelText="Medium" @size="md" />
    <br />
    <TimePicker @labelText="Large" @size="lg" />
  </template>,
});

export const Invalid = meta.story({
  args: {
    invalid: true,
    invalidText: 'Enter a valid time',
  },
});

export const Warning = meta.story({
  args: {
    warning: true,
    warningText: 'This value may cause issues',
  },
});

export const Disabled = meta.story({
  args: {
    disabled: true,
    value: '11:00',
  },
  parameters: {
    a11y: {
      config: {
        // WCAG 1.4.3 exempts inactive components from contrast minimums;
        // axe can't tell the disabled field's texts are inactive.
        rules: [{ id: 'color-contrast', enabled: false }],
      },
    },
  },
});

export const ReadOnly = meta.story({
  args: {
    readOnly: true,
    value: '11:00',
  },
  render: (args: Args) => <template>
    <TimePicker
      @labelText={{args.labelText}}
      @readOnly={{args.readOnly}}
      @value={{args.value}}
      as |TimePickerSelect|
    >
      <TimePickerSelect aria-label="Period" as |SelectItem|>
        <SelectItem @value="AM" @text="AM" />
        <SelectItem @value="PM" @text="PM" />
      </TimePickerSelect>
    </TimePicker>
  </template>,
});

ReadOnly.test(
  'cannot be typed into or changed',
  async ({ canvas, userEvent }) => {
    const input = canvas.getByRole('textbox', { name: 'Select a time' });

    await userEvent.type(input, '2');
    await expect(input).toHaveValue('11:00');

    const select = canvas.getByRole('combobox', { name: 'Period' });

    select.focus();
    await userEvent.keyboard('{ArrowDown}');
    await expect(select).toHaveValue('AM');
  },
);

export const HiddenLabel = meta.story({
  args: {
    hideLabel: true,
  },
});

HiddenLabel.test('keeps the accessible name', async ({ canvas }) => {
  await expect(
    canvas.getByRole('textbox', { name: 'Select a time' }),
  ).toBeInTheDocument();
});

export const WithLayer = Default.extend({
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
