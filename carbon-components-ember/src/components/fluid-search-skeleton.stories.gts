import preview from '#storybook/preview.ts';
import FluidSearchSkeleton from './fluid-search-skeleton.gts';

// Carbon React has no stories of its own for FluidSearchSkeleton: it's the
// `Skeleton` story of Components/Fluid Components/FluidSearch.

const meta = preview.meta({
  title: 'Components/Fluid Components/FluidSearch/FluidSearchSkeleton',
  component: FluidSearchSkeleton,
  parameters: {
    docs: {
      description: {
        component:
          'A loading placeholder for a `FluidSearch`. It takes no arguments; any attributes are applied to its root `<div>`.',
      },
    },
  },
});

export const Default = meta.story();
