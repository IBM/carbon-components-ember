import { RenderStory } from 'ember-storybook';
import { expect } from 'storybook/test';
import BookmarkSvg from '@carbon/icons/es/bookmark/32';

import preview from '#storybook/preview.ts';
import Icon, { registerIcon } from './icon.gts';
import Bee from './icons/bee.ts';
import Bookmark from './icons/bookmark.ts';
import Edit from './icons/edit.ts';
import Information from './icons/information.ts';
import Task from './icons/task.ts';

import '#storybook/styles/icon.css';

import type { Decorator } from 'ember-storybook';
import type { IconSignature } from './icon.gts';

// Carbon React parity: mirrors Elements/Icons' `Default` and
// `WithRelativeSize` stories, which render `@carbon/icons-react`'s
// components. The rest show the generated icon components exported from
// `carbon-components-ember/icons`, and the base `Icon` for SVGs registered
// by name.

// Like the decorator on Carbon React's page: the size, then the icon.
const sizeLabel = (size: IconSignature['Args']['size']) => {
  if (typeof size === 'number') {
    return size === 16 ? `${size} pixel (default)` : `${size} pixel`;
  }

  return size?.includes('rem') ? `${size} (responsive)` : size;
};

const withSizeHeading: Decorator<IconSignature['Args']> = (
  Story,
  context,
) => <template>
  <section class="icon-story__example">
    <h2>{{sizeLabel context.args.size}}</h2>
    <RenderStory @story={{Story}} @args={{context.args}} />
  </section>
</template>;

const meta = preview.type<{ args: IconSignature['Args'] }>().meta({
  title: 'Elements/Icons',
  component: Icon,
  parameters: {
    docs: {
      description: {
        component: `Every icon in \`@carbon/icons\` is a component exported from \`carbon-components-ember/icons\` (\`<Bee />\`), as \`@carbon/icons-react\` exports them. Find one by what it shows in the [icon library](?path=/story/elements-icon-library--default), and copy its import. \`@size\` takes a number, in pixels, 16 by default, or a string with a unit: \`<Edit @size="1rem" />\` scales with the browser's font size, which helps people who make text bigger. A component that renders an icon you give it as \`@renderIcon\` takes one with its size bound the same way: \`@renderIcon={{component Edit size="1rem"}}\`. \`class\`, \`aria-label\`, other attributes and modifiers go on the icon's \`<svg>\`; without a label, it's hidden from screen readers. A label that changes, or arrives late, goes in \`@ariaLabel\`.\n\nTo render an SVG from \`@carbon/icons\` by name, register it with \`registerIcon(name, svg)\` and render \`<Icon @icon="name" />\`.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/icon.gts) | [Usage guidelines](https://carbondesignsystem.com/elements/icons/usage/)`,
      },
    },
  },
});

export const Default = meta.story({
  args: { size: 16 },
  argTypes: {
    size: { control: 'select', options: [16, 20, 32] },
  },
  decorators: [withSizeHeading],
  parameters: {
    docs: {
      description: {
        story:
          'Each icon is a component, rendered at 16px by default. `@size` takes a number of pixels.',
      },
    },
    controls: { include: ['size'] },
  },
  render: (args) => <template><Bee @size={{args.size}} /></template>,
});

Default.test('renders the icon at its size', async ({ canvasElement }) => {
  const svg = canvasElement.querySelector('svg');

  await expect(svg).toHaveAttribute('width', '16');
  await expect(svg).toHaveAttribute('height', '16');
  await expect(canvasElement.querySelector('h2')).toHaveTextContent(
    '16 pixel (default)',
  );
});

export const WithRelativeSize = meta.story({
  args: { size: '1rem' },
  argTypes: { size: { control: 'text' } },
  decorators: [withSizeHeading],
  parameters: {
    docs: {
      description: {
        story:
          '`@size` also takes a string with a unit. `@size="1rem"` scales the icon with the browser\'s font size.',
      },
    },
    controls: { include: ['size'] },
  },
  render: (args) => <template><Edit @size={{args.size}} /></template>,
});

WithRelativeSize.test(
  'scales with the font size',
  async ({ canvasElement }) => {
    const svg = canvasElement.querySelector('svg')!;
    const rem = parseFloat(getComputedStyle(document.documentElement).fontSize);

    await expect(svg).toHaveAttribute('width', '1rem');
    await expect(svg.getBoundingClientRect().width).toBe(rem);
  },
);

export const RegisteredByName = meta.story({
  args: { icon: 'bookmark' },
  render: (args) => {
    registerIcon('bookmark', BookmarkSvg);

    return <template>
      <Icon @icon={{args.icon}} @size={{args.size}} />
    </template>;
  },
  parameters: {
    docs: {
      description: {
        story:
          "An SVG from `@carbon/icons` registered with `registerIcon('bookmark', Bookmark32)` and rendered by name.",
      },
    },
  },
});

RegisteredByName.test(
  'renders the registered SVG',
  async ({ canvasElement }) => {
    const svg = canvasElement.querySelector('svg');

    await expect(svg).not.toBeNull();
    await expect(svg).toHaveAttribute('aria-hidden', 'true');
  },
);

export const IconComponents = meta.story({
  args: { size: 32 },
  parameters: {
    docs: {
      description: {
        story:
          'Icons at the size the control sets. A size an icon has no artwork for scales its 32px drawing, as in `@carbon/icons-react`.',
      },
    },
  },
  render: (args) => <template>
    <Bookmark @size={{args.size}} />
    <Task @size={{args.size}} />
    <Information @size={{args.size}} />
  </template>,
});

export const Sizes = meta.story({
  render: () => <template>
    <Bookmark @size={{16}} />
    <Bookmark @size={{20}} />
    <Bookmark @size={{24}} />
    <Bookmark @size={{32}} />
  </template>,
});
