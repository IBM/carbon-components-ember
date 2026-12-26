import TabularData from '../../charts/-components/tabular-data.gts';
import Axis from '../../charts/-components/axis.gts';
import ColorPairing from '../../charts/-components/color/pairing.gts';
import ColorScale from '../../charts/-components/color/scale.gts';
import { createChart } from './create-chart.ts';
import { modifier } from 'ember-modifier';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { service } from '@ember/service';
import { ThemeContext } from '../../-private/theme-context.ts';
import { ContextConsumer } from '../../../utils/context.ts';

import type ThemeService from '../../../services/theme.ts';
import type {
  AxisChartOptions,
  Chart as CarbonChartsChart,
} from '@carbon/charts';
import type CarbonChartTabularData from '../../charts/-components/tabular-data.gts';
import type { WithBoundArgs } from '@glint/template';
import type ChartAxis from '../../charts/-components/axis.gts';
import type { AnyChartPart } from './chart-part.ts';

export type ChartData = {
  group: string;
  date?: Date | number;
  key?: string;
  value: number;
};

/**
 * A date whose string has its milliseconds. `@carbon/charts` keys points by
 * that string, so on every change it would draw those within one second again.
 */
class PointDate extends Date {
  override toString() {
    return Number.isNaN(this.getTime()) ? super.toString() : this.toISOString();
  }
}

// `model.setOptions` merges into the current options, so only a new chart
// drops one that was taken away.
function removesOption(from: AxisChartOptions, to: AxisChartOptions) {
  return (
    (from.title != null && to.title == null) ||
    (from.color?.pairing != null && to.color?.pairing == null) ||
    (['left', 'bottom'] as const).some(
      (side) =>
        from.axes?.[side]?.scaleType != null &&
        to.axes?.[side] &&
        to.axes[side].scaleType == null,
    ) ||
    Object.keys(from.color?.scale ?? {}).some(
      (name) => !Object.hasOwn(to.color?.scale ?? {}, name),
    )
  );
}

/** The chart options each chart takes. */
export interface ChartArgs {
  /**
   * The chart's title, which Carbon Charts renders as its heading.
   */
  title?: string;
  /** Whether the chart resizes with its container. Defaults to `true`. */
  resizable?: boolean;
  /**
   * Whether clicking a legend item shows or hides its data. Defaults to
   * `true`.
   */
  legendClickable?: boolean;
  /**
   * Whether Carbon Charts animates the chart as its data and options change.
   * Defaults to `true`.
   */
  animations?: boolean;
}

export interface ChartSignature {
  Args: ChartArgs & {
    ChartClass?: typeof CarbonChartsChart;
  };
  Element: HTMLDivElement;
  Blocks: {
    default: [
      {
        TabularData: WithBoundArgs<typeof CarbonChartTabularData, 'chart'>;
        Axis: WithBoundArgs<typeof ChartAxis, 'chart'>;
        ColorPairing: WithBoundArgs<typeof ColorPairing, 'chart'>;
        ColorScale: WithBoundArgs<typeof ColorScale, 'chart'>;
      },
    ];
  };
}

export default class Chart extends Component<ChartSignature> {
  @service('carbon.theme') declare globalTheme: ThemeService;

  parentTheme = new ContextConsumer(ThemeContext);

  /**
   * The yielded `Axis`, `TabularData`, `ColorScale` and `ColorPairing`
   * components register themselves here. The chart's options and data are
   * derived from their args, so nothing is written while rendering.
   */
  @tracked parts: AnyChartPart[] = [];

  register = (part: AnyChartPart) => {
    this.parts = [...this.parts, part];
  };

  unregister = (part: AnyChartPart) => {
    this.parts = this.parts.filter((p) => p !== part);
  };

  get options(): AxisChartOptions {
    const axes: AxisChartOptions['axes'] = {};
    const scale: Record<string, string> = {};
    let pairing: ColorPairing['pairing'] | undefined;

    for (const part of this.parts) {
      if (part instanceof Axis) {
        axes[part.args.axis] = part.options;
      }

      if (part instanceof ColorScale) {
        scale[part.args.name] = part.args.color;
      }

      if (part instanceof ColorPairing) {
        pairing = part.pairing;
      }
    }

    const hasScale = this.parts.some((part) => part instanceof ColorScale);

    return {
      animations: this.args.animations ?? true,
      axes,
      color: {
        ...(hasScale ? { scale } : {}),
        ...(pairing ? { pairing } : {}),
      },
      legend: { clickable: this.args.legendClickable ?? true },
      resizable: this.args.resizable ?? true,
      // The nearest `Theme`'s, else the app's: the chart has its own tokens.
      theme: this.parentTheme.value ?? this.globalTheme.theme,
      timeScale: {},
      title: this.args.title,
    };
  }

  get data(): ChartData[] {
    const points = this.parts.flatMap((part) =>
      part instanceof TabularData ? part.data : [],
    );
    // On a time axis, `@carbon/charts` makes numbers dates too.
    const hasTimeAxis = this.parts.some(
      (part) => part instanceof Axis && part.args.scaleType === 'time',
    );

    return points.map((point) =>
      point.date instanceof Date || (hasTimeAxis && point.date != null)
        ? { ...point, date: new PointDate(point.date) }
        : point,
    );
  }

  private chart?: CarbonChartsChart;
  private chartContainer?: HTMLDivElement;
  private appliedOptions?: AxisChartOptions;
  private appliedData?: ChartData[];

  // Owns the @carbon/charts instance's lifetime; `syncChart` creates it.
  mountChart = modifier(() => () => this.destroyChart());

  private destroyChart() {
    this.chart?.destroy();
    this.chart = undefined;
    this.chartContainer?.remove();
    this.chartContainer = undefined;
  }

  // Applies the derived options and data. Each argument keeps its value
  // until something it read changes, so comparing them with the ones
  // applied last sets only what changed: setting either redraws the chart.
  syncChart = modifier(
    (
      element: HTMLDivElement,
      [options, data]: [AxisChartOptions, ChartData[]],
    ) => {
      const optionsChanged = options !== this.appliedOptions;
      const dataChanged = data !== this.appliedData;
      const previous = this.appliedOptions;

      this.appliedOptions = options;
      this.appliedData = data;

      if (this.chart && previous && removesOption(previous, options)) {
        this.destroyChart();
      }

      if (!this.chart) {
        // Wait for the data and both axes before creating the chart.
        if (!data.length || !options.axes?.left || !options.axes?.bottom) {
          return;
        }

        if (!this.args.ChartClass) {
          return;
        }

        this.chartContainer = document.createElement('div');
        this.chartContainer.style.height = element.style.height;
        element.appendChild(this.chartContainer);
        this.chart = createChart(this.args.ChartClass, this.chartContainer, {
          options,
          data: data.slice(),
        });
        this.chart.model.setOptions(options);

        return;
      }

      if (this.chartContainer) {
        this.chartContainer.style.height = element.style.height;
      }

      if (optionsChanged) {
        this.chart.model.setOptions(options);
      }

      if (dataChanged) {
        this.chart.model.setData(data.slice());
      }
    },
  );

  <template>
    {{~this.parentTheme.marker~}}
    {{! Before the element, whose `syncChart` reads the parts. }}
    {{~yield
      (hash
        TabularData=(component TabularData chart=this)
        Axis=(component Axis chart=this)
        ColorPairing=(component ColorPairing chart=this)
        ColorScale=(component ColorScale chart=this)
      )
    ~}}
    <div
      ...attributes
      {{this.mountChart}}
      {{this.syncChart this.options this.data}}
    >
    </div>
  </template>
}
