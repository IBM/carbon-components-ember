import ChartPart from '../chart-part.ts';

import type CarbonChart from '../../../charts/-components/chart.gts';

export interface ColorPairingSignature {
  Args: {
    /**
     * The number of colors in the palette. Defaults to the number of data
     * groups.
     */
    numberOfVariants?: number;
    /** Which of Carbon's palettes of that size to use, counted from 1. */
    option: number;
    chart: CarbonChart;
  };
}

export default class ColorPairing extends ChartPart<ColorPairingSignature> {
  get pairing() {
    return {
      option: this.args.option,
      numberOfVariants: this.args.numberOfVariants,
    };
  }

  // eslint-disable-next-line ember/template-require-splattributes -- configures its chart; renders nothing
  <template></template>
}
