import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click, find, findAll, rerender } from '@ember/test-helpers';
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

  test('a per-item @disabled disables only that item and cannot be opened', async function (assert) {
    await render(
      <template>
        <Accordion as |Item|>
          <Item @title="Section 1" @disabled={{true}}>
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
      .isDisabled('the @disabled item heading is disabled');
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

  test('a per-item @disabled={{false}} overrides Accordion @disabled', async function (assert) {
    await render(
      <template>
        <Accordion @disabled={{true}} as |Item|>
          <Item @title="Section 1" @disabled={{false}}>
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

    await render(
      <template>
        <Accordion as |Item|><Item @title="">Content</Item></Accordion>
      </template>,
    );

    assert.strictEqual(
      find('.cds--accordion__title')?.textContent,
      '',
      'an empty @title stays empty',
    );
  });

  test('@aria-label names the heading, not the item', async function (assert) {
    await render(
      <template>
        <Accordion as |Item|>
          <Item @title="Section 1" @aria-label="First section">Content</Item>
        </Accordion>
      </template>,
    );

    assert
      .dom('.cds--accordion__heading')
      .hasAttribute('aria-label', 'First section');
    assert.dom('.cds--accordion__item').doesNotHaveAttribute('aria-label');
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

  test('@isFlush adds the flush class, except with @align="start"', async function (assert) {
    const align = tracked<'start' | 'end'>('end');

    await render(
      <template>
        <Accordion @isFlush={{true}} @align={{align.value}} as |Item|>
          <Item @title="Section 1">Content</Item>
        </Accordion>
      </template>,
    );

    assert.dom('.cds--accordion').hasClass('cds--accordion--flush');

    align.value = 'start';
    await rerender();
    assert.dom('.cds--accordion').doesNotHaveClass('cds--accordion--flush');
  });

  test('it is a ul, and an ol with @ordered', async function (assert) {
    const ordered = tracked(false);

    await render(
      <template>
        <Accordion @ordered={{ordered.value}} as |Item|>
          <Item @title="Section 1">Content</Item>
        </Accordion>
      </template>,
    );

    assert.dom('ul.cds--accordion').exists();

    ordered.value = true;
    await rerender();
    assert.dom('ol.cds--accordion').exists();
    assert.dom('ul.cds--accordion').doesNotExist();
  });

  test('an item opens and closes with its @open', async function (assert) {
    const open = tracked(false);

    await render(
      <template>
        <Accordion as |Item|>
          <Item @title="Section 1" @open={{open.value}}>Content</Item>
          <Item @title="Section 2">Content</Item>
        </Accordion>
      </template>,
    );

    const items = document.querySelectorAll('.cds--accordion__item');

    assert.dom(items[0]).doesNotHaveClass('cds--accordion__item--active');

    open.value = true;
    await rerender();
    assert.dom(items[0]).hasClass('cds--accordion__item--active');

    open.value = false;
    await rerender();
    assert.dom(items[0]).doesNotHaveClass('cds--accordion__item--active');
  });

  test('each item opens and closes on its own, as in Carbon React', async function (assert) {
    await render(
      <template>
        <Accordion as |Item|>
          <Item @title="Section 1">Content</Item>
          <Item @title="Section 2">Content</Item>
        </Accordion>
      </template>,
    );

    const [first, second] = findAll('.cds--accordion__heading');

    await click(first!);
    await click(second!);
    assert.dom('.cds--accordion__item--active').exists({ count: 2 });

    await click(first!);
    assert.dom(first).hasAttribute('aria-expanded', 'false');
    assert.dom(second).hasAttribute('aria-expanded', 'true');
  });

  test('the heading toggles an item given @open, until @open changes', async function (assert) {
    const open = tracked(true);
    const clicks: boolean[] = [];
    const onHeadingClick = ({ isOpen }: { isOpen: boolean }) =>
      clicks.push(isOpen);

    await render(
      <template>
        <Accordion as |Item|>
          <Item
            @title="Section 1"
            @open={{open.value}}
            @onHeadingClick={{onHeadingClick}}
          >Content</Item>
        </Accordion>
      </template>,
    );

    await click('.cds--accordion__heading');
    assert
      .dom('.cds--accordion__heading')
      .hasAttribute('aria-expanded', 'false', 'the heading closes it');
    assert.deepEqual(clicks, [false]);

    open.value = false;
    await rerender();
    open.value = true;
    await rerender();
    assert
      .dom('.cds--accordion__heading')
      .hasAttribute('aria-expanded', 'true', 'a change to @open opens it');
  });

  test('@open going from unset to false keeps what the heading did', async function (assert) {
    const open = tracked<boolean | undefined>(undefined);

    await render(
      <template>
        <Accordion as |Item|>
          <Item @title="Section 1" @open={{open.value}}>Content</Item>
        </Accordion>
      </template>,
    );

    await click('.cds--accordion__heading');
    open.value = false;
    await rerender();
    assert
      .dom('.cds--accordion__heading')
      .hasAttribute('aria-expanded', 'true', 'unset is false, as in React');
  });

  test('@onHeadingClick gets whether the item is now open and the click', async function (assert) {
    const calls: { isOpen: boolean; event: MouseEvent }[] = [];
    const onHeadingClick = (state: { isOpen: boolean; event: MouseEvent }) =>
      calls.push(state);

    await render(
      <template>
        <Accordion as |Item|>
          <Item @title="Section 1" @onHeadingClick={{onHeadingClick}}>
            Content
          </Item>
        </Accordion>
      </template>,
    );

    await click('.cds--accordion__heading');
    await click('.cds--accordion__heading');

    assert.deepEqual(
      calls.map(({ isOpen }) => isOpen),
      [true, false],
    );
    assert.true(calls[0]?.event instanceof MouseEvent);
    assert.strictEqual(
      calls[0]?.event.target,
      find('.cds--accordion__heading'),
    );
  });

  test('a disabled item can be open, but not active', async function (assert) {
    await render(
      <template>
        <Accordion as |Item|>
          <Item @title="Section 1" @open={{true}} @disabled={{true}}>
            Content
          </Item>
        </Accordion>
      </template>,
    );

    assert
      .dom('.cds--accordion__heading')
      .hasAttribute('aria-expanded', 'true');
    assert
      .dom('.cds--accordion__item')
      .hasClass('cds--accordion__item--disabled')
      .doesNotHaveClass('cds--accordion__item--active');
  });

  test("@size adds both of Carbon React's size classes", async function (assert) {
    await render(
      <template>
        <Accordion @size="sm" as |Item|>
          <Item @title="Section 1">Content</Item>
        </Accordion>
      </template>,
    );

    assert
      .dom('.cds--accordion')
      .hasClass('cds--accordion--sm')
      .hasClass('cds--layout--size-sm');
  });
});
