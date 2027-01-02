# SimpleBarChart

A simple bar chart, rendered by `@carbon/charts`. It yields `Axis` (one each for `left` and `bottom`, both required), `TabularData` (one per data group, from `@values` plus `@keys` or `@dates`, or from `@data`), `ColorScale` (a color per group) and `ColorPairing` (a Carbon color pairing). It takes the theme of the `Theme` around it, else the app's. Load `@carbon/charts/styles.css` alongside the Carbon styles.

```js
import { SimpleBarChart } from 'carbon-components-ember/charts';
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

### Discrete

```gts
import '@carbon/charts/styles.css';

import { SimpleBarChart } from 'carbon-components-ember/charts';

const KEYS = ['Qty', 'More', 'Sold', 'Restocking', 'Misc'];

const VALUES = [65000, 29123, 35213, 51213, 16932];

<template>
  <SimpleBarChart
    @title="Inventory by category"
    @resizable={{true}}
    @legendClickable={{true}}
    @animations={{true}}
    class="charts-simple-bar-chart-story__chart"
    as |chart|
  >
    <chart.Axis @axis="left" @title="2018 Annual Sales" />
    <chart.Axis @axis="bottom" @title="Figures" @scaleType="labels" />
    <chart.TabularData @group="Name" @keys={{KEYS}} @values={{VALUES}} />
  </SimpleBarChart>
</template>
```

### Time Series

```gts
import '@carbon/charts/styles.css';

import { SimpleBarChart } from 'carbon-components-ember/charts';

const VALUES = [65000, 29123, 35213, 51213, 16932];

const DATES = [
  new Date(2019, 0, 1),
  new Date(2019, 0, 5),
  new Date(2019, 0, 8),
  new Date(2019, 0, 13),
  new Date(2019, 0, 17),
];

<template>
  <SimpleBarChart
    @title="Inventory by category"
    @resizable={{true}}
    @legendClickable={{true}}
    @animations={{true}}
    class="charts-simple-bar-chart-story__chart"
    as |chart|
  >
    <chart.Axis @axis="left" @title="Sales" />
    <chart.Axis @axis="bottom" @title="Date" @scaleType="time" />
    <chart.TabularData @group="Qty" @dates={{DATES}} @values={{VALUES}} />
  </SimpleBarChart>
</template>
```

### Custom Colors

`ColorScale` assigns a color to a data group (by its `@group` name).

```gts
import '@carbon/charts/styles.css';

import { SimpleBarChart } from 'carbon-components-ember/charts';

const KEYS = ['Qty', 'More', 'Sold', 'Restocking', 'Misc'];

const VALUES = [65000, 29123, 35213, 51213, 16932];

<template>
  <SimpleBarChart
    @title="Inventory by category"
    @resizable={{true}}
    @legendClickable={{true}}
    @animations={{true}}
    class="charts-simple-bar-chart-story__chart"
    as |chart|
  >
    <chart.ColorScale @name="Name" @color="#6929c4" />
    <chart.Axis @axis="left" @title="2018 Annual Sales" />
    <chart.Axis @axis="bottom" @title="Figures" @scaleType="labels" />
    <chart.TabularData @group="Name" @keys={{KEYS}} @values={{VALUES}} />
  </SimpleBarChart>
</template>
```
