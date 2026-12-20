import { withFeatureFlags } from '#storybook/decorators.gts';
import preview from '#storybook/preview.ts';
import MenuButton from '../menu-button.gts';

import type { MenuButtonSignature } from '../menu-button.gts';

const meta = preview.type<{ args: MenuButtonSignature['Args'] }>().meta({
  title: 'Components/MenuButton/Feature Flag',
  component: MenuButton,
  decorators: [withFeatureFlags],
  parameters: {
    docs: {
      description: {
        component:
          "With the `enable-v12-dynamic-floating-styles` flag, the MenuButton's menu stays on its `@menuAlignment` side rather than flipping when there's no room. This page turns every flag on, as Carbon React's does.",
      },
    },
    controls: { include: ['label', 'menuAlignment'] },
  },
  args: {
    label: 'Actions',
    menuAlignment: 'bottom',
  },
  argTypes: {
    label: { control: 'text' },
    menuAlignment: { control: 'radio', options: ['top', 'bottom'] },
  },
});

export const FloatingStyles = meta.story({
  render: (args) => <template>
    <MenuButton
      @label={{args.label}}
      @menuAlignment={{args.menuAlignment}}
      as |MenuItem|
    >
      <MenuItem @label="First action" />
      <MenuItem
        @label="Second action that is a longer item to test overflow and title."
      />
      <MenuItem @label="Third action" @disabled={{true}} />
    </MenuButton>
  </template>,
});
