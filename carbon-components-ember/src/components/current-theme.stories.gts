import { expect } from 'storybook/test';

import preview from '#storybook/preview.ts';
import CurrentTheme from './current-theme.gts';
import Theme from './theme.gts';

// Carbon React has no page for this: it's the `useTheme` hook, whose story is
// in Components/Theme.

const meta = preview.meta({
  title: 'Components/Theme/CurrentTheme',
  component: CurrentTheme,
  parameters: {
    docs: {
      description: {
        component: `Yields the \`theme\` it's in and whether that's a dark one, as Carbon React's \`useTheme\` hook returns them: the nearest \`Theme\`'s, or else the app's, from the \`carbon.theme\` service. Use it in a component that has to differ from theme to theme in more than Carbon's tokens, such as one with an image for dark themes. It renders no element.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/current-theme.gts)`,
      },
    },
  },
  render: () => <template>
    <Theme @theme="g100">
      <CurrentTheme as |current|>
        <p>{{current.theme}}, a {{if current.isDark "dark" "light"}} theme</p>
      </CurrentTheme>
    </Theme>
  </template>,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story: 'Inside a `Theme`, it yields the theme that one sets.',
      },
    },
  },
});

Default.test("yields the Theme's theme", async ({ canvas }) => {
  await expect(canvas.getByText(/a dark theme/)).toHaveTextContent('g100');
});
