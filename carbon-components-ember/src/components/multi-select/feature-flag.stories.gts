import { fn } from 'storybook/test';

import { withFeatureFlags } from '#storybook/decorators.gts';
import preview from '#storybook/preview.ts';
import MultiSelect from '../multi-select.gts';

import type { MultiSelectSignature } from '../multi-select.gts';

interface Item {
  id: string;
  text: string;
  disabled?: boolean;
}

const items: Item[] = [
  {
    id: 'option-0',
    text: 'An example option that is really long to show what should be done to handle long text',
  },
  { id: 'option-1', text: 'Option 1' },
  { id: 'option-2', text: 'Option 2' },
  { id: 'option-3', text: 'Option 3 - a disabled item', disabled: true },
  { id: 'option-4', text: 'Option 4' },
  { id: 'option-5', text: 'Option 5' },
];

const itemToString = (item: Item) => item.text;

const meta = preview.type<{ args: MultiSelectSignature<Item>['Args'] }>().meta({
  title: 'Components/MultiSelect/Feature Flag',
  component: MultiSelect,
  decorators: [withFeatureFlags],
  parameters: {
    a11y: {
      // WCAG 1.4.3 exempts inactive components from contrast minimums; axe
      // can't tell a disabled item is inactive.
      context: { exclude: ['.cds--list-box__menu-item[disabled]'] },
    },
    docs: {
      description: {
        component:
          'With the `enable-v12-dynamic-floating-styles` flag, Floating UI positions the MultiSelect\'s menu on its `@direction` side, as wide as the field and no taller than the room there, so an ancestor doesn\'t clip it. With `@autoAlign` or the `enable-v12-autoalign` flag, it also flips to the side with room and hides when the field scrolls out of view. This page turns every flag on, as Carbon React\'s does, so it auto-aligns too: set `autoAlign` to false to see the floating flag alone. To turn on just this one:\n\n```hbs\n<FeatureFlags @enableV12DynamicFloatingStyles={{true}}>\n  <MultiSelect @titleText="Label" @label="Choose options" @items={{this.items}} />\n</FeatureFlags>\n```',
      },
    },
    controls: {
      include: [
        'autoAlign',
        'clearSelectionDescription',
        'clearSelectionText',
        'direction',
        'disabled',
        'helperText',
        'hideLabel',
        'invalid',
        'invalidText',
        'label',
        'onChange',
        'size',
        'type',
        'useTitleInItem',
        'warn',
        'warnText',
      ],
    },
  },
  argTypes: {
    size: { control: 'select', options: ['sm', 'md', 'lg'] },
    autoAlign: { control: 'boolean' },
    direction: { control: 'radio', options: ['top', 'bottom'] },
    type: { control: 'radio', options: ['inline', 'default'] },
  },
  args: {
    items,
    itemToString,
    size: 'md',
    type: 'default',
    titleText: 'Multiselect title',
    disabled: false,
    hideLabel: false,
    invalid: false,
    warn: false,
    helperText: 'This is helper text',
    warnText: 'Warning message goes here',
    invalidText: 'Error message goes here',
    label: 'Multiselect Label',
    clearSelectionDescription: 'Total items selected: ',
    useTitleInItem: false,
    clearSelectionText: 'To clear selection, press Delete or Backspace,',
    direction: 'bottom',
    onChange: fn(),
  },
});

export const FloatingStyles = meta.story({
  render: (args) => <template>
    <MultiSelect
      @id="carbon-multiselect-example"
      @items={{args.items}}
      @itemToString={{args.itemToString}}
      @selectionFeedback="top-after-reopen"
      @titleText={{args.titleText}}
      @label={{args.label}}
      @helperText={{args.helperText}}
      @size={{args.size}}
      @type={{args.type}}
      @direction={{args.direction}}
      @autoAlign={{args.autoAlign}}
      @hideLabel={{args.hideLabel}}
      @useTitleInItem={{args.useTitleInItem}}
      @clearSelectionDescription={{args.clearSelectionDescription}}
      @clearSelectionText={{args.clearSelectionText}}
      @disabled={{args.disabled}}
      @invalid={{args.invalid}}
      @invalidText={{args.invalidText}}
      @warn={{args.warn}}
      @warnText={{args.warnText}}
      @onChange={{args.onChange}}
    />
  </template>,
});
