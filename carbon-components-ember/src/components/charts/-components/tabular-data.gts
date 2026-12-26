import ChartPart from './chart-part.ts';

import type CarbonChart from '../../charts/-components/chart.gts';
import type { ChartData } from '../../charts/-components/chart.gts';

export interface ChartTabularDataSignature {
  Args: {
    /**
     * The name of the data group, which the legend shows. Groups stay in the
     * order they first rendered, so to sort them, key their `{{#each}}` by
     * `@index`.
     */
    group: string;
    chart?: CarbonChart;
    /** The points' values, each with its entry in `@keys` or `@dates`. */
    values?: number[];
    /** The date of each of the `@values`, for a `time` axis. */
    dates?: Date[];
    /** The label of each of the `@values`, for a `labels` axis. */
    keys?: string[];
    /**
     * The points themselves, instead of `@values`. They all get this
     * `@group`, whatever their own.
     */
    data?: ChartData[];
  };
}

export default class ChartTabularData extends ChartPart<ChartTabularDataSignature> {
  /**
   * This group's points: a copy of `@data` tagged with `@group`, or one point
   * per `@values` entry with the matching `@keys`/`@dates` entry.
   */
  get data(): ChartData[] {
    const group = this.args.group;

    if (this.args.data?.length) {
      return this.args.data.map((point) => ({ ...point, group }));
    }

    return (this.args.values ?? []).map((value, i) => ({
      date: this.args.dates?.[i] || undefined,
      key: this.args.keys?.[i] || undefined,
      value,
      group,
    }));
  }

  // eslint-disable-next-line ember/template-require-splattributes -- configures its chart; renders nothing
  <template></template>
}
