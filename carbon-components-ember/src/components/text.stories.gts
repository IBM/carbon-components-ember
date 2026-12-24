import { expect } from 'storybook/test';

import preview from '#storybook/preview.ts';
import '#storybook/styles/text.css';
import LayoutDirection from './layout-direction.gts';
import RadioButtonGroup from './radio-button/radio-button-group.gts';
import Text from './text.gts';
import TextDirection from './text-direction.gts';

import type { GetTextDirection } from './text-direction.gts';

// Carbon React parity gap: `UsageExamples` needs `Heading` (#452) and
// `ContentSwitcher`'s `Switch` (#421). Dropdown's default block is React's
// `itemToElement`.

const meta = preview.meta({
  title: 'Preview/preview_Text',
  component: Text,
  subcomponents: { TextDirection },
  parameters: {
    docs: {
      description: {
        component: `\`Text\` renders content wrapped in an element with the appropriate \`dir\` attribute set (\`auto\` by default), so that bidirectional text (mixing left-to-right and right-to-left scripts) is displayed and aligned correctly. Use \`@as\` to change the element (defaults to \`span\`).

\`TextDirection\` sets the text direction in part of the page, and its \`@getTextDirection\` decides the direction of each text inside. Components render their own labels and other text arguments with a \`dir\` too, so they follow it. What you pass to a component in a block may not have one: use \`Text\` there.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/text.gts)`,
      },
    },
  },
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`Text` sets the `dir` attribute on its content, `auto` unless `@dir` says otherwise, so right-to-left text lines up on its own.',
      },
    },
  },
  render: () => <template>
    <p>
      <Text>Hello world</Text>
    </p>
    <p>
      <Text>لكن لا بد أن أوضح لك أن كل</Text>
    </p>
  </template>,
});

export const LayoutAndText = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`LayoutDirection` sets the layout direction of what it wraps, independently of the text direction: a right-to-left `LayoutDirection` inside a left-to-right one.',
      },
    },
  },
  render: () => <template>
    <LayoutDirection @dir="ltr">
      <p>
        Ipsum ipsa repellat doloribus magni architecto totam Laborum maxime
        ratione nobis voluptatibus facilis nostrum, necessitatibus magnam Maxime
        esse consequatur nemo sit repellat Dignissimos rem nobis hic
        reprehenderit ducimus? Fuga voluptatem?
      </p>
      <LayoutDirection @dir="rtl">
        <Text @as="p">
          المغلوطة حول استنكار النشوة وتمجيد الألم نشأت بالفعل، وسأعرض لك
          التفاصيل لتكتشف حقيقة وأساس تلك السعادة البشرية، فلا أحد يرفض أو يكره
          أو يتجنب الشعور بالسعادة، ولكن بفضل هؤ.
        </Text>
      </LayoutDirection>
      <p>
        Ipsum ipsa repellat doloribus magni architecto totam Laborum maxime
        ratione nobis voluptatibus facilis nostrum, necessitatibus magnam Maxime
        esse consequatur nemo sit repellat Dignissimos rem nobis hic
        reprehenderit ducimus? Fuga voluptatem?
      </p>
    </LayoutDirection>
  </template>,
});

const legendText = 'הכותרת שלי!';

const legendLeftToRight: GetTextDirection = (text) =>
  text === legendText ? 'ltr' : 'auto';

export const SetTextDirection = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          "`TextDirection` sets the text direction in part of the page. Its `@getTextDirection` gets each text inside, the components' own labels too, and returns its direction: here `ltr` for the legend.",
      },
    },
  },
  render: () => <template>
    <TextDirection @getTextDirection={{legendLeftToRight}}>
      <RadioButtonGroup
        class="text-story__group"
        @legendText={{legendText}}
        @name="radio-button-group"
        @defaultSelected="radio-1"
        as |Radio|
      >
        <Radio @labelText="שלום עולם Option 1" @value="radio-1" />
        <Radio @labelText="שלום עולם Option 2" @value="radio-2" />
        <Radio @labelText="שלום עולם Option 3" @value="radio-3" />
      </RadioButtonGroup>
    </TextDirection>
  </template>,
});

SetTextDirection.test(
  'sets the direction of the legend',
  async ({ canvas }) => {
    await expect(canvas.getByText(legendText)).toHaveAttribute('dir', 'ltr');
    await expect(canvas.getByText('שלום עולם Option 1')).toHaveAttribute(
      'dir',
      'auto',
    );
  },
);
