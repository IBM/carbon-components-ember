import { RenderStory } from 'ember-storybook';
import { expect, fn } from 'storybook/test';

import { withLayer } from '#storybook/decorators.gts';
import preview from '#storybook/preview.ts';
import FluidTextArea from './fluid-text-area.gts';
import FluidTextAreaSkeleton from './fluid-text-area-skeleton.gts';
import Information from './icons/information.ts';
import Toggletip from './toggletip.gts';

import '#storybook/styles/fluid-text-area.css';

import type { Decorator } from 'ember-storybook';
import type { FluidTextAreaSignature } from './fluid-text-area.gts';

type Args = FluidTextAreaSignature['Args'] & {
  /** Story-only: the `<textarea>`'s `placeholder` attribute. */
  placeholder?: string;
  /** Story-only: the `<textarea>`'s `rows` attribute. */
  rows?: number;
  /** Story-only: called on each `input`, through `{{on "input"}}`. */
  onInput: (event: Event) => void;
};

// Carbon React parity gaps (Components/Fluid Components/FluidTextArea):
// Its `defaultWidth` control is the container's width here, fixed at 300px.

const inContainer: Decorator = (Story, context) => <template>
  <div class="fluid-text-area-story__container">
    <RenderStory @story={{Story}} @args={{context.args}} />
  </div>
</template>;

const meta = preview.type<{ args: Args }>().meta({
  title: 'Components/Fluid Components/FluidTextArea',
  component: FluidTextArea,
  subcomponents: { FluidTextAreaSkeleton },
  parameters: {
    docs: {
      description: {
        component:
          'FluidTextArea is a TextArea in the fluid style, for fluid forms: it fills its container, and its label and any invalid or warning text sit inside the field. As in Carbon React, it shows no helper text, and `@hideLabel` leaves the label visible.\n\nPass `@defaultValue` for an uncontrolled field, or `@value` and update it from `{{on "input"}}` to control it. Attributes go to the `<textarea>`, so `{{on "input"}}` hears each change, and the text is `event.target.value`.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/fluid-text-area.gts)',
      },
    },
  },
  argTypes: {
    // Deprecated, so hidden, as in Carbon React's stories.
    light: { table: { disable: true } },
  },
  args: {
    className: 'test-class',
    cols: 40,
    disabled: false,
    enableCounter: false,
    invalid: false,
    invalidText:
      'Error message that is really long can wrap to more lines but should not be excessively long.',
    labelText: 'Text Area label',
    maxCount: 500,
    placeholder: 'Placeholder text',
    readOnly: false,
    rows: 4,
    warn: false,
    warnText: 'This is a warning message.',
    onInput: fn(),
  },
  render: (args: Args) => <template>
    <FluidTextArea
      @id={{args.id}}
      @className={{args.className}}
      @labelText={{args.labelText}}
      @hideLabel={{args.hideLabel}}
      @helperText={{args.helperText}}
      @value={{args.value}}
      @defaultValue={{args.defaultValue}}
      @cols={{args.cols}}
      @disabled={{args.disabled}}
      @readOnly={{args.readOnly}}
      @invalid={{args.invalid}}
      @invalidText={{args.invalidText}}
      @warn={{args.warn}}
      @warnText={{args.warnText}}
      @enableCounter={{args.enableCounter}}
      @maxCount={{args.maxCount}}
      @translateWithId={{args.translateWithId}}
      placeholder={{args.placeholder}}
      rows={{args.rows}}
      {{on "input" args.onInput}}
    />
  </template>,
});

export const Default = meta.story({
  decorators: [inContainer],
  parameters: {
    docs: {
      description: {
        story:
          'A `FluidTextArea` takes the arguments of `TextArea`. Its label, and any invalid or warning text, sit inside the field.',
      },
    },
  },
});

Default.test('reports typed text', async ({ canvas, userEvent, args }) => {
  const textarea = canvas.getByRole('textbox', { name: 'Text Area label' });

  await userEvent.type(textarea, 'Hello');
  await expect(textarea).toHaveValue('Hello');
  await expect(args.onInput).toHaveBeenCalledTimes(5);
});

export const DefaultWithLayers = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          "`FluidTextArea` inside a `Layer`, which takes the next layer's background.",
      },
    },
  },
  decorators: [inContainer, withLayer],
});

export const DefaultWithToggletip = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'A `Toggletip` placed beside the label. It sits outside the `<label>`, since interactive content is invalid in one.',
      },
    },
  },
  decorators: [inContainer],
  render: (args: Args) => <template>
    {{! Outside the label: interactive content is invalid in labels. }}
    <span class="fluid-text-area-story__toggletip">
      <Toggletip @align="top-start" as |t|>
        <t.Button @label="Show information">
          <Information />
        </t.Button>
        <t.Content>
          <p>Additional field information here.</p>
        </t.Content>
      </Toggletip>
    </span>
    <FluidTextArea
      @className={{args.className}}
      @cols={{args.cols}}
      @disabled={{args.disabled}}
      @enableCounter={{args.enableCounter}}
      @invalid={{args.invalid}}
      @invalidText={{args.invalidText}}
      @labelText="Text Area label"
      @maxCount={{args.maxCount}}
      placeholder={{args.placeholder}}
      @readOnly={{args.readOnly}}
      rows={{args.rows}}
      @warn={{args.warn}}
      @warnText={{args.warnText}}
      {{on "input" args.onInput}}
    />
  </template>,
});

export const Skeleton = meta.story({
  parameters: {
    controls: { disable: true },
    docs: {
      description: {
        story:
          '`FluidTextAreaSkeleton` stands in for the component while its content loads.',
      },
    },
  },
  decorators: [inContainer],
  render: () => <template><FluidTextAreaSkeleton /></template>,
});
