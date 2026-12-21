import Chart from './-components/chart.gts';
import { LineChart as CarbonChartsLineChart } from '@carbon/charts';
import Component from '@glimmer/component';

import type { ChartArgs, ChartSignature } from './-components/chart.gts';

export interface LineChartSignature {
  Args: ChartArgs & {};
  Element: ChartSignature['Element'];
  Blocks: {
    default: ChartSignature['Blocks']['default'];
  };
}

export default class LineChart extends Component<LineChartSignature> {
  ChartClass = CarbonChartsLineChart;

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
