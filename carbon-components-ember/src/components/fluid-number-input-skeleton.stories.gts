import preview from '#storybook/preview.ts';
import FluidNumberInputSkeleton from './fluid-number-input-skeleton.gts';

// Carbon React has no stories of its own for FluidNumberInputSkeleton: it's
// the `Skeleton` story of Components/Fluid Components/FluidNumberInput.

const meta = preview.meta({
  title:
    'Components/Fluid Components/FluidNumberInput/FluidNumberInputSkeleton',
  component: FluidNumberInputSkeleton,
  parameters: {
    docs: {
      description: {
        component:
          'A loading placeholder for a `FluidNumberInput`. It takes no arguments; any attributes are applied to its root `<div>`.',
      },
    },
  },
});

export const Default = meta.story();
