import { module, test } from 'qunit';
import { setupApplicationTest, setupRenderingTest } from 'ember-qunit';
import { render, click } from '@ember/test-helpers';
import OverflowMenu from '#src/components/overflow-menu.gts';
import { setupRoutes, visitWith } from '../helpers';
import { tracked } from '@glimmer/tracking';

module('Integration | Component | OverflowMenuItem', (hooks) => {
  setupRenderingTest(hooks);

  test('should render itemText as the option content', async function (assert) {
    await render(
      <template>
        <OverflowMenu @direction="bottom" as |Item|>
          <Item @itemText="Stop app" />
        </OverflowMenu>
      </template>,
    );

    await click('.cds--overflow-menu');

    assert
      .dom('.cds--overflow-menu-options__option-content')
      .hasText('Stop app');
  });

  test('should support the disabled argument', async function (assert) {
    await render(
      <template>
        <OverflowMenu @direction="bottom" as |Item|>
          <Item @itemText="Clone and move app" @disabled={{true}} />
        </OverflowMenu>
      </template>,
    );

    await click('.cds--overflow-menu');

    assert
      .dom('.cds--overflow-menu-options__option')
      .hasClass('cds--overflow-menu-options__option--disabled');
    assert.dom('.cds--overflow-menu-options__btn').isDisabled();
  });

  test('should support the hasDivider argument', async function (assert) {
    await render(
      <template>
        <OverflowMenu @direction="bottom" as |Item|>
          <Item @itemText="Edit routes and access" @hasDivider={{true}} />
        </OverflowMenu>
      </template>,
    );

    await click('.cds--overflow-menu');

    assert
      .dom('.cds--overflow-menu-options__option')
      .hasClass('cds--overflow-menu--divider');
  });

  test('should support the isDelete and dangerDescription arguments', async function (assert) {
    await render(
      <template>
        <OverflowMenu @direction="bottom" as |Item|>
          <Item
            @itemText="Delete app"
            @isDelete={{true}}
            @dangerDescription="will permanently delete the app"
          />
        </OverflowMenu>
      </template>,
    );

    await click('.cds--overflow-menu');

    assert
      .dom('.cds--overflow-menu-options__option')
      .hasClass('cds--overflow-menu-options__option--danger');
    assert
      .dom('.cds--visually-hidden')
      .hasText('will permanently delete the app');
  });

  test('should render as a link when href is provided', async function (assert) {
    await render(
      <template>
        <OverflowMenu @direction="bottom" as |Item|>
          <Item @itemText="Docs" @href="https://carbondesignsystem.com" />
        </OverflowMenu>
      </template>,
    );

    await click('.cds--overflow-menu');

    assert
      .dom('.cds--overflow-menu-options__btn')
      .hasTagName('a')
      .hasAttribute('href', 'https://carbondesignsystem.com');
  });

  test('should set the title attribute only when requireTitle is true', async function (assert) {
    await render(
      <template>
        <OverflowMenu @direction="bottom" as |Item|>
          <Item @itemText="Long option text" @requireTitle={{true}} />
          <Item @itemText="Short option" />
        </OverflowMenu>
      </template>,
    );

    await click('.cds--overflow-menu');

    const options = document.querySelectorAll(
      '.cds--overflow-menu-options__btn',
    );

    assert.dom(options[0]).hasAttribute('title', 'Long option text');
    assert.dom(options[1]).doesNotHaveAttribute('title');
  });

  test('calls a click handler', async function (assert) {
    const clicked = tracked(false);
    const onClick = () => (clicked.value = true);

    await render(
      <template>
        <OverflowMenu @direction="bottom" as |Item|>
          <Item @itemText="option 1" {{on "click" onClick}} />
        </OverflowMenu>
      </template>,
    );

    await click('.cds--overflow-menu');
    await click('.cds--overflow-menu-options__btn');

    assert.true(clicked.value);
  });

  test('puts class on the button and @wrapperClassName on its item', async function (assert) {
    await render(
      <template>
        <OverflowMenu @direction="bottom" as |Item|>
          <Item
            @itemText="option 1"
            class="my-btn-class"
            @wrapperClassName="my-wrapper-class"
          />
        </OverflowMenu>
      </template>,
    );

    await click('.cds--overflow-menu');

    assert.dom('.cds--overflow-menu-options__btn').hasClass('my-btn-class');
    assert
      .dom('.cds--overflow-menu-options__option')
      .hasClass('my-wrapper-class');
  });
});

module(
  'Integration | Component | OverflowMenuItem > with @route',
  function (hooks) {
    setupApplicationTest(hooks);
    setupRoutes(hooks);

    test('an item links to its route, and closes the menu on the way', async function (assert) {
      await visitWith(
        this,
        <template>
          <OverflowMenu @direction="bottom" as |Item|>
            <Item @itemText="Settings" @route="settings" />
            <Item @itemText="Locked" @route="settings" @disabled={{true}} />
          </OverflowMenu>
        </template>,
      );
      await click('.cds--overflow-menu');
      assert
        .dom('a.cds--overflow-menu-options__btn')
        .hasAttribute('href', '/settings')
        .hasAttribute('role', 'menuitem');
      assert
        .dom('button.cds--overflow-menu-options__btn')
        .isDisabled('a disabled one stays a button');

      await click('a.cds--overflow-menu-options__btn');
      const router = this.owner.lookup('service:router');

      assert.strictEqual(router.currentRouteName, 'settings');
      assert.dom('.cds--overflow-menu-options').doesNotExist();
    });
  },
);
