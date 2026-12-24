import { RenderStory } from 'ember-storybook';
import { expect, fn } from 'storybook/test';

import { AIExplanation } from '#storybook/fixtures/ai-label.gts';
import preview from '#storybook/preview.ts';
import FluidSelect from './fluid-select.gts';
import FluidSelectSkeleton from './fluid-select-skeleton.gts';
import Information from './icons/information.ts';
import Toggletip from './toggletip.gts';
import guide from './select.guide.md?raw';

import '#storybook/styles/fluid-select.css';

import type { FluidSelectSignature } from './fluid-select.gts';

type Args = FluidSelectSignature['Args'] & {
  /** Story-only: called on each `change`, through `{{on "change"}}`. */
  onChange: (event: Event) => void;
};

// Carbon React parity gaps (Components/Fluid Components/FluidSelect):
// Its `defaultWidth` control is the container's width here, fixed at 400px.

const meta = preview.type<{ args: Args }>().meta({
  title: 'Components/Fluid Components/FluidSelect',
  component: FluidSelect,
  subcomponents: { FluidSelectSkeleton },
  parameters: {
    guide,
    docs: {
      description: {
        component:
          'FluidSelect is a Select in the fluid style, for fluid forms: it fills its container, and its label and any invalid or warning text sit inside the field.\n\nIt yields `SelectItem` for the options. Attributes go to the `<select>`, so `{{on "change"}}` hears each change, and the value is `event.target.value`. The `decorator` block takes an AI label.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/fluid-select.gts)',
      },
    },
  },
  args: {
    className: 'test-class',
    disabled: false,
    invalid: false,
    invalidText:
      'Error message that is really long can wrap to more lines but should not be excessively long.',
    labelText: 'Select an option',
    readOnly: false,
    warn: false,
    warnText:
      'Warning message that is really long can wrap to more lines but should not be excessively long.',
    onChange: fn(),
  },
  decorators: [
    (Story, context) => <template>
      <div class="fluid-select-story__container">
        <RenderStory @story={{Story}} @args={{context.args}} />
      </div>
    </template>,
  ],
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'A select that fills its container, with its label inside the field. `@labelText` labels it and the `SelectItem`s it yields are its options.',
      },
    },
  },
  render: (args: Args) => <template>
    {{! Outside the label: interactive content is invalid in labels. }}
    <span class="fluid-select-story__toggletip">
      <Toggletip @align="top-start" as |t|>
        <t.Button @label="Show information">
          <Information />
        </t.Button>
        <t.Content>
          <p>Additional field information here.</p>
        </t.Content>
      </Toggletip>
    </span>
    <FluidSelect
      @id="select-1"
      @className={{args.className}}
      @disabled={{args.disabled}}
      @invalid={{args.invalid}}
      @invalidText={{args.invalidText}}
      @labelText={{args.labelText}}
      @readOnly={{args.readOnly}}
      @warn={{args.warn}}
      @warnText={{args.warnText}}
      {{on "change" args.onChange}}
      as |SelectItem|
    >
      <SelectItem @value="" @text="" />
      <SelectItem @value="option-1" @text="Option 1" />
      <SelectItem @value="option-2" @text="Option 2" />
      <SelectItem @value="option-3" @text="Option 3" />
      <SelectItem @value="option-4" @text="Option 4" />
    </FluidSelect>
  </template>,
});

Default.test(
  'reports the chosen option',
  async ({ canvas, userEvent, args }) => {
    const select = canvas.getByRole('combobox', { name: 'Select an option' });

    await userEvent.selectOptions(select, 'option-2');
    await expect(select).toHaveValue('option-2');
    await expect(args.onChange).toHaveBeenCalledOnce();
  },
);

export const withAILabel = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'The `decorator` block yields an `AILabel` already set up for the field, which gets the AI styling.',
      },
    },
  },
  render: (args: Args) => <template>
    <FluidSelect
      @id="select-1"
      @className={{args.className}}
      @disabled={{args.disabled}}
      @invalid={{args.invalid}}
      @invalidText={{args.invalidText}}
      @labelText={{args.labelText}}
      @readOnly={{args.readOnly}}
      @warn={{args.warn}}
      @warnText={{args.warnText}}
      {{on "change" args.onChange}}
    >
      <:default as |SelectItem|>
        <SelectItem @value="" @text="" />
        <SelectItem
          @value="An example option that is really long to show what should be done to handle long text"
          @text="An example option that is really long to show what should be done to handle long text"
        />
        <SelectItem @value="Option 2" @text="Option 2" />
        <SelectItem @value="Option 3" @text="Option 3" />
        <SelectItem @value="Option 4" @text="Option 4" />
      </:default>
      <:decorator as |AILabel|>
        <AILabel @align="bottom-end" as |label|>
          <label.Content><AIExplanation /></label.Content>
        </AILabel>
      </:decorator>
    </FluidSelect>
  </template>,
});

export const Skeleton = meta.story({
  parameters: {
    controls: { disable: true },
    docs: {
      description: {
        story:
          '`FluidSelectSkeleton` stands in for the component while its content loads.',
      },
    },
  },
  render: () => <template><FluidSelectSkeleton /></template>,
});
