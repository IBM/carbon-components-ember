import ChartPart from '../chart-part.ts';

import type CarbonChart from '../../../../components/charts/-components/chart.gts';

export interface ColorScaleSignature {
  Args: {
    /** The data group's name. */
    name: string;
    /** The group's color, as CSS writes it. */
    color: string;
    chart: CarbonChart | null;
  };
}

export default class ColorScale extends ChartPart<ColorScaleSignature> {
  // eslint-disable-next-line ember/template-require-splattributes -- configures its chart; renders nothing
  <template></template>
}
