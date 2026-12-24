import { RenderStory } from 'ember-storybook';
import { expect, fn } from 'storybook/test';

import { INPUT_MODES } from '#storybook/fixtures/number-input.ts';
import preview from '#storybook/preview.ts';
import FluidNumberInput from './fluid-number-input.gts';
import FluidNumberInputSkeleton from './fluid-number-input-skeleton.gts';
import Information from './icons/information.ts';
import Toggletip from './toggletip.gts';

import '#storybook/styles/fluid-number-input.css';

import type { FluidNumberInputSignature } from './fluid-number-input.gts';

// Its attributes, for the controls Carbon React's stories have.
type Args = FluidNumberInputSignature['Args'] & {
  inputMode?: string;
  placeholder?: string;
};

// Carbon React parity gaps (Components/Fluid Components/FluidNumberInput):
// - React's `defaultWidth` control is the container's width here, fixed at 400px.

const meta = preview.type<{ args: Args }>().meta({
  title: 'Components/Fluid Components/FluidNumberInput',
  component: FluidNumberInput,
  subcomponents: { FluidNumberInputSkeleton },
  argTypes: {
    inputMode: {
      control: 'select',
      options: INPUT_MODES,
      description: 'The `inputmode` attribute of the `<input>`.',
    },
    placeholder: {
      control: 'text',
      description: 'The `placeholder` attribute of the `<input>`.',
    },
    type: { control: 'select', options: ['number', 'text'] },
    locale: { control: 'text' },
  },
  parameters: {
    docs: {
      description: {
        component:
          'FluidNumberInput is a NumberInput in the fluid style, for fluid forms: it fills its container and puts its label inside the field.\n\n`@onChange` is called with the event and `{ value, direction }`, whether typing or stepping. Pass `@defaultValue` for an uncontrolled field, or `@value` with `@onChange` to control it. `@type="text"` formats and parses the value with `@locale`, as NumberInput does.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/fluid-number-input.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/NumberInput/usage) | [Accessibility](https://www.carbondesignsystem.com/components/NumberInput/accessibility)',
      },
    },
  },
  args: {
    allowEmpty: false,
    className: '',
    defaultValue: 50,
    disabled: false,
    disableWheel: false,
    iconDescription: 'Adjust number',
    id: 'input-default',
    inputMode: 'decimal',
    invalid: false,
    invalidText:
      'Error message that is really long can wrap to more lines but should not be excessively long.',
    label: 'Label',
    locale: 'en-US',
    max: 100,
    min: 0,
    placeholder: 'Placeholder text',
    readOnly: false,
    step: 10,
    type: 'number',
    warn: false,
    warnText:
      'Warning message that is really long can wrap to more lines but should not be excessively long.',
    onChange: fn(),
  },
  decorators: [
    (Story, context) => <template>
      <div class="fluid-number-input-story__container">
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
          "A number field that fills its container, with its label inside the field. `@min`, `@max` and `@step` set the range and the steppers' increment.",
      },
    },
  },
  render: (args: Args) => <template>
    {{! Outside the label: interactive content is invalid in labels. }}
    <span class="fluid-number-input-story__toggletip">
      <Toggletip @align="top-start" as |t|>
        <t.Button @label="Show information">
          <Information />
        </t.Button>
        <t.Content>
          <p>Additional field information here.</p>
        </t.Content>
      </Toggletip>
    </span>
    <FluidNumberInput
      @allowEmpty={{args.allowEmpty}}
      @className={{args.className}}
      @defaultValue={{args.defaultValue}}
      @disabled={{args.disabled}}
      @disableWheel={{args.disableWheel}}
      @iconDescription={{args.iconDescription}}
      @id={{args.id}}
      @invalid={{args.invalid}}
      @invalidText={{args.invalidText}}
      @label={{args.label}}
      @locale={{args.locale}}
      @max={{args.max}}
      @min={{args.min}}
      @readOnly={{args.readOnly}}
      @step={{args.step}}
      @type={{args.type}}
      @warn={{args.warn}}
      @warnText={{args.warnText}}
      @onChange={{args.onChange}}
      inputmode={{args.inputMode}}
      placeholder={{args.placeholder}}
    />
  </template>,
});

Default.test('steps by its step', async ({ canvas, userEvent, args }) => {
  await userEvent.click(canvas.getByRole('button', { name: /increment/i }));
  await expect(canvas.getByRole('spinbutton', { name: 'Label' })).toHaveValue(
    60,
  );
  await expect(args.onChange).toHaveBeenCalledOnce();
});

export const Skeleton = meta.story({
  parameters: {
    controls: { disable: true },
    docs: {
      description: {
        story:
          '`FluidNumberInputSkeleton` stands in for the component while its content loads.',
      },
    },
  },
  render: () => <template><FluidNumberInputSkeleton /></template>,
});
