import { RenderStory } from 'ember-storybook';
import { expect } from 'storybook/test';

import preview from '#storybook/preview.ts';
import GridSettings from './grid-settings.gts';

import '#storybook/styles/grid.scss';

// Carbon React's GridSettings has no stories of its own (it's the
// `WithGridSettings` story of Elements/Grid).

const meta = preview.meta({
  title: 'Elements/Grid/GridSettings',
  component: GridSettings,
  parameters: {
    docs: {
      description: {
        component:
          '`GridSettings` renders no markup of its own. It yields `Grid`, `Column`, `Row` and `ColumnHang` as Carbon React’s `GridSettings` context sets them up: the `Column` for `@mode`’s grid. `@subgrid={{true}}` makes the yielded `Grid` render as a subgrid of a surrounding CSS Grid. See *Elements/Grid*.',
      },
    },
  },
  args: {
    subgrid: false,
  },
  decorators: [
    (Story, context) => <template>
      <div class="grid-story__container">
        <RenderStory @story={{Story}} @args={{context.args}} />
      </div>
    </template>,
  ],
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

export const Default = meta.story();

Default.test(
  'binds the mode to the yielded column',
  async ({ canvasElement }) => {
    const grid = canvasElement.querySelector('.cds--css-grid');

    await expect(grid).not.toBeNull();
    await expect(
      grid!.querySelectorAll(':scope > .cds--css-grid-column'),
    ).toHaveLength(4);
  },
);
