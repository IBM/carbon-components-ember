import Chart from './-components/chart.gts';
import { PieChart as CarbonChartsPieChart } from '@carbon/charts';
import Component from '@glimmer/component';

import type { ChartArgs, ChartSignature } from './-components/chart.gts';

export interface PieChartSignature {
  Args: ChartArgs & {};
  Element: ChartSignature['Element'];
  Blocks: {
    default: ChartSignature['Blocks']['default'];
  };
}

export default class PieChart extends Component<PieChartSignature> {
  ChartClass = CarbonChartsPieChart;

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
