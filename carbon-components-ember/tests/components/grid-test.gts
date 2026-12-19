import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, rerender } from '@ember/test-helpers';
import Grid from '#src/components/grid.gts';
import FlexGrid from '#src/components/grid/flex-grid.gts';
import Row from '#src/components/grid/row.gts';
import Column from '#src/components/grid/column.gts';
import ColumnHang from '#src/components/grid/column-hang.gts';
import GridSettings from '#src/components/grid/grid-settings.gts';
import * as carbonDarkStyle from '../styles/carbon-gray-90.scss?inline';
import { tracked } from '@glimmer/tracking';
import {
  getAllElementComputedStyles,
  getStylesDiff,
  waitForAnimationFrame,
  disableCarbonStyles,
  enableCarbonStyles,
  nonce,
} from '../helpers';

import type { RenderingTestContext } from '@ember/test-helpers/setup-rendering-context';

module('Integration | Component | Grid', (hooks) => {
  setupRenderingTest(hooks);

  test('white theme: should display grid', async function (this: RenderingTestContext, assert) {
    disableCarbonStyles();
    await render(
      <template>
        <FlexGrid>
          <Row>
            <Column>Column 1</Column>
            <Column>Column 2</Column>
          </Row>
        </FlexGrid>
      </template>,
    );

    await waitForAnimationFrame();
    const styles = getAllElementComputedStyles(this.element.firstElementChild!);

    enableCarbonStyles();
    await waitForAnimationFrame();
    const withCarbonStyles = getAllElementComputedStyles(
      this.element.firstElementChild!,
    );

    const stylesDiff = getStylesDiff(styles, withCarbonStyles);

    assert.snapshot(stylesDiff, 'should have correct initial styles');
  });

  test('dark theme: should display grid', async function (this: RenderingTestContext, assert) {
    disableCarbonStyles();
    const darkStyleValue = tracked('');

    await render(
      <template>
        <FlexGrid>
          <Row>
            <Column>Column 1</Column>
            <Column>Column 2</Column>
          </Row>
        </FlexGrid>
        <style nonce={{nonce}}>
          {{darkStyleValue.value}}
        </style>
      </template>,
    );

    await waitForAnimationFrame();
    const styles = getAllElementComputedStyles(this.element.firstElementChild!);

    enableCarbonStyles();
    darkStyleValue.value = carbonDarkStyle.default;
    await rerender();
    await waitForAnimationFrame();
    const withCarbonStyles = getAllElementComputedStyles(
      this.element.firstElementChild!,
    );

    const stylesDiff = getStylesDiff(styles, withCarbonStyles);

    assert.snapshot(stylesDiff, 'should correctly switch to dark styles');
  });

  test('FlexGrid renders the base grid class', async function (assert) {
    await render(
      <template>
        <FlexGrid>content</FlexGrid>
      </template>,
    );

    assert.dom('.cds--grid').exists();
    assert.dom('.cds--css-grid').doesNotExist();
  });

  test('FlexGrid modifier arguments add the grid modifier classes', async function (assert) {
    await render(
      <template>
        <FlexGrid
          @condensed={{true}}
          @narrow={{true}}
          @fullWidth={{true}}
          @withRowGap={{true}}
        >content</FlexGrid>
      </template>,
    );

    assert
      .dom('.cds--grid')
      .hasClass('cds--grid--condensed')
      .hasClass('cds--grid--narrow')
      .hasClass('cds--grid--full-width')
      .hasClass('cds--grid--with-row-gap');
  });

  test('Row renders the base row class', async function (assert) {
    await render(
      <template>
        <Row>content</Row>
      </template>,
    );

    assert.dom('.cds--row').exists();
  });

  test('Row @condensed and @narrow add modifier classes', async function (assert) {
    await render(
      <template>
        <Row @condensed={{true}} @narrow={{true}}>content</Row>
      </template>,
    );

    assert.dom('.cds--row--condensed').exists();
    assert.dom('.cds--row--narrow').exists();
  });

  test('Column defaults to the auto-width col class', async function (assert) {
    await render(
      <template>
        <Column>content</Column>
      </template>,
    );

    assert.dom('.cds--col').exists();
  });

  test('Column @sm as true adds the auto column class for the breakpoint', async function (assert) {
    await render(
      <template>
        <Column @sm={{true}}>content</Column>
      </template>,
    );

    assert.dom('.cds--col-sm').exists();
  });

  test('Column breakpoint span numbers add the matching column classes', async function (assert) {
    await render(
      <template>
        <Column @sm={{2}} @md={{4}} @lg={{6}}>content</Column>
      </template>,
    );

    assert.dom('.cds--col-sm-2').exists();
    assert.dom('.cds--col-md-4').exists();
    assert.dom('.cds--col-lg-6').exists();
  });

  test('Column breakpoint objects add span and offset classes', async function (assert) {
    await render(
      <template>
        <Column @sm={{hash span=1 offset=3}}>content</Column>
      </template>,
    );

    assert.dom('.cds--col-sm-1').exists();
    assert.dom('.cds--offset-sm-3').exists();
  });

  test('FlexGrid yields its Row and flexbox Column', async function (assert) {
    await render(
      <template>
        <FlexGrid @condensed={{true}} as |grid|>
          <grid.Row><grid.Column @lg={{4}}>content</grid.Column></grid.Row>
        </FlexGrid>
      </template>,
    );

    assert.dom('.cds--grid.cds--grid--condensed').exists();
    assert.dom('.cds--css-grid').doesNotExist();
    assert.dom('.cds--row .cds--col-lg-4').hasText('content');
  });

  test('FlexGrid passes @as and attributes to the grid element', async function (assert) {
    await render(
      <template>
        <FlexGrid @as="section" class="custom" data-test-grid>content</FlexGrid>
      </template>,
    );

    assert.dom('section.cds--grid.custom[data-test-grid]').hasText('content');
  });

  test('a Grid nested in a FlexGrid is a CSS Grid of its own', async function (assert) {
    await render(
      <template>
        <FlexGrid as |g|>
          <g.Grid>nested</g.Grid>
        </FlexGrid>
      </template>,
    );

    assert.dom('.cds--grid > .cds--css-grid').hasText('nested');
    assert.dom('.cds--subgrid').doesNotExist();
  });

  test('ColumnHang renders the column hang class', async function (assert) {
    await render(
      <template>
        <ColumnHang>Text</ColumnHang>
      </template>,
    );

    assert.dom('.cds--grid-column-hang').exists().hasText('Text');
  });

  module('Grid', function () {
    test('renders the CSS Grid', async function (assert) {
      await render(
        <template>
          <Grid>content</Grid>
        </template>,
      );

      assert.dom('.cds--css-grid').exists();
      assert.dom('.cds--grid').doesNotExist();
    });

    test('@as renders a custom element type', async function (assert) {
      await render(
        <template>
          <Grid @as="section">content</Grid>
        </template>,
      );

      assert.dom('section.cds--css-grid').hasText('content');
    });

    test('renders the flexbox grid with enable-css-grid off', async function (this: RenderingTestContext, assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .disable('enable-css-grid');

      await render(
        <template>
          <Grid @condensed={{true}} as |g|>
            <g.Row><g.Column @sm={{2}}>content</g.Column></g.Row>
            <g.Grid>nested</g.Grid>
          </Grid>
        </template>,
      );

      assert.dom('.cds--css-grid').doesNotExist();
      assert.dom('.cds--grid.cds--grid--condensed').exists();
      assert.dom('.cds--row .cds--col-sm-2').hasText('content');
      assert.dom('.cds--grid .cds--grid').hasText('nested');
      assert.dom('.cds--subgrid').doesNotExist();
    });

    test('modifier arguments add the css grid modifier classes', async function (assert) {
      await render(
        <template>
          <Grid
            @condensed={{true}}
            @fullWidth={{true}}
            @withRowGap={{true}}
          >content</Grid>
        </template>,
      );

      assert.dom('.cds--css-grid--condensed').exists();
      assert.dom('.cds--css-grid--full-width').exists();
      assert.dom('.cds--css-grid--with-row-gap').exists();
    });

    test('@narrow takes precedence over @condensed', async function (assert) {
      await render(
        <template>
          <Grid @narrow={{true}} @condensed={{true}}>content</Grid>
        </template>,
      );

      assert.dom('.cds--css-grid--narrow').exists();
      assert.dom('.cds--css-grid--condensed').doesNotExist();
    });

    test('@align adds the alignment class', async function (assert) {
      await render(
        <template>
          <Grid @align="start">content</Grid>
          <Grid @align="end">content</Grid>
          <Grid @align="center">content</Grid>
        </template>,
      );

      assert.dom('.cds--css-grid--start').exists({ count: 1 });
      assert.dom('.cds--css-grid--end').exists({ count: 1 });
    });

    test('the yielded Column renders css grid column classes', async function (assert) {
      await render(
        <template>
          <Grid as |g|>
            <g.Column @sm={{4}} @md={{true}} @lg="75%">content</g.Column>
          </Grid>
        </template>,
      );

      assert.dom('.cds--css-grid-column').exists();
      assert.dom('.cds--sm\\:col-span-4').exists();
      assert.dom('.cds--md\\:col-span-auto').exists();
      assert.dom('.cds--lg\\:col-span-75').exists();
    });

    test('the yielded Column supports offset, start and end', async function (assert) {
      await render(
        <template>
          <Grid as |g|>
            <g.Column @sm={{hash span=1 offset=3}}>offset</g.Column>
            <g.Column @md={{hash start=3 end=9}}>start/end</g.Column>
          </Grid>
        </template>,
      );

      assert.dom('.cds--sm\\:col-span-1').exists();
      assert.dom('.cds--sm\\:col-start-4').exists();
      assert.dom('.cds--md\\:col-start-3').exists();
      assert.dom('.cds--md\\:col-end-9').exists();
    });

    test('the yielded Column supports a breakpoint-independent @span', async function (assert) {
      await render(
        <template>
          <Grid as |g|>
            <g.Column @span={{8}}>span</g.Column>
            <g.Column @span={{hash start=2 end=6}}>start/end</g.Column>
          </Grid>
        </template>,
      );

      assert.dom('.cds--col-span-8').exists();
      assert.dom('.cds--col-start-2').exists();
      assert.dom('.cds--col-end-6').exists();
    });

    test('a nested Grid renders as a subgrid', async function (assert) {
      await render(
        <template>
          <Grid as |g|>
            <g.Column @sm={{4}}>
              <g.Grid @narrow={{true}} @withRowGap={{true}}>nested</g.Grid>
            </g.Column>
          </Grid>
        </template>,
      );

      assert.dom('.cds--subgrid').exists();
      assert.dom('.cds--subgrid--narrow').exists();
      assert.dom('.cds--subgrid--with-row-gap').exists();
      assert.dom('.cds--css-grid').exists({ count: 1 });
    });

    test('a nested Grid defaults to the wide subgrid gutter mode', async function (assert) {
      await render(
        <template>
          <Grid as |g|>
            <g.Grid>nested</g.Grid>
          </Grid>
        </template>,
      );

      assert.dom('.cds--subgrid--wide').exists();
    });
  });

  module('GridSettings', function () {
    test('yields a Column for the given mode', async function (assert) {
      await render(
        <template>
          <GridSettings @mode="css-grid" as |g|>
            <g.Grid>
              <g.Column @sm={{2}}>content</g.Column>
            </g.Grid>
          </GridSettings>
        </template>,
      );

      assert.dom('.cds--css-grid').exists();
      assert.dom('.cds--css-grid-column').exists();
      assert.dom('.cds--sm\\:col-span-2').exists();
    });

    test('@subgrid makes the yielded Grid render as a subgrid', async function (assert) {
      await render(
        <template>
          <GridSettings @mode="css-grid" @subgrid={{true}} as |g|>
            <g.Grid>content</g.Grid>
          </GridSettings>
        </template>,
      );

      assert.dom('.cds--subgrid').exists();
      assert.dom('.cds--css-grid').doesNotExist();
    });

    test('yields a flexbox Column by default', async function (assert) {
      await render(
        <template>
          <GridSettings as |g|>
            <g.Row>
              <g.Column @sm={{2}}>content</g.Column>
            </g.Row>
          </GridSettings>
        </template>,
      );

      assert.dom('.cds--row > .cds--col-sm-2').hasText('content');
    });
  });
});
