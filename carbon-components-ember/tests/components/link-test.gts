import { module, test } from 'qunit';
import { setupApplicationTest, setupRenderingTest } from 'ember-qunit';
import Controller from '@ember/controller';
import Route from '@ember/routing/route';
import {
  render,
  click,
  currentURL,
  find,
  settled,
  waitFor,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import Link from '#src/components/link.gts';
import HeaderMenuItem from '#src/components/ui-shell/header-menu-item.gts';
import { Add } from '#src/icons.ts';
import { setupRoutes, SizeProbe, visitWith } from '../helpers';

module('Integration | Component | Link', (hooks) => {
  setupRenderingTest(hooks);

  test('should render an anchor with an href', async function (assert) {
    await render(
      <template>
        <Link @href="/foo">Link text</Link>
      </template>,
    );

    assert.dom('a.cds--link').exists();
    assert.dom('a.cds--link').hasAttribute('href', '/foo');
    assert.dom('a.cds--link').hasText('Link text');
  });

  test('should apply the inline class', async function (assert) {
    await render(
      <template>
        <Link @href="/foo" @inline={{true}}>Link text</Link>
      </template>,
    );

    assert.dom('a.cds--link').hasClass('cds--link--inline');
  });

  test('should apply the visited class', async function (assert) {
    await render(
      <template>
        <Link @href="/foo" @visited={{true}}>Link text</Link>
      </template>,
    );

    assert.dom('a.cds--link').hasClass('cds--link--visited');
  });

  test('should apply the size class', async function (assert) {
    await render(
      <template>
        <Link @href="/foo" @size="lg">Link text</Link>
      </template>,
    );

    assert.dom('a.cds--link').hasClass('cds--link--lg');
  });

  test('should render the disabled state without an href', async function (assert) {
    await render(
      <template>
        <Link @href="/foo" @disabled={{true}}>Link text</Link>
      </template>,
    );

    assert.dom('a.cds--link').hasClass('cds--link--disabled');
    assert.dom('a.cds--link').doesNotHaveAttribute('href');
    assert.dom('a.cds--link').hasAttribute('role', 'link');
    assert.dom('a.cds--link').hasAttribute('aria-disabled', 'true');
  });

  test('should add rel=noopener when target is _blank', async function (assert) {
    await render(
      <template>
        <Link @href="/foo" @target="_blank">Link text</Link>
      </template>,
    );

    assert.dom('a.cds--link').hasAttribute('rel', 'noopener');
  });

  test("passes an anchor's attributes to the anchor", async function (assert) {
    await render(
      <template>
        <Link
          @href="/report.csv"
          download="report.csv"
          hreflang="en"
          referrerpolicy="no-referrer"
          rel="external"
        >Report</Link>
      </template>,
    );

    assert
      .dom('a.cds--link')
      .hasAttribute('download', 'report.csv')
      .hasAttribute('hreflang', 'en')
      .hasAttribute('referrerpolicy', 'no-referrer')
      .hasAttribute('rel', 'external');
  });

  test('should call onClick when clicked', async function (assert) {
    let called = false;

    const onClick = (event: MouseEvent) => {
      event.preventDefault();
      called = true;
    };

    await render(
      <template>
        <Link @href="/foo" @onClick={{onClick}}>Link text</Link>
      </template>,
    );
    await click('a.cds--link');

    assert.true(called);
  });

  test('should not call onClick when disabled', async function (assert) {
    let called = false;
    const onClick = () => (called = true);

    await render(
      <template>
        <Link @href="/foo" @disabled={{true}} @onClick={{onClick}}>Link text</Link>
      </template>,
    );
    await click('a.cds--link');

    assert.false(called);
  });

  test('should render a renderIcon component', async function (assert) {
    await render(
      <template>
        <Link @href="/foo" @renderIcon={{Add}}>Link text</Link>
      </template>,
    );

    assert.dom('a.cds--link').hasClass('cds--link--icon');
    assert
      .dom('.cds--link__icon svg')
      .hasAttribute('width', '16', 'drawn at 16px, as Carbon React');
  });

  test('should not render the icon wrapper when inline', async function (assert) {
    await render(
      <template>
        <Link @href="/foo" @inline={{true}} @renderIcon={{Add}}>Link text</Link>
      </template>,
    );

    assert.dom('.cds--link__icon').doesNotExist();
  });

  test('@renderIcon is given no @size, as in Carbon React', async function (assert) {
    await render(
      <template>
        <Link @href="/foo" @renderIcon={{SizeProbe}} id="probe">Docs</Link>
      </template>,
    );

    assert.dom('#probe .cds--link__icon svg').hasAttribute('data-size', 'none');
  });

  test('puts no whitespace around its text and icon, as Carbon React', async function (assert) {
    await render(
      <template>
        <Link @href="/foo" id="plain">Link text</Link>
        <Link @href="/foo" @renderIcon={{Add}} id="icon">Link text</Link>
      </template>,
    );

    // A space would be underlined before what follows, such as a full stop.
    assert.strictEqual(
      document.querySelector('#plain')!.textContent,
      'Link text',
    );
    assert.strictEqual(
      document.querySelector('#icon')!.firstChild!.textContent,
      'Link text',
    );
    assert.dom('#icon > .cds--link__icon').exists();
    assert.strictEqual(document.querySelector('#icon')!.childNodes.length, 2);
  });

  test('should render as a different element when @as is provided', async function (assert) {
    await render(
      <template>
        <Link @as="span">Link text</Link>
      </template>,
    );

    assert.dom('span.cds--link').exists();
  });

  test('puts no whitespace beside the link either', async function (assert) {
    await render(
      <template>
        <p id="sentence">See <Link @href="/docs">the docs</Link>.</p>
      </template>,
    );

    assert.strictEqual(
      document.querySelector('#sentence')!.textContent,
      'See the docs.',
    );
  });
});

module('Integration | Component | Link > with @route', function (hooks) {
  setupApplicationTest(hooks);
  setupRoutes(hooks);

  test('links to the route, and navigates there with the router', async function (assert) {
    const models = ['42'];
    const query = { tab: 'profile' };

    await visitWith(
      this,
      <template>
        <Link @route="user" @models={{models}} @query={{query}}>Ada</Link>
        <Link @route="settings" id="settings">Settings</Link>
      </template>,
    );
    assert.dom('a.cds--link').hasAttribute('href', '/users/42?tab=profile');
    assert.dom('#settings').doesNotHaveClass('active');

    await click('#settings');
    const router = this.owner.lookup('service:router');

    assert.strictEqual(router.currentURL, '/settings');
    assert.dom('#settings').hasClass('active');
  });

  test('a route link gives @renderIcon no @size either', async function (assert) {
    await visitWith(
      this,
      <template>
        <Link @route="settings" @renderIcon={{SizeProbe}}>Settings</Link>
      </template>,
    );

    assert.dom('.cds--link__icon svg').hasAttribute('data-size', 'none');
  });

  test('puts no whitespace around its text', async function (assert) {
    await visitWith(
      this,
      <template>
        <Link @route="settings">Settings</Link>
      </template>,
    );
    assert.strictEqual(
      document.querySelector('a.cds--link')!.textContent,
      'Settings',
    );
  });

  test('a click handler can cancel the navigation, as in React Router', async function (assert) {
    const cancel = (event: MouseEvent) => event.preventDefault();

    await visitWith(
      this,
      <template>
        <Link @route="settings" @onClick={{cancel}}>Settings</Link>
      </template>,
    );
    await click('a.cds--link');
    const router = this.owner.lookup('service:router');

    assert.notStrictEqual(router.currentRouteName, 'settings');
  });

  test('what holds a link hears a click that cancels its navigation', async function (assert) {
    const heard: (string | null)[] = [];

    const hear = (event: MouseEvent) =>
      heard.push((event.target as Element).textContent);

    const isCancelled = tracked(true);

    const cancel = (event: MouseEvent) => {
      if (isCancelled.value) {
        event.preventDefault();
      }
    };

    await visitWith(
      this,
      <template>
        {{! eslint-disable-next-line ember/template-no-invalid-interactive -- it only listens }}
        <div {{on "click" hear}}>
          <Link @route="settings" id="route" {{on "click" cancel}}>Route</Link>
          <Link
            @externalRoute="settings"
            id="external"
            {{on "click" cancel}}
          >External</Link>
        </div>
      </template>,
    );
    await click('#route');
    await click('#external');
    assert.deepEqual(heard, ['Route', 'External']);
    assert.strictEqual(currentURL(), '/');
    assert.dom('#route').doesNotHaveClass('disabled');

    isCancelled.value = false;
    await click('#route');
    assert.strictEqual(currentURL(), '/settings', 'the next click navigates');
  });

  test("@query takes the query params' names in the controller, on either kind of link", async function (assert) {
    class SettingsController extends Controller {
      queryParams = [{ page: 'p' }, 'sort', 'tags'];
      page = 1;
      sort = 'name';
      tags: string[] = [];
    }
    this.owner.register('controller:settings', SettingsController);

    const page = { page: 2 };
    const all = { page: 1, sort: 'name', tags: ['a', 'b'] };

    await visitWith(
      this,
      <template>
        <HeaderMenuItem @route="settings" @query={{page}} data-test-item>
          Page 2
        </HeaderMenuItem>
        <Link @route="settings" @query={{page}} id="route">Page 2</Link>
        <Link @externalRoute="settings" @query={{page}} id="external">
          Page 2
        </Link>
        <Link @route="settings" @query={{all}} id="route-all">All</Link>
        <Link @externalRoute="settings" @query={{all}} id="external-all">
          All
        </Link>
      </template>,
    );

    const href = (id: string) => find(`#${id}`)!.getAttribute('href');

    assert.strictEqual(href('route'), '/settings?p=2');
    assert.strictEqual(href('external'), href('route'));
    assert.strictEqual(href('external-all'), href('route-all'));

    await click('#external');
    assert.strictEqual(currentURL(), '/settings?p=2');
    assert.dom('#external').hasClass('active');
    assert.dom('#external-all').doesNotHaveClass('active');
    assert.dom('[data-test-item]').hasClass('cds--header__menu-item--current');
  });

  test('the link to the route stays current while the next one loads', async function (assert) {
    let finish: (() => void) | undefined;

    class SettingsRoute extends Route {
      model() {
        return new Promise<void>((resolve) => (finish = resolve));
      }
    }
    this.owner.register('route:settings', SettingsRoute);
    this.owner.register(
      'template:loading',
      <template>
        <p data-test-loading>Loading</p>
      </template>,
    );

    await visitWith(
      this,
      <template>
        <HeaderMenuItem @route="docs.guides" data-test-guides>
          Guides
        </HeaderMenuItem>
        <HeaderMenuItem @route="settings" data-test-settings>
          Settings
        </HeaderMenuItem>
        {{outlet}}
      </template>,
    );
    await click('[data-test-guides]');

    const current = 'cds--header__menu-item--current';

    void click('[data-test-settings]');
    await waitFor('[data-test-loading]');
    assert.dom('[data-test-guides]').hasClass(current);
    assert.dom('[data-test-settings]').doesNotHaveClass(current);

    finish!();
    await settled();
    assert.dom('[data-test-guides]').doesNotHaveClass(current);
    assert.dom('[data-test-settings]').hasClass(current);
  });

  test('a disabled one is no link', async function (assert) {
    await visitWith(
      this,
      <template>
        <Link @route="settings" @disabled={{true}}>Settings</Link>
      </template>,
    );
    assert
      .dom('.cds--link')
      .doesNotHaveAttribute('href')
      .hasAttribute('aria-disabled', 'true');
  });
});
