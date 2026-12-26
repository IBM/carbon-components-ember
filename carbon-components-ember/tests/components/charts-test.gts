import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { find, findAll, render, settled, waitUntil } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import {
  LineChart as CarbonLineChart,
  PieChart as CarbonPieChart,
  SimpleBarChart as CarbonSimpleBarChart,
} from '@carbon/charts';
import LineChart from '#src/components/charts/line-chart.gts';
import PieChart from '#src/components/charts/pie-chart.gts';
import SimpleBarChart from '#src/components/charts/simple-bar-chart.gts';
import Theme from '#src/components/theme.gts';
import style from 'ember-style-modifier';

import type { Chart as CarbonChart } from '@carbon/charts';
import type { RenderingTestContext } from '@ember/test-helpers';
import type { CarbonTheme } from '#src/utils/theme.ts';
import type { ChartData } from '#src/components/charts/-components/chart.gts';

const KEYS = ['Qty', 'More', 'Sold'];
const FIRST = [10, 20, 30];
const SECOND = [30, 20, 10];

const lines = () => findAll('path.line');
const chartText = () =>
  document.querySelector('[data-test-chart]')?.textContent ?? '';

module('Integration | Component | Charts', function (hooks) {
  setupRenderingTest(hooks);

  test('removing a TabularData removes its dataset', async function (assert) {
    const showSecond = tracked(true);

    await render(
      <template>
        <LineChart
          data-test-chart
          {{style height="300px" width="500px"}}
          as |chart|
        >
          <chart.Axis @axis="left" @title="y" />
          <chart.Axis @axis="bottom" @title="x" @scaleType="labels" />
          <chart.TabularData @group="First" @keys={{KEYS}} @values={{FIRST}} />
          {{#if showSecond.value}}
            <chart.TabularData
              @group="Second"
              @keys={{KEYS}}
              @values={{SECOND}}
            />
          {{/if}}
        </LineChart>
      </template>,
    );

    await waitUntil(() => lines().length === 2, { timeout: 5000 });
    assert.strictEqual(lines().length, 2);

    showSecond.value = false;
    await settled();

    await waitUntil(() => lines().length === 1, { timeout: 5000 });
    assert.strictEqual(lines().length, 1, 'the removed group is gone');
  });

  test('groups keyed by @index follow the order they are sorted in', async function (assert) {
    const groups = tracked(['Ada', 'Bo', 'Cy']);
    const one = [1];
    const keysOf = (name: string) => [name];

    await render(
      <template>
        <LineChart
          data-test-chart
          @animations={{false}}
          {{style height="300px" width="500px"}}
          as |chart|
        >
          <chart.Axis @axis="left" @title="y" />
          <chart.Axis @axis="bottom" @title="x" @scaleType="labels" />
          {{#each groups.value key="@index" as |name|}}
            <chart.TabularData
              @group={{name}}
              @keys={{keysOf name}}
              @values={{one}}
            />
          {{/each}}
        </LineChart>
      </template>,
    );

    // Carbon Charts draws each label twice.
    const ticks = () =>
      [
        ...new Set(
          findAll('g.axis.bottom g.tick text').map((tick) =>
            tick.textContent?.trim(),
          ),
        ),
      ].join(' ');

    await waitUntil(() => ticks() === 'Ada Bo Cy', { timeout: 5000 });

    groups.value = ['Cy', 'Ada', 'Bo'];
    await waitUntil(() => ticks() === 'Cy Ada Bo', { timeout: 5000 });
    assert.strictEqual(ticks(), 'Cy Ada Bo');
  });

  test('changing @group replaces the dataset instead of adding one', async function (assert) {
    const group = tracked('Original');

    await render(
      <template>
        <LineChart
          data-test-chart
          {{style height="300px" width="500px"}}
          as |chart|
        >
          <chart.Axis @axis="left" @title="y" />
          <chart.Axis @axis="bottom" @title="x" @scaleType="labels" />
          <chart.TabularData
            @group={{group.value}}
            @keys={{KEYS}}
            @values={{FIRST}}
          />
        </LineChart>
      </template>,
    );

    await waitUntil(() => chartText().includes('Original'), { timeout: 5000 });

    group.value = 'Renamed';
    await settled();

    await waitUntil(() => chartText().includes('Renamed'), { timeout: 5000 });
    assert.notOk(chartText().includes('Original'), 'the old group is gone');
    assert.strictEqual(lines().length, 1);
  });

  test('option changes reach an existing chart', async function (assert) {
    const title = tracked('First title');

    await render(
      <template>
        <LineChart
          data-test-chart
          @title={{title.value}}
          {{style height="300px" width="500px"}}
          as |chart|
        >
          <chart.Axis @axis="left" @title="y" />
          <chart.Axis @axis="bottom" @title="x" @scaleType="labels" />
          <chart.TabularData @group="First" @keys={{KEYS}} @values={{FIRST}} />
        </LineChart>
      </template>,
    );

    await waitUntil(() => chartText().includes('First title'), {
      timeout: 5000,
    });

    title.value = 'Second title';
    await settled();

    await waitUntil(() => chartText().includes('Second title'), {
      timeout: 5000,
    });
    assert.notOk(chartText().includes('First title'));
  });

  test('new data or options update the chart it has, each on its own', async function (assert) {
    const values = tracked(FIRST);
    const title = tracked('Sold');
    const calls: string[] = [];

    // Records each chart made, and what it's asked to change.
    class RecordingChart extends CarbonLineChart {
      constructor(...args: ConstructorParameters<typeof CarbonLineChart>) {
        super(...args);
        calls.push('create');

        const { model } = this;
        const setOptions = model.setOptions.bind(model);
        const setData = model.setData.bind(model);

        model.setOptions = (options: unknown) => {
          calls.push('setOptions');
          setOptions(options);
        };

        model.setData = (data: unknown) => {
          calls.push('setData');

          return setData(data) as unknown;
        };
      }
    }

    class RecordingLineChart extends LineChart {
      ChartClass = RecordingChart;
    }

    await render(
      <template>
        <RecordingLineChart
          data-test-chart
          @title={{title.value}}
          {{style height="300px" width="500px"}}
          as |chart|
        >
          <chart.Axis @axis="left" @title="y" />
          <chart.Axis @axis="bottom" @title="x" @scaleType="labels" />
          <chart.TabularData
            @group="First"
            @keys={{KEYS}}
            @values={{values.value}}
          />
        </RecordingLineChart>
      </template>,
    );

    await waitUntil(() => lines().length === 1, { timeout: 5000 });

    assert.strictEqual(calls.filter((call) => call === 'create').length, 1);

    calls.length = 0;
    values.value = SECOND;
    await settled();

    assert.deepEqual(calls, ['setData'], 'new data sets only the data');

    calls.length = 0;
    title.value = 'Qty';
    await settled();

    assert.deepEqual(
      calls,
      ['setOptions'],
      'a new title sets only the options',
    );
  });

  test('@animations reaches each chart, and is on by default', async function (assert) {
    const animations = tracked<boolean | undefined>(undefined);
    const charts: CarbonChart[] = [];

    class Line extends LineChart {
      ChartClass = class extends CarbonLineChart {
        constructor(...args: ConstructorParameters<typeof CarbonLineChart>) {
          super(...args);
          charts.push(this);
        }
      };
    }

    class Pie extends PieChart {
      ChartClass = class extends CarbonPieChart {
        constructor(...args: ConstructorParameters<typeof CarbonPieChart>) {
          super(...args);
          charts.push(this);
        }
      };
    }

    class Bar extends SimpleBarChart {
      ChartClass = class extends CarbonSimpleBarChart {
        constructor(
          ...args: ConstructorParameters<typeof CarbonSimpleBarChart>
        ) {
          super(...args);
          charts.push(this);
        }
      };
    }

    const animated = () =>
      charts.map(
        (chart) =>
          (chart.model.getOptions() as { animations?: boolean }).animations,
      );

    await render(
      <template>
        <Line
          @animations={{animations.value}}
          {{style height="300px" width="500px"}}
          as |chart|
        >
          <chart.Axis @axis="left" @title="y" />
          <chart.Axis @axis="bottom" @title="x" @scaleType="labels" />
          <chart.TabularData @group="First" @keys={{KEYS}} @values={{FIRST}} />
        </Line>
        <Pie
          @animations={{animations.value}}
          {{style height="300px" width="500px"}}
          as |chart|
        >
          <chart.Axis @axis="left" @title="y" />
          <chart.Axis @axis="bottom" @title="x" @scaleType="labels" />
          <chart.TabularData @group="First" @keys={{KEYS}} @values={{FIRST}} />
        </Pie>
        <Bar
          @animations={{animations.value}}
          {{style height="300px" width="500px"}}
          as |chart|
        >
          <chart.Axis @axis="left" @title="y" />
          <chart.Axis @axis="bottom" @title="x" @scaleType="labels" />
          <chart.TabularData @group="First" @keys={{KEYS}} @values={{FIRST}} />
        </Bar>
      </template>,
    );

    await waitUntil(() => charts.length === 3, { timeout: 5000 });

    assert.deepEqual(animated(), [true, true, true], 'on by default');

    animations.value = false;
    await settled();

    assert.deepEqual(animated(), [false, false, false]);
  });

  test('it redraws when it resizes, and marks its holder while the page is full screen', async function (assert) {
    const width = tracked('500px');

    await render(
      <template>
        <SimpleBarChart
          data-test-chart
          @animations={{false}}
          {{style height="300px" width=width.value}}
          as |chart|
        >
          <chart.Axis @axis="left" @title="y" />
          <chart.Axis @axis="bottom" @title="x" @scaleType="labels" />
          <chart.TabularData @group="First" @keys={{KEYS}} @values={{FIRST}} />
        </SimpleBarChart>
      </template>,
    );

    const barWidth = () => find('path.bar')?.getBoundingClientRect().width ?? 0;
    const axisWidth = () =>
      find('g.axis.bottom path.domain')?.getBoundingClientRect().width ?? 0;

    await waitUntil(() => axisWidth() > 0);
    const before = axisWidth();

    width.value = '300px';
    await waitUntil(() => axisWidth() < before);
    assert.true(barWidth() > 0, 'it is redrawn to fit');

    const holder = '[data-test-chart] > .cds--chart-holder';

    document.dispatchEvent(new Event('fullscreenchange'));
    assert.dom(holder).hasClass('fullscreen');

    document.dispatchEvent(new Event('fullscreenchange'));
    assert.dom(holder).doesNotHaveClass('fullscreen');
  });

  test("it has the theme around it, else the app's, and follows it", async function (this: RenderingTestContext, assert) {
    const theme = tracked<CarbonTheme>('g90');
    const service = this.owner.lookup('service:carbon.theme');
    const themes = () =>
      findAll('.cds--chart-holder').map((holder) =>
        holder.getAttribute('data-carbon-theme'),
      );

    service.theme = 'g100';

    const Pie = <template>
      <PieChart @animations={{false}} as |chart|>
        <chart.Axis @axis="left" @title="y" />
        <chart.Axis @axis="bottom" @title="x" @scaleType="labels" />
        <chart.TabularData @group="First" @keys={{KEYS}} @values={{FIRST}} />
      </PieChart>
    </template>;

    await render(
      <template>
        <Theme @theme={{theme.value}}><Pie /></Theme>
        <Pie />
      </template>,
    );
    assert.deepEqual(themes(), ['g90', 'g100']);

    theme.value = 'white';
    service.theme = 'g10';
    await settled();
    assert.deepEqual(themes(), ['white', 'g10']);
  });

  for (const [name, dateOf] of [
    ['dates days apart', (i: number) => new Date(2026, 0, i + 1)],
    ['dates within a second', (i: number) => new Date(2026, 0, 1, 0, 0, 0, i)],
    ['timestamps within a second', (i: number) => i],
  ] as const) {
    test(`a point added keeps the others' dots, with ${name}`, async function (assert) {
      const point = (i: number): ChartData => ({
        group: '',
        date: dateOf(i),
        value: i % 5,
      });
      const data = tracked(Array.from({ length: 10 }, (_, i) => point(i)));

      await render(
        <template>
          <LineChart
            data-test-chart
            @animations={{false}}
            {{style height="300px" width="500px"}}
            as |chart|
          >
            <chart.Axis @axis="left" @title="y" />
            <chart.Axis @axis="bottom" @title="x" @scaleType="time" />
            <chart.TabularData @group="First" @data={{data.value}} />
          </LineChart>
        </template>,
      );
      await waitUntil(() => findAll('circle.dot').length === 10);
      const dots = findAll('circle.dot');

      data.value = [...data.value, point(10)];
      await waitUntil(() => findAll('circle.dot').length === 11);
      assert.strictEqual(
        dots.filter((dot) => dot.isConnected).length,
        10,
        'none is drawn again',
      );
    });
  }

  test('@data points are copied, not tagged in place', async function (assert) {
    const data: ChartData[] = KEYS.map((key, i) => ({
      group: '',
      key,
      value: FIRST[i]!,
    }));

    await render(
      <template>
        <LineChart
          data-test-chart
          {{style height="300px" width="500px"}}
          as |chart|
        >
          <chart.Axis @axis="left" @title="y" />
          <chart.Axis @axis="bottom" @title="x" @scaleType="labels" />
          <chart.TabularData @group="Tagged" @data={{data}} />
        </LineChart>
      </template>,
    );

    await waitUntil(() => lines().length === 1, { timeout: 5000 });
    assert.deepEqual(
      data.map((point) => point.group),
      ['', '', ''],
      "the caller's objects keep their own group",
    );
  });

  for (const { removed, scale, pairing } of [
    { removed: 'ColorScale', scale: true, pairing: false },
    { removed: 'ColorPairing', scale: false, pairing: true },
  ]) {
    test(`removing a ${removed} gives the default color back`, async function (assert) {
      const custom = tracked(false);

      await render(
        <template>
          <LineChart
            data-test-chart
            @animations={{false}}
            {{style height="300px" width="500px"}}
            as |chart|
          >
            {{#if custom.value}}
              {{#if scale}}
                <chart.ColorScale @name="First" @color="rgb(255, 0, 0)" />
              {{/if}}
              {{#if pairing}}
                <chart.ColorPairing @numberOfVariants={{1}} @option={{2}} />
              {{/if}}
            {{/if}}
            <chart.Axis @axis="left" @title="y" />
            <chart.Axis @axis="bottom" @title="x" @scaleType="labels" />
            <chart.TabularData
              @group="First"
              @keys={{KEYS}}
              @values={{FIRST}}
            />
          </LineChart>
        </template>,
      );
      await waitUntil(() => lines().length === 1, { timeout: 5000 });

      // The class names the palette's color, and a scale's color is a style.
      const look = () => {
        const line = lines()[0];

        return `${line?.getAttribute('class')} ${line?.getAttribute('style')}`;
      };

      const before = look();

      custom.value = true;
      await settled();
      await waitUntil(() => look() !== before, { timeout: 5000 });

      custom.value = false;
      await settled();
      await waitUntil(() => look() === before, { timeout: 5000 });
      assert.strictEqual(look(), before);
    });
  }

  test("removing an axis's @scaleType gives the default scale back", async function (assert) {
    const scaleType = tracked<'log' | undefined>(undefined);

    await render(
      <template>
        <LineChart
          data-test-chart
          @animations={{false}}
          {{style height="300px" width="500px"}}
          as |chart|
        >
          <chart.Axis @axis="left" @title="y" @scaleType={{scaleType.value}} />
          <chart.Axis @axis="bottom" @title="x" @scaleType="labels" />
          <chart.TabularData @group="First" @keys={{KEYS}} @values={{FIRST}} />
        </LineChart>
      </template>,
    );
    await waitUntil(() => lines().length === 1, { timeout: 5000 });

    const path = () => lines()[0]?.getAttribute('d');
    const linear = path();

    scaleType.value = 'log';
    await settled();
    await waitUntil(() => path() !== linear, { timeout: 5000 });

    scaleType.value = undefined;
    await settled();
    await waitUntil(() => path() === linear, { timeout: 5000 });
    assert.strictEqual(path(), linear);
  });

  test('removing @title removes the heading, and changing it keeps the chart', async function (assert) {
    const title = tracked<string | undefined>('Quarterly sales');

    await render(
      <template>
        <LineChart
          data-test-chart
          @title={{title.value}}
          @animations={{false}}
          {{style height="300px" width="500px"}}
          as |chart|
        >
          <chart.Axis @axis="left" @title="y" />
          <chart.Axis @axis="bottom" @title="x" @scaleType="labels" />
          <chart.TabularData @group="First" @keys={{KEYS}} @values={{FIRST}} />
        </LineChart>
      </template>,
    );
    await waitUntil(() => chartText().includes('Quarterly sales'), {
      timeout: 5000,
    });

    const svg = find('.cds--cc--chart-wrapper');

    title.value = 'Yearly sales';
    await settled();
    await waitUntil(() => chartText().includes('Yearly sales'), {
      timeout: 5000,
    });
    assert.strictEqual(find('.cds--cc--chart-wrapper'), svg, 'the same chart');

    title.value = undefined;
    await settled();
    await waitUntil(
      () => lines().length === 1 && !chartText().includes('Yearly sales'),
      { timeout: 5000 },
    );
    assert.notOk(chartText().includes('Yearly sales'));
  });
});
