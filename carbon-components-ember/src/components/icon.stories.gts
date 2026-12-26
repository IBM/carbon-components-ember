import { RenderStory } from 'ember-storybook';
import { expect } from 'storybook/test';
import BookmarkSvg from '@carbon/icons/es/bookmark/32';

import preview from '#storybook/preview.ts';
import Icon, { registerIcon } from './icon.gts';
import Bee from './icons/bee.ts';
import Edit from './icons/edit.ts';
// eslint-disable-next-line no-restricted-imports -- the gallery story lists every icon
import * as Icons from '../icons.ts';

import '#storybook/styles/icon.css';

import type { Decorator } from 'ember-storybook';
import type { IconSignature } from './icon.gts';

// Carbon React parity: mirrors Elements/Icons' `Default` and
// `WithRelativeSize` stories, which render `@carbon/icons-react`'s
// components. The rest show the generated icon components exported from
// `carbon-components-ember/icons`, and the base `Icon` for SVGs registered
// by name.

const ICONS = Object.entries(
  Icons as unknown as Record<string, typeof Icon>,
).map(([name, component]) => ({ name, component }));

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

const meta = preview
  .type<{ args: IconSignature['Args'] & { filter?: string; limit?: number } }>()
  .meta({
    title: 'Elements/Icons',
    component: Icon,
    parameters: {
      docs: {
        description: {
          component: `Every icon in \`@carbon/icons\` is a component exported from \`carbon-components-ember/icons\` (\`<Bee />\`), as \`@carbon/icons-react\` exports them. \`@size\` takes a number, in pixels, 16 by default, or a string with a unit: \`<Edit @size="1rem" />\` scales with the browser's font size, which helps people who make text bigger. A component that renders an icon you give it as \`@renderIcon\` takes one with its size bound the same way: \`@renderIcon={{component Edit size="1rem"}}\`.\n\nTo render an SVG from \`@carbon/icons\` by name, register it with \`registerIcon(name, svg)\` and render \`<Icon @icon="name" />\`.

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
    <Icons.Bookmark @size={{args.size}} />
    <Icons.Task @size={{args.size}} />
    <Icons.Information @size={{args.size}} />
  </template>,
});

export const Sizes = meta.story({
  render: () => <template>
    <Icons.Bookmark @size={{16}} />
    <Icons.Bookmark @size={{20}} />
    <Icons.Bookmark @size={{24}} />
    <Icons.Bookmark @size={{32}} />
  </template>,
});

export const Loading = meta.story({
  args: { loading: true },
});

export const Gallery = meta.story({
  args: {
    filter: '',
    size: 32,
    limit: 200,
  },
  argTypes: {
    filter: { control: 'text', description: 'Filter icons by name' },
    limit: {
      control: { type: 'number', min: 1 },
      description: 'Render at most this many icons',
    },
    size: { control: 'select', options: [16, 20, 24, 32] },
  },
  parameters: {
    controls: { include: ['filter', 'size', 'limit'] },
    docs: {
      description: {
        story: `Every generated icon component exported from \`carbon-components-ember/icons\` (${ICONS.length} in total). Use the filter control to search by name.`,
      },
    },
  },
  render: (args) => {
    const term = (args.filter ?? '').trim().toLowerCase();
    const matching = ICONS.filter(({ name }) =>
      name.toLowerCase().includes(term),
    );
    const shown = matching.slice(0, args.limit ?? 200);

    return <template>
      <p class="cds--label">
        Showing
        {{shown.length}}
        of
        {{matching.length}}
        matching icons ({{ICONS.length}}
        total)
      </p>
      <ul class="icon-story__list">
        {{#each shown as |entry|}}
          <li class="icon-story__item">
            <entry.component @size={{args.size}} />
            <code class="icon-story__code">
              {{entry.name}}
            </code>
          </li>
        {{/each}}
      </ul>
    </template>;
  },
});

export const GalleryFiltered = Gallery.extend({
  args: { filter: 'bookmark' },
  parameters: {
    docs: {
      description: {
        story:
          'The gallery filtered to the icons whose names contain `bookmark`.',
      },
    },
  },
});

GalleryFiltered.test(
  'lists the icons matching the filter',
  async ({ canvas, canvasElement }) => {
    await expect(canvas.getAllByRole('listitem')).toHaveLength(3);
    await expect(canvasElement.querySelectorAll('svg')).toHaveLength(3);
    await expect(canvas.getByText('Bookmark')).toBeVisible();
    await expect(canvas.getByText('BookmarkAdd')).toBeVisible();
    await expect(canvas.getByText('BookmarkFilled')).toBeVisible();
    await expect(
      canvas.getByText(/Showing 3 of 3 matching icons/),
    ).toBeVisible();
  },
);
