import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click, find, rerender } from '@ember/test-helpers';
import Accordion from '#src/components/accordion.gts';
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

module('Integration | Component | Accordion', (hooks) => {
  setupRenderingTest(hooks);

  test('white theme: should display accordion', async function (this: RenderingTestContext, assert) {
    disableCarbonStyles();
    await render(
      <template>
        <Accordion as |A|>
          <A @title="Section 1">
            <p>Lorem ipsum</p>
          </A>
        </Accordion>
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

  test('dark theme: should display accordion', async function (this: RenderingTestContext, assert) {
    disableCarbonStyles();
    const darkStyleValue = tracked('');

    await render(
      <template>
        <Accordion as |A|>
          <A @title="Section 1">
            <p>Lorem ipsum</p>
          </A>
        </Accordion>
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

  test('should open and close accordion item on click', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <Accordion as |Item|>
          <Item @title="Section 1">
            <p>Lorem ipsum</p>
          </Item>
        </Accordion>
      </template>,
    );

    await waitForAnimationFrame();
    const closedStyles = getAllElementComputedStyles(
      this.element.firstElementChild!,
    );

    await click('.cds--accordion__heading');
    assert.dom('.cds--accordion__item--active').exists('item is active');
    await waitForAnimationFrame();
    const openStyles = getAllElementComputedStyles(
      this.element.firstElementChild!,
    );

    const stylesDiff = getStylesDiff(closedStyles, openStyles);

    assert.snapshot(stylesDiff, 'should have correct styles when opened');

    await click('.cds--accordion__heading');
    await waitForAnimationFrame();
    const closedAgainStyles = getAllElementComputedStyles(
      this.element.firstElementChild!,
    );

    assert
      .dom('.cds--accordion__item--active')
      .doesNotExist('item is not active');

    const stylesDiff2 = getStylesDiff(openStyles, closedAgainStyles);

    assert.snapshot(
      stylesDiff2,
      'should have correct styles when closed again',
    );
  });

  test('should not open disabled accordion item', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <Accordion @disabled={{true}} as |Item|>
          <Item @title="Section 1">
            <p>Lorem ipsum</p>
          </Item>
        </Accordion>
      </template>,
    );

    await waitForAnimationFrame();
    const disabledStyles = getAllElementComputedStyles(
      this.element.firstElementChild!,
    );

    assert.dom('.cds--accordion__item--disabled').exists('item is disabled');

    try {
      await click('.cds--accordion__heading');
    } catch (e) {
      assert.ok(
        (e as Error).message.includes('Can not `click` disabled'),
        'error message is correct when clicking disabled item',
      );
    }

    await waitForAnimationFrame();
    const stylesAfterClick = getAllElementComputedStyles(
      this.element.firstElementChild!,
    );

    const stylesDiff = getStylesDiff(disabledStyles, stylesAfterClick);

    assert.deepEqual(stylesDiff, [], 'styles should not change after click');
  });

  test('a per-item @isDisabled disables only that item and cannot be opened', async function (assert) {
    await render(
      <template>
        <Accordion as |Item|>
          <Item @title="Section 1" @isDisabled={{true}}>
            <p>Disabled body</p>
          </Item>
          <Item @title="Section 2">
            <p>Enabled body</p>
          </Item>
        </Accordion>
      </template>,
    );

    const headings = document.querySelectorAll('.cds--accordion__heading');
    const items = document.querySelectorAll('.cds--accordion__item');

    assert
      .dom(headings[0])
      .isDisabled('the @isDisabled item heading is disabled');
    assert.dom(items[0]).hasClass('cds--accordion__item--disabled');
    assert.dom(headings[1]).isNotDisabled('sibling heading stays enabled');
    assert.dom(items[1]).doesNotHaveClass('cds--accordion__item--disabled');

    await click(headings[1]!);
    assert
      .dom(items[1])
      .hasClass('cds--accordion__item--active', 'enabled sibling opens');
    assert
      .dom(items[0])
      .doesNotHaveClass(
        'cds--accordion__item--active',
        'disabled item stays closed',
      );
  });

  test('a per-item @isDisabled={{false}} overrides Accordion @disabled', async function (assert) {
    await render(
      <template>
        <Accordion @disabled={{true}} as |Item|>
          <Item @title="Section 1" @isDisabled={{false}}>
            <p>Body 1</p>
          </Item>
          <Item @title="Section 2">
            <p>Body 2</p>
          </Item>
        </Accordion>
      </template>,
    );

    const headings = document.querySelectorAll('.cds--accordion__heading');
    const items = document.querySelectorAll('.cds--accordion__item');

    assert.dom(headings[0]).isNotDisabled('the per-item override wins');
    assert.dom(items[0]).doesNotHaveClass('cds--accordion__item--disabled');
    assert
      .dom(headings[1])
      .isDisabled('items without an override inherit @disabled');

    await click(headings[0]!);
    assert.dom(items[0]).hasClass('cds--accordion__item--active');
  });

  test('@title is the title, with no whitespace around it', async function (assert) {
    await render(
      <template>
        <Accordion as |Item|><Item @title="Section 1">Content</Item></Accordion>
      </template>,
    );

    assert.strictEqual(
      find('.cds--accordion__title')?.textContent,
      'Section 1',
    );
  });

  test('without a title, it is "title", as in Carbon React', async function (assert) {
    await render(
      <template>
        <Accordion as |Item|><Item>Content</Item></Accordion>
      </template>,
    );

    assert.strictEqual(find('.cds--accordion__title')?.textContent, 'title');
  });

  test('the title block takes markup, with the content in the default block', async function (assert) {
    await render(
      <template>
        <Accordion as |Item|>
          <Item>
            <:title>Production <strong data-test-badge>Live</strong></:title>
            <:default><p data-test-content>Lorem ipsum</p></:default>
          </Item>
        </Accordion>
      </template>,
    );

    assert
      .dom('.cds--accordion__heading .cds--accordion__title [data-test-badge]')
      .hasText('Live');
    assert.strictEqual(
      find('.cds--accordion__title')?.textContent,
      'Production Live',
    );
    assert.dom('.cds--accordion__content [data-test-content]').exists();

    await click('.cds--accordion__heading');

    assert
      .dom('.cds--accordion__item')
      .hasClass('cds--accordion__item--active');
  });
});
