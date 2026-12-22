import { fn } from 'storybook/test';

import { withFeatureFlags } from '#storybook/decorators.gts';
import preview from '#storybook/preview.ts';
import ComboBox from '../combo-box.gts';

import '#storybook/styles/combo-box/feature-flag.css';

import type { ComboBoxSignature } from '../combo-box.gts';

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
  { id: 'option-3', text: 'Option 3', disabled: true },
  { id: 'option-4', text: 'Option 4' },
  { id: 'option-5', text: 'Option 5' },
];

const itemToString = (item: Item) => item.text;

const meta = preview.type<{ args: ComboBoxSignature<Item>['Args'] }>().meta({
  title: 'Components/ComboBox/Feature Flag',
  component: ComboBox,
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
          "With the `enable-v12-dynamic-floating-styles` flag, Floating UI positions the ComboBox's menu on its `@direction` side, as wide as the field, so an ancestor doesn't clip it. With `@autoAlign` or the `enable-v12-autoalign` flag, it also flips to the side with room and hides when the field scrolls out of view. This page turns every flag on, as Carbon React's does, so it auto-aligns too: set `autoAlign` to false to see the floating flag alone. To turn on just this one:\n\n```hbs\n<FeatureFlags @enableV12DynamicFloatingStyles={{true}}>\n  <ComboBox @titleText=\"Label\" @items={{this.items}} />\n</FeatureFlags>\n```",
      },
    },
    controls: { include: ['autoAlign', 'direction'] },
  },
  argTypes: {
    autoAlign: { control: 'boolean' },
    direction: { control: 'radio', options: ['top', 'bottom'] },
  },
  args: {
    items,
    itemToString,
    direction: 'bottom',
    onChange: fn(),
  },
});

export const FloatingStyles = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          "With `enable-v12-dynamic-floating-styles` on, Floating UI positions the menu on the `@direction` side, as wide as the field, so an ancestor doesn't clip it. This page turns every flag on, so `@autoAlign` is on too: set it to false to see the floating flag alone.",
      },
    },
  },
  render: (args) => <template>
    <div class="combo-box-feature-flag-story__container">
      <ComboBox
        @id="carbon-combobox"
        @items={{args.items}}
        @itemToString={{args.itemToString}}
        @titleText="Label"
        @helperText="Helper text"
        @invalidText="Error message goes here"
        @warnText="Warning message goes here"
        @direction={{args.direction}}
        @autoAlign={{args.autoAlign}}
        @onChange={{args.onChange}}
      />
    </div>
  </template>,
});
