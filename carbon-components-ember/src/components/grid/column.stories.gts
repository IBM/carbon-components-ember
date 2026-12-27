import { RenderStory } from 'ember-storybook';
import { expect } from 'storybook/test';

import preview from '#storybook/preview.ts';
import Grid from '../grid.gts';
import Column from './column.gts';
import FlexGrid from './flex-grid.gts';

import '#storybook/styles/grid.scss';
import '#storybook/styles/grid/flex-grid.scss';
import '#storybook/styles/grid/column.css';

import type { TOC } from '@ember/component/template-only';
import type { ColumnSignature } from './column.gts';

// Carbon React has no stories of its own for Column: it's a subcomponent of
// Elements/Grid and Elements/FlexGrid. The controls drive the highlighted
// first column; its two siblings span the rest of the grid.

const Columns: TOC<{ Args: { args: ColumnSignature['Args'] } }> = <template>
  <Column
    @as={{@args.as}}
    @mode={{@args.mode}}
    @sm={{@args.sm}}
    @md={{@args.md}}
    @lg={{@args.lg}}
    @xlg={{@args.xlg}}
    @max={{@args.max}}
    @span={{@args.span}}
    class="grid-column-story__focus-outline"
  >Column</Column>
  <Column @mode={{@args.mode}} @sm={{1}} @md={{2}} @lg={{4}}>Sibling</Column>
  <Column @mode={{@args.mode}} @sm={{1}} @md={{2}} @lg={{4}}>Sibling</Column>
</template>;

const isFlexbox = (mode: string | undefined) => mode === 'flexbox';

const meta = preview.meta({
  title: 'Elements/Grid/Column',
  component: Column,
  parameters: {
    docs: {
      description: {
        component: `A column of the 2x Grid. Render the \`Column\` yielded by \`Grid\`, \`FlexGrid\` or \`GridSettings\`, which is set up for its grid: in the CSS Grid it's a direct child of the \`Grid\`, in the flexbox grid it goes inside a \`Row\`.

Each breakpoint arg (\`@sm\`, \`@md\`, \`@lg\`, \`@xlg\`, \`@max\`) takes \`true\` (an equal share of the remaining space), a number of columns, or an object like \`{{hash span=4 offset=2}}\`. In the CSS Grid a column also takes a percentage (\`'25%'\` ... \`'100%'\`), \`start\`/\`end\` grid lines, and a breakpoint-independent \`@span\`. See *Elements/Grid* for examples.`,
      },
    },
  },
  argTypes: {
    mode: { control: 'radio', options: ['css-grid', 'flexbox'] },
    as: { control: 'text' },
  },
  args: {
    mode: 'css-grid',
    sm: 2,
    md: 4,
    lg: 8,
  },
  decorators: [
    (Story, context) => <template>
      <div class="grid-story__container grid-flex-grid-story__container">
        <RenderStory @story={{Story}} @args={{context.args}} />
      </div>
    </template>,
  ],
  render: (args) => <template>
    {{#if (isFlexbox args.mode)}}
      <FlexGrid as |g|>
        <g.Row><Columns @args={{args}} /></g.Row>
      </FlexGrid>
    {{else}}
      <Grid><Columns @args={{args}} /></Grid>
    {{/if}}
  </template>,
});

export const Default = meta.story();

Default.test('applies the breakpoint spans', async ({ canvasElement }) => {
  const column = canvasElement.querySelector('.cds--css-grid > *');

  await expect(column).toHaveClass(
    'cds--css-grid-column',
    'cds--sm:col-span-2',
    'cds--md:col-span-4',
    'cds--lg:col-span-8',
  );
});
