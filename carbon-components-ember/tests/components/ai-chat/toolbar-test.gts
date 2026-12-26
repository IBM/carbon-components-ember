import { module, test } from 'qunit';
import { setupApplicationTest, setupRenderingTest } from 'ember-qunit';
import {
  render,
  click,
  focus,
  triggerEvent,
  waitUntil,
  find,
  findAll,
  settled,
} from '@ember/test-helpers';
import { trackedObject } from '@ember/reactive/collections';
import { tracked } from '@glimmer/tracking';
import Button from '#src/components/button.gts';
import Card from '#src/components/ai-chat/card.gts';
import Toolbar from '#src/components/ai-chat/toolbar.gts';
import { Add, Settings } from '#src/icons.ts';
import style from 'ember-style-modifier';
import { setupRoutes, visitWith, waitForAnimationFrame } from '../../helpers';

import type { ToolbarAction } from '#src/components/ai-chat/toolbar.gts';

const noActions: ToolbarAction[] = [];

module('Integration | Component | ai-chat/Toolbar', (hooks) => {
  setupRenderingTest(hooks);

  test('only the button in the corner of a card follows its radius', async function (assert) {
    const actions = [
      { text: 'Add', icon: Add, onClick: () => {} },
      { text: 'Settings', icon: Settings, onClick: () => {} },
    ];
    const hasFixed = tracked(false);

    await render(
      <template>
        <Card @isFlush={{true}}>
          <:header>
            <Toolbar @actions={{actions}}>
              <:fixedActions>
                {{#if hasFixed.value}}
                  <Button>Fixed</Button>
                {{/if}}
              </:fixedActions>
            </Toolbar>
          </:header>
        </Card>
      </template>,
    );

    const radii = () =>
      findAll('button').map(
        (button) => getComputedStyle(button).borderTopRightRadius,
      );

    assert.deepEqual(radii(), ['0px', '7px']);

    hasFixed.value = true;
    await settled();
    assert.deepEqual(radii(), ['0px', '0px', '7px']);
  });

  test('@overflow measures again when the actions change', async function (assert) {
    const close: ToolbarAction = { text: 'Close', icon: Add, fixed: true };
    const actions = tracked<ToolbarAction[]>([close]);

    await render(
      <template>
        <div {{style inlineSize="640px"}}>
          <Toolbar @overflow={{true}} @actions={{actions.value}} />
        </div>
      </template>,
    );
    const shown = '.cds-aichat-toolbar__actions-container button';

    // The first measurement, which adds no element to wait for.
    await waitForAnimationFrame();
    await waitForAnimationFrame();
    await settled();

    actions.value = [
      { text: 'New chat', icon: Add },
      { text: 'Settings', icon: Settings },
      close,
    ];
    await waitUntil(() => findAll(shown).length === 3);

    assert
      .dom('.cds-aichat-toolbar__actions-container .cds--overflow-menu')
      .doesNotExist();
  });

  test('a link action keeps its target and test id in the overflow menu', async function (assert) {
    const actions = [
      {
        text: 'Docs',
        icon: Add,
        href: 'https://example.com/',
        target: '_blank',
        testId: 'docs',
      },
      { text: 'Settings', icon: Settings },
    ];

    await render(
      <template>
        <div {{style maxInlineSize="40px"}}>
          <Toolbar @overflow={{true}} @actions={{actions}} />
        </div>
      </template>,
    );
    await waitUntil(() => find('.cds-aichat-toolbar .cds--overflow-menu'));
    await click('.cds-aichat-toolbar .cds--overflow-menu');

    assert
      .dom('.cds--overflow-menu-options [data-testid="docs"]')
      .hasAttribute('target', '_blank');
  });

  test('renders @titleText/@nameText and all actions when @overflow is not set', async function (assert) {
    let clicks = 0;
    const actions = [
      { text: 'Add', icon: Add, onClick: () => clicks++ },
      { text: 'Settings', icon: Settings, onClick: () => clicks++ },
    ];

    await render(
      <template>
        <Toolbar @titleText="My" @nameText="Toolbar" @actions={{actions}} />
      </template>,
    );

    assert.dom('.cds-aichat-toolbar__title').hasText('My Toolbar');
    assert
      .dom('.cds-aichat-toolbar__actions-container button')
      .exists({ count: 2 });
    assert.dom('.cds-aichat-toolbar .cds--overflow-menu').doesNotExist();

    await click('.cds-aichat-toolbar__actions-container button');
    assert.strictEqual(clicks, 1);
  });

  test('isSelected makes an action a toggle, and feedback shows after a click', async function (assert) {
    const actions = [
      { text: 'Pin', icon: Add, isSelected: true },
      { text: 'Copy', feedback: 'Copied!', onClick: () => {} },
    ];

    await render(<template><Toolbar @actions={{actions}} /></template>);

    const [pin, copy] = [
      ...document.querySelectorAll(
        '.cds-aichat-toolbar__actions-container button',
      ),
    ];

    assert.dom(pin).hasAttribute('aria-pressed', 'true');
    assert.dom(copy).doesNotHaveAttribute('aria-pressed');
    assert.dom(copy!.querySelector('svg')).exists('a copy icon by default');

    // A mouse press doesn't open a tooltip, the hover before it does.
    await triggerEvent(copy!.closest('.cds--tooltip')!, 'mouseenter');
    await click(copy!);
    const tooltip = copy!
      .closest('.cds--tooltip')!
      .querySelector('.cds--tooltip-content');

    assert.dom(tooltip).hasAttribute('aria-hidden', 'false');
    assert.dom(tooltip).hasText('Copied!');
    assert
      .dom(copy!.closest('.cds--tooltip')!.nextElementSibling)
      .hasAttribute('aria-live', 'polite')
      .hasText('Copied!');
  });

  test('feedback reverts to the label after @feedbackTimeout', async function (assert) {
    const actions = [
      { text: 'Copy', feedback: 'Copied!', feedbackTimeout: 20 },
    ];

    await render(<template><Toolbar @actions={{actions}} /></template>);
    const content = () =>
      find('.cds-aichat-toolbar .cds--tooltip-content')?.textContent?.trim();

    assert.strictEqual(content(), 'Copy');

    await click('.cds-aichat-toolbar__actions-container button');
    assert.strictEqual(content(), 'Copied!');

    await waitUntil(() => content() === 'Copy');
    assert.strictEqual(content(), 'Copy', 'reverted');
  });

  test('in the overflow menu a toggle is a menuitemcheckbox with aria-checked', async function (assert) {
    const actions = [
      { text: 'Pin', icon: Add, isSelected: true, onClick: () => {} },
      { text: 'Star', icon: Add, isSelected: false, onClick: () => {} },
      { text: 'Settings', icon: Settings, onClick: () => {} },
      { text: 'Settings 2', icon: Settings, onClick: () => {} },
    ];

    await render(
      <template>
        <div {{style maxInlineSize="40px"}}>
          <Toolbar @overflow={{true}} @actions={{actions}} />
        </div>
      </template>,
    );
    await waitUntil(() => find('.cds-aichat-toolbar .cds--overflow-menu'));
    await click('.cds-aichat-toolbar .cds--overflow-menu');

    const items = [
      ...document.querySelectorAll('.cds--overflow-menu-options__btn'),
    ];

    assert.strictEqual(items.length, 4, 'every action is in the menu');
    assert.dom(items[0]).hasAttribute('role', 'menuitemcheckbox');
    assert.dom(items[0]).hasAttribute('aria-checked', 'true');
    assert.dom(items[1]).hasAttribute('role', 'menuitemcheckbox');
    assert.dom(items[1]).hasAttribute('aria-checked', 'false');
    assert.dom(items[2]).hasAttribute('role', 'menuitem');
    assert.dom(items[2]).doesNotHaveAttribute('aria-checked');
  });

  test('its tooltips and overflow menu open toward its middle, right to left too', async function (assert) {
    const actions: ToolbarAction[] = [
      { text: 'Settings', icon: Settings, onClick: () => {} },
      { text: 'Copy', feedback: 'Copied', onClick: () => {} },
      { text: 'Docs', icon: Add, href: '#docs' },
    ];

    try {
      for (const dir of ['ltr', 'rtl']) {
        document.documentElement.dir = dir;

        const [align, other] =
          dir === 'rtl'
            ? ['bottom-start', 'bottom-end']
            : ['bottom-end', 'bottom-start'];

        await render(<template><Toolbar @actions={{actions}} /></template>);
        assert
          .dom(`.cds-aichat-toolbar .cds--popover--${align}`)
          .exists({ count: 3 }, `${dir}: every action's tooltip`);
        assert
          .dom(`.cds-aichat-toolbar .cds--popover--${other}`)
          .doesNotExist();

        await render(
          <template>
            <div {{style maxInlineSize="40px"}}>
              <Toolbar
                @overflow={{true}}
                @titleText="A title too long to fit"
                @actions={{actions}}
              />
            </div>
          </template>,
        );
        await waitUntil(() => find('.cds-aichat-toolbar .cds--overflow-menu'));
        await waitUntil(() =>
          find('.cds-aichat-toolbar__title .cds--popover-container'),
        );
        assert
          .dom('.cds-aichat-toolbar__title .cds--popover-container')
          .hasClass(`cds--popover--${other}`, `${dir}: the title's tooltip`);
        assert
          .dom(find('.cds--overflow-menu')!.closest('.cds--popover-container'))
          .hasClass(`cds--popover--${align}`, `${dir}: the menu's tooltip`);

        await click('.cds-aichat-toolbar .cds--overflow-menu');

        const trigger = find('.cds--overflow-menu')!.getBoundingClientRect();
        const menu = find(
          '.cds--overflow-menu-options',
        )!.getBoundingClientRect();
        const [edge, menuEdge] =
          dir === 'rtl'
            ? [trigger.left, menu.left]
            : [trigger.right, menu.right];

        assert.true(
          Math.abs(edge - menuEdge) < 1,
          `${dir}: the menu lines up with the trigger's outer edge`,
        );
      }
    } finally {
      document.documentElement.removeAttribute('dir');
    }
  });

  test('its tooltips follow the page as its direction changes', async function (assert) {
    const actions: ToolbarAction[] = [
      { text: 'Settings', icon: Settings, onClick: () => {} },
      { text: 'Copy', feedback: 'Copied', onClick: () => {} },
      { text: 'Docs', icon: Add, href: '#docs' },
    ];

    await render(<template><Toolbar @actions={{actions}} /></template>);
    assert.dom('.cds-aichat-toolbar .cds--popover--bottom-end').exists({
      count: 3,
    });

    try {
      document.documentElement.dir = 'rtl';
      await settled();
      assert
        .dom('.cds-aichat-toolbar .cds--popover--bottom-start')
        .exists({ count: 3 }, 'right to left');
      assert
        .dom('.cds-aichat-toolbar .cds--popover--bottom-end')
        .doesNotExist();
    } finally {
      document.documentElement.removeAttribute('dir');
    }

    await settled();
    assert
      .dom('.cds-aichat-toolbar .cds--popover--bottom-end')
      .exists({ count: 3 }, 'left to right again');
  });

  test('floating, its tooltips are left to Floating UI, which follows the direction', async function (assert) {
    this.owner
      .lookup('service:carbon.feature-flags')
      .enable('enable-v12-dynamic-floating-styles');

    const actions: ToolbarAction[] = [
      { text: 'Settings', icon: Settings, onClick: () => {} },
      { text: 'Copy', feedback: 'Copied', onClick: () => {} },
      { text: 'Open the documentation', icon: Add, href: '#docs' },
    ];
    const center = (rect: DOMRect) => rect.left + rect.width / 2;

    try {
      for (const dir of ['ltr', 'rtl']) {
        document.documentElement.dir = dir;

        await render(<template><Toolbar @actions={{actions}} /></template>);
        assert
          .dom('.cds-aichat-toolbar .cds--popover--bottom-end')
          .exists({ count: 3 }, `${dir}: every action's tooltip`);

        await focus('.cds-aichat-toolbar a');

        const trigger = find('.cds-aichat-toolbar a')!.getBoundingClientRect();
        const tooltip = find(
          '.cds--popover--open .cds--popover-content',
        )!.getBoundingClientRect();
        const offCenter = center(tooltip) - center(trigger);

        assert.true(
          dir === 'rtl' ? offCenter > 10 : offCenter < -10,
          `${dir}: the outermost action's tooltip opens toward the middle`,
        );
      }
    } finally {
      document.documentElement.removeAttribute('dir');
    }
  });

  test('an action with feedback ignores href, as upstream', async function (assert) {
    const actions = [
      {
        text: 'Copy',
        feedback: 'Copied!',
        href: '#nowhere',
        onClick: () => {},
      },
    ];

    await render(<template><Toolbar @actions={{actions}} /></template>);

    assert.dom('.cds-aichat-toolbar__actions-container a').doesNotExist();
    assert.dom('.cds-aichat-toolbar__actions-container button').exists();
  });

  test('a navigation block renders in the leading area', async function (assert) {
    await render(
      <template>
        <Toolbar @actions={{noActions}}>
          <:navigation><button
              type="button"
              class="nav-btn"
            >Back</button></:navigation>
        </Toolbar>
      </template>,
    );

    assert.dom('.cds-aichat-toolbar__navigation .nav-btn').exists();
  });

  test('a title block overrides @titleText', async function (assert) {
    await render(
      <template>
        <Toolbar @titleText="Ignored" @actions={{noActions}}>
          <:title><span class="custom-title">Custom</span></:title>
        </Toolbar>
      </template>,
    );

    assert.dom('.cds-aichat-toolbar__title .custom-title').hasText('Custom');
    assert.dom('.cds-aichat-toolbar__title').doesNotContainText('Ignored');
  });

  test('@overflow collapses actions that do not fit into an overflow menu', async function (assert) {
    const actions = [
      { text: 'Add', icon: Add, onClick: () => {} },
      { text: 'Settings', icon: Settings, onClick: () => {} },
      { text: 'Add 2', icon: Add, onClick: () => {} },
      { text: 'Settings 2', icon: Settings, onClick: () => {} },
    ];

    await render(
      <template>
        <div {{style maxInlineSize="80px"}}>
          <Toolbar @overflow={{true}} @actions={{actions}} />
        </div>
      </template>,
    );

    await waitUntil(() => find('.cds-aichat-toolbar .cds--overflow-menu'));

    assert.dom('.cds-aichat-toolbar .cds--overflow-menu').exists();
    const visibleButtons = document.querySelectorAll(
      '.cds-aichat-toolbar__actions-container > button',
    );

    assert.true(
      visibleButtons.length < actions.length,
      'fewer than all actions render as visible buttons',
    );
  });

  test('@overflow measures an action with feedback once', async function (assert) {
    const actions = (feedback?: string) =>
      ['1', '2', '3', '4'].map((n) => ({
        text: `Copy ${n}`,
        icon: Add,
        feedback,
        testId: `action-${n}`,
        onClick: () => {},
      }));
    const plain = actions();
    const withFeedback = actions('Copied!');

    await render(
      <template>
        <div class="plain" {{style maxInlineSize="300px"}}>
          <Toolbar @overflow={{true}} @actions={{plain}} />
        </div>
        <div class="feedback" {{style maxInlineSize="300px"}}>
          <Toolbar @overflow={{true}} @actions={{withFeedback}} />
        </div>
      </template>,
    );
    await waitUntil(
      () =>
        find('.plain .cds--overflow-menu') &&
        find('.feedback .cds--overflow-menu'),
    );

    const visible = (root: string) =>
      document.querySelectorAll(
        `${root} .cds-aichat-toolbar__actions-container [data-testid]`,
      ).length;
    const fit = visible('.plain');

    assert.true(fit > 0 && fit < 4, 'some actions fit, not all');
    assert.strictEqual(
      visible('.feedback'),
      visible('.plain'),
      'as many fit with feedback as without',
    );
  });

  test('@overflow renders the current @actions after they change (no stale measurement)', async function (assert) {
    const calls: string[] = [];
    const state = trackedObject({
      actions: [
        { text: 'Add', icon: Add, onClick: () => calls.push('old') },
      ] as ToolbarAction[],
    });

    await render(
      <template>
        <Toolbar @overflow={{true}} @actions={{state.actions}} />
      </template>,
    );

    // Let the ResizeObserver fire and the deferred measurement run.
    await new Promise((resolve) => requestAnimationFrame(resolve));
    await new Promise((resolve) => requestAnimationFrame(resolve));
    await settled();

    // Same number of actions, so the overflow split doesn't change.
    state.actions = [
      { text: 'Add', icon: Add, onClick: () => calls.push('new') },
    ];
    await settled();

    await click('.cds-aichat-toolbar__actions-container button');
    assert.deepEqual(calls, ['new'], 'the current action handler runs');
  });

  test('a fixedActions block renders after the action list', async function (assert) {
    await render(
      <template>
        <Toolbar @actions={{noActions}}>
          <:fixedActions><button
              type="button"
              class="fixed-btn"
            >Pinned</button></:fixedActions>
        </Toolbar>
      </template>,
    );

    assert.dom('.cds-aichat-toolbar__fixed-actions .fixed-btn').exists();
  });

  test('an href action renders as a link', async function (assert) {
    const actions = [
      { text: 'Docs', icon: Add, href: 'https://example.com/docs' },
    ];

    await render(<template><Toolbar @actions={{actions}} /></template>);

    assert
      .dom('.cds-aichat-toolbar__actions-container a')
      .hasAttribute('href', 'https://example.com/docs');
    assert
      .dom('.cds-aichat-toolbar__actions-container a')
      .doesNotHaveAttribute('aria-disabled');
  });

  test('a disabled href action strips href and is not navigable', async function (assert) {
    const actions = [
      {
        text: 'Docs',
        icon: Add,
        href: 'https://example.com/docs',
        disabled: true,
      },
    ];

    await render(<template><Toolbar @actions={{actions}} /></template>);

    const link = document.querySelector(
      '.cds-aichat-toolbar__actions-container a',
    );

    assert.dom(link).hasClass('cds--btn--disabled');
    assert.dom(link).doesNotHaveAttribute('href');
    assert.dom(link).hasAttribute('role', 'link');
    assert.dom(link).hasAttribute('aria-disabled', 'true');

    // Safe to click: href was stripped above, so there's nothing to navigate to.
    await click(link as HTMLElement);
  });

  test('without @overflow, actions render in their given order even when a @fixed action is not listed first', async function (assert) {
    const actions = [
      { text: 'Extra', icon: Add, onClick: () => {}, testId: 'extra' },
      {
        text: 'Pinned',
        icon: Settings,
        onClick: () => {},
        fixed: true,
        testId: 'pinned',
      },
    ];

    await render(<template><Toolbar @actions={{actions}} /></template>);

    const testIds = [
      ...document.querySelectorAll(
        '.cds-aichat-toolbar__actions-container button',
      ),
    ].map((el) => el.getAttribute('data-testid'));

    assert.deepEqual(
      testIds,
      ['extra', 'pinned'],
      'actions render in raw array order, not fixed-first',
    );
  });

  test('@fixed actions never collapse into the overflow menu, even when they do not all fit', async function (assert) {
    const actions = [
      {
        text: 'Pinned 1',
        icon: Add,
        onClick: () => {},
        fixed: true,
        testId: 'pinned-1',
      },
      {
        text: 'Pinned 2',
        icon: Settings,
        onClick: () => {},
        fixed: true,
        testId: 'pinned-2',
      },
      { text: 'Extra 1', icon: Add, onClick: () => {}, testId: 'extra-1' },
      { text: 'Extra 2', icon: Settings, onClick: () => {}, testId: 'extra-2' },
    ];

    await render(
      <template>
        <div {{style maxInlineSize="60px"}}>
          <Toolbar @overflow={{true}} @actions={{actions}} />
        </div>
      </template>,
    );

    await waitUntil(() => find('.cds-aichat-toolbar .cds--overflow-menu'));

    assert
      .dom('.cds-aichat-toolbar__actions-container [data-testid="pinned-1"]')
      .exists();
    assert
      .dom('.cds-aichat-toolbar__actions-container [data-testid="pinned-2"]')
      .exists();
  });

  test('hides the decorator container without a decorator', async function (assert) {
    await render(
      <template><Toolbar @titleText="My" @nameText="Toolbar" /></template>,
    );

    // Its CSS hides it while it's :empty.
    const element = find('.cds-aichat-toolbar__decorator-container')!;

    assert.true(element.matches(':empty'));
    assert.strictEqual(getComputedStyle(element).display, 'none');
  });
});

module(
  'Integration | Component | ai-chat/Toolbar > with routes',
  function (hooks) {
    setupApplicationTest(hooks);
    setupRoutes(hooks);

    test('a route action links to its route, unless it is disabled', async function (assert) {
      let clicks = 0;
      const actions = [
        {
          text: 'Settings',
          icon: Settings,
          route: 'settings',
          onClick: () => clicks++,
          testId: 'on',
        },
        {
          text: 'User',
          icon: Add,
          route: 'user',
          models: [7],
          disabled: true,
          testId: 'off',
        },
      ];

      await visitWith(
        this,
        <template><Toolbar @actions={{actions}} /></template>,
      );

      assert
        .dom('.cds-aichat-toolbar__actions-container [data-testid="off"]')
        .doesNotHaveAttribute('href')
        .hasAttribute('aria-disabled', 'true');
      await click('.cds-aichat-toolbar__actions-container [data-testid="on"]');
      const router = this.owner.lookup('service:router');

      assert.strictEqual(router.currentRouteName, 'settings');
      assert.strictEqual(clicks, 1, 'it calls onClick too');
    });

    test('a route action in the overflow menu links to its route', async function (assert) {
      const actions = [
        { text: 'Add', icon: Add, onClick: () => {} },
        { text: 'Add 2', icon: Add, onClick: () => {} },
        { text: 'Settings', icon: Settings, route: 'settings' },
        { text: 'User', icon: Settings, route: 'user', models: [7] },
      ];

      await visitWith(
        this,
        <template>
          <div {{style maxInlineSize="80px"}}>
            <Toolbar @overflow={{true}} @actions={{actions}} />
          </div>
        </template>,
      );
      await waitUntil(() => find('.cds-aichat-toolbar .cds--overflow-menu'));
      await click('.cds-aichat-toolbar .cds--overflow-menu');

      assert
        .dom('a.cds--overflow-menu-options__btn[href="/users/7"]')
        .hasText('User');
      await click('a.cds--overflow-menu-options__btn[href="/users/7"]');
      const router = this.owner.lookup('service:router');

      assert.strictEqual(router.currentURL, '/users/7');
    });
  },
);
