import { withFeatureFlags } from '#storybook/decorators.gts';
import preview from '#storybook/preview.ts';
import ComboButton from '../combo-button.gts';

import type { ComboButtonSignature } from '../combo-button.gts';

const meta = preview.type<{ args: ComboButtonSignature['Args'] }>().meta({
  title: 'Components/ComboButton/Feature Flag',
  component: ComboButton,
  decorators: [withFeatureFlags],
  parameters: {
    docs: {
      description: {
        component:
          "With the `enable-v12-dynamic-floating-styles` flag, the ComboButton's menu stays on its `@menuAlignment` side rather than flipping when there's no room, and stays shown when the ComboButton is scrolled out of view inside its container. This page turns every flag on, as Carbon React's does.",
      },
    },
    controls: { include: ['menuAlignment'] },
  },
  args: {
    label: 'Primary action',
    menuAlignment: 'bottom',
  },
  argTypes: {
    menuAlignment: { control: 'radio', options: ['top', 'bottom'] },
  },
});

export const FloatingStyles = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'With the `enable-v12-dynamic-floating-styles` flag, `@menuAlignment` (`top` or `bottom`) sets the side the menu opens on, and it stays there when there is no room.',
      },
    },
  },
  render: (args) => <template>
    <ComboButton
      @label={{args.label}}
      @menuAlignment={{args.menuAlignment}}
      as |MenuItem|
    >
      <MenuItem @label="Second action with a long label description" />
      <MenuItem @label="Third action" />
      <MenuItem @label="Fourth action" @disabled={{true}} />
    </ComboButton>
  </template>,
});
