import { expect, fn } from 'storybook/test';

import preview from '#storybook/preview.ts';
import TimePicker from '../time-picker.gts';
import TimePickerSelect from './time-picker-select.gts';

import type { TimePickerSelectSignature } from './time-picker-select.gts';

type Args = TimePickerSelectSignature['Args'] & {
  /** Story-only: called on each `change`, through `{{on "change"}}`. */
  onChange: (event: Event) => void;
};

// Carbon React has no stories of its own for TimePickerSelect: it's a
// subcomponent of Components/TimePicker, so it's rendered inside one here,
// next to a second (fixed) time zone select.

const meta = preview.type<{ args: Args }>().meta({
  title: 'Components/TimePicker/TimePickerSelect',
  component: TimePickerSelect,
  parameters: {
    docs: {
      description: {
        component:
          'A compact native `<select>` rendered next to the `TimePicker` field, e.g. for AM/PM or a time zone. Render it with the one `TimePicker` yields (`<TimePicker as |TimePickerSelect|>`), which takes the picker\'s `@disabled` and `@readOnly`, fill it with the `SelectItem` it yields, and name it with `aria-label` (it defaults to "open list of options"). Pass `@defaultValue` for an uncontrolled select, or `@value` to control it: the select goes back to it after a change that isn\'t passed back.',
      },
    },
  },
  args: {
    defaultValue: 'PM',
    disabled: false,
    readOnly: false,
    onChange: fn(),
  },
  render: (args: Args) => <template>
    <TimePicker @labelText="Select a time" as |TimePickerSelect|>
      <TimePickerSelect
        @id={{args.id}}
        @defaultValue={{args.defaultValue}}
        @value={{args.value}}
        @disabled={{args.disabled}}
        @readOnly={{args.readOnly}}
        aria-label="Period"
        {{on "change" args.onChange}}
        as |SelectItem|
      >
        <SelectItem @value="AM" @text="AM" />
        <SelectItem @value="PM" @text="PM" />
      </TimePickerSelect>
      <TimePickerSelect aria-label="Time zone" as |SelectItem|>
        <SelectItem @value="Time zone 1" @text="Time zone 1" />
        <SelectItem @value="Time zone 2" @text="Time zone 2" />
      </TimePickerSelect>
    </TimePicker>
  </template>,
});

export const Default = meta.story();

Default.test(
  'reports the picked option',
  async ({ canvas, userEvent, args }) => {
    const select = canvas.getByRole('combobox', { name: 'Period' });

    await expect(select).toHaveValue('PM');

    await userEvent.selectOptions(select, 'AM');
    await expect(select).toHaveValue('AM');
    await expect(args.onChange).toHaveBeenLastCalledWith(
      expect.objectContaining({ target: select }),
    );
  },
);
