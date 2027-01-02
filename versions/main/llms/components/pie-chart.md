# PieChart

A pie chart, rendered by `@carbon/charts`: one slice per `TabularData` group. It takes the theme of the `Theme` around it, else the app's. Load `@carbon/charts/styles.css` alongside the Carbon styles.

```js
import { PieChart } from 'carbon-components-ember/charts';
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

import { PieChart } from 'carbon-components-ember/charts';

const quantity = [65000];
const leads = [29123];
const sold = [35213];
const restocking = [51213];
const misc = [16932];

<template>
  <PieChart
    @title="Share by category"
    @resizable={{true}}
    @legendClickable={{true}}
    @animations={{true}}
    class="charts-pie-chart-story__chart"
    as |chart|
  >
    <chart.Axis @axis="left" @title="2018 Annual Sales" />
    <chart.Axis @axis="bottom" @title="Figures" @scaleType="labels" />
    <chart.TabularData @group="Quantity" @values={{quantity}} />
    <chart.TabularData @group="Leads" @values={{leads}} />
    <chart.TabularData @group="Sold" @values={{sold}} />
    <chart.TabularData @group="Restocking" @values={{restocking}} />
    <chart.TabularData @group="Misc" @values={{misc}} />
  </PieChart>
</template>
```
