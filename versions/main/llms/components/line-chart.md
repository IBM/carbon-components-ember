# LineChart

A line chart, rendered by `@carbon/charts`: one line per `TabularData` group. It yields `Axis` (one each for `left` and `bottom`, both required), `TabularData` (from `@values` plus `@keys` or `@dates`, or from `@data`), `ColorScale` (a color per group) and `ColorPairing` (a Carbon color pairing). It takes the theme of the `Theme` around it, else the app's. Load `@carbon/charts/styles.css` alongside the Carbon styles.

```js
import { LineChart } from 'carbon-components-ember/charts';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@title` | `string` |  | The chart's title, which Carbon Charts renders as its heading. |
| `@resizable` | `boolean` | `true` | Whether the chart resizes with its container. |
| `@legendClickable` | `boolean` | `true` | Whether clicking a legend item shows or hides its data. |
| `@animations` | `boolean` | `true` | Whether Carbon Charts animates the chart as its data and options change. |

## Blocks

- default block
  - yields a hash:
    - `TabularData`: component
    - `Axis`: component
    - `ColorPairing`: component
    - `ColorScale`: component

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import '@carbon/charts/styles.css';

import { LineChart } from 'carbon-components-ember/charts';

const values = [65000, 29123, 35213, 51213, 16932];
const keys = ['Quantity', 'Leads', 'Sold', 'Restocking', 'Misc'];

<template>
  <LineChart
    @title="Sales over time"
    @resizable={{true}}
    @legendClickable={{true}}
    @animations={{true}}
    class="charts-line-chart-story__chart"
    as |chart|
  >
    <chart.Axis @axis="left" @title="2018 Annual Sales" />
    <chart.Axis @axis="bottom" @title="Figures" @scaleType="labels" />
    <chart.TabularData @group="Name" @keys={{keys}} @values={{values}} />
  </LineChart>
</template>
```

### Discrete

```gts
import '@carbon/charts/styles.css';

import { LineChart } from 'carbon-components-ember/charts';

const KEYS = ['Qty', 'More', 'Sold', 'Restocking', 'Misc'];

const DATASETS = [
  { group: 'Dataset 1', values: [34200, 23500, 53100, 42300, 12300] },
  { group: 'Dataset 2', values: [34200, 53200, 42300, 21400, 0] },
  { group: 'Dataset 3', values: [41200, 18400, 34210, 1400, 42100] },
  { group: 'Dataset 4', values: [22000, 1200, 9000, 24000, 3000] },
];

<template>
  <LineChart
    @title="Sales over time"
    @resizable={{true}}
    @legendClickable={{true}}
    @animations={{true}}
    class="charts-line-chart-story__chart"
    as |chart|
  >
    <chart.Axis @axis="left" @title="Conversion rate" />
    <chart.Axis @axis="bottom" @title="2019 Annual Sales" @scaleType="labels" />
    {{#each DATASETS as |dataset|}}
      <chart.TabularData
        @group={{dataset.group}}
        @keys={{KEYS}}
        @values={{dataset.values}}
      />
    {{/each}}
  </LineChart>
</template>
```

### Time Series

```gts
import '@carbon/charts/styles.css';

import { LineChart } from 'carbon-components-ember/charts';

const DATASETS = [
  { group: 'Dataset 1', values: [34200, 23500, 53100, 42300, 12300] },
  { group: 'Dataset 2', values: [34200, 53200, 42300, 21400, 0] },
  { group: 'Dataset 3', values: [41200, 18400, 34210, 1400, 42100] },
  { group: 'Dataset 4', values: [22000, 1200, 9000, 24000, 3000] },
];

const DATES = [
  new Date(2019, 0, 1),
  new Date(2019, 0, 5),
  new Date(2019, 0, 8),
  new Date(2019, 0, 13),
  new Date(2019, 0, 17),
];

<template>
  <LineChart
    @title="Sales over time"
    @resizable={{true}}
    @legendClickable={{true}}
    @animations={{true}}
    class="charts-line-chart-story__chart"
    as |chart|
  >
    <chart.Axis @axis="left" @title="Conversion rate" />
    <chart.Axis @axis="bottom" @title="Date" @scaleType="time" />
    {{#each DATASETS as |dataset|}}
      <chart.TabularData
        @group={{dataset.group}}
        @dates={{DATES}}
        @values={{dataset.values}}
      />
    {{/each}}
  </LineChart>
</template>
```

### Color Pairing

`ColorPairing` picks one of Carbon’s color pairings: `@numberOfVariants` is the number of colors in the palette and `@option` which pairing of that size to use.

```gts
import '@carbon/charts/styles.css';

import { LineChart } from 'carbon-components-ember/charts';

const KEYS = ['Qty', 'More', 'Sold', 'Restocking', 'Misc'];

const DATASETS = [
  { group: 'Dataset 1', values: [34200, 23500, 53100, 42300, 12300] },
  { group: 'Dataset 2', values: [34200, 53200, 42300, 21400, 0] },
  { group: 'Dataset 3', values: [41200, 18400, 34210, 1400, 42100] },
  { group: 'Dataset 4', values: [22000, 1200, 9000, 24000, 3000] },
];

<template>
  <LineChart
    @title="Sales over time"
    @resizable={{true}}
    @legendClickable={{true}}
    @animations={{true}}
    class="charts-line-chart-story__chart"
    as |chart|
  >
    <chart.ColorPairing @numberOfVariants={{4}} @option={{2}} />
    <chart.Axis @axis="left" @title="Conversion rate" />
    <chart.Axis @axis="bottom" @title="2019 Annual Sales" @scaleType="labels" />
    {{#each DATASETS as |dataset|}}
      <chart.TabularData
        @group={{dataset.group}}
        @keys={{KEYS}}
        @values={{dataset.values}}
      />
    {{/each}}
  </LineChart>
</template>
```

### Custom Colors

`ColorScale` assigns a color to a data group (by its name).

```gts
import '@carbon/charts/styles.css';

import { LineChart } from 'carbon-components-ember/charts';

const KEYS = ['Qty', 'More', 'Sold', 'Restocking', 'Misc'];

const DATASETS = [
  { group: 'Dataset 1', values: [34200, 23500, 53100, 42300, 12300] },
  { group: 'Dataset 2', values: [34200, 53200, 42300, 21400, 0] },
  { group: 'Dataset 3', values: [41200, 18400, 34210, 1400, 42100] },
  { group: 'Dataset 4', values: [22000, 1200, 9000, 24000, 3000] },
];

<template>
  <LineChart
    @title="Sales over time"
    @resizable={{true}}
    @legendClickable={{true}}
    @animations={{true}}
    class="charts-line-chart-story__chart"
    as |chart|
  >
    <chart.ColorScale @name="Dataset 1" @color="#da1e28" />
    <chart.ColorScale @name="Dataset 2" @color="#0f62fe" />
    <chart.ColorScale @name="Dataset 3" @color="#198038" />
    <chart.ColorScale @name="Dataset 4" @color="#8a3ffc" />
    <chart.Axis @axis="left" @title="Conversion rate" />
    <chart.Axis @axis="bottom" @title="2019 Annual Sales" @scaleType="labels" />
    {{#each DATASETS as |dataset|}}
      <chart.TabularData
        @group={{dataset.group}}
        @keys={{KEYS}}
        @values={{dataset.values}}
      />
    {{/each}}
  </LineChart>
</template>
```

### Sinus

The chart follows changes to its data: this sine wave shifts every second.

```gts
import '@carbon/charts/styles.css';

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { rawTimeout, task } from 'ember-concurrency';
import { LineChart } from 'carbon-components-ember/charts';

import type Owner from '@ember/owner';
import type { ChartData } from 'carbon-components-ember/components/charts/-components/chart';
import type { LineChartSignature } from 'carbon-components-ember/components/charts/line-chart';

/**
 * The docs-app's sine wave: shifts the wave every second, to show that the
 * chart follows changes to its `TabularData`.
 */
interface SinusSignature {
  Args: LineChartSignature['Args'];
}

class Sinus extends Component<SinusSignature> {
  @tracked start = 0;

  constructor(owner: Owner, args: SinusSignature['Args']) {
    super(owner, args);
    void this.tick.perform();
  }

  // rawTimeout: tests shouldn't wait for an endless animation.
  tick = task(async () => {
    for (;;) {
      await rawTimeout(1000);
      this.start = (this.start + 1) % 200;
    }
  });

  get data(): ChartData[] {
    const values: ChartData[] = [];
    const s = (this.start * 2 * Math.PI) / 100;
    let c = 0;

    for (let i = s; i < s + 2 * Math.PI; i += Math.PI / 50) {
      c++;
      values.push({ group: 'sinus', date: c, value: Math.sin(i) });
    }

    return values;
  }

  <template>
    <LineChart
      @title={{@title}}
      @resizable={{@resizable}}
      @legendClickable={{@legendClickable}}
      @animations={{@animations}}
      class="charts-line-chart-story__chart"
      as |chart|
    >
      <chart.Axis @axis="left" @title="y" />
      <chart.Axis @axis="bottom" @title="x" @scaleType="time" />
      <chart.TabularData @group="sinus" @data={{this.data}} />
    </LineChart>
  </template>
}

<template>
  <Sinus
    @title="Sales over time"
    @resizable={{true}}
    @legendClickable={{true}}
    @animations={{true}}
  />
</template>
```
