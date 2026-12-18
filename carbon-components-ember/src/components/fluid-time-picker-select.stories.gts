import { expect, fn } from 'storybook/test';

import preview from '#storybook/preview.ts';
import FluidTimePickerSelect from './fluid-time-picker-select.gts';

import '#storybook/styles/fluid-time-picker-select.css';

import type { FluidTimePickerSelectSignature } from './fluid-time-picker-select.gts';

type Args = FluidTimePickerSelectSignature['Args'] & {
  /** Story-only: called on each `change`, through `{{on "change"}}`. */
  onChange: (event: Event) => void;
};

// Carbon React has no stories of its own for FluidTimePickerSelect: it
// appears in Components/Fluid Components/FluidTimePicker's.

const meta = preview.type<{ args: Args }>().meta({
  title: 'Components/Fluid Components/FluidTimePicker/FluidTimePickerSelect',
  component: FluidTimePickerSelect,
  parameters: {
    docs: {
      description: {
        component:
          "A FluidSelect for beside a `FluidTimePicker`'s field, such as for AM and PM. The picker yields it already set up, so its `@disabled` and `@readOnly` reach it; on its own, it's a FluidSelect with fewer options. It yields `SelectItem` for the options.",
      },
    },
  },
  args: {
    disabled: false,
    labelText: 'Clock',
    readOnly: false,
    onChange: fn(),
  },
  render: (args: Args) => <template>
    <div class="fluid-time-picker-select-story__container">
      <FluidTimePickerSelect
        @id="select-1"
        @disabled={{args.disabled}}
        @labelText={{args.labelText}}
        @readOnly={{args.readOnly}}
        {{on "change" args.onChange}}
        as |SelectItem|
      >
        <SelectItem @value="am" @text="AM" />
        <SelectItem @value="pm" @text="PM" />
      </FluidTimePickerSelect>
    </div>
  </template>,
});

export const Default = meta.story();

Default.test(
  'reports the chosen option',
  async ({ canvas, userEvent, args }) => {
    await userEvent.selectOptions(
      canvas.getByRole('combobox', { name: 'Clock' }),
      'pm',
    );
    await expect(args.onChange).toHaveBeenCalledOnce();
  },
);
