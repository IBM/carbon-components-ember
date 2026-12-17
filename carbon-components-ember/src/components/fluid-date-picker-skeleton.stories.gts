import preview from '#storybook/preview.ts';
import FluidDatePickerSkeleton from './fluid-date-picker-skeleton.gts';

// Carbon React has no stories of its own for FluidDatePickerSkeleton: it's
// the `Skeleton` story of Components/Fluid Components/FluidDatePicker.

const meta = preview.meta({
  title: 'Components/Fluid Components/FluidDatePicker/FluidDatePickerSkeleton',
  component: FluidDatePickerSkeleton,
  parameters: {
    docs: {
      description: {
        component:
          'A loading placeholder for a `FluidDatePicker`. `@datePickerType` picks the variant it mimics: `simple` has no calendar icon, `range` has two fields. Any attributes are applied to its root `<div>`.',
      },
    },
  },
  argTypes: {
    datePickerType: {
      control: 'inline-radio',
      options: ['simple', 'single', 'range'],
    },
  },
});

export const Default = meta.story();

export const Simple = meta.story({ args: { datePickerType: 'simple' } });

export const Range = meta.story({ args: { datePickerType: 'range' } });
