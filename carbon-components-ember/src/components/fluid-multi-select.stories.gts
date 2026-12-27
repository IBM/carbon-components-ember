import { RenderStory } from 'ember-storybook';
import { expect, fn } from 'storybook/test';

import { withLayer } from '#storybook/decorators.gts';
import { ExplainedLabel } from '#storybook/fixtures/ai-label.gts';
import { items, itemToString } from '#storybook/fixtures/fluid-list-box.ts';
import preview from '#storybook/preview.ts';
import FluidMultiSelect from './fluid-multi-select.gts';
import FluidMultiSelectSkeleton from './fluid-multi-select-skeleton.gts';

import '#storybook/styles/fluid-multi-select.css';

import type { FluidMultiSelectSignature } from './fluid-multi-select.gts';
import type { FluidListBoxItem } from '#storybook/fixtures/fluid-list-box.ts';

// Carbon React parity gaps (Components/Fluid Components/FluidMultiSelect):
// - No `downshiftProps`, as neither list box is built on downshift; a block
//   renders each item instead of `itemToElement`.
// - No `className` control: it's the `class` attribute here.

// FluidMultiSelect is generic over its item type, which signature inference
// can't follow, so declare the story's args explicitly.
type StoryArgs = FluidMultiSelectSignature<FluidListBoxItem>['Args'];

const render = (args: StoryArgs) => <template>
  <FluidMultiSelect
    @titleText={{args.titleText}}
    @label={{args.label}}
    @items={{args.items}}
    @itemToString={{args.itemToString}}
    @initialSelectedItems={{args.initialSelectedItems}}
    @isFilterable={{args.isFilterable}}
    @isCondensed={{args.isCondensed}}
    @direction={{args.direction}}
    @autoAlign={{args.autoAlign}}
    @clearSelectionDescription={{args.clearSelectionDescription}}
    @clearSelectionText={{args.clearSelectionText}}
    @disabled={{args.disabled}}
    @readOnly={{args.readOnly}}
    @invalid={{args.invalid}}
    @invalidText={{args.invalidText}}
    @locale={{args.locale}}
    @selectionFeedback={{args.selectionFeedback}}
    @useTitleInItem={{args.useTitleInItem}}
    @warn={{args.warn}}
    @warnText={{args.warnText}}
    @onChange={{args.onChange}}
    @onInputValueChange={{args.onInputValueChange}}
  />
</template>;

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Components/Fluid Components/FluidMultiSelect',
  component: FluidMultiSelect,
  subcomponents: { FluidMultiSelectSkeleton },
  parameters: {
    a11y: {
      // WCAG 1.4.3 exempts inactive components from contrast minimums; axe
      // can't tell a disabled item is inactive.
      context: { exclude: ['.cds--list-box__menu-item[disabled]'] },
    },
    docs: {
      description: {
        component:
          "`FluidMultiSelect` is a `MultiSelect` in the fluid style, for fluid forms: it fills its container, puts its label inside the field, and shows the invalid or warning text below it, after a divider. With `@isFilterable` it is a `FilterableMultiSelect` instead, with a field to type into.\n\nIt takes the arguments of `MultiSelect`, and `@isCondensed` for the menu's condensed height.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/fluid-multi-select.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/Multiselect/usage) | [Accessibility](https://www.carbondesignsystem.com/components/Multiselect/accessibility)",
      },
    },
  },
  argTypes: {
    direction: { control: 'inline-radio', options: ['top', 'bottom'] },
    selectionFeedback: {
      control: 'inline-radio',
      options: ['top', 'fixed', 'top-after-reopen'],
    },
  },
  args: {
    clearSelectionDescription: 'Total items selected: ',
    clearSelectionText: 'To clear selection, press Delete or Backspace.',
    direction: 'bottom',
    disabled: false,
    invalid: false,
    invalidText:
      'Error message that is really long can wrap to more lines but should not be excessively long.',
    isCondensed: false,
    items,
    itemToString,
    label: 'Choose an option',
    locale: 'en',
    onChange: fn(),
    onInputValueChange: fn(),
    readOnly: false,
    selectionFeedback: 'top-after-reopen',
    titleText: 'Label',
    useTitleInItem: false,
    warn: false,
    warnText:
      'Warning message that is really long can wrap to more lines but should not be excessively long.',
  },
  decorators: [
    (Story, context) => <template>
      <div class="fluid-multi-select-story__container">
        <RenderStory @story={{Story}} @args={{context.args}} />
      </div>
    </template>,
  ],
  render,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'A `FluidMultiSelect` with the arguments of `MultiSelect`. It stays open while items are selected, and `@onChange` receives the `selectedItems`.',
      },
    },
  },
});

Default.test(
  'checks the items clicked',
  async ({ canvas, userEvent, args }) => {
    const combobox = canvas.getByRole('combobox', { name: /Label/ });

    await userEvent.click(combobox);
    await userEvent.click(canvas.getByRole('option', { name: 'Option 2' }));
    await expect(args.onChange).toHaveBeenCalledWith({
      selectedItems: [items[2]!],
    });
  },
);

export const Filterable = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`@isFilterable` renders a `FilterableMultiSelect`, with a field to type into and filter the items. `@initialSelectedItems` selects items from the start.',
      },
    },
  },
  args: { initialSelectedItems: [items[2]!], isFilterable: true },
});

export const FilterableWithLayer = Filterable.extend({
  parameters: {
    docs: {
      description: {
        story:
          "The filterable variant inside a `Layer`, which takes the next layer's background.",
      },
    },
  },
  args: {
    initialSelectedItems: [],
    label: '',
    titleText: 'Multiselect title',
  },
  decorators: [withLayer],
});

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
  args: { initialSelectedItems: [items[2]!] },
  render: (args: StoryArgs) => <template>
    <FluidMultiSelect
      @titleText={{args.titleText}}
      @label={{args.label}}
      @items={{args.items}}
      @itemToString={{args.itemToString}}
      @initialSelectedItems={{args.initialSelectedItems}}
      @onChange={{args.onChange}}
      @direction={{args.direction}}
      @disabled={{args.disabled}}
      @invalid={{args.invalid}}
      @autoAlign={{args.autoAlign}}
      @readOnly={{args.readOnly}}
      @warn={{args.warn}}
      @isCondensed={{args.isCondensed}}
      @isFilterable={{args.isFilterable}}
    >
      <:decorator as |AILabel|>
        <AILabel @align="bottom-end" as |label|>
          <ExplainedLabel @label={{label}} />
        </AILabel>
      </:decorator>
    </FluidMultiSelect>
  </template>,
});

export const Skeleton = meta.story({
  parameters: {
    controls: { disable: true },
    docs: {
      description: {
        story:
          '`FluidMultiSelectSkeleton` stands in for the component while its content loads.',
      },
    },
  },
  render: () => <template><FluidMultiSelectSkeleton /></template>,
});
