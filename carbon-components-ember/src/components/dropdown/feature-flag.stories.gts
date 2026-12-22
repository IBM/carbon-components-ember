import { fn } from 'storybook/test';

import { withFeatureFlags } from '#storybook/decorators.gts';
import preview from '#storybook/preview.ts';
import Dropdown from '../dropdown.gts';

import '#storybook/styles/dropdown/feature-flag.css';

import type { DropdownSignature } from '../dropdown.gts';

interface Item {
  text: string;
  disabled?: boolean;
}

const items: Item[] = [
  { text: 'Lorem, ipsum dolor sit amet consectetur adipisicing elit.' },
  { text: 'Option 1' },
  { text: 'Option 2' },
  { text: 'Option 3', disabled: true },
  { text: 'Option 4' },
  { text: 'Option 5' },
  { text: 'Option 6' },
  { text: 'Option 7' },
  { text: 'Option 8' },
];

const itemToString = (item: Item) => item.text;

const meta = preview.type<{ args: DropdownSignature<Item>['Args'] }>().meta({
  title: 'Components/Dropdown/Feature Flag',
  component: Dropdown,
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
          'With the `enable-v12-dynamic-floating-styles` flag, Floating UI positions the Dropdown\'s menu on its `@direction` side, as wide as the field and no taller than the room there, so an ancestor doesn\'t clip it. With `@autoAlign` or the `enable-v12-autoalign` flag, it also flips to the side with room and hides when the field scrolls out of view. This page turns every flag on, as Carbon React\'s does, so it auto-aligns too: set `autoAlign` to false to see the floating flag alone. To turn on just this one:\n\n```hbs\n<FeatureFlags @enableV12DynamicFloatingStyles={{true}}>\n  <Dropdown @titleText="Label" @label="Choose an option" @items={{this.items}} />\n</FeatureFlags>\n```',
      },
    },
    controls: {
      include: [
        'autoAlign',
        'direction',
        'disabled',
        'helperText',
        'hideLabel',
        'invalid',
        'invalidText',
        'label',
        'onChange',
        'readOnly',
        'size',
        'titleText',
        'type',
        'warn',
        'warnText',
      ],
    },
  },
  argTypes: {
    autoAlign: { control: 'boolean' },
    direction: { control: 'radio', options: ['top', 'bottom'] },
    size: { control: 'select', options: ['xs', 'sm', 'md', 'lg'] },
    type: { control: 'select', options: ['default', 'inline'] },
  },
  args: {
    items,
    itemToString,
    initialSelectedItem: items[1],
    direction: 'bottom',
    disabled: false,
    helperText: 'Helper text',
    hideLabel: false,
    invalid: false,
    invalidText: 'Error message goes here',
    label: 'Option 1',
    readOnly: false,
    size: 'md',
    titleText: 'Label',
    type: 'default',
    warn: false,
    warnText: 'Warning message goes here',
    onChange: fn(),
  },
});

export const FloatingStyles = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          "With `enable-v12-dynamic-floating-styles`, Floating UI positions the menu with fixed positioning, so an ancestor that clips its overflow doesn't clip it. Set `autoAlign` to false to see the flag alone.",
      },
    },
  },
  render: (args) => <template>
    <div class="dropdown-feature-flag-story__container">
      <Dropdown
        @id="default"
        @items={{args.items}}
        @itemToString={{args.itemToString}}
        @initialSelectedItem={{args.initialSelectedItem}}
        @titleText={{args.titleText}}
        @label={{args.label}}
        @helperText={{args.helperText}}
        @hideLabel={{args.hideLabel}}
        @size={{args.size}}
        @type={{args.type}}
        @direction={{args.direction}}
        @autoAlign={{args.autoAlign}}
        @disabled={{args.disabled}}
        @readOnly={{args.readOnly}}
        @invalid={{args.invalid}}
        @invalidText={{args.invalidText}}
        @warn={{args.warn}}
        @warnText={{args.warnText}}
        @onChange={{args.onChange}}
      />
    </div>
  </template>,
});
