import { expect } from 'storybook/test';

import preview from '#storybook/preview.ts';
import CurrentLayer from './current-layer.gts';
import Layer from './layer.gts';

import '#storybook/styles/layer.css';

import type { LayerSignature } from './layer.gts';

// `label` isn't one of Layer's args: it's the text rendered on each layer.
const meta = preview
  .type<{ args: LayerSignature['Args'] & { label: string } }>()
  .meta({
    title: 'Components/Layer',
    component: Layer,
    subcomponents: { CurrentLayer },
    parameters: {
      controls: { include: ['label'] },
      docs: {
        description: {
          component: `The \`Layer\` component renders content on a specific Carbon layer. Each layer has a set of token values associated with it, which other components (like \`Tile\`) key off of to determine their own background. You can use these tokens directly, or use contextual tokens from Carbon's styles package like \`$layer\` or \`$field\`.

A \`Layer\` inside another is one level up, to three levels deep; past that, the level stays at the third. A \`Theme\` starts again from the page's level. \`CurrentLayer\` tells a component which level it's on, as Carbon React's \`useLayer\` hook does.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/layer.gts)`,
        },
      },
    },
    args: {
      label: 'Workspace settings',
    },
    argTypes: {
      label: { control: { type: 'text' } },
    },
    render: (args) => <template>
      <div class="layer-story__box">{{args.label}}</div>
      <Layer>
        <div class="layer-story__box">{{args.label}}</div>
        <Layer>
          <div class="layer-story__box">{{args.label}}</div>
        </Layer>
      </Layer>
    </template>,
  });

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'Each `Layer` renders what it holds on the next layer, so nested `Layer`s step through the layer tokens. The first box is outside any `Layer`.',
      },
    },
  },
});

export const WithBackground = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          "Passing `@withBackground` applies a background color using the layer's background token, so you don't need to set one manually.",
      },
    },
  },
  render: (args) => <template>
    <div class="layer-story__box-no-background">{{args.label}}</div>
    <Layer @withBackground={{true}}>
      <div class="layer-story__box-no-background">{{args.label}}</div>
      <Layer @withBackground={{true}}>
        <div class="layer-story__box-no-background">{{args.label}}</div>
      </Layer>
    </Layer>
  </template>,
});

export const CustomLevel = meta.story({
  args: {
    level: 2,
  },
  argTypes: {
    level: { control: { type: 'select' }, options: [0, 1, 2] },
  },
  parameters: {
    controls: { include: ['label', 'level'] },
    docs: {
      description: {
        story: 'Override the rendered level with `@level` (`0`, `1`, or `2`).',
      },
    },
  },
  render: (args) => <template>
    <Layer @level={{args.level}}>
      <div class="layer-story__box">{{args.label}}</div>
    </Layer>
  </template>,
});

export const ResetLevel = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'A nested `Layer` can use `@level` to reset back to the first layer regardless of nesting.',
      },
    },
  },
  render: (args) => <template>
    <Layer>
      <div class="layer-story__box">{{args.label}} (layer two)</div>
      <Layer @level={{0}}>
        <div class="layer-story__box">{{args.label}} (reset to layer one)</div>
      </Layer>
    </Layer>
  </template>,
});

export const UseLayer = meta.story({
  name: 'useLayer',
  args: {
    label: 'Current layer level',
  },
  parameters: {
    docs: {
      description: {
        story:
          "`CurrentLayer` yields the `level` of the layer it's on, like React's `useLayer` hook, however deep inside the `Layer` it is.",
      },
    },
  },
  render: (args) => <template>
    <CurrentLayer as |layer|>
      <div class="layer-story__box">{{args.label}}: {{layer.level}}</div>
    </CurrentLayer>
    <Layer>
      <CurrentLayer as |layer|>
        <div class="layer-story__box">{{args.label}}: {{layer.level}}</div>
      </CurrentLayer>
    </Layer>
  </template>,
});

UseLayer.test(
  'reads the level outside and inside a Layer',
  async ({ canvas }) => {
    const [outside, inside] = canvas.getAllByText(/^Current layer level/);

    await expect(outside).toHaveTextContent('Current layer level: 1');
    await expect(inside).toHaveTextContent('Current layer level: 2');
  },
);
