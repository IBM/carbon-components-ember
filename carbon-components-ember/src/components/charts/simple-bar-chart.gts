import Chart from './-components/chart.gts';
import { SimpleBarChart as CarbonChartsSimpleBarChart } from '@carbon/charts';
import Component from '@glimmer/component';

import type { ChartArgs, ChartSignature } from './-components/chart.gts';

export interface SimpleBarChartSignature {
  Args: ChartArgs & {};
  Element: ChartSignature['Element'];
  Blocks: {
    default: ChartSignature['Blocks']['default'];
  };
}

export default class SimpleBarChart extends Component<SimpleBarChartSignature> {
  ChartClass = CarbonChartsSimpleBarChart;

  <template>
    <Chart
      {{! eslint-disable-next-line ember/template-no-capital-arguments }}
      @ChartClass={{this.ChartClass}}
      @title={{@title}}
      @resizable={{@resizable}}
      @legendClickable={{@legendClickable}}
      @animations={{@animations}}
      ...attributes
      as |chart|
    >
      {{~yield chart~}}
    </Chart>
  </template>
}
