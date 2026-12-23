import '@carbon/charts/styles.css';

import { expect, waitFor } from 'storybook/test';

import preview from '#storybook/preview.ts';
import SimpleBarChart from './simple-bar-chart.gts';
import '#storybook/styles/charts/simple-bar-chart.css';

// Mirrors the simple bar stories of `@carbon/charts`' own storybook
// ("Simple bar (discrete)" / "Simple bar (time series)") with the same
// demo data, as far as the Ember wrapper supports them.
//
// Parity gaps: the wrapper only exposes the axis `title`, `scaleType` and
// `stacked` options (no `mapsTo`, `domain`, ticks, ...), only `resizable`,
// `legendClickable` and `animations` of the chart options, and only
// `SimpleBarChart` (no grouped/stacked/floating/horizontal bar charts).

const KEYS = ['Qty', 'More', 'Sold', 'Restocking', 'Misc'];
const VALUES = [65000, 29123, 35213, 51213, 16932];
const DATES = [
  new Date(2019, 0, 1),
  new Date(2019, 0, 5),
  new Date(2019, 0, 8),
  new Date(2019, 0, 13),
  new Date(2019, 0, 17),
];

const meta = preview.meta({
  title: 'Charts/SimpleBarChart',
  component: SimpleBarChart,
  parameters: {
    a11y: {
      config: {
        // @carbon/charts' own toolbar nests focusable elements in its
        // role="button" controls (carbon-design-system/carbon-charts#2130);
        // the wrapper renders no interactive controls of its own.
        rules: [{ id: 'nested-interactive', enabled: false }],
      },
    },
    docs: {
      description: {
        component:
          "A simple bar chart, rendered by `@carbon/charts`. It yields `Axis` (one each for `left` and `bottom`, both required), `TabularData` (one per data group, from `@values` plus `@keys` or `@dates`, or from `@data`), `ColorScale` (a color per group) and `ColorPairing` (a Carbon color pairing). It takes the theme of the `Theme` around it, else the app's. Load `@carbon/charts/styles.css` alongside the Carbon styles.",
      },
    },
  },
  args: {
    title: 'Inventory by category',
    resizable: true,
    legendClickable: true,
    animations: true,
  },
  render: (args) => <template>
    <SimpleBarChart
      @title={{args.title}}
      @resizable={{args.resizable}}
      @legendClickable={{args.legendClickable}}
      @animations={{args.animations}}
      class="charts-simple-bar-chart-story__chart"
      as |chart|
    >
      <chart.Axis @axis="left" @title="2018 Annual Sales" @primary={{true}} />
      <chart.Axis
        @axis="bottom"
        @title="Figures"
        @secondary={{true}}
        @scaleType="labels"
      />
      <chart.TabularData @group="Name" @keys={{KEYS}} @values={{VALUES}} />
    </SimpleBarChart>
  </template>,
});

export const Discrete = meta.story();

Discrete.test('draws a bar per key', async ({ canvasElement }) => {
  await waitFor(
    () => expect(canvasElement.querySelectorAll('path.bar')).toHaveLength(5),
    { timeout: 5000 },
  );
  await expect(canvasElement).toHaveTextContent('2018 Annual Sales');
});

Discrete.test('renders @title as the chart heading', async ({ canvas }) => {
  await expect(
    await canvas.findByRole('heading', { name: 'Inventory by category' }),
  ).toBeInTheDocument();
});

export const TimeSeries = meta.story({
  render: (args) => <template>
    <SimpleBarChart
      @title={{args.title}}
      @resizable={{args.resizable}}
      @legendClickable={{args.legendClickable}}
      @animations={{args.animations}}
      class="charts-simple-bar-chart-story__chart"
      as |chart|
    >
      <chart.Axis @axis="left" @title="Sales" />
      <chart.Axis @axis="bottom" @title="Date" @scaleType="time" />
      <chart.TabularData @group="Qty" @dates={{DATES}} @values={{VALUES}} />
    </SimpleBarChart>
  </template>,
});

export const CustomColors = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`ColorScale` assigns a color to a data group (by its `@group` name).',
      },
    },
  },
  render: (args) => <template>
    <SimpleBarChart
      @title={{args.title}}
      @resizable={{args.resizable}}
      @legendClickable={{args.legendClickable}}
      @animations={{args.animations}}
      class="charts-simple-bar-chart-story__chart"
      as |chart|
    >
      <chart.ColorScale @name="Name" @color="#6929c4" />
      <chart.Axis @axis="left" @title="2018 Annual Sales" />
      <chart.Axis @axis="bottom" @title="Figures" @scaleType="labels" />
      <chart.TabularData @group="Name" @keys={{KEYS}} @values={{VALUES}} />
    </SimpleBarChart>
  </template>,
});
