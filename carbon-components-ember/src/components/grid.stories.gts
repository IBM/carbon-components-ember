import { RenderStory } from 'ember-storybook';
import { expect } from 'storybook/test';

import preview from '#storybook/preview.ts';
import Grid from './grid.gts';
import Column from './grid/column.gts';
import ColumnHang from './grid/column-hang.gts';
import Row from './grid/row.gts';
import GridSettings from './grid/grid-settings.gts';
import guide from './grid.guide.md?raw';

import '#storybook/styles/grid.scss';

// Mirrors Carbon React's `Elements/Grid` stories (the CSS Grid). The Flexbox
// grid (React's `Elements/FlexGrid`) lives in `grid/flex-grid.stories.gts`.
// `Alignment` is Ember-only.

const meta = preview.meta({
  title: 'Elements/Grid',
  component: Grid,
  subcomponents: { Column, ColumnHang, Row, GridSettings },
  parameters: {
    guide,
    docs: {
      description: {
        component: `The 2x Grid is a flexible, 16-column grid system that can be used to build custom layouts. Carbon ships two layout engines for it:

- **CSS Grid** (\`Grid\`, these stories) — there are no rows; columns are direct children of the \`Grid\`. It also supports subgrids, percentage spans, and explicit \`start\`/\`end\` placement.
- **Flexbox grid** (\`FlexGrid\`) — a \`FlexGrid\` renders one or more \`Row\`s, and each \`Row\` renders one or more \`Column\`s. See *Elements/FlexGrid*. \`Grid\` renders it too when the \`enable-css-grid\` feature flag is off, as in Carbon React.

\`Grid\` yields \`Grid\`, \`Column\`, \`Row\` and \`ColumnHang\` set up for it: its \`Column\` is a CSS Grid column, and its \`Grid\` a subgrid.

### Column span shorthand

\`Column\` accepts a value for each breakpoint (\`sm\`, \`md\`, \`lg\`, \`xlg\`, \`max\`):

- \`true\` — the column takes up an equal share of the remaining space
- a \`number\` — the column spans that many columns
- an object like \`{{hash span=4 offset=2}}\` — the column spans \`span\` columns and is offset by \`offset\` columns

In the CSS Grid a column also accepts a percentage (\`'25%'\`, \`'50%'\`, \`'75%'\`, \`'100%'\`) and \`start\`/\`end\` grid lines.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/grid.gts) | [Usage guidelines](https://carbondesignsystem.com/elements/2x-grid/overview/)`,
      },
    },
  },
  args: {
    align: 'center',
    condensed: false,
    fullWidth: false,
    narrow: false,
    withRowGap: false,
  },
  argTypes: {
    align: { control: 'radio', options: ['start', 'center', 'end'] },
  },
  decorators: [
    (Story, context) => <template>
      <div class="grid-story__container">
        <RenderStory @story={{Story}} @args={{context.args}} />
      </div>
    </template>,
  ],
  render: (args) => <template>
    <Grid
      @align={{args.align}}
      @condensed={{args.condensed}}
      @fullWidth={{args.fullWidth}}
      @narrow={{args.narrow}}
      @withRowGap={{args.withRowGap}}
      as |g|
    >
      <g.Column @sm={{4}} />
      <g.Column @sm={{4}} />
      <g.Column @sm={{4}} />
      <g.Column @sm={{4}} />
    </Grid>
  </template>,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'Render the yielded `Column` directly — the CSS Grid has no row element.',
      },
    },
  },
});

Default.test('renders a CSS Grid with columns', async ({ canvasElement }) => {
  const grid = canvasElement.querySelector('.cds--css-grid');

  await expect(grid).not.toBeNull();
  await expect(grid!.querySelectorAll('.cds--css-grid-column')).toHaveLength(4);
  await expect(grid!.querySelector('.cds--sm\\:col-span-4')).not.toBeNull();
});

export const WithRowGap = meta.story({
  args: { withRowGap: true },
  parameters: {
    docs: {
      description: {
        story:
          'Adds a row gap to the grid that matches the current gutter size, so columns that wrap onto a new row get consistent vertical spacing.',
      },
    },
  },
  render: (args) => <template>
    <Grid
      @align={{args.align}}
      @condensed={{args.condensed}}
      @fullWidth={{args.fullWidth}}
      @narrow={{args.narrow}}
      @withRowGap={{args.withRowGap}}
      as |g|
    >
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
    </Grid>
  </template>,
});

export const Narrow = meta.story({
  args: { narrow: true },
  parameters: {
    docs: {
      description: {
        story:
          'The container hangs 16px into the gutter, which is useful for typographic alignment with and without containers. It halves the gutter between columns, and lets the first and last column touch the edge of the grid.',
      },
    },
  },
});

Narrow.test('applies the narrow gutter', async ({ canvasElement }) => {
  await expect(
    canvasElement.querySelector('.cds--css-grid--narrow'),
  ).not.toBeNull();
});

export const Condensed = meta.story({
  args: { condensed: true },
  parameters: {
    docs: {
      description: {
        story:
          'Collapses the gutter to 1px, which is useful for fluid layouts.',
      },
    },
  },
});

export const FullWidth = meta.story({
  args: { fullWidth: true },
  parameters: {
    docs: {
      description: {
        story: 'Removes the default max width that the grid sets.',
      },
    },
  },
});

export const Responsive = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'Each breakpoint can span a different number of columns, or a percentage of the grid. A span of `0` hides the column at that breakpoint.',
      },
    },
  },
  render: (args) => <template>
    <Grid
      @align={{args.align}}
      @condensed={{args.condensed}}
      @fullWidth={{args.fullWidth}}
      @narrow={{args.narrow}}
      @withRowGap={{args.withRowGap}}
      as |g|
    >
      <g.Column @sm={{2}} @md={{4}} @lg={{6}}>
        <p>Small: Span 2 of 4</p>
        <p>Medium: Span 4 of 8</p>
        <p>Large: Span 6 of 16</p>
      </g.Column>
      <g.Column @sm={{2}} @md={{2}} @lg={{3}}>
        <p>Small: Span 2 of 4</p>
        <p>Medium: Span 2 of 8</p>
        <p>Large: Span 3 of 16</p>
      </g.Column>
      <g.Column @sm={{0}} @md={{2}} @lg={{3}}>
        <p>Small: Span 0 of 4</p>
        <p>Medium: Span 2 of 8</p>
        <p>Large: Span 3 of 16</p>
      </g.Column>
      <g.Column @sm={{0}} @md={{0}} @lg={{4}}>
        <p>Small: Span 0 of 4</p>
        <p>Medium: Span 0 of 8</p>
        <p>Large: Span 4 of 16</p>
      </g.Column>
      <g.Column @sm="25%" @md="50%" @lg="75%">
        <p>Small: Span 25%</p>
        <p>Medium: Span 50%</p>
        <p>Large: Span 75%</p>
      </g.Column>
    </Grid>
  </template>,
});

export const Subgrid = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'A `Grid` nested inside a CSS Grid renders as a subgrid, inheriting the column tracks of its parent instead of starting a new grid. It has its own gutter mode, from `@narrow` or `@condensed`.',
      },
    },
  },
  render: (args) => <template>
    <Grid
      @align={{args.align}}
      @condensed={{args.condensed}}
      @fullWidth={{args.fullWidth}}
      @narrow={{args.narrow}}
      @withRowGap={{args.withRowGap}}
      as |g|
    >
      <g.Column @sm={{2}} @md={{4}} @lg={{3}}>
        <p>Small: Span 2 of 4</p>
        <p>Medium: Span 4 of 8</p>
        <p>Large: Span 3 of 16</p>
      </g.Column>
      <g.Column @sm={{2}} @md={{4}} @lg={{10}}>
        <p>Small: Span 2 of 4</p>
        <p>Medium: Span 4 of 8</p>
        <p>Large: Span 10 of 16</p>
        <g.Grid as |sub|>
          <sub.Column @sm={{1}} @md={{1}} @lg={{2}}>
            <p>sm=1</p><p>md=1</p><p>lg=2</p>
          </sub.Column>
          <sub.Column @sm={{1}} @md={{1}} @lg={{2}}>
            <p>sm=1</p><p>md=1</p><p>lg=2</p>
          </sub.Column>
          <sub.Column @sm={{0}} @md={{1}} @lg={{1}}>
            <p>sm=0</p><p>md=1</p><p>lg=1</p>
          </sub.Column>
          <sub.Column @sm={{0}} @md={{1}} @lg={{1}}>
            <p>sm=0</p><p>md=1</p><p>lg=1</p>
          </sub.Column>
          <sub.Column @sm={{0}} @md={{0}} @lg={{1}}>
            <p>sm=0</p><p>md=0</p><p>lg=1</p>
          </sub.Column>
          <sub.Column @sm={{0}} @md={{0}} @lg={{1}}>
            <p>sm=0</p><p>md=0</p><p>lg=1</p>
          </sub.Column>
          <sub.Column @sm={{0}} @md={{0}} @lg={{1}}>
            <p>sm=0</p><p>md=0</p><p>lg=1</p>
          </sub.Column>
          <sub.Column @sm={{0}} @md={{0}} @lg={{1}}>
            <p>sm=0</p><p>md=0</p><p>lg=1</p>
          </sub.Column>
        </g.Grid>
      </g.Column>
      <g.Column @sm={{0}} @md={{0}} @lg={{3}}>
        <p>Small: Span 0 of 4</p>
        <p>Medium: Span 0 of 8</p>
        <p>Large: Span 3 of 16</p>
      </g.Column>
    </Grid>

    <h2 class="cds--label grid-story__heading">Wide</h2>
    <Grid as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{8}} @lg={{16}}>
        <g.Grid as |sub|>
          <sub.Column @sm={{4}} @md={{4}} @lg={{4}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{4}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{4}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{4}} />
        </g.Grid>
      </g.Column>
    </Grid>

    <h2 class="cds--label grid-story__heading">Narrow</h2>
    <Grid @narrow={{true}} as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{8}} @lg={{16}}>
        <g.Grid @narrow={{true}} as |sub|>
          <sub.Column @sm={{4}} @md={{4}} @lg={{4}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{4}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{4}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{4}} />
        </g.Grid>
      </g.Column>
    </Grid>

    <h2 class="cds--label grid-story__heading">Condensed</h2>
    <Grid @condensed={{true}} as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{4}} @lg={{4}} />
      <g.Column @sm={{4}} @md={{8}} @lg={{16}}>
        <g.Grid @condensed={{true}} as |sub|>
          <sub.Column @sm={{4}} @md={{4}} @lg={{4}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{4}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{4}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{4}} />
        </g.Grid>
      </g.Column>
    </Grid>
  </template>,
});

Subgrid.test(
  'renders the nested grid as a subgrid',
  async ({ canvasElement }) => {
    await expect(
      canvasElement.querySelector(
        '.cds--css-grid .cds--subgrid.cds--subgrid--wide',
      ),
    ).not.toBeNull();
  },
);

export const SubgridWithRowGap = meta.story({
  args: { withRowGap: true },
  parameters: {
    docs: {
      description: {
        story:
          '`@withRowGap` works on subgrids too, in each gutter mode: wide, narrow and condensed.',
      },
    },
  },
  render: (args) => <template>
    <Grid
      @align={{args.align}}
      @condensed={{args.condensed}}
      @fullWidth={{args.fullWidth}}
      @narrow={{args.narrow}}
      @withRowGap={{args.withRowGap}}
      as |g|
    >
      <g.Column @sm={{4}} @md={{8}} @lg={{16}}>
        <g.Grid @withRowGap={{true}} as |sub|>
          <sub.Column @sm={{4}} @md={{4}} @lg={{8}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{8}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{8}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{8}} />
        </g.Grid>
      </g.Column>
      <g.Column @sm={{4}} @md={{8}} @lg={{16}}>
        <g.Grid @withRowGap={{true}} @narrow={{true}} as |sub|>
          <sub.Column @sm={{4}} @md={{4}} @lg={{8}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{8}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{8}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{8}} />
        </g.Grid>
      </g.Column>
      <g.Column @sm={{4}} @md={{8}} @lg={{16}}>
        <g.Grid @withRowGap={{true}} @condensed={{true}} as |sub|>
          <sub.Column @sm={{4}} @md={{4}} @lg={{8}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{8}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{8}} />
          <sub.Column @sm={{4}} @md={{4}} @lg={{8}} />
        </g.Grid>
      </g.Column>
    </Grid>
  </template>,
});

export const MixedGutterModes = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`ColumnHang` renders content that hangs into the gutter, so text stays aligned across grids that use different gutter modes: here "Text" starts at the same distance from its column in the narrow and condensed subgrids as in the wide ones.',
      },
    },
  },
  render: (args) => <template>
    <Grid
      @align={{args.align}}
      @condensed={{args.condensed}}
      @fullWidth={{args.fullWidth}}
      @narrow={{args.narrow}}
      @withRowGap={{args.withRowGap}}
      as |g|
    >
      <g.Column @span={{8}}>
        <g.Grid as |wide|>
          <wide.Column @span={{8}}>
            <wide.Grid @narrow={{true}} as |narrow|>
              <narrow.Column><narrow.ColumnHang
                >Text</narrow.ColumnHang></narrow.Column>
              <narrow.Column><narrow.ColumnHang
                >Text</narrow.ColumnHang></narrow.Column>
              <narrow.Column><narrow.ColumnHang
                >Text</narrow.ColumnHang></narrow.Column>
              <narrow.Column><narrow.ColumnHang
                >Text</narrow.ColumnHang></narrow.Column>
              <narrow.Column @span={{4}}>
                <narrow.Grid as |inner|>
                  <inner.Column>Text</inner.Column>
                  <inner.Column>Text</inner.Column>
                  <inner.Column @span={{2}}>
                    <inner.Grid @condensed={{true}} as |condensed|>
                      <condensed.Column><condensed.ColumnHang
                        >Text</condensed.ColumnHang></condensed.Column>
                      <condensed.Column><condensed.ColumnHang
                        >Text</condensed.ColumnHang></condensed.Column>
                    </inner.Grid>
                  </inner.Column>
                </narrow.Grid>
              </narrow.Column>
            </wide.Grid>
          </wide.Column>
        </g.Grid>
      </g.Column>
    </Grid>
    <Grid
      @align={{args.align}}
      @fullWidth={{args.fullWidth}}
      @withRowGap={{args.withRowGap}}
      @narrow={{true}}
      as |g|
    >
      <g.Column @span={{8}}>
        <g.Grid as |wide|>
          <wide.Column @span={{4}} />
          <wide.Column @span={{4}}>
            <wide.Grid @narrow={{true}} as |narrow|>
              <narrow.Column><narrow.ColumnHang
                >Text</narrow.ColumnHang></narrow.Column>
              <narrow.Column><narrow.ColumnHang
                >Text</narrow.ColumnHang></narrow.Column>
              <narrow.Column><narrow.ColumnHang
                >Text</narrow.ColumnHang></narrow.Column>
              <narrow.Column><narrow.ColumnHang
                >Text</narrow.ColumnHang></narrow.Column>
            </wide.Grid>
          </wide.Column>
        </g.Grid>
      </g.Column>
    </Grid>
  </template>,
});

export const GridStartEnd = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'Instead of an offset, a column can be placed on explicit grid lines with `start` and `end`.',
      },
    },
  },
  render: (args) => <template>
    <Grid
      @align={{args.align}}
      @condensed={{args.condensed}}
      @fullWidth={{args.fullWidth}}
      @narrow={{args.narrow}}
      @withRowGap={{args.withRowGap}}
      as |g|
    >
      <g.Column
        @sm={{hash span=1 start=4}}
        @md={{hash span=2 start=7}}
        @lg={{hash span=4 start=13}}
      >
        span, start
      </g.Column>
      <g.Column
        @sm={{hash span=2 end=5}}
        @md={{hash span=4 end=9}}
        @lg={{hash span=8 end=17}}
      >
        span, end
      </g.Column>
      <g.Column
        @sm={{hash start=1 end=4}}
        @md={{hash start=3 end=9}}
        @lg={{hash start=5 end=17}}
      >
        start, end
      </g.Column>
    </Grid>
  </template>,
});

export const Offset = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'Pass an object with `span` and `offset` to push a column to the right.',
      },
    },
  },
  render: (args) => <template>
    <Grid
      @align={{args.align}}
      @condensed={{args.condensed}}
      @fullWidth={{args.fullWidth}}
      @narrow={{args.narrow}}
      @withRowGap={{args.withRowGap}}
      as |g|
    >
      <g.Column
        @sm={{hash span=1 offset=3}}
        @md={{hash span=2 offset=6}}
        @lg={{hash span=4 offset=12}}
      >
        offset
      </g.Column>
      <g.Column
        @sm={{hash span=2 offset=2}}
        @md={{hash span=4 offset=4}}
        @lg={{hash span=8 offset=8}}
      >
        offset
      </g.Column>
      <g.Column
        @sm={{hash span=3 offset=1}}
        @md={{hash span=6 offset=2}}
        @lg={{hash span=12 offset=4}}
      >
        offset
      </g.Column>
      <g.Column @sm={{hash span=4}} @md={{hash span=8}} @lg={{hash span=16}}>
        no offset
      </g.Column>
      <g.Column
        @sm={{hash span="25%" offset=1}}
        @md={{hash span="50%" offset=2}}
        @lg={{hash span="75%" offset=4}}
      >
        percentage span
      </g.Column>
    </Grid>
  </template>,
});

export const Alignment = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`@align` positions the grid within its container. It defaults to `center`. `@align` only has room to move the grid once its container is wider than the grid’s own max width, so these are in a container wider than that: scroll sideways to see all of it.',
      },
    },
  },
  render: () => <template>
    <h2 class="cds--label grid-story__heading">start</h2>
    <div class="grid-story__wide">
      <Grid @align="start" as |g|>
        <g.Column @sm={{4}}>Column</g.Column>
      </Grid>
    </div>
    <h2 class="cds--label grid-story__heading">end</h2>
    <div class="grid-story__wide">
      <Grid @align="end" as |g|>
        <g.Column @sm={{4}}>Column</g.Column>
      </Grid>
    </div>
  </template>,
});

export const WithGridSettings = meta.story({
  args: { subgrid: false },
  argTypes: {
    subgrid: {
      control: 'boolean',
      description: 'If true, will specify whether subgrid should be enabled',
    },
  },
  parameters: {
    controls: { include: ['subgrid'] },
    docs: {
      description: {
        story:
          '`GridSettings` renders no markup of its own. It yields `Grid`, `Column`, `Row` and `ColumnHang` as Carbon React’s `GridSettings` context sets them up: the `Column` for `@mode`’s grid, here the CSS Grid. Passing `@subgrid={{true}}` makes the yielded `Grid` render as a subgrid of a surrounding CSS Grid.',
      },
    },
  },
  render: (args) => <template>
    <GridSettings @mode="css-grid" @subgrid={{args.subgrid}} as |g|>
      <g.Grid>
        <g.Column @sm={{4}} @md={{4}} @lg={{4}}><p>Column 1</p></g.Column>
        <g.Column @sm={{4}} @md={{4}} @lg={{4}}><p>Column 2</p></g.Column>
        <g.Column @sm={{4}} @md={{4}} @lg={{4}}><p>Column 3</p></g.Column>
        <g.Column @sm={{4}} @md={{4}} @lg={{4}}><p>Column 4</p></g.Column>
      </g.Grid>
    </GridSettings>
  </template>,
});
