import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  click,
  find,
  focus,
  render,
  settled,
  triggerEvent,
  triggerKeyEvent,
} from '@ember/test-helpers';
import ComboButton from '#src/components/combo-button.gts';
import { setupCarbon } from '#src/test-support.ts';
import { nonce, waitForAnimationFrame } from '../helpers';

import type { RenderingTestContext } from '@ember/test-helpers/setup-rendering-context';

module('Integration | Component | ComboButton', function (hooks) {
  setupRenderingTest(hooks);
  setupCarbon(hooks);

  test('it renders a primary action and a trigger for the menu', async function (assert) {
    await render(
      <template>
        <ComboButton @label="Save" class="extra" data-test-combo as |MenuItem|>
          <MenuItem @label="Save as" />
        </ComboButton>
      </template>,
    );

    assert
      .dom('[data-test-combo]')
      .hasClass('cds--combo-button__container')
      .hasClass('cds--combo-button__container--lg')
      .hasClass('extra');
    assert
      .dom('.cds--combo-button__primary-action button')
      .hasText('Save')
      .hasAttribute('title', 'Save');
    assert
      .dom('button.cds--combo-button__trigger')
      .hasAria('haspopup', 'true')
      .hasAria('expanded', 'false')
      .doesNotHaveAria('controls');
    const tooltipId = find('.cds--combo-button__trigger')?.getAttribute(
      'aria-labelledby',
    );

    assert.dom(`[id="${tooltipId}"]`).hasText('Additional actions');
    assert.dom('[role="menu"]').doesNotExist();
  });

  test("pressing the trigger doesn't open its tooltip", async function (assert) {
    await render(
      <template>
        <ComboButton @label="Save" as |MenuItem|>
          <MenuItem @label="Save as" />
        </ComboButton>
      </template>,
    );

    await triggerEvent('.cds--combo-button__trigger', 'mousedown');

    assert.dom('.cds--combo-button__trigger').isFocused();
    assert
      .dom('.cds--icon-tooltip:has(.cds--combo-button__trigger)')
      .doesNotHaveClass('cds--popover--open');
  });

  test('@size, @disabled and @tooltipAlignment', async function (assert) {
    await render(
      <template>
        <ComboButton
          @label="Save"
          @size="sm"
          @disabled={{true}}
          @tooltipAlignment="bottom"
          as |MenuItem|
        >
          <MenuItem @label="Save as" />
        </ComboButton>
      </template>,
    );

    assert
      .dom('.cds--combo-button__container')
      .hasClass('cds--combo-button__container--sm');
    assert.dom('.cds--combo-button__primary-action button').isDisabled();
    assert
      .dom('button.cds--combo-button__trigger')
      .isDisabled()
      .hasClass('cds--btn--sm');
    assert
      .dom('.cds--icon-tooltip:has(.cds--combo-button__trigger)')
      .hasClass('cds--popover--bottom');
  });

  test('@onClick gets clicks on the primary action', async function (assert) {
    const clicks: MouseEvent[] = [];
    const onClick = (event: MouseEvent) => clicks.push(event);

    await render(
      <template>
        <ComboButton @label="Save" @onClick={{onClick}} as |MenuItem|>
          <MenuItem @label="Save as" />
        </ComboButton>
      </template>,
    );

    await click('.cds--combo-button__trigger');
    assert.strictEqual(clicks.length, 0, 'the trigger is not the action');
    await click('.cds--combo-button__primary-action button');
    assert.strictEqual(clicks.length, 1);
    assert.true(clicks[0] instanceof MouseEvent);
  });

  test('the trigger opens a menu as wide as the ComboButton, below it', async function (assert) {
    await render(
      <template>
        <ComboButton @label="Save" as |MenuItem|>
          <MenuItem @label="Save as" />
        </ComboButton>
      </template>,
    );

    await click('.cds--combo-button__trigger');
    await waitForAnimationFrame();

    const menu = find('[role="menu"]') as HTMLElement;
    const container = find('.cds--combo-button__container') as HTMLElement;

    assert
      .dom(menu)
      .hasAria('label', 'Additional actions')
      .hasClass('cds--combo-button__bottom')
      .hasClass('cds--menu--lg');
    assert
      .dom('.cds--combo-button__container')
      .hasClass('cds--combo-button__container--open')
      .hasAttribute('aria-owns', menu.id);
    assert
      .dom('.cds--combo-button__trigger')
      .hasAria('expanded', 'true')
      .hasAria('controls', menu.id);

    const containerRect = container.getBoundingClientRect();

    // offsetWidth is the layout width, which the scaled test container's
    // client rects aren't; it rounds.
    assert.true(
      Math.abs(parseFloat(menu.style.width) - container.offsetWidth) < 1,
      `the menu is ${menu.style.width} wide, the ComboButton ${container.offsetWidth}px`,
    );
    assert.strictEqual(
      Math.round(menu.getBoundingClientRect().top),
      Math.round(containerRect.bottom),
    );
    assert.strictEqual(
      Math.round(menu.getBoundingClientRect().left),
      Math.round(containerRect.left),
    );

    await click('.cds--combo-button__trigger');
    assert.dom('[role="menu"]').doesNotExist('the trigger closes it');
  });

  test('the menu flips above without room below, unless enable-v12-dynamic-floating-styles is on', async function (this: RenderingTestContext, assert) {
    const renderAtBottom = () =>
      render(
        <template>
          <style nonce={{nonce}}>
            .combo-button-test__bottom {
              position: absolute;
              inset-block-end: 0;
              inset-inline-start: 0;
            }
          </style>
          <div class="combo-button-test__bottom">
            <ComboButton @label="Save" as |MenuItem|>
              <MenuItem @label="Save as" />
              <MenuItem @label="Export" />
            </ComboButton>
          </div>
        </template>,
      );
    const menuIsAbove = () =>
      find('[role="menu"]')!.getBoundingClientRect().bottom <=
      find('.cds--combo-button__container')!.getBoundingClientRect().top + 1;

    await renderAtBottom();
    await click('.cds--combo-button__trigger');
    await waitForAnimationFrame();
    assert.true(menuIsAbove(), 'it flips');

    this.owner
      .lookup('service:carbon.feature-flags')
      .enable('enable-v12-dynamic-floating-styles');
    await renderAtBottom();
    await click('.cds--combo-button__trigger');
    await waitForAnimationFrame();
    assert.false(menuIsAbove(), 'it stays below with the flag');
  });

  test('the menu hides once the ComboButton scrolls out of view, unless enable-v12-dynamic-floating-styles is on', async function (this: RenderingTestContext, assert) {
    const renderScrolled = async () => {
      await render(
        <template>
          <style nonce={{nonce}}>
            .combo-button-test__scroller {
              block-size: 100px;
              overflow: auto;
            }
            .combo-button-test__spacer {
              block-size: 400px;
            }
          </style>
          <div class="combo-button-test__scroller">
            <ComboButton @label="Save" as |MenuItem|>
              <MenuItem @label="Save as" />
            </ComboButton>
            <div class="combo-button-test__spacer"></div>
          </div>
        </template>,
      );
      await click('.cds--combo-button__trigger');
      await waitForAnimationFrame();
      find('.combo-button-test__scroller')!.scrollTop = 300;
      await waitForAnimationFrame();
      await waitForAnimationFrame();
      await settled();
      const menu = find('[role="menu"]') as HTMLElement | null;

      return menu ? menu.style.visibility || 'visible' : 'closed';
    };

    // Hiding it takes focus out of it, which closes it.
    assert.true(
      ['hidden', 'closed'].includes(await renderScrolled()),
      'it hides',
    );

    this.owner
      .lookup('service:carbon.feature-flags')
      .enable('enable-v12-dynamic-floating-styles');
    assert.strictEqual(
      await renderScrolled(),
      'visible',
      'it stays visible with the flag',
    );
  });

  test('@menuAlignment places the menu, and only top and bottom set its width', async function (assert) {
    const renderWithRoomAbove = async (alignment: 'top' | 'top-end') => {
      await render(
        <template>
          <style nonce={{nonce}}>
            .combo-button-test__room-above {
              padding-block-start: 400px;
            }
          </style>
          <div class="combo-button-test__room-above">
            <ComboButton
              @label="Save"
              @menuAlignment={{alignment}}
              as |MenuItem|
            >
              <MenuItem @label="Save as" />
            </ComboButton>
          </div>
        </template>,
      );
      await click('.cds--combo-button__trigger');
      await waitForAnimationFrame();

      return {
        menu: find('[role="menu"]') as HTMLElement,
        container: find(
          '.cds--combo-button__container',
        )!.getBoundingClientRect(),
      };
    };

    // Carbon's top classes also move the menu up, which it mustn't add to
    // where Floating UI puts it.
    let { menu, container } = await renderWithRoomAbove('top');

    assert
      .dom(menu)
      .hasClass('cds--combo-button__top')
      .hasClass('cds--menu--box-shadow-top');
    assert.strictEqual(
      Math.round(menu.getBoundingClientRect().bottom),
      Math.round(container.top),
      'it sits right above the ComboButton',
    );
    assert.notStrictEqual(menu.style.width, '');

    ({ menu, container } = await renderWithRoomAbove('top-end'));
    assert.dom(menu).hasClass('cds--combo-button__top-end');
    assert.strictEqual(
      Math.round(menu.getBoundingClientRect().bottom),
      Math.round(container.top),
    );
    assert.strictEqual(
      Math.round(menu.getBoundingClientRect().right),
      Math.round(container.right),
      'it lines up with the end',
    );
    assert.strictEqual(menu.style.width, '');
  });

  test('@translateWithId names the trigger and the menu', async function (assert) {
    const t = () => 'More actions';

    await render(
      <template>
        <ComboButton @label="Save" @translateWithId={{t}} as |MenuItem|>
          <MenuItem @label="Save as" />
        </ComboButton>
      </template>,
    );

    const tooltipId = find('.cds--combo-button__trigger')?.getAttribute(
      'aria-labelledby',
    );

    assert.dom(`[id="${tooltipId}"]`).hasText('More actions');
    await click('.cds--combo-button__trigger');
    assert.dom('[role="menu"]').hasAria('label', 'More actions');
  });

  test('opened with a click, Tab closes the menu and focuses the trigger', async function (assert) {
    await render(
      <template>
        <button type="button" id="before">Before</button>
        <ComboButton @label="Save" as |MenuItem|>
          <MenuItem @label="Save as" />
        </ComboButton>
      </template>,
    );

    (find('#before') as HTMLElement).focus();
    await click('.cds--combo-button__trigger');
    await waitForAnimationFrame();
    assert.dom('.cds--menu-item').isFocused();

    await triggerKeyEvent('[role="menu"]', 'keydown', 'Tab');
    assert.dom('[role="menu"]').doesNotExist();
    assert.dom('.cds--combo-button__trigger').isFocused();
  });

  test('choosing an item closes the menu', async function (assert) {
    let chosen = 0;
    const choose = () => chosen++;

    await render(
      <template>
        <ComboButton @label="Save" as |MenuItem|>
          <MenuItem @label="Save as" @onClick={{choose}} />
        </ComboButton>
      </template>,
    );

    await click('.cds--combo-button__trigger');
    await waitForAnimationFrame();
    await click('.cds--menu-item');

    assert.strictEqual(chosen, 1);
    assert.dom('[role="menu"]').doesNotExist();
  });

  test('Space on an item chooses it, closes the menu and focuses the trigger', async function (assert) {
    let chosen = 0;
    const choose = () => chosen++;

    await render(
      <template>
        <ComboButton @label="Save" as |MenuItem|>
          <MenuItem @label="Save as" @onClick={{choose}} />
        </ComboButton>
      </template>,
    );

    await focus('.cds--combo-button__trigger');
    await click('.cds--combo-button__trigger');
    await waitForAnimationFrame();
    await triggerKeyEvent('.cds--menu-item', 'keydown', ' ');
    await triggerKeyEvent('.cds--menu-item', 'keyup', ' ');

    assert.strictEqual(chosen, 1);
    assert.dom('[role="menu"]').doesNotExist();
    assert.dom('.cds--combo-button__trigger').isFocused();
  });
});
