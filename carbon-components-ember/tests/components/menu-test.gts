import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  click,
  find,
  focus,
  settled,
  triggerKeyEvent,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import Menu from '#src/components/menu.gts';
import Modal from '#src/components/modal.gts';
import MenuItemDivider from '#src/components/menu/menu-item-divider.gts';
import MenuItemGroup from '#src/components/menu/menu-item-group.gts';
import { Copy } from '#src/icons.ts';
import { waitForAnimationFrame } from '../helpers';

import type { TestContext } from '@ember/test-helpers';
import type { RenderingTestContext } from '@ember/test-helpers/setup-rendering-context';

module('Integration | Component | Menu', (hooks) => {
  setupRenderingTest(hooks);

  // The root Menu renders via `{{in-element}}` into `document.body` by
  // default, outside the rendering-test root, and rendering there corrupts
  // `#qunit-fixture` on teardown. So tests point `@target` at a container of
  // their own and query within it, or set the `carbon.layers` service's
  // `root` to the rendering-test root.
  hooks.beforeEach(function (this: { container: HTMLElement }) {
    this.container = document.createElement('div');
    document.body.appendChild(this.container);
  });

  hooks.afterEach(function (this: { container: HTMLElement }) {
    this.container.remove();
  });

  test('does not render anything when @open is false', async function (this: {
    container: HTMLElement;
  }, assert) {
    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{false}}
          @target={{target}}
          as |MenuItem|
        >
          <MenuItem @label="Cut" />
        </Menu>
      </template>,
    );

    assert.dom('[role="menu"]', this.container).doesNotExist();
  });

  test('renders items with the correct roles when open', async function (this: {
    container: HTMLElement;
  }, assert) {
    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          as |MenuItem|
        >
          <MenuItem @label="Cut" />
          <MenuItemDivider />
          <MenuItem @label="Delete" @kind="danger" />
        </Menu>
      </template>,
    );

    await waitForAnimationFrame();

    assert.dom('[role="menu"]', this.container).exists();
    assert
      .dom('[role="menu"]', this.container)
      .hasAttribute('aria-label', 'Test menu');
    assert.dom('[role="menuitem"]', this.container).exists({ count: 2 });
    assert.dom('[role="separator"]', this.container).exists({ count: 1 });
    assert.dom('.cds--menu-item--danger', this.container).exists({ count: 1 });
  });

  test("renders in the carbon.layers service's root, where tests look", async function (this: RenderingTestContext, assert) {
    const layers = this.owner.lookup('service:carbon.layers');

    layers.root = document.querySelector('#ember-testing');

    await render(
      <template>
        <Menu @label="Test menu" @open={{true}} as |MenuItem|>
          <MenuItem @label="Cut" />
        </Menu>
      </template>,
    );
    await waitForAnimationFrame();

    assert.dom('[role="menu"]').exists();
    await click('[role="menuitem"]');
  });

  test('clicking an item invokes @onClick and closes the menu via @onClose', async function (this: {
    container: HTMLElement;
  }, assert) {
    let clicked = false;
    let closed = false;

    const onClick = () => {
      clicked = true;
    };

    const onClose = () => {
      closed = true;
    };

    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          @onClose={{onClose}}
          as |MenuItem|
        >
          <MenuItem @label="Cut" @onClick={{onClick}} />
        </Menu>
      </template>,
    );

    await waitForAnimationFrame();
    await click(this.container.querySelector('[role="menuitem"]')!);

    assert.true(clicked, '@onClick was called');
    assert.true(closed, '@onClose was called');
  });

  test('disabled items cannot be clicked', async function (this: {
    container: HTMLElement;
  }, assert) {
    let clicked = false;

    const onClick = () => {
      clicked = true;
    };

    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          as |MenuItem|
        >
          <MenuItem @label="Cut" @disabled={{true}} @onClick={{onClick}} />
        </Menu>
      </template>,
    );

    await waitForAnimationFrame();

    assert
      .dom('[role="menuitem"]', this.container)
      .hasAttribute('aria-disabled', 'true');
    assert
      .dom('[role="menuitem"]', this.container)
      .hasAttribute('tabindex', '-1');

    await click(this.container.querySelector('[role="menuitem"]')!);
    assert.false(clicked, '@onClick was not called for a disabled item');
  });

  test('renders an icon and adds the with-icons modifier class', async function (this: {
    container: HTMLElement;
  }, assert) {
    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          as |MenuItem|
        >
          <MenuItem @label="Copy" @renderIcon={{Copy}} />
        </Menu>
      </template>,
    );

    await waitForAnimationFrame();

    assert
      .dom('[role="menu"]', this.container)
      .hasClass('cds--menu--with-icons');
    assert.dom('.cds--menu-item__icon svg', this.container).exists();
  });

  test('the with-icons and with-selectable-items classes follow items being added and removed', async function (this: {
    container: HTMLElement;
  }, assert) {
    class State {
      @tracked extras = false;
    }
    const state = new State();

    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          as |MenuItem MenuItemSelectable|
        >
          <MenuItem @label="Cut" />
          {{#if state.extras}}
            <MenuItem @label="Copy" @renderIcon={{Copy}} />
            <MenuItemSelectable @label="Bold" />
          {{/if}}
        </Menu>
      </template>,
    );

    await waitForAnimationFrame();

    assert
      .dom('[role="menu"]', this.container)
      .doesNotHaveClass('cds--menu--with-icons');
    assert
      .dom('[role="menu"]', this.container)
      .doesNotHaveClass('cds--menu--with-selectable-items');

    state.extras = true;
    await settled();

    assert
      .dom('[role="menu"]', this.container)
      .hasClass('cds--menu--with-icons');
    assert
      .dom('[role="menu"]', this.container)
      .hasClass('cds--menu--with-selectable-items');

    state.extras = false;
    await settled();

    assert
      .dom('[role="menu"]', this.container)
      .doesNotHaveClass('cds--menu--with-icons');
    assert
      .dom('[role="menu"]', this.container)
      .doesNotHaveClass('cds--menu--with-selectable-items');
  });

  test('a submenu tracks its own items rather than the root menu ones', async function (this: {
    container: HTMLElement;
  }, assert) {
    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          as |MenuItem|
        >
          <MenuItem @label="Share with" as |MenuItem MenuItemSelectable|>
            <MenuItemSelectable @label="Product team" />
          </MenuItem>
        </Menu>
      </template>,
    );

    await waitForAnimationFrame();

    assert
      .dom('[role="menu"]', this.container)
      .doesNotHaveClass(
        'cds--menu--with-selectable-items',
        'the root menu only has a plain item',
      );
    assert
      .dom('.cds--menu-item .cds--menu', this.container)
      .hasClass('cds--menu--with-selectable-items');
  });

  test('a submenu has the size of its root menu', async function (this: {
    container: HTMLElement;
  }, assert) {
    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @size="lg"
          @target={{target}}
          as |MenuItem|
        >
          <MenuItem @label="Share with" as |SubmenuItem|>
            <SubmenuItem @label="Product team" />
          </MenuItem>
        </Menu>
      </template>,
    );

    assert
      .dom('.cds--menu-item .cds--menu', target)
      .hasClass('cds--menu--lg')
      .doesNotHaveClass('cds--menu--sm');
  });

  test('MenuItemSelectable toggles its checked state on click and calls @onChange', async function (this: {
    container: HTMLElement;
  }, assert) {
    let checked: boolean | undefined;

    const onChange = (value: boolean) => {
      checked = value;
    };

    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          as |MenuItem MenuItemSelectable|
        >
          <MenuItemSelectable
            @label="Bold"
            @defaultSelected={{true}}
            @onChange={{onChange}}
          />
        </Menu>
      </template>,
    );

    await waitForAnimationFrame();

    assert
      .dom('[role="menuitemcheckbox"]', this.container)
      .hasAttribute('aria-checked', 'true');
    assert
      .dom('[role="menu"]', this.container)
      .hasClass('cds--menu--with-selectable-items');

    await click(this.container.querySelector('[role="menuitemcheckbox"]')!);

    assert.strictEqual(checked, false);
    assert
      .dom('[role="menuitemcheckbox"]', this.container)
      .hasAttribute('aria-checked', 'false');
  });

  test('MenuItemGroup wraps its items in a labelled group', async function (this: {
    container: HTMLElement;
  }, assert) {
    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          as |MenuItem MenuItemSelectable|
        >
          <MenuItemGroup @label="Font style">
            <MenuItemSelectable @label="Bold" />
            <MenuItemSelectable @label="Italic" />
          </MenuItemGroup>
        </Menu>
      </template>,
    );

    await waitForAnimationFrame();

    assert.dom('.cds--menu-item-group', this.container).exists({ count: 1 });
    assert
      .dom('.cds--menu-item-group > ul', this.container)
      .hasAttribute('aria-label', 'Font style');
    assert
      .dom('.cds--menu-item-group [role="menuitemcheckbox"]', this.container)
      .exists({ count: 2 });
  });

  test('MenuItemRadioGroup renders one item per entry and only one is checked at a time', async function (this: {
    container: HTMLElement;
  }, assert) {
    let selected: string | undefined;

    const onChange = (value: string) => {
      selected = value;
    };

    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          as |MenuItem MenuItemSelectable MenuItemRadioGroup|
        >
          <MenuItemRadioGroup
            @label="Text decoration"
            @items={{array "None" "Underline"}}
            @defaultSelectedItem="None"
            @onChange={{onChange}}
          />
        </Menu>
      </template>,
    );

    await waitForAnimationFrame();

    assert.dom('[role="menuitemradio"]', this.container).exists({ count: 2 });
    assert
      .dom('[role="menuitemradio"]:nth-child(1)', this.container)
      .hasAttribute('aria-checked', 'true');
    assert
      .dom('[role="menuitemradio"]:nth-child(2)', this.container)
      .hasAttribute('aria-checked', 'false');

    await click(
      this.container.querySelector('[role="menuitemradio"]:nth-child(2)')!,
    );

    assert.strictEqual(selected, 'Underline');
    assert
      .dom('[role="menuitemradio"]:nth-child(1)', this.container)
      .hasAttribute('aria-checked', 'false');
    assert
      .dom('[role="menuitemradio"]:nth-child(2)', this.container)
      .hasAttribute('aria-checked', 'true');
  });

  test('a MenuItem with a submenu opens it on click and closes it on ArrowLeft', async function (this: {
    container: HTMLElement;
  }, assert) {
    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          as |MenuItem|
        >
          <MenuItem @label="Share with" as |MenuItem|>
            <MenuItem @label="Product team" />
          </MenuItem>
        </Menu>
      </template>,
    );

    await waitForAnimationFrame();

    assert
      .dom('[aria-haspopup="true"]', this.container)
      .hasAttribute('aria-expanded', 'false');
    assert
      .dom('.cds--menu-item .cds--menu', this.container)
      .doesNotHaveClass('cds--menu--open');

    await click(this.container.querySelector('[aria-haspopup="true"]')!);
    await waitForAnimationFrame();

    assert
      .dom('[aria-haspopup="true"]', this.container)
      .hasAttribute('aria-expanded', 'true');
    assert
      .dom('.cds--menu-item .cds--menu', this.container)
      .hasClass('cds--menu--open');
    assert.dom('[role="menuitem"]', this.container).exists({ count: 2 });

    await triggerKeyEvent(
      this.container.querySelector('.cds--menu-item .cds--menu')!,
      'keydown',
      'ArrowLeft',
    );

    assert
      .dom('.cds--menu-item .cds--menu', this.container)
      .doesNotHaveClass('cds--menu--open');
  });

  test('a submenu is positioned relative to its anchor even when @target has a transform', async function (this: {
    container: HTMLElement;
  }, assert) {
    const target = this.container;

    // A `transform` makes `target` the containing block for every
    // `position: fixed` menu rendered inside it (root and submenus alike),
    // which is what a shadow-DOM docs preview does. Offsetting the target
    // from the viewport origin makes a coordinate-space mismatch obvious.
    target.style.transform = 'translateZ(0)';
    target.style.marginInlineStart = '200px';
    target.style.marginBlockStart = '150px';

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          as |MenuItem|
        >
          <MenuItem @label="Share with" as |MenuItem|>
            <MenuItem @label="Product team" as |MenuItem|>
              <MenuItem @label="Nested" />
            </MenuItem>
          </MenuItem>
        </Menu>
      </template>,
    );

    await waitForAnimationFrame();
    await click(this.container.querySelector('[aria-haspopup="true"]')!);
    await waitForAnimationFrame();

    let anchor = this.container.querySelector('[aria-haspopup="true"]')!;
    const submenu = this.container.querySelector('.cds--menu-item .cds--menu')!;
    let anchorRect = anchor.getBoundingClientRect();
    const submenuRect = submenu.getBoundingClientRect();

    assert.ok(
      Math.abs(submenuRect.left - anchorRect.right) < 10,
      `submenu left (${submenuRect.left}) should be near anchor right (${anchorRect.right})`,
    );
    assert.ok(
      Math.abs(submenuRect.top - anchorRect.top) < 10,
      `submenu top (${submenuRect.top}) should be near anchor top (${anchorRect.top})`,
    );

    // Two levels deep, to exercise walking back up through an intermediate
    // (non-root) menu to find the root's target.
    await click(submenu.querySelector('[aria-haspopup="true"]')!);
    await waitForAnimationFrame();

    anchor = submenu.querySelector('[aria-haspopup="true"]')!;
    const nestedSubmenu = submenu.querySelector('.cds--menu-item .cds--menu')!;

    anchorRect = anchor.getBoundingClientRect();
    const nestedRect = nestedSubmenu.getBoundingClientRect();

    assert.ok(
      Math.abs(nestedRect.left - anchorRect.right) < 10,
      `nested submenu left (${nestedRect.left}) should be near anchor right (${anchorRect.right})`,
    );
    assert.ok(
      Math.abs(nestedRect.top - anchorRect.top) < 10,
      `nested submenu top (${nestedRect.top}) should be near anchor top (${anchorRect.top})`,
    );
  });

  test('a root menu takes @x and @y in its containing block, as Carbon React does, when @target has a transform', async function (this: {
    container: HTMLElement;
  }, assert) {
    const target = this.container;

    // The transform makes the target the menu's containing block, which @x
    // and @y count from, as `left` and `top` do in Carbon React.
    Object.assign(target.style, {
      position: 'fixed',
      left: '100px',
      top: '50px',
      transform: 'translate(0)',
    });

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @x={{30}}
          @y={{90}}
          @target={{target}}
          as |MenuItem|
        >
          <MenuItem @label="Cut" />
        </Menu>
      </template>,
    );
    await waitForAnimationFrame();

    const { left, top } = target
      .querySelector('[role="menu"]')!
      .getBoundingClientRect();

    assert.deepEqual([left, top], [130, 140]);
  });

  test('in a right-to-left page it opens at @x, as in a left-to-right one', async function (this: {
    container: HTMLElement;
  }, assert) {
    const target = this.container;

    target.dir = 'rtl';
    target.style.transform = 'translateZ(0)';

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          @x={{40}}
          as |MenuItem|
        >
          <MenuItem @label="Cut" />
        </Menu>
      </template>,
    );
    await waitForAnimationFrame();

    const menu = target.querySelector<HTMLElement>('.cds--menu')!;
    const left = menu.getBoundingClientRect().left;

    assert.strictEqual(getComputedStyle(menu).direction, 'rtl');
    assert.strictEqual(
      Math.round(left - target.getBoundingClientRect().left),
      40,
    );
  });

  test('in a right-to-left page a submenu opens beside its item', async function (this: {
    container: HTMLElement;
  }, assert) {
    const target = this.container;

    target.dir = 'rtl';
    target.style.transform = 'translateZ(0)';

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          @x={{300}}
          as |MenuItem|
        >
          <MenuItem @label="Share with" as |MenuItem|>
            <MenuItem @label="Product team" />
          </MenuItem>
        </Menu>
      </template>,
    );
    await waitForAnimationFrame();
    await click(target.querySelector('[aria-haspopup="true"]')!);
    await waitForAnimationFrame();

    const item = target
      .querySelector('[aria-haspopup="true"]')!
      .getBoundingClientRect();
    const submenu = target
      .querySelector('.cds--menu-item .cds--menu')!
      .getBoundingClientRect();
    // Either side: Carbon React opens it to the left here (#1374).
    const gap = Math.min(
      Math.abs(submenu.left - item.right),
      Math.abs(submenu.right - item.left),
    );

    assert.true(gap < 10, `${gap}px from its item`);
    assert.true(submenu.right <= window.innerWidth, 'on the page');
  });

  test('without @target it renders into an open Modal', async function (assert) {
    await render(
      <template>
        <Modal @open={{true}}>
          <Menu @label="Test menu" @open={{true}} as |MenuItem|>
            <MenuItem @label="Cut" />
          </Menu>
        </Modal>
      </template>,
    );

    await waitForAnimationFrame();
    const menu = document.querySelector('[role="menu"]');

    assert.strictEqual(menu?.parentElement, document.querySelector('dialog'));
    assert.dom('.cds--menu-item', menu).isFocused();
  });

  test('pressing Escape calls @onClose', async function (this: {
    container: HTMLElement;
  }, assert) {
    let closed = false;

    const onClose = () => {
      closed = true;
    };

    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          @onClose={{onClose}}
          as |MenuItem|
        >
          <MenuItem @label="Cut" />
        </Menu>
      </template>,
    );

    await waitForAnimationFrame();
    await triggerKeyEvent(
      this.container.querySelector('[role="menu"]')!,
      'keydown',
      'Escape',
    );

    assert.true(closed);
  });

  test('closing from the menu gives focus back to what had it when it opened', async function (this: {
    container: HTMLElement;
  }, assert) {
    const open = tracked(false);
    let closes = 0;

    const onClose = () => {
      closes++;
      open.value = false;
    };

    const target = this.container;

    await render(
      <template>
        <button type="button" id="trigger">Open</button>
        <button type="button" id="other">Other</button>
        <Menu
          @label="Test menu"
          @open={{open.value}}
          @target={{target}}
          @onClose={{onClose}}
          as |MenuItem|
        >
          <MenuItem @label="Cut" />
        </Menu>
      </template>,
    );

    await focus('#trigger');
    open.value = true;
    await settled();
    await waitForAnimationFrame();
    assert.dom('.cds--menu-item', this.container).isFocused();

    await triggerKeyEvent(
      this.container.querySelector('[role="menu"]')!,
      'keydown',
      'Escape',
    );
    assert.dom('#trigger').isFocused('Escape gives it back');
    assert.strictEqual(closes, 1, 'and closes it once');

    open.value = true;
    await settled();
    await waitForAnimationFrame();
    await focus('#other');
    assert.false(open.value, 'moving focus away closes it');
    assert.dom('#other').isFocused('and focus stays where it went');
  });

  test('Enter and Space choose an item on keyup, closing the menu first, as in Carbon React', async function (this: {
    container: HTMLElement;
  }, assert) {
    const open = tracked(false);
    const calls: string[] = [];

    const onClose = () => {
      calls.push('close');
      open.value = false;
    };

    const onClick = (event: MouseEvent | KeyboardEvent) => {
      calls.push(`click on ${event.type}`);
    };

    const target = this.container;

    await render(
      <template>
        <button type="button" id="trigger">Open</button>
        <Menu
          @label="Test menu"
          @open={{open.value}}
          @target={{target}}
          @onClose={{onClose}}
          as |MenuItem|
        >
          <MenuItem @label="Cut" @onClick={{onClick}} />
        </Menu>
      </template>,
    );

    for (const key of ['Enter', ' ']) {
      calls.length = 0;
      await focus('#trigger');
      open.value = true;
      await settled();
      await waitForAnimationFrame();

      const item = this.container.querySelector('[role="menuitem"]')!;

      await triggerKeyEvent(item, 'keydown', key);
      assert.deepEqual(calls, [], `"${key}" does nothing on keydown`);

      await triggerKeyEvent(item, 'keyup', key);
      assert.deepEqual(
        calls,
        ['close', 'click on keyup'],
        `"${key}" closes the menu on keyup, then calls @onClick`,
      );
      assert.dom('#trigger').isFocused('and focus goes back to the trigger');
    }
  });

  test("an item's keyup chooses it only after a keydown on it", async function (this: {
    container: HTMLElement;
  }, assert) {
    let chosen = 0;

    const onClick = () => {
      chosen++;
    };

    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          as |MenuItem|
        >
          <MenuItem @label="Cut" @onClick={{onClick}} />
        </Menu>
      </template>,
    );

    await waitForAnimationFrame();
    const item = this.container.querySelector('[role="menuitem"]')!;

    // As when Enter on the trigger opens the menu and its keyup lands here.
    await triggerKeyEvent(item, 'keyup', 'Enter');
    assert.strictEqual(chosen, 0, 'not without a keydown');

    await triggerKeyEvent(item, 'keydown', 'Enter');
    await triggerKeyEvent(item, 'keydown', 'ArrowDown');
    await triggerKeyEvent(item, 'keyup', 'Enter');
    assert.strictEqual(chosen, 0, 'not when another key went down since');

    await triggerKeyEvent(item, 'keydown', 'Enter');
    await triggerKeyEvent(item, 'keyup', 'Enter');
    await triggerKeyEvent(item, 'keyup', 'Enter');
    assert.strictEqual(chosen, 1, 'once for each keydown');
  });

  test('choosing an item in a submenu closes the root menu', async function (this: {
    container: HTMLElement;
  }, assert) {
    const open = tracked(true);
    let chosen = 0;
    let closes = 0;

    const onClose = () => {
      closes++;
      open.value = false;
    };

    const onClick = () => {
      chosen++;
    };

    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{open.value}}
          @target={{target}}
          @onClose={{onClose}}
          as |MenuItem|
        >
          <MenuItem @label="Share with" as |MenuItem|>
            <MenuItem @label="Product team" @onClick={{onClick}} />
          </MenuItem>
        </Menu>
      </template>,
    );

    const openSubmenu = async () => {
      await waitForAnimationFrame();
      await click(this.container.querySelector('[aria-haspopup="true"]')!);
      await waitForAnimationFrame();

      return this.container.querySelector('[title="Product team"]')!;
    };

    const item = await openSubmenu();

    await triggerKeyEvent(item, 'keydown', 'Enter');
    await triggerKeyEvent(item, 'keyup', 'Enter');
    assert.strictEqual(chosen, 1, 'Enter chooses it');
    assert.strictEqual(closes, 1, 'and closes the root menu');
    assert.dom('[role="menu"]', this.container).doesNotExist();

    open.value = true;
    await settled();
    await click(await openSubmenu());
    assert.strictEqual(chosen, 2, 'a click chooses it');
    assert.strictEqual(closes, 2, 'and closes the root menu');
  });

  test('@size sets the size modifier class, defaulting to sm', async function (this: {
    container: HTMLElement;
  }, assert) {
    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          as |MenuItem|
        >
          <MenuItem @label="Cut" />
        </Menu>
      </template>,
    );

    await waitForAnimationFrame();
    assert.dom('[role="menu"]', this.container).hasClass('cds--menu--sm');

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          @size="lg"
          as |MenuItem|
        >
          <MenuItem @label="Cut" />
        </Menu>
      </template>,
    );

    await waitForAnimationFrame();
    assert.dom('[role="menu"]', this.container).hasClass('cds--menu--lg');
  });

  test('@border, @backgroundToken, and @menuAlignment add their modifier classes', async function (this: {
    container: HTMLElement;
  }, assert) {
    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          @border={{true}}
          @backgroundToken="background"
          @menuAlignment="top-start"
          as |MenuItem|
        >
          <MenuItem @label="Cut" />
        </Menu>
      </template>,
    );

    await waitForAnimationFrame();

    assert.dom('[role="menu"]', this.container).hasClass('cds--menu--border');
    assert
      .dom('[role="menu"]', this.container)
      .hasClass('cds--menu--background-token__background');
    assert
      .dom('[role="menu"]', this.container)
      .hasClass('cds--menu--box-shadow-top');
  });

  test('enable-v12-release gives it a border', async function (this: TestContext & {
    container: HTMLElement;
  }, assert) {
    this.owner
      .lookup('service:carbon.feature-flags')
      .enable('enable-v12-release');
    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          as |MenuItem|
        >
          <MenuItem @label="Cut" />
        </Menu>
      </template>,
    );

    await waitForAnimationFrame();
    assert.dom('[role="menu"]', this.container).hasClass('cds--menu--border');
  });

  test('ArrowDown/ArrowUp move roving focus between items and wrap around', async function (this: {
    container: HTMLElement;
  }, assert) {
    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          as |MenuItem|
        >
          <MenuItem @label="Cut" />
          <MenuItem @label="Copy" />
          <MenuItem @label="Paste" />
        </Menu>
      </template>,
    );

    await waitForAnimationFrame();

    const items = this.container.querySelectorAll('[role="menuitem"]');
    // Keys go to the focused item.
    const press = (key: string) =>
      triggerKeyEvent(document.activeElement!, 'keydown', key);

    assert.strictEqual(document.activeElement, items[0]);

    await press('ArrowDown');
    assert.strictEqual(document.activeElement, items[1]);

    await press('ArrowDown');
    assert.strictEqual(document.activeElement, items[2]);

    await press('ArrowDown');
    assert.strictEqual(
      document.activeElement,
      items[0],
      'wraps around past the last item',
    );

    await press('ArrowUp');
    assert.strictEqual(
      document.activeElement,
      items[2],
      'wraps around past the first item',
    );
  });

  test('Home and End go to the ends, and the arrows skip disabled items', async function (this: {
    container: HTMLElement;
  }, assert) {
    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          as |MenuItem|
        >
          <MenuItem @label="Cut" id="cut" />
          <MenuItem @label="Copy" @disabled={{true}} />
          <MenuItem @label="Paste" id="paste" />
          <MenuItem @label="Delete" @disabled={{true}} />
        </Menu>
      </template>,
    );
    await waitForAnimationFrame();
    const press = (key: string) =>
      triggerKeyEvent(document.activeElement!, 'keydown', key);

    assert.dom('#cut', target).isFocused();
    await press('ArrowDown');
    assert.dom('#paste', target).isFocused();
    await press('Home');
    assert.dom('#cut', target).isFocused();
    await press('End');
    assert.dom('#paste', target).isFocused();
  });

  test('the arrows in a submenu move between its own items', async function (this: {
    container: HTMLElement;
  }, assert) {
    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          as |MenuItem|
        >
          <MenuItem @label="Share with" id="share" as |MenuItem|>
            <MenuItem @label="Product team" id="product" />
            <MenuItem @label="Design team" id="design" />
          </MenuItem>
          <MenuItem @label="Delete" />
        </Menu>
      </template>,
    );
    await waitForAnimationFrame();
    const press = (key: string) =>
      triggerKeyEvent(document.activeElement!, 'keydown', key);

    await press('ArrowRight');
    await waitForAnimationFrame();
    assert.dom('#product', target).isFocused();
    await press('ArrowDown');
    assert.dom('#design', target).isFocused();
    await press('ArrowDown');
    assert.dom('#product', target).isFocused('wraps within the submenu');

    await press('ArrowLeft');
    assert.dom('#share', target).isFocused();
  });

  test('@dangerDescription is only rendered for a danger item without a submenu', async function (this: {
    container: HTMLElement;
  }, assert) {
    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          as |MenuItem|
        >
          <MenuItem
            @label="Delete"
            @kind="danger"
            @dangerDescription="This cannot be undone"
          />
          <MenuItem @label="Share with" @kind="danger" as |MenuItem|>
            <MenuItem @label="Product team" />
          </MenuItem>
        </Menu>
      </template>,
    );

    await waitForAnimationFrame();

    assert
      .dom('.cds--visually-hidden', this.container)
      .exists({ count: 1 }, 'only the leaf danger item renders the hint');
    assert
      .dom('[role="menuitem"]:nth-child(1)', this.container)
      .hasClass('cds--menu-item--danger');
    assert
      .dom('[aria-haspopup="true"]', this.container)
      .doesNotHaveClass(
        'cds--menu-item--danger',
        'a submenu-parent item is never marked danger',
      );
  });

  test('a selectable item takes @kind and @dangerDescription', async function (this: {
    container: HTMLElement;
  }, assert) {
    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          as |_MenuItem MenuItemSelectable|
        >
          <MenuItemSelectable
            @label="Delete backups too"
            @kind="danger"
            @dangerDescription="This cannot be undone"
          />
        </Menu>
      </template>,
    );
    await waitForAnimationFrame();

    assert
      .dom('[role="menuitemcheckbox"]', this.container)
      .hasClass('cds--menu-item--danger');
    assert
      .dom('[role="menuitemcheckbox"] .cds--visually-hidden', this.container)
      .hasText('This cannot be undone');
  });

  test('a MenuItem with a submenu ignores @disabled since it cannot be individually disabled', async function (this: {
    container: HTMLElement;
  }, assert) {
    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          as |MenuItem|
        >
          <MenuItem @label="Share with" @disabled={{true}} as |MenuItem|>
            <MenuItem @label="Product team" />
          </MenuItem>
        </Menu>
      </template>,
    );

    await waitForAnimationFrame();

    const parent = this.container.querySelector('[aria-haspopup="true"]')!;

    assert.dom(parent).doesNotHaveClass('cds--menu-item--disabled');
    assert.dom(parent).doesNotHaveAttribute('aria-disabled');
    // As Carbon React's, it's no tab stop and the arrows skip it.
    assert.dom(parent).hasAttribute('tabindex', '-1');
    assert.dom(parent).isNotFocused();

    await click(parent);
    await waitForAnimationFrame();

    assert
      .dom('.cds--menu-item .cds--menu', this.container)
      .hasClass('cds--menu--open', 'the submenu still opens on click');
  });

  test('the groups put attributes on their <ul> and @className on their <li>, as Carbon React does', async function (this: {
    container: HTMLElement;
  }, assert) {
    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          as |MenuItem MenuItemSelectable MenuItemRadioGroup|
        >
          <MenuItemGroup
            @label="Font style"
            @className="my-group"
            aria-label="Other"
            data-test-group
          >
            <MenuItemSelectable @label="Bold" />
          </MenuItemGroup>
          <MenuItemRadioGroup
            @label="Size"
            @items={{array "Small" "Large"}}
            @className="my-radio-group"
            data-test-radio-group
          />
        </Menu>
      </template>,
    );
    await waitForAnimationFrame();

    assert.dom('li.cds--menu-item-group', target).hasClass('my-group');
    assert
      .dom('ul[data-test-group]', target)
      .hasAttribute('aria-label', 'Font style');
    assert
      .dom('li.cds--menu-item-radio-group', target)
      .hasClass('my-radio-group');
    assert
      .dom('ul[data-test-radio-group]', target)
      .hasAttribute('aria-label', 'Size');
  });

  test("an item's icon slots stay empty without an icon, as in Carbon React", async function (this: {
    container: HTMLElement;
  }, assert) {
    const target = this.container;

    await render(
      <template>
        <Menu
          @label="Test menu"
          @open={{true}}
          @target={{target}}
          as |MenuItem|
        >
          <MenuItem @label="Cut" />
        </Menu>
      </template>,
    );
    await waitForAnimationFrame();

    for (const slot of ['__selection-icon', '__icon']) {
      const element = target.querySelector(`.cds--menu-item${slot}`)!;

      assert.true(element.matches(':empty'), slot);
    }
  });

  test('a Modal in its block opens without the menu moving into it', async function (this: RenderingTestContext, assert) {
    this.owner.lookup('service:carbon.layers').root = this.element as Element;

    const open = tracked(false);

    await render(
      <template>
        <Menu @label="Actions" @open={{true}} as |MenuItem|>
          <MenuItem @label="Delete" />
          <Modal @open={{open.value}} @modalHeading="Sure?" />
        </Menu>
      </template>,
    );
    open.value = true;
    await settled();

    assert.true(find('dialog')!.matches(':modal'));
    assert.dom('.cds--menu').exists({ count: 1 });
    assert.false(find('dialog')!.contains(find('.cds--menu')));
  });
});
