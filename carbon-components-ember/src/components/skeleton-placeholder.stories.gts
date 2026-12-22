import preview from '#storybook/preview.ts';
import SkeletonPlaceholder from './skeleton-placeholder.gts';
import style from 'ember-style-modifier';

// Carbon React parity gaps: none. React's `className` arg is covered by
// Ember's `...attributes` (pass `class=` directly).

const sizeStyle = (width: number, height: number) => ({
  width: `${width}px`,
  height: `${height}px`,
});

// `width`/`height` aren't SkeletonPlaceholder args (it has none): the story
// turns them into an inline style, like Carbon React's story does.
const meta = preview.type<{ args: { width: number; height: number } }>().meta({
  title: 'Components/Skeleton/SkeletonPlaceholder',
  component: SkeletonPlaceholder,
  parameters: {
    docs: {
      description: {
        component:
          'A generic placeholder block shown while content is loading. Size it with a `class`, or with the `{{style}}` modifier for a computed size.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/skeleton-placeholder.gts) | [Usage guidelines](https://www.carbondesignsystem.com/patterns/loading-pattern/#skeleton-states)',
      },
    },
  },
  argTypes: {
    height: {
      control: { type: 'range', min: 16, max: 400, step: 4 },
    },
    width: {
      control: { type: 'range', min: 16, max: 400, step: 4 },
    },
  },
  args: {
    height: 100,
    width: 100,
  },
  render: (args) => <template>
    <SkeletonPlaceholder {{style (sizeStyle args.width args.height)}} />
  </template>,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`SkeletonPlaceholder` stands in for an image or other block while it loads. Give it a size with a class or the `{{style}}` modifier, as this story does from its `width` and `height` controls.',
      },
    },
  },
});
