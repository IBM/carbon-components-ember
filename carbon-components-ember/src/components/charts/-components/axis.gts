import toBool from '../-helpers/to-bool.ts';
import ChartPart from './chart-part.ts';

import type CarbonChart from '../../charts/-components/chart.gts';
import type { ScaleTypes } from '@carbon/charts';

export interface ChartAxisSignature {
  Args: {
    /** The axis's title. */
    title: string;
    /**
     * Whether a value axis is long enough for the groups' values added up,
     * instead of the highest one.
     */
    stacked?: boolean | string;
    /**
     * How the axis places its points: `labels` goes with the data's keys, and
     * `time` with its dates.
     * @default 'linear'
     */
    scaleType?: `${ScaleTypes}`;
    chart: CarbonChart;
    /** Which side of the chart it's on. A chart needs one of each. */
    axis: 'left' | 'bottom';
  };
}

export default class ChartAxis extends ChartPart<ChartAxisSignature> {
  get options() {
    return {
      title: this.args.title,
      stacked: toBool(this.args.stacked),
      scaleType: this.args.scaleType as ScaleTypes | undefined,
    };
  }

  // eslint-disable-next-line ember/template-require-splattributes -- configures its chart; renders nothing
  <template></template>
}
