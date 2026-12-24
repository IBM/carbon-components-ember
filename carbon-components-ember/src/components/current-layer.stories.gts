import { expect } from 'storybook/test';

import preview from '#storybook/preview.ts';
import CurrentLayer from './current-layer.gts';
import Layer from './layer.gts';

// Carbon React has no page for this: it's the `useLayer` hook, whose story is
// in Components/Layer.

const meta = preview.meta({
  title: 'Components/Layer/CurrentLayer',
  component: CurrentLayer,
  parameters: {
    docs: {
      description: {
        component: `Yields the \`level\` of the layer it's on, as Carbon React's \`useLayer\` hook returns it: what a \`Layer\` in its place would have. Use it in a component that has to differ from layer to layer in more than Carbon's layer tokens, which already follow the \`Layer\`. It renders no element.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/current-layer.gts)`,
      },
    },
  },
  render: () => <template>
    <Layer>
      <CurrentLayer as |layer|>
        <p>Level {{layer.level}}</p>
      </CurrentLayer>
    </Layer>
  </template>,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'Inside a `Layer`, the level is `2`. Outside every one it is `1`, and it stops at `2`.',
      },
    },
  },
});

Default.test('yields the level', async ({ canvas }) => {
  await expect(canvas.getByText('Level 2')).toBeInTheDocument();
});
