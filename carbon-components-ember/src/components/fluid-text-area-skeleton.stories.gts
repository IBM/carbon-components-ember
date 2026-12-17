import preview from '#storybook/preview.ts';
import FluidTextAreaSkeleton from './fluid-text-area-skeleton.gts';

// Carbon React has no stories of its own for FluidTextAreaSkeleton: it's the
// `Skeleton` story of Components/Fluid Components/FluidTextArea.

const meta = preview.meta({
  title: 'Components/Fluid Components/FluidTextArea/FluidTextAreaSkeleton',
  component: FluidTextAreaSkeleton,
  parameters: {
    docs: {
      description: {
        component:
          'A loading placeholder for a `FluidTextArea`. It takes no arguments; any attributes are applied to its root `<div>`.',
      },
    },
  },
});

export const Default = meta.story();
