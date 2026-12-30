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
import Component from '@glimmer/component';
import { setOwner } from '@ember/owner';
import { tracked } from '@glimmer/tracking';
import { trackedObject } from '@ember/reactive/collections';
import ButtonSet from '#src/components/button-set.gts';
import FeatureFlags from '#src/components/feature-flags.gts';
import MenuButton from '#src/components/menu-button.gts';
import Modal from '#src/components/modal.gts';
import ToastNotificationList from '#src/components/notification/toast-notification-list.gts';
import Portal from '#src/components/portal.gts';
import ProgressBar from '#src/components/progress-bar.gts';
import { ScopedFeatureFlags } from '#src/utils/feature-flags.ts';
import { waitForAnimationFrame } from '../helpers';

import type Owner from '@ember/owner';
import type { RenderingTestContext } from '@ember/test-helpers';
import type { FeatureFlagName } from '#src/services/feature-flags.ts';

class Flag extends Component<{
  Element: HTMLSpanElement;
  Args: { name: FeatureFlagName };
}> {
  flags = new ScopedFeatureFlags(this);

  get enabled() {
    return String(this.flags.enabled(this.args.name));
  }

  <template>
    {{~this.flags.marker~}}
    <span ...attributes>{{this.enabled}}</span>
  </template>
}

module('Integration | Component | FeatureFlags', (hooks) => {
  setupRenderingTest(hooks);

  test('turns flags on for its block only', async function (assert) {
    await render(
      <template>
        <FeatureFlags @enablePresence={{true}}>
          <Flag @name="enable-presence" data-test-inside />
        </FeatureFlags>
        <Flag @name="enable-presence" data-test-after />
      </template>,
    );

    assert.dom('[data-test-inside]').hasText('true');
    assert.dom('[data-test-after]').hasText('false');
  });

  test('renders no element', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <FeatureFlags @enablePresence={{true}}><span
          >Content</span></FeatureFlags>
      </template>,
    );

    assert.dom('span', this.element).exists();
    assert.strictEqual(this.element.children.length, 1);
    assert.strictEqual(this.element.textContent, 'Content');
  });

  test('merges its flags over the FeatureFlags around it', async function (assert) {
    await render(
      <template>
        <FeatureFlags @enablePresence={{true}} @enableDialogElement={{true}}>
          <FeatureFlags @enableDialogElement={{false}}>
            <Flag @name="enable-presence" data-test-presence />
            <Flag @name="enable-dialog-element" data-test-dialog />
          </FeatureFlags>
        </FeatureFlags>
      </template>,
    );

    assert.dom('[data-test-presence]').hasText('true');
    assert.dom('[data-test-dialog]').hasText('false');
  });

  test('enableV12Release turns on every v12 flag, as in Carbon React', async function (assert) {
    await render(
      <template>
        <FeatureFlags @enableV12Release={{true}}>
          <Flag @name="enable-v12-autoalign" data-test-autoalign />
          <Flag @name="enable-presence" data-test-presence />
        </FeatureFlags>
      </template>,
    );

    assert.dom('[data-test-autoalign]').hasText('true');
    assert.dom('[data-test-presence]').hasText('false');
  });

  test('follows its arguments and the app-wide flags', async function (assert) {
    const flags = this.owner.lookup('service:carbon.feature-flags');
    const state = trackedObject<{ dialog?: boolean }>({});

    await render(
      <template>
        <FeatureFlags @enableDialogElement={{state.dialog}}>
          <Flag @name="enable-presence" data-test-presence />
          <Flag @name="enable-dialog-element" data-test-dialog />
        </FeatureFlags>
      </template>,
    );

    assert.dom('[data-test-presence]').hasText('false');
    assert.dom('[data-test-dialog]').hasText('false');

    flags.enable('enable-presence');
    state.dialog = true;
    await settled();

    assert.dom('[data-test-presence]').hasText('true');
    assert.dom('[data-test-dialog]').hasText('true');
  });

  test('reaches into a Portal and a Menu', async function (assert) {
    const container = document.createElement('div');

    document.body.append(container);

    try {
      await render(
        <template>
          <FeatureFlags @enableV12Release={{true}}>
            <Portal @container={{container}}>
              <Flag @name="enable-v12-release" data-test-portal />
            </Portal>
            <MenuButton
              @label="Actions"
              @menuTarget={{container}}
              as |MenuItem|
            >
              <MenuItem @label="Share with" as |MenuItem|>
                <MenuItem @label="Team" />
              </MenuItem>
            </MenuButton>
          </FeatureFlags>
        </template>,
      );

      assert.dom('[data-test-portal]', container).hasText('true');

      await click('.cds--menu-button__trigger');

      // The submenu renders inside the menu, in the container.
      assert
        .dom('.cds--menu .cds--menu', container)
        .hasClass('cds--menu--border');
    } finally {
      container.remove();
    }
  });

  test('reaches the toasts of a ToastNotificationList in it, in an open Modal too', async function (assert) {
    const notifications = this.owner.lookup('service:carbon.notifications');
    const open = tracked(false);
    const Content = <template>
      <Flag @name="enable-v12-release" data-test-flag />
    </template>;
    const flags = () =>
      findAll('[data-test-flag]').map((flag) => flag.textContent);

    await render(
      <template>
        <FeatureFlags @enableV12Release={{true}}>
          <ToastNotificationList />
        </FeatureFlags>
        <Modal @open={{open.value}} @modalHeading="Edit" />
      </template>,
    );

    notifications.error({ title: 'Failed', content: Content });
    await waitUntil(() => find('[data-test-flag]'));
    assert.deepEqual(flags(), ['true']);

    open.value = true;
    await settled();
    notifications.error({ title: 'Quota', content: Content });
    await waitUntil(() => findAll('dialog [data-test-flag]').length === 2);

    assert.deepEqual(
      flags(),
      ['true', 'true'],
      'a toast rendered in the modal',
    );
  });

  test("reaches a fluid ButtonSet's buttons, which the set moves", async function (assert) {
    await render(
      <template>
        <div id="container">
          <ButtonSet @fluid={{true}} as |SetButton|>
            <FeatureFlags @enableV12Release={{true}}>
              <SetButton @kind="ghost"><Flag
                  @name="enable-v12-release"
                  data-test-inside
                /></SetButton>
            </FeatureFlags>
            <SetButton><Flag
                @name="enable-v12-release"
                data-test-outside
              /></SetButton>
          </ButtonSet>
        </div>
      </template>,
    );
    (find('#container') as HTMLElement).style.inlineSize = '1000px';
    await waitForAnimationFrame();
    await settled();

    assert.dom('.cds--btn-set__fluid-inner [data-test-inside]').hasText('true');
    assert.dom('[data-test-outside]').hasText('false');
  });

  test("components read the flags of the FeatureFlags they're in", async function (assert) {
    await render(
      <template>
        <FeatureFlags @enableV12Release={{true}}>
          <ProgressBar @label="Inside" @value={{50}} data-test-inside />
        </FeatureFlags>
        <ProgressBar @label="Outside" @value={{50}} data-test-outside />
      </template>,
    );

    const bar = (selector: string) =>
      document.querySelector<HTMLElement>(
        `${selector} .cds--progress-bar__bar`,
      )!;

    assert.strictEqual(bar('[data-test-inside]').style.inlineSize, '50%');
    assert.strictEqual(bar('[data-test-outside]').style.inlineSize, '');
    assert.strictEqual(
      bar('[data-test-outside]').style.transform,
      'scaleX(0.5)',
    );
  });

  test("in an app without the service, they're Carbon React's", function (assert) {
    const component = {};

    setOwner(component, { lookup: () => undefined } as unknown as Owner);

    const flags = new ScopedFeatureFlags(component);

    assert.true(flags.enabled('enable-css-grid'));
    assert.false(flags.enabled('enable-v12-release'));
  });
});
