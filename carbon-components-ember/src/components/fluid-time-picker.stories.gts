import { expect, fn } from 'storybook/test';

import preview from '#storybook/preview.ts';
import FluidTimePicker from './fluid-time-picker.gts';
import FluidTimePickerSelect from './fluid-time-picker-select.gts';
import FluidTimePickerSkeleton from './fluid-time-picker-skeleton.gts';
import Information from './icons/information.ts';
import Toggletip from './toggletip.gts';

import '#storybook/styles/fluid-time-picker.css';

import type { FluidTimePickerSignature } from './fluid-time-picker.gts';

type Args = FluidTimePickerSignature['Args'] & {
  /** Story-only: the `<input>`'s `placeholder` attribute. */
  placeholder?: string;
  /** Story-only: called on each `input`, through `{{on "input"}}`. */
  onInput: (event: Event) => void;
};

const meta = preview.type<{ args: Args }>().meta({
  title: 'Components/Fluid Components/FluidTimePicker',
  component: FluidTimePicker,
  subcomponents: { FluidTimePickerSelect, FluidTimePickerSkeleton },
  parameters: {
    docs: {
      description: {
        component:
          'FluidTimePicker is a time field in the fluid style, with the `FluidTimePickerSelect`s it yields beside it, such as for AM and PM or the time zone. Its invalid or warning text shows once, under them all, and its `@disabled` and `@readOnly` reach its selects. With one select, the fields share the width equally.\n\nAttributes go to the `<input>` of the field, so `{{on "input"}}` hears its `input` events; each select takes its own `{{on "change"}}`.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/fluid-time-picker.gts)',
      },
    },
  },
  args: {
    className: 'test-class',
    disabled: false,
    invalid: false,
    labelText: 'Time',
    invalidText:
      'Error message that is really long can wrap to more lines but should not be excessively long.',
    placeholder: 'hh:mm',
    readOnly: false,
    warn: false,
    warnText:
      'Warning message that is really long can wrap to more lines but should not be excessively long.',
    onInput: fn(),
  },
});

const ClockToggletip = <template>
  <Toggletip @align="top-start" as |t|>
    <t.Button @label="Show information">
      <Information />
    </t.Button>
    <t.Content>
      <p>Additional field information here.</p>
    </t.Content>
  </Toggletip>
</template>;

export const Skeleton = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`FluidTimePickerSkeleton` stands in for the component while its content loads. `@isOnlyTwo` renders the variant with two inputs.',
      },
    },
    controls: { disable: true },
  },
  render: () => <template>
    <div class="fluid-time-picker-story__skeletons">
      <FluidTimePickerSkeleton />
      <FluidTimePickerSkeleton @isOnlyTwo={{true}} />
    </div>
  </template>,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`FluidTimePicker` yields `FluidTimePickerSelect` for each select beside the time field, so a picker can have one or two. The label sits inside the field.',
      },
    },
  },
  render: (args: Args) => <template>
    <div class="fluid-time-picker-story__pickers">
      <div class="fluid-time-picker-story__picker">
        <FluidTimePicker
          @id="time-picker-1"
          @className={{args.className}}
          @disabled={{args.disabled}}
          @invalid={{args.invalid}}
          @invalidText={{args.invalidText}}
          @labelText={{args.labelText}}
          placeholder={{args.placeholder}}
          @readOnly={{args.readOnly}}
          @warn={{args.warn}}
          @warnText={{args.warnText}}
          {{on "input" args.onInput}}
          as |FluidTimePickerSelect|
        >
          <FluidTimePickerSelect
            @id="select-1"
            @labelText="Clock"
            as |SelectItem|
          >
            <SelectItem @value="am" @text="AM" />
            <SelectItem @value="pm" @text="PM" />
          </FluidTimePickerSelect>
          <FluidTimePickerSelect
            @id="select-2"
            @labelText="Timezone"
            as |SelectItem|
          >
            <SelectItem @value="et" @text="Eastern Time (ET)" />
            <SelectItem @value="ct" @text="Central Time (CT)" />
            <SelectItem @value="mt" @text="Mountain Time (MT)" />
            <SelectItem @value="pt" @text="Pacific Time (PT)" />
          </FluidTimePickerSelect>
        </FluidTimePicker>
        <span
          class="fluid-time-picker-story__toggletip fluid-time-picker-story__toggletip--three-inputs"
        ><ClockToggletip /></span>
      </div>
      <div class="fluid-time-picker-story__picker">
        <FluidTimePicker
          @id="time-picker-2"
          @className={{args.className}}
          @disabled={{args.disabled}}
          @invalid={{args.invalid}}
          @invalidText={{args.invalidText}}
          @labelText={{args.labelText}}
          placeholder={{args.placeholder}}
          @readOnly={{args.readOnly}}
          @warn={{args.warn}}
          @warnText={{args.warnText}}
          {{on "input" args.onInput}}
          as |FluidTimePickerSelect|
        >
          <FluidTimePickerSelect
            @id="select-3"
            @labelText="Clock"
            as |SelectItem|
          >
            <SelectItem @value="am" @text="AM" />
            <SelectItem @value="pm" @text="PM" />
          </FluidTimePickerSelect>
        </FluidTimePicker>
        <span
          class="fluid-time-picker-story__toggletip fluid-time-picker-story__toggletip--two-inputs"
        ><ClockToggletip /></span>
      </div>
    </div>
  </template>,
});

Default.test(
  'gives one select the equal-width layout',
  async ({ canvasElement, canvas, userEvent, args }) => {
    const pickers = canvasElement.querySelectorAll('.cds--time-picker--fluid');

    await expect(pickers[0]).not.toHaveClass('cds--time-picker--equal-width');
    await expect(pickers[1]).toHaveClass('cds--time-picker--equal-width');

    await userEvent.type(
      canvas.getAllByRole('textbox', { name: 'Time' })[0]!,
      '10:30',
    );
    await expect(args.onInput).toHaveBeenCalledTimes(5);
  },
);
