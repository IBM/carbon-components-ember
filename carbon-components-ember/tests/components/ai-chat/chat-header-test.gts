import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  click,
  find,
  findAll,
  render,
  settled,
  waitUntil,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import ChatHeader from '#src/components/ai-chat/chat-header.gts';
import { Add, Settings } from '#src/icons.ts';

import type { ChatHeaderHandle } from '#src/components/ai-chat/chat-header.gts';

const NAV = '.cds-aichat-toolbar__navigation';
const TITLE = '.cds-aichat-toolbar__title';

module('Integration | Component | ai-chat/ChatHeader', (hooks) => {
  setupRenderingTest(hooks);

  hooks.afterEach(() => document.documentElement.removeAttribute('dir'));

  test('renders the title and name, over the title block', async function (assert) {
    const title = tracked('Title');

    await render(
      <template>
        <ChatHeader @headerTitle={{title.value}} @headerName="Name">
          <:title>custom</:title>
        </ChatHeader>
      </template>,
    );

    assert.dom(TITLE).hasText('Title Name');
    assert.dom('.cds-aichat-toolbar__name').hasText('Name');

    title.value = 'Updated';
    await settled();
    assert.dom(TITLE).hasText('Updated Name');
  });

  test('renders the title block without a title or name', async function (assert) {
    await render(
      <template>
        <ChatHeader><:title>custom</:title></ChatHeader>
      </template>,
    );

    assert.dom(TITLE).hasText('custom');
  });

  test('passes actions and overflow to the toolbar, and renders its blocks', async function (assert) {
    const actions = [{ text: 'Add', icon: Add }];

    await render(
      <template>
        <ChatHeader @actions={{actions}} @overflow={{true}}>
          <:decorator><span data-test-decorator>AI</span></:decorator>
          <:fixedActions><button type="button">Close</button></:fixedActions>
        </ChatHeader>
      </template>,
    );

    assert
      .dom('.cds-aichat-toolbar__actions-container button[aria-labelledby]')
      .exists();
    assert.dom('.cds-aichat-toolbar__measure').exists();
    assert
      .dom('.cds-aichat-toolbar__decorator-container [data-test-decorator]')
      .hasText('AI');
    assert.dom('.cds-aichat-toolbar__fixed-actions button').hasText('Close');
    assert.dom(`${NAV} *`).doesNotExist();
  });

  test('renders a back button, and calls @navigationBackOnClick', async function (assert) {
    let clicks = 0;
    const back = () => clicks++;

    await render(
      <template>
        <ChatHeader
          @navigationType="back"
          @navigationBackIcon={{Add}}
          @navigationBackOnClick={{back}}
        >
          <:navigation>custom</:navigation>
        </ChatHeader>
      </template>,
    );

    assert.dom(`${NAV} button svg`).exists();
    assert.dom(NAV).hasText('Back', 'the default label, and no block');

    await click(`${NAV} button`);
    assert.strictEqual(clicks, 1);
  });

  test('renders no back button without an icon, and no menu without items', async function (assert) {
    const type = tracked<'back' | 'overflow' | 'none'>('back');

    await render(
      <template>
        <ChatHeader @navigationType={{type.value}}>
          <:navigation>custom</:navigation>
        </ChatHeader>
      </template>,
    );
    assert.dom(`${NAV} button`).doesNotExist();

    type.value = 'overflow';
    await settled();
    assert.dom(`${NAV} button`).doesNotExist();

    type.value = 'none';
    await settled();
    assert.dom(NAV).hasText('custom');
  });

  test('renders the navigation overflow menu', async function (assert) {
    const calls: string[] = [];
    const items = [
      { text: 'Settings', onClick: () => calls.push('settings') },
      { text: 'Docs', href: '#docs' },
      { text: 'Off', disabled: true, testId: 'off' },
    ];
    const opened = () => calls.push('menu');

    await render(
      <template>
        <ChatHeader
          @navigationType="overflow"
          @navigationOverflowItems={{items}}
          @navigationOverflowLabel="Menu"
          @navigationOverflowAriaLabel="Chat menu"
          @navigationOverflowIcon={{Settings}}
          @navigationOverflowOnClick={{opened}}
        />
      </template>,
    );
    assert.dom(NAV).hasText('Menu');
    assert.dom(`${NAV} svg.cds-aichat-chat-header__overflow-icon`).exists();

    await click(`${NAV} button`);
    assert.dom('[role="menu"]').hasAttribute('aria-label', 'Chat menu');
    assert.dom('[role="menuitem"]').exists({ count: 3 });
    assert.dom('a[role="menuitem"]').hasAttribute('target', '_self');
    assert.dom('[data-testid="off"]').isDisabled();

    await click('[role="menuitem"]');
    assert.deepEqual(calls, ['menu', 'settings']);
    assert.dom('[role="menu"]').doesNotExist();
  });

  test('mirrors the navigation tooltip right to left', async function (assert) {
    await render(
      <template>
        <ChatHeader @navigationType="back" @navigationBackIcon={{Add}} />
      </template>,
    );
    assert.dom(`${NAV} .cds--popover--right`).exists();

    document.documentElement.dir = 'rtl';
    await settled();
    assert.dom(`${NAV} .cds--popover--left`).exists();
  });

  test('right to left, floating tooltips mirror only the navigation', async function (assert) {
    this.owner
      .lookup('service:carbon.feature-flags')
      .enable('enable-v12-dynamic-floating-styles');
    document.documentElement.dir = 'rtl';

    // Only a truncated title has a tooltip.
    const longTitle = 'A long title '.repeat(60);

    await render(
      <template>
        <ChatHeader
          @navigationType="back"
          @navigationBackIcon={{Add}}
          @headerTitle={{longTitle}}
        />
      </template>,
    );
    assert.dom(`${NAV} .cds--popover--left`).exists();
    await waitUntil(() => find('.cds--popover--bottom-start'));
    assert.dom('.cds--popover--bottom-start').exists();
    assert.dom('.cds--popover--bottom-end').doesNotExist();
  });

  test('requestFocus() focuses the navigation, then fixed actions, then actions, then anything', async function (assert) {
    let header: ChatHeaderHandle | undefined;
    const ready = (value: ChatHeaderHandle) => (header = value);
    const back = tracked(true);
    const fixed = tracked(true);
    const actions = tracked(true);
    const list = [{ text: 'Add', icon: Add }];

    await render(
      <template>
        <ChatHeader
          @onReady={{ready}}
          @navigationType={{if back.value "back" "none"}}
          @navigationBackIcon={{Add}}
          @actions={{if actions.value list}}
        >
          <:title><a href="#anything">anything</a></:title>
          <:decorator><button type="button">decorator</button></:decorator>
          <:fixedActions>
            <button type="button" disabled>off</button>
            {{#if fixed.value}}<button type="button">fixed</button>{{/if}}
          </:fixedActions>
        </ChatHeader>
      </template>,
    );

    const focused = () => {
      header!.requestFocus();

      return document.activeElement;
    };

    assert.strictEqual(focused(), find(`${NAV} button`));

    back.value = false;
    await settled();
    assert.dom(focused()).hasText('fixed');

    fixed.value = false;
    await settled();
    assert.strictEqual(
      focused(),
      find('.cds-aichat-toolbar__actions-container button[aria-labelledby]'),
      'the action, over the decorator before it',
    );

    actions.value = false;
    await settled();
    assert.dom(focused()).hasText('anything', 'the first in the header');
  });

  test('requestFocus() returns false with nothing to focus', async function (assert) {
    let header: ChatHeaderHandle | undefined;
    const ready = (value: ChatHeaderHandle) => (header = value);

    await render(<template><ChatHeader @onReady={{ready}} /></template>);

    assert.false(header!.requestFocus());
    assert.strictEqual(findAll('.cds-aichat-chat-header button').length, 0);
  });
});
