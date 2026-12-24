import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { find, render, rerender } from '@ember/test-helpers';
import HStack from '#src/components/h-stack.gts';
import Stack from '#src/components/stack.gts';
import VStack from '#src/components/v-stack.gts';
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

module('Integration | Component | Stack', (hooks) => {
  setupRenderingTest(hooks);

  test('white theme: should display stack', async function (this: RenderingTestContext, assert) {
    disableCarbonStyles();
    await render(
      <template>
        <Stack @gap={{6}}>
          <div>Item 1</div>
          <div>Item 2</div>
          <div>Item 3</div>
        </Stack>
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

  test('dark theme: should display stack', async function (this: RenderingTestContext, assert) {
    disableCarbonStyles();
    const darkStyleValue = tracked('');

    await render(
      <template>
        <Stack @gap={{6}}>
          <div>Item 1</div>
          <div>Item 2</div>
          <div>Item 3</div>
        </Stack>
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

  test('renders a vertical stack by default', async function (assert) {
    await render(
      <template>
        <Stack>
          <div>Item 1</div>
        </Stack>
      </template>,
    );

    assert.dom('div').hasClass('cds--stack-vertical');
    assert.dom('div').doesNotHaveClass('cds--stack-horizontal');
  });

  test('@orientation="horizontal" renders a horizontal stack', async function (assert) {
    await render(
      <template>
        <Stack @orientation="horizontal">
          <div>Item 1</div>
        </Stack>
      </template>,
    );

    assert.dom('div').hasClass('cds--stack-horizontal');
    assert.dom('div').doesNotHaveClass('cds--stack-vertical');
  });

  test('@gap as a number sets the spacing scale class', async function (assert) {
    await render(
      <template>
        <Stack @gap={{6}}>
          <div>Item 1</div>
        </Stack>
      </template>,
    );

    assert.dom('div').hasClass('cds--stack-scale-6');
  });

  test('@gap as a string sets a custom gap style', async function (assert) {
    await render(
      <template>
        <Stack @gap="2rem">
          <div>Item 1</div>
        </Stack>
      </template>,
    );

    assert.dom('div').hasAttribute('style', '--cds-stack-gap: 2rem;');
  });

  test('@as renders a custom element type', async function (assert) {
    await render(
      <template>
        <Stack @as="ul">
          <li>Item 1</li>
        </Stack>
      </template>,
    );

    assert.dom('div').doesNotExist();
    assert.dom('ul').exists();
    assert.dom('ul').hasClass('cds--stack-vertical');
  });

  test('passes through html attributes', async function (assert) {
    await render(
      <template>
        <Stack id="my-stack" class="custom-class">
          <div>Item 1</div>
        </Stack>
      </template>,
    );

    assert.dom('#my-stack').exists();
    assert.dom('div').hasClass('custom-class');
    assert.dom('div').hasClass('cds--stack-vertical');
  });

  test('HStack and VStack are a Stack in one direction', async function (assert) {
    await render(
      <template>
        <HStack @as="ul" @gap={{4}} class="h"><li>Item</li></HStack>
        <VStack @as="ol" @gap={{5}} class="v"><li>Item</li></VStack>
      </template>,
    );

    assert
      .dom('ul')
      .hasAttribute('class', 'cds--stack-horizontal cds--stack-scale-4 h');
    assert
      .dom('ol')
      .hasAttribute('class', 'cds--stack-vertical cds--stack-scale-5 v');
    assert.strictEqual(find('ul')!.innerHTML, '<li>Item</li>');
  });
});
