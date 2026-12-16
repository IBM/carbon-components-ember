import preview from '#storybook/preview.ts';
import FluidDropdownSkeleton from './fluid-dropdown-skeleton.gts';

// Carbon React has no stories of its own for FluidDropdownSkeleton: it's the
// `Skeleton` story of Components/Fluid Components/FluidDropdown.

const meta = preview.meta({
  title: 'Components/Fluid Components/FluidDropdown/FluidDropdownSkeleton',
  component: FluidDropdownSkeleton,
  parameters: {
    docs: {
      description: {
        component:
          'A loading placeholder for a `FluidDropdown`. It takes no arguments; any attributes are applied to its root `<div>`.',
      },
    },
  },
});

export const Default = meta.story();
