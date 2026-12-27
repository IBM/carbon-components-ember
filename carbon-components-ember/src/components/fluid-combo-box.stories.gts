import { RenderStory } from 'ember-storybook';
import { expect, fn } from 'storybook/test';

import { ExplainedLabel } from '#storybook/fixtures/ai-label.gts';
import { items, itemToString } from '#storybook/fixtures/fluid-list-box.ts';
import preview from '#storybook/preview.ts';
import FluidComboBox from './fluid-combo-box.gts';
import FluidComboBoxSkeleton from './fluid-combo-box-skeleton.gts';

import '#storybook/styles/fluid-combo-box.css';

import type { FluidComboBoxSignature } from './fluid-combo-box.gts';
import type { FluidListBoxItem } from '#storybook/fixtures/fluid-list-box.ts';

// Carbon React parity gaps (Components/Fluid Components/FluidComboBox):
// - No `downshiftProps`, `downshiftActions` or `inputProps`, as ComboBox isn't
//   built on downshift; attributes go to the input, and a block renders each
//   item instead of `itemToElement`.

// FluidComboBox is generic over its item type, which signature inference
// can't follow, so declare the story's args explicitly.
type StoryArgs = FluidComboBoxSignature<FluidListBoxItem>['Args'] & {
  /** Story-only: the `<input>`'s `placeholder` attribute. */
  placeholder?: string;
};

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Components/Fluid Components/FluidComboBox',
  component: FluidComboBox,
  subcomponents: { FluidComboBoxSkeleton },
  parameters: {
    a11y: {
      // WCAG 1.4.3 exempts inactive components from contrast minimums; axe
      // can't tell a disabled item is inactive.
      context: { exclude: ['.cds--list-box__menu-item[disabled]'] },
    },
    docs: {
      description: {
        component:
          "`FluidComboBox` is a `ComboBox` in the fluid style, for fluid forms: it fills its container, puts its label inside the field, and shows the invalid or warning text below it, after a divider. Like Carbon React's, it leaves out the helper text.\n\nIt takes the arguments of `ComboBox`, and `@isCondensed` for the menu's condensed height.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/fluid-combo-box.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/ComboBox/usage) | [Accessibility](https://www.carbondesignsystem.com/components/ComboBox/accessibility)",
      },
    },
  },
  argTypes: {
    direction: { control: 'inline-radio', options: ['top', 'bottom'] },
  },
  args: {
    direction: 'bottom',
    disabled: false,
    invalid: false,
    invalidText:
      'Error message that is really long can wrap to more lines but should not be excessively long.',
    isCondensed: false,
    items,
    itemToString,
    onChange: fn(),
    onInputChange: fn(),
    onToggleClick: fn(),
    readOnly: false,
    titleText: 'Label',
    warn: false,
    warnText:
      'Warning message that is really long can wrap to more lines but should not be excessively long.',
  },
  decorators: [
    (Story, context) => <template>
      <div class="fluid-combo-box-story__container">
        <RenderStory @story={{Story}} @args={{context.args}} />
      </div>
    </template>,
  ],
  render: (args: StoryArgs) => <template>
    <FluidComboBox
      @titleText={{args.titleText}}
      @items={{args.items}}
      @itemToString={{args.itemToString}}
      @initialSelectedItem={{args.initialSelectedItem}}
      placeholder={{args.placeholder}}
      @direction={{args.direction}}
      @autoAlign={{args.autoAlign}}
      @isCondensed={{args.isCondensed}}
      @disabled={{args.disabled}}
      @readOnly={{args.readOnly}}
      @invalid={{args.invalid}}
      @invalidText={{args.invalidText}}
      @warn={{args.warn}}
      @warnText={{args.warnText}}
      @onChange={{args.onChange}}
      @onInputChange={{args.onInputChange}}
      @onToggleClick={{args.onToggleClick}}
    />
  </template>,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'A `FluidComboBox` with the arguments of `ComboBox`, without its helper text. `@onChange` receives the `selectedItem`.',
      },
    },
  },
});

Default.test(
  'selects an item from the menu',
  async ({ canvas, userEvent, args }) => {
    const combobox = canvas.getByRole('combobox', { name: 'Label' });

    await userEvent.click(combobox);
    await userEvent.click(canvas.getByRole('option', { name: 'Option 2' }));
    await expect(args.onChange).toHaveBeenCalledWith({
      selectedItem: items[2],
    });
    await expect(combobox).toHaveValue('Option 2');
  },
);

export const Condensed = meta.story({
  parameters: {
    docs: {
      description: {
        story: '`@isCondensed` gives the menu its condensed height.',
      },
    },
  },
  args: { isCondensed: true },
});

export const WithAILabel = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'The `decorator` named block yields `AILabel`, which marks the field as AI-generated and opens its explanation.',
      },
    },
  },
  render: (args: StoryArgs) => <template>
    <FluidComboBox
      @titleText={{args.titleText}}
      @items={{args.items}}
      @itemToString={{args.itemToString}}
      @onChange={{args.onChange}}
      @direction={{args.direction}}
      @disabled={{args.disabled}}
      @invalid={{args.invalid}}
      @autoAlign={{args.autoAlign}}
      @readOnly={{args.readOnly}}
      @warn={{args.warn}}
      @isCondensed={{args.isCondensed}}
    >
      <:decorator as |AILabel|>
        <AILabel @align="bottom-end" as |label|>
          <ExplainedLabel @label={{label}} />
        </AILabel>
      </:decorator>
    </FluidComboBox>
  </template>,
});

export const Skeleton = meta.story({
  parameters: {
    controls: { disable: true },
    docs: {
      description: {
        story:
          '`FluidComboBoxSkeleton` stands in for the component while its content loads.',
      },
    },
  },
  render: () => <template><FluidComboBoxSkeleton /></template>,
});
