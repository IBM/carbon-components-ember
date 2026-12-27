import { RenderStory } from 'ember-storybook';
import { expect, fn } from 'storybook/test';

import { ExplainedLabel } from '#storybook/fixtures/ai-label.gts';
import { items, itemToString } from '#storybook/fixtures/fluid-list-box.ts';
import preview from '#storybook/preview.ts';
import FluidDropdown from './fluid-dropdown.gts';
import FluidDropdownSkeleton from './fluid-dropdown-skeleton.gts';

import '#storybook/styles/fluid-dropdown.css';

import type { FluidDropdownSignature } from './fluid-dropdown.gts';
import type { FluidListBoxItem } from '#storybook/fixtures/fluid-list-box.ts';

// Carbon React parity gaps (Components/Fluid Components/FluidDropdown):
// - No `downshiftProps`, as Dropdown isn't built on downshift; a block renders
//   each item instead of `itemToElement`, and the `selectedItem` block renders
//   the selection instead of `renderSelectedItem`.
// - No `className` control: it's the `class` attribute here.

// FluidDropdown is generic over its item type, which signature inference
// can't follow, so declare the story's args explicitly.
type StoryArgs = FluidDropdownSignature<FluidListBoxItem>['Args'];

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Components/Fluid Components/FluidDropdown',
  component: FluidDropdown,
  subcomponents: { FluidDropdownSkeleton },
  parameters: {
    a11y: {
      // WCAG 1.4.3 exempts inactive components from contrast minimums; axe
      // can't tell a disabled item is inactive.
      context: { exclude: ['.cds--list-box__menu-item[disabled]'] },
    },
    docs: {
      description: {
        component:
          "`FluidDropdown` is a `Dropdown` in the fluid style, for fluid forms: it fills its container, puts its label inside the field, and shows the invalid or warning text below it, after a divider. Like Carbon React's, it leaves out the helper text.\n\nIt takes the arguments of `Dropdown`, and `@isCondensed` for the menu's condensed height.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/fluid-dropdown.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/Dropdown/usage) | [Accessibility](https://www.carbondesignsystem.com/components/Dropdown/accessibility)",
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
    label: 'Choose an option',
    onChange: fn(),
    readOnly: false,
    titleText: 'Label',
    warn: false,
    warnText:
      'Warning message that is really long can wrap to more lines but should not be excessively long.',
  },
  decorators: [
    (Story, context) => <template>
      <div class="fluid-dropdown-story__container">
        <RenderStory @story={{Story}} @args={{context.args}} />
      </div>
    </template>,
  ],
  render: (args: StoryArgs) => <template>
    <FluidDropdown
      @titleText={{args.titleText}}
      @label={{args.label}}
      @items={{args.items}}
      @itemToString={{args.itemToString}}
      @initialSelectedItem={{args.initialSelectedItem}}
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
    />
  </template>,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'A `FluidDropdown` fills its container, with its label inside the field.',
      },
    },
  },
});

Default.test(
  'selects an item from the menu',
  async ({ canvas, userEvent, args }) => {
    const combobox = canvas.getByRole('combobox', { name: /Label/ });

    await userEvent.click(combobox);
    await userEvent.click(canvas.getByRole('option', { name: 'Option 2' }));
    await expect(args.onChange).toHaveBeenCalledWith({
      selectedItem: items[2],
    });
    await expect(combobox).toHaveTextContent('Option 2');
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
          'An `AILabel` in the `<:decorator>` block marks the field as AI generated.',
      },
    },
  },
  args: { initialSelectedItem: items[2] },
  render: (args: StoryArgs) => <template>
    <FluidDropdown
      @titleText={{args.titleText}}
      @label={{args.label}}
      @items={{args.items}}
      @itemToString={{args.itemToString}}
      @initialSelectedItem={{args.initialSelectedItem}}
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
    </FluidDropdown>
  </template>,
});

export const Skeleton = meta.story({
  parameters: {
    controls: { disable: true },
    docs: {
      description: {
        story:
          '`FluidDropdownSkeleton` stands in for the component while its content loads.',
      },
    },
  },
  render: () => <template><FluidDropdownSkeleton /></template>,
});
