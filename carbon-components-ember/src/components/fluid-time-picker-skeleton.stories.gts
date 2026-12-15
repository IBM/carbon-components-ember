import preview from '#storybook/preview.ts';
import FluidTimePickerSkeleton from './fluid-time-picker-skeleton.gts';

// Carbon React has no stories of its own for FluidTimePickerSkeleton: it's
// the `Skeleton` story of Components/Fluid Components/FluidTimePicker.

const meta = preview.meta({
  title: 'Components/Fluid Components/FluidTimePicker/FluidTimePickerSkeleton',
  component: FluidTimePickerSkeleton,
  parameters: {
    docs: {
      description: {
        component:
          'A loading placeholder for a `FluidTimePicker`: the time field and two selects, or one with `@isOnlyTwo`. Any attributes are applied to its root `<div>`.',
      },
    },
  },
  args: { isOnlyTwo: false },
});

export const Default = meta.story();

export const IsOnlyTwo = meta.story({ args: { isOnlyTwo: true } });
