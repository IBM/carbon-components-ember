import { expect } from 'storybook/test';

import preview from '#storybook/preview.ts';
import LayoutDirection from './layout-direction.gts';
import Text from './text.gts';
import TextDirection from './text-direction.gts';

const meta = preview.meta({
  title: 'Preview/preview_Text/TextDirection',
  component: TextDirection,
  parameters: {
    docs: {
      description: {
        component:
          'Tells the `Text`s inside the direction around them, so one with the same `@dir` has no `dir` of its own, or decides the direction of each with `@getTextDirection`. It renders no element: for the direction of the layout, use `LayoutDirection`.',
      },
    },
  },
  argTypes: {
    dir: { control: 'inline-radio', options: ['ltr', 'rtl', 'auto'] },
  },
  args: {
    dir: 'rtl',
  },
  render: (args) => <template>
    <LayoutDirection @dir="rtl">
      <TextDirection
        @dir={{args.dir}}
        @getTextDirection={{args.getTextDirection}}
      >
        <Text @as="p" @dir="rtl">
          المغلوطة حول استنكار النشوة وتمجيد الألم نشأت بالفعل، وسأعرض لك
          التفاصيل لتكتشف حقيقة وأساس تلك السعادة البشرية.
        </Text>
        <Text @as="p">Hello world</Text>
      </TextDirection>
    </LayoutDirection>
  </template>,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'The page around the texts is right to left. The first one is too, so it has no `dir`. The second one follows its own text.',
      },
    },
  },
});

Default.test(
  'a text has a direction only where it needs one',
  async ({ canvas }) => {
    await expect(canvas.getByText(/المغلوطة/)).not.toHaveAttribute('dir');
    await expect(canvas.getByText('Hello world')).toHaveAttribute(
      'dir',
      'auto',
    );
  },
);
