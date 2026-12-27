import { RenderStory } from 'ember-storybook';
import { expect } from 'storybook/test';

import preview from '#storybook/preview.ts';
import Column from './column.gts';
import FlexGrid from './flex-grid.gts';
import Row from './row.gts';
import guide from './flex-grid.guide.md?raw';

import '#storybook/styles/grid/flex-grid.scss';

import type { TOC } from '@ember/component/template-only';

// Mirrors Carbon React's `Elements/FlexGrid` stories; `grid.stories.gts` covers
// the CSS Grid (`Elements/Grid`). React's `align` control is left out: alignment
// only applies to the CSS Grid.

const DemoContent: TOC<{ Blocks: { default: [] } }> = <template>
  <div class="grid-flex-grid-story__cell">
    {{yield}}
  </div>
</template>;

const meta = preview.meta({
  title: 'Elements/FlexGrid',
  component: FlexGrid,
  subcomponents: { Row, Column },
  parameters: {
    guide,
    docs: {
      description: {
        component:
          'The Flexbox flavour of the 2x Grid: a grid renders one or more `Row`s, and each `Row` renders one or more `Column`s. `Grid` renders it too when the `enable-css-grid` feature flag is off, as in Carbon React. See *Elements/Grid* for the column span shorthand and the CSS Grid.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/grid/flex-grid.gts) | [Usage guidelines](https://carbondesignsystem.com/elements/2x-grid/overview/)',
      },
    },
  },
  args: {
    condensed: false,
    fullWidth: false,
    narrow: false,
    withRowGap: false,
  },
  decorators: [
    (Story, context) => <template>
      <div class="grid-flex-grid-story__container">
        <RenderStory @story={{Story}} @args={{context.args}} />
      </div>
    </template>,
  ],
  render: (args) => <template>
    <FlexGrid
      @condensed={{args.condensed}}
      @fullWidth={{args.fullWidth}}
      @narrow={{args.narrow}}
      @withRowGap={{args.withRowGap}}
      as |g|
    >
      <g.Row>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
      </g.Row>
    </FlexGrid>
  </template>,
});

export const AutoColumns = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'A `Column` with no span arguments is an auto column: the columns of a `Row` share its width equally, so four of them take 25% each.',
      },
    },
  },
  render: (args) => <template>
    <FlexGrid
      @condensed={{args.condensed}}
      @fullWidth={{args.fullWidth}}
      @narrow={{args.narrow}}
      @withRowGap={{args.withRowGap}}
      as |g|
    >
      <g.Row>
        <g.Column><DemoContent>Span 25%</DemoContent></g.Column>
        <g.Column><DemoContent>Span 25%</DemoContent></g.Column>
        <g.Column><DemoContent>Span 25%</DemoContent></g.Column>
        <g.Column><DemoContent>Span 25%</DemoContent></g.Column>
      </g.Row>
    </FlexGrid>
  </template>,
});

AutoColumns.test(
  'renders flexbox rows and auto columns',
  async ({ canvasElement }) => {
    const row = canvasElement.querySelector('.cds--grid > .cds--row');

    await expect(row).not.toBeNull();
    await expect(row!.querySelectorAll(':scope > .cds--col')).toHaveLength(4);
  },
);

export const ResponsiveGrid = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`@sm`, `@md` and `@lg` set how many columns a `Column` spans at each breakpoint. A span of `0` hides the column at that breakpoint.',
      },
    },
  },
  render: (args) => <template>
    <FlexGrid
      @condensed={{args.condensed}}
      @fullWidth={{args.fullWidth}}
      @narrow={{args.narrow}}
      @withRowGap={{args.withRowGap}}
      as |g|
    >
      <g.Row>
        <g.Column @sm={{2}} @md={{4}} @lg={{6}}>
          <DemoContent>
            <p>Small: Span 2 of 4</p>
            <p>Medium: Span 4 of 8</p>
            <p>Large: Span 6 of 16</p>
          </DemoContent>
        </g.Column>
        <g.Column @sm={{2}} @md={{2}} @lg={{3}}>
          <DemoContent>
            <p>Small: Span 2 of 4</p>
            <p>Medium: Span 2 of 8</p>
            <p>Large: Span 3 of 16</p>
          </DemoContent>
        </g.Column>
        <g.Column @sm={{0}} @md={{2}} @lg={{3}}>
          <DemoContent>
            <p>Small: Span 0 of 4</p>
            <p>Medium: Span 2 of 8</p>
            <p>Large: Span 3 of 16</p>
          </DemoContent>
        </g.Column>
      </g.Row>
    </FlexGrid>
  </template>,
});

export const Offset = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'A breakpoint argument also takes `(hash span=… offset=…)` to offset a `Column` by some columns, here at `@sm`.',
      },
    },
  },
  render: (args) => <template>
    <FlexGrid
      @condensed={{args.condensed}}
      @fullWidth={{args.fullWidth}}
      @narrow={{args.narrow}}
      @withRowGap={{args.withRowGap}}
      as |g|
    >
      <g.Row>
        <g.Column @sm={{hash span=1 offset=3}}>
          <DemoContent>Small: offset 3</DemoContent>
        </g.Column>
        <g.Column @sm={{hash span=2 offset=2}}>
          <DemoContent>Small: offset 2</DemoContent>
        </g.Column>
        <g.Column @sm={{hash span=3 offset=1}}>
          <DemoContent>Small: offset 1</DemoContent>
        </g.Column>
        <g.Column @sm={{hash span=4 offset=0}}>
          <DemoContent>Small: offset 0</DemoContent>
        </g.Column>
      </g.Row>
    </FlexGrid>
  </template>,
});

export const Condensed = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`@condensed` turns the gutter into 1px. A `Row` takes `@condensed` too, to condense only that row.',
      },
    },
  },
  args: { condensed: true },
});

export const CondensedColumns = meta.story({
  render: (args) => <template>
    <FlexGrid
      @fullWidth={{args.fullWidth}}
      @withRowGap={{args.withRowGap}}
      as |g|
    >
      <g.Row>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
      </g.Row>
      <g.Row @condensed={{true}}>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
      </g.Row>
      <g.Row>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
      </g.Row>
    </FlexGrid>
  </template>,
});

export const Narrow = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`@narrow` hangs the grid 16px into the gutter. A `Row` takes `@narrow` too, to narrow only that row.',
      },
    },
  },
  args: { narrow: true },
});

export const NarrowColumns = meta.story({
  render: (args) => <template>
    <FlexGrid
      @fullWidth={{args.fullWidth}}
      @withRowGap={{args.withRowGap}}
      as |g|
    >
      <g.Row>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
      </g.Row>
      <g.Row @narrow={{true}}>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
      </g.Row>
      <g.Row>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
      </g.Row>
    </FlexGrid>
  </template>,
});

export const FullWidth = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          "`@fullWidth` removes the grid's maximum width, so it spans its container.",
      },
    },
  },
  args: { fullWidth: true },
});

export const MixedGutterModes = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`@narrow` and `@condensed` on a `Row` set the gutter mode of that row alone: a wide, a narrow and a condensed row in one `FlexGrid`.',
      },
    },
  },
  render: (args) => <template>
    <FlexGrid
      @fullWidth={{args.fullWidth}}
      @withRowGap={{args.withRowGap}}
      as |g|
    >
      <g.Row>
        <g.Column><DemoContent>Wide</DemoContent></g.Column>
        <g.Column><DemoContent>Wide</DemoContent></g.Column>
        <g.Column><DemoContent>Wide</DemoContent></g.Column>
        <g.Column><DemoContent>Wide</DemoContent></g.Column>
      </g.Row>
      <g.Row @narrow={{true}}>
        <g.Column><DemoContent>Narrow</DemoContent></g.Column>
        <g.Column><DemoContent>Narrow</DemoContent></g.Column>
        <g.Column><DemoContent>Narrow</DemoContent></g.Column>
        <g.Column><DemoContent>Narrow</DemoContent></g.Column>
      </g.Row>
      <g.Row @condensed={{true}}>
        <g.Column><DemoContent>Condensed</DemoContent></g.Column>
        <g.Column><DemoContent>Condensed</DemoContent></g.Column>
        <g.Column><DemoContent>Condensed</DemoContent></g.Column>
        <g.Column><DemoContent>Condensed</DemoContent></g.Column>
      </g.Row>
    </FlexGrid>
  </template>,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'The first docs-app example: a `FlexGrid` with one `Row` of auto columns, and one with responsive spans.',
      },
    },
  },
  render: (args) => <template>
    <FlexGrid
      @condensed={{args.condensed}}
      @fullWidth={{args.fullWidth}}
      @narrow={{args.narrow}}
      @withRowGap={{args.withRowGap}}
      as |g|
    >
      <g.Row>
        <g.Column><DemoContent>Column 1</DemoContent></g.Column>
        <g.Column><DemoContent>Column 2</DemoContent></g.Column>
        <g.Column><DemoContent>Column 3</DemoContent></g.Column>
        <g.Column><DemoContent>Column 4</DemoContent></g.Column>
      </g.Row>
    </FlexGrid>
    <br />
    <FlexGrid
      @condensed={{args.condensed}}
      @fullWidth={{args.fullWidth}}
      @narrow={{args.narrow}}
      @withRowGap={{args.withRowGap}}
      as |g|
    >
      <g.Row>
        <g.Column @sm={{2}} @md={{4}} @lg={{6}}>
          <DemoContent>Span 2 of 4 / 4 of 8 / 6 of 16</DemoContent>
        </g.Column>
        <g.Column @sm={{2}} @md={{4}} @lg={{10}}>
          <DemoContent>Span 2 of 4 / 4 of 8 / 10 of 16</DemoContent>
        </g.Column>
      </g.Row>
    </FlexGrid>
  </template>,
});

export const WithRowGap = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`@withRowGap` adds vertical space between the `Row`s that matches the gutter: 32px wide, 16px narrow, 1px condensed.',
      },
    },
  },
  args: { withRowGap: true },
  render: (args) => <template>
    <FlexGrid
      @condensed={{args.condensed}}
      @fullWidth={{args.fullWidth}}
      @narrow={{args.narrow}}
      @withRowGap={{args.withRowGap}}
      as |g|
    >
      <g.Row>
        <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
          <DemoContent>Row 1, Col 1</DemoContent>
        </g.Column>
        <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
          <DemoContent>Row 1, Col 2</DemoContent>
        </g.Column>
        <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
          <DemoContent>Row 1, Col 3</DemoContent>
        </g.Column>
        <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
          <DemoContent>Row 1, Col 4</DemoContent>
        </g.Column>
      </g.Row>
      <g.Row>
        <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
          <DemoContent>Row 2, Col 1</DemoContent>
        </g.Column>
        <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
          <DemoContent>Row 2, Col 2</DemoContent>
        </g.Column>
        <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
          <DemoContent>Row 2, Col 3</DemoContent>
        </g.Column>
        <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
          <DemoContent>Row 2, Col 4</DemoContent>
        </g.Column>
      </g.Row>
    </FlexGrid>
  </template>,
});
