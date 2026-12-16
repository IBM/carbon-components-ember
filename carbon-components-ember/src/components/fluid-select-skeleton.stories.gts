import preview from '#storybook/preview.ts';
import FluidSelectSkeleton from './fluid-select-skeleton.gts';

// Carbon React has no stories of its own for FluidSelectSkeleton: it's the
// `Skeleton` story of Components/Fluid Components/FluidSelect.

const meta = preview.meta({
  title: 'Components/Fluid Components/FluidSelect/FluidSelectSkeleton',
  component: FluidSelectSkeleton,
  parameters: {
    docs: {
      description: {
        component:
          'A loading placeholder for a `FluidSelect`. It takes no arguments; any attributes are applied to its root `<div>`.',
      },
    },
  },
});

export const Default = meta.story();
