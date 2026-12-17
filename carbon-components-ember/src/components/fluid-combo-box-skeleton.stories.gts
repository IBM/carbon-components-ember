import preview from '#storybook/preview.ts';
import FluidComboBoxSkeleton from './fluid-combo-box-skeleton.gts';

// Carbon React has no stories of its own for FluidComboBoxSkeleton: it's the
// `Skeleton` story of Components/Fluid Components/FluidComboBox.

const meta = preview.meta({
  title: 'Components/Fluid Components/FluidComboBox/FluidComboBoxSkeleton',
  component: FluidComboBoxSkeleton,
  parameters: {
    docs: {
      description: {
        component:
          'A loading placeholder for a `FluidComboBox`. It takes no arguments; any attributes are applied to its root `<div>`.',
      },
    },
  },
});

export const Default = meta.story();
