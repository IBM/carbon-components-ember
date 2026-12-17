import preview from '#storybook/preview.ts';
import FluidMultiSelectSkeleton from './fluid-multi-select-skeleton.gts';

// Carbon React has no stories of its own for FluidMultiSelectSkeleton: it's the
// `Skeleton` story of Components/Fluid Components/FluidMultiSelect.

const meta = preview.meta({
  title:
    'Components/Fluid Components/FluidMultiSelect/FluidMultiSelectSkeleton',
  component: FluidMultiSelectSkeleton,
  parameters: {
    docs: {
      description: {
        component:
          'A loading placeholder for a `FluidMultiSelect`. It takes no arguments; any attributes are applied to its root `<div>`.',
      },
    },
  },
});

export const Default = meta.story();
