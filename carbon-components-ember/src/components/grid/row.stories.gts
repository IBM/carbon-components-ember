import { RenderStory } from 'ember-storybook';
import { expect } from 'storybook/test';

import preview from '#storybook/preview.ts';
import FlexGrid from './flex-grid.gts';
import Row from './row.gts';

import '#storybook/styles/grid/flex-grid.scss';

import type { TOC } from '@ember/component/template-only';

// Carbon React has no stories of its own for Row: it's a subcomponent of
// Elements/FlexGrid (`flex-grid.stories.gts`, next to this file). Both rows
// here take the controls, so the effect of `@condensed` on adjacent rows is
// visible.

const DemoContent: TOC<{ Blocks: { default: [] } }> = <template>
  <div class="grid-flex-grid-story__cell">
    {{yield}}
  </div>
</template>;

const meta = preview.meta({
  title: 'Elements/Grid/Row',
  component: Row,
  parameters: {
    docs: {
      description: {
        component:
          'A row of the flexbox grid: render it (the `Row` yielded by `FlexGrid`) inside a `FlexGrid`, and the columns inside it. The CSS Grid has no rows. `@condensed` and `@narrow` change the gutter of a single row. See *Elements/FlexGrid* for examples.',
      },
    },
  },
  argTypes: {
    as: { control: 'text' },
  },
  args: {
    condensed: false,
    narrow: false,
  },
  decorators: [
    (Story, context) => <template>
      <div class="grid-flex-grid-story__container">
        <RenderStory @story={{Story}} @args={{context.args}} />
      </div>
    </template>,
  ],
  render: (args) => <template>
    <FlexGrid as |g|>
      <Row
        @as={{args.as}}
        @condensed={{args.condensed}}
        @narrow={{args.narrow}}
      >
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
        <g.Column><DemoContent>1/4</DemoContent></g.Column>
      </Row>
      <Row
        @as={{args.as}}
        @condensed={{args.condensed}}
        @narrow={{args.narrow}}
      >
        <g.Column><DemoContent>1/2</DemoContent></g.Column>
        <g.Column><DemoContent>1/2</DemoContent></g.Column>
      </Row>
    </FlexGrid>
  </template>,
});

export const Default = meta.story();

Default.test('renders flexbox rows', async ({ canvasElement }) => {
  const rows = canvasElement.querySelectorAll('.cds--grid > .cds--row');

  await expect(rows).toHaveLength(2);
  await expect(rows[0]!.querySelectorAll(':scope > .cds--col')).toHaveLength(4);
});
