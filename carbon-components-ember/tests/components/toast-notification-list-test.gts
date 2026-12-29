import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  blur,
  click,
  find,
  findAll,
  focus,
  render,
  settled,
  waitUntil,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { timeout } from 'ember-concurrency';
import Modal from '#src/components/modal.gts';
import ToastNotificationList from '#src/components/notification/toast-notification-list.gts';

module('Unit | Service | notifications', (hooks) => {
  setupRenderingTest(hooks);

  test('adds toasts newest first and removes them', function (assert) {
    const service = this.owner.lookup('service:carbon.notifications');

    const saved = service.success({ title: 'Saved' });
    const failed = service.error({ title: 'Failed' });

    assert.deepEqual(
      service.toasts.map((toast) => toast.title),
      ['Failed', 'Saved'],
    );
    assert.strictEqual(saved.kind, 'success');

    service.remove(failed);
    assert.deepEqual(service.toasts, [saved]);
    service.clear();
    assert.deepEqual(service.toasts, []);
  });

  test('only info and success toasts time out by default', function (assert) {
    const service = this.owner.lookup('service:carbon.notifications');

    assert.strictEqual(service.info({}).timeout, 5000);
    assert.strictEqual(service.add({ kind: 'info-square' }).timeout, 5000);
    assert.strictEqual(service.success({}).timeout, 5000);
    assert.strictEqual(service.warning({}).timeout, 0);
    assert.strictEqual(service.add({ kind: 'warning-alt' }).timeout, 0);
    assert.strictEqual(service.error({}).timeout, 0);
    assert.strictEqual(service.add({}).timeout, 0, 'kind defaults to error');
    assert.strictEqual(
      service.success({ actionButtonLabel: 'Undo' }).timeout,
      0,
      'toasts with an action stay',
    );
    assert.strictEqual(service.error({ timeout: 3000 }).timeout, 3000);
    assert.strictEqual(service.success({ timeout: 0 }).timeout, 0);
  });
});

// Whether script's focus matches :focus-visible depends on what the browser
// was last used with, and a test can't really click.
const focusVisible = (visible: boolean) => (element: Element) =>
  Object.defineProperty(element, 'matches', { value: () => visible });
const focusByKey = focusVisible(true);
const focusByClick = focusVisible(false);

module('Integration | Component | ToastNotificationList', (hooks) => {
  setupRenderingTest(hooks);

  test("renders the service's toasts and removes closed ones", async function (assert) {
    const service = this.owner.lookup('service:carbon.notifications');

    await render(<template><ToastNotificationList /></template>);
    assert
      .dom('.cds--ember-toast-notification-list')
      .hasAttribute('aria-live', 'polite', 'the list announces its toasts');

    service.error({
      title: 'Upload failed',
      onClose: () => assert.step('onClose'),
    });
    service.warning({ title: 'Quota', role: 'alert' });
    await waitUntil(() => findAll('.cds--toast-notification').length === 2);

    const [quota, upload] = findAll('.cds--toast-notification');

    assert
      .dom(quota)
      .hasAttribute('role', 'alert')
      .hasAttribute('aria-live', 'off', "it's read once, as an alert");
    assert.dom('.cds--toast-notification__title', quota).hasText('Quota');
    assert
      .dom(upload)
      .doesNotHaveAttribute('role')
      .doesNotHaveAttribute('aria-live');
    assert
      .dom('.cds--toast-notification__title', upload)
      .hasText('Upload failed');

    await click(upload!.querySelector('button')!);
    assert.verifySteps(['onClose']);
    assert.deepEqual(
      service.toasts.map((toast) => toast.title),
      ['Quota'],
    );
    assert.dom('.cds--toast-notification').exists({ count: 1 });
  });

  test("puts a toast's attributes on its element, and renders its content in it", async function (assert) {
    const service = this.owner.lookup('service:carbon.notifications');
    const Content = <template>
      <strong>3 files</strong> saved
    </template>;

    await render(<template><ToastNotificationList /></template>);

    service.success({
      title: 'Changes saved',
      timeout: 0,
      role: 'status',
      attributes: {
        id: 'saved',
        'data-test-toast': 'saved',
        class: 'my-toast',
        role: 'alert',
      },
      content: Content,
    });
    await waitUntil(() => find('.cds--toast-notification'));

    assert
      .dom('#saved')
      .hasClass('cds--toast-notification', 'its own classes stay')
      .hasClass('my-toast')
      .hasAttribute('data-test-toast', 'saved')
      .doesNotHaveAttribute(
        'role',
        "the list announces it, whatever it's given",
      );
    assert
      .dom('#saved .cds--toast-notification__details strong')
      .hasText('3 files');
  });

  test('a toast with an action takes attributes and content too', async function (assert) {
    const service = this.owner.lookup('service:carbon.notifications');
    const Content = <template>
      <a href="/trash">Open the trash</a>
    </template>;

    await render(<template><ToastNotificationList /></template>);

    service.info({
      title: 'Project deleted',
      actionButtonLabel: 'Undo',
      attributes: { id: 'deleted' },
      content: Content,
    });
    await waitUntil(() => find('.cds--actionable-notification'));

    assert.dom('#deleted').hasClass('cds--actionable-notification');
    assert.dom('#deleted a').hasText('Open the trash');
  });

  test('keeps a toast whose onClose returns false', async function (assert) {
    const service = this.owner.lookup('service:carbon.notifications');

    await render(<template><ToastNotificationList /></template>);
    service.error({ title: 'Failed', onClose: () => false });
    await waitUntil(() => find('.cds--toast-notification'));

    await click('.cds--toast-notification button');
    assert.dom('.cds--toast-notification').exists();
    assert.strictEqual(service.toasts.length, 1);
  });

  test('removes a toast once it times out', async function (assert) {
    const service = this.owner.lookup('service:carbon.notifications');

    await render(<template><ToastNotificationList /></template>);
    service.success({ title: 'Saved', timeout: 20 });

    await waitUntil(() => service.toasts.length === 0);
    assert.dom('.cds--toast-notification').doesNotExist();
  });

  test('moves into an open Modal, so its toasts can be used over it', async function (assert) {
    const service = this.owner.lookup('service:carbon.notifications');
    const open = tracked(false);

    await render(
      <template>
        <ToastNotificationList class="app-toasts" />
        <Modal @open={{open.value}} @modalHeading="Edit" />
      </template>,
    );
    const home = find('.cds--ember-toast-notification-list__home');

    service.error({ title: 'Failed' });
    await waitUntil(() => find('.cds--toast-notification'));
    const toast = find('.cds--toast-notification');

    open.value = true;
    await settled();
    const dialog = find('dialog');

    assert.strictEqual(
      find('.app-toasts')?.parentElement,
      dialog,
      'the list is in the modal',
    );
    assert.strictEqual(
      find('.cds--toast-notification'),
      toast,
      'its toasts are not rendered again',
    );
    // Nothing outside an open modal dialog can take focus.
    const close = toast!.querySelector('button')!;

    close.focus();
    assert.dom(close).isFocused();

    service.warning({ title: 'Quota' });
    await waitUntil(() => findAll('.cds--toast-notification').length === 2);
    assert.dom('.cds--toast-notification', dialog).exists({ count: 2 });

    open.value = false;
    await settled();
    assert.strictEqual(find('.app-toasts')?.parentElement, home, 'and back');
  });

  test('goes back when an open Modal goes away', async function (assert) {
    const service = this.owner.lookup('service:carbon.notifications');
    const shown = tracked(true);

    await render(
      <template>
        <ToastNotificationList class="app-toasts" />
        {{#if shown.value}}
          <Modal @open={{true}} @modalHeading="Edit" />
        {{/if}}
      </template>,
    );
    service.error({ title: 'Failed' });
    await waitUntil(() => find('dialog .cds--toast-notification'));

    shown.value = false;
    await settled();
    assert.strictEqual(
      find('.app-toasts')?.parentElement,
      find('.cds--ember-toast-notification-list__home'),
    );
    assert.dom('.cds--toast-notification').exists();
  });

  // VoiceOver says nothing of a toast added as focus moves.
  test('a toast waits until focus has gone back from what raised it', async function (assert) {
    const service = this.owner.lookup('service:carbon.notifications');
    const open = tracked(true);

    await render(
      <template>
        <Modal @open={{open.value}} @modalHeading="Edit" />
        <ToastNotificationList />
      </template>,
    );
    const list = find('.cds--ember-toast-notification-list')!;
    const home = find('.cds--ember-toast-notification-list__home');
    const titles = () =>
      [...list.children].map(
        (toast) =>
          toast.querySelector('[class$="notification__title"]')?.textContent,
      );
    const undo = { title: 'Deleted', actionButtonLabel: 'Undo' };

    service.success({ title: 'Saved' });
    service.info(undo);
    service.info({ ...undo, title: 'Archived', role: 'status' });
    open.value = false;
    await waitUntil(() => list.parentElement === home);
    assert.deepEqual(titles(), ['Deleted'], 'only one that takes focus is in');

    service.success({ title: 'Sent' });
    await settled();
    assert.deepEqual(
      titles(),
      ['Sent', 'Archived', 'Deleted', 'Saved'],
      'newest first, whichever came first',
    );
  });

  test('a toast removed while it waits is never shown', async function (assert) {
    const service = this.owner.lookup('service:carbon.notifications');

    await render(<template><ToastNotificationList /></template>);
    const saved = service.success({ title: 'Saved' });

    await timeout(20);
    service.remove(saved);
    await settled();
    assert.dom('.cds--toast-notification').doesNotExist();
  });

  test('a toast with an action is an ActionableNotification', async function (assert) {
    const service = this.owner.lookup('service:carbon.notifications');

    await render(<template><ToastNotificationList /></template>);
    const toast = service.info({
      title: 'Project deleted',
      actionButtonLabel: 'Undo',
      onActionButtonClick: () => service.remove(toast),
    });

    await waitUntil(() => find('.cds--actionable-notification'));

    assert
      .dom('.cds--actionable-notification')
      .hasClass('cds--actionable-notification--toast')
      .hasAttribute('role', 'alertdialog')
      .hasAttribute('aria-live', 'off', "it's read once, as it takes focus");
    await click('.cds--actionable-notification__action-button');
    assert.dom('.cds--actionable-notification').doesNotExist();
  });

  test('focus moves to the next toast when the one with it closes, and back after the last', async function (assert) {
    const service = this.owner.lookup('service:carbon.notifications');

    await render(
      <template>
        <button type="button" data-test-page>Save</button>
        <ToastNotificationList />
      </template>,
    );

    const closeButton = (title: string) =>
      findAll('.cds--toast-notification')
        .find((toast) => toast.textContent.includes(title))!
        .querySelector('button')!;

    for (const title of ['Oldest', 'Middle', 'Newest']) {
      service.error({ title });
    }

    await settled();
    findAll('.cds--toast-notification button').forEach(focusByKey);
    await focus('[data-test-page]');
    await focus(closeButton('Middle'));
    await click(closeButton('Middle'));
    assert.dom(closeButton('Oldest')).isFocused('the one below it');

    await click(closeButton('Oldest'));
    assert.dom(closeButton('Newest')).isFocused('else the one above it');

    await click(closeButton('Newest'));
    assert.dom('[data-test-page]').isFocused('else where it was before');
  });

  test("a click's focus goes back rather than to the next toast, whose countdown it would stop", async function (assert) {
    const service = this.owner.lookup('service:carbon.notifications');

    await render(
      <template>
        <button type="button" data-test-page>Save</button>
        <ToastNotificationList />
      </template>,
    );
    service.success({ title: 'Older' });
    service.success({ title: 'Newer' });
    await settled();

    const close = find('.cds--toast-notification button')!;

    focusByClick(close);
    await focus('[data-test-page]');
    await click(close);

    assert.dom('.cds--toast-notification').exists({ count: 1 });
    assert.dom('[data-test-page]').isFocused();
  });

  test('focus goes back from a toast that took it, whatever else the list shows', async function (assert) {
    const service = this.owner.lookup('service:carbon.notifications');

    await render(
      <template>
        <button type="button" data-test-page>Delete</button>
        <ToastNotificationList />
      </template>,
    );
    service.error({ title: 'Failed' });
    await focus('[data-test-page]');

    const first = service.info({ title: 'First', actionButtonLabel: 'Undo' });
    const action = '.cds--actionable-notification__action-button';

    await settled();
    assert.dom(action).isFocused('it takes focus');

    const second = service.info({ title: 'Second', actionButtonLabel: 'Undo' });

    await settled();
    service.remove(second);
    await settled();
    assert.dom(action).isFocused('one still waiting for an answer has it next');

    service.remove(first);
    await settled();
    assert.dom('[data-test-page]').isFocused();
  });

  test('focus goes to another toast when where it was is gone', async function (assert) {
    const service = this.owner.lookup('service:carbon.notifications');
    const shown = tracked(true);

    await render(
      <template>
        {{#if shown.value}}
          <button type="button" data-test-page>Delete</button>
        {{/if}}
        <ToastNotificationList />
      </template>,
    );
    service.error({ title: 'Failed' });
    await focus('[data-test-page]');
    const undo = service.info({ title: 'Deleted', actionButtonLabel: 'Undo' });

    await settled();
    focusByKey(find('.cds--actionable-notification__action-button')!);
    await focus('[data-test-page]');
    await focus('.cds--actionable-notification__action-button');
    shown.value = false;
    await settled();
    service.remove(undo);
    await settled();

    assert.dom('.cds--toast-notification button').isFocused();
  });

  test('a toast with an action, shown as a Modal closes, has focus and gives it back to what opened the Modal', async function (assert) {
    const service = this.owner.lookup('service:carbon.notifications');
    const open = tracked(false);

    await render(
      <template>
        <button type="button" data-test-page>Delete</button>
        <Modal @open={{open.value}} @modalHeading="Delete it?" />
        <ToastNotificationList />
      </template>,
    );
    await focus('[data-test-page]');
    open.value = true;
    await settled();
    assert.true(find('dialog')!.contains(document.activeElement));

    open.value = false;

    const undo = service.info({ title: 'Deleted', actionButtonLabel: 'Undo' });

    await settled();
    assert.dom('.cds--actionable-notification__action-button').isFocused();

    service.remove(undo);
    await settled();
    assert.dom('[data-test-page]').isFocused();
  });

  test('a toast with an action, shown as a render removes a Modal, has focus', async function (assert) {
    const service = this.owner.lookup('service:carbon.notifications');
    const shown = tracked(true);

    await render(
      <template>
        {{#if shown.value}}
          <Modal @open={{true}} @modalHeading="Delete it?" />
        {{/if}}
        <ToastNotificationList />
      </template>,
    );
    service.error({ title: 'Failed' });
    await waitUntil(() => find('dialog .cds--toast-notification'));

    shown.value = false;
    service.info({ title: 'Deleted', actionButtonLabel: 'Undo' });
    await settled();

    assert.dom('.cds--actionable-notification__action-button').isFocused();
  });

  test('a toast that had focus keeps it when its Modal closes with nothing to give it back to', async function (assert) {
    const service = this.owner.lookup('service:carbon.notifications');
    const open = tracked(true);

    await render(
      <template>
        <Modal @open={{open.value}} @modalHeading="Edit" />
        <ToastNotificationList />
      </template>,
    );
    service.error({
      title: 'Failed',
      content: <template>
        <button type="button">Details</button>
      </template>,
    });
    await waitUntil(() => find('dialog .cds--toast-notification'));
    await focus('.cds--toast-notification__close-button');
    open.value = false;
    await settled();

    assert.dom('dialog').doesNotHaveAttribute('open');
    assert.dom('.cds--toast-notification__close-button').isFocused();
  });

  test('a toast that had focus keeps it when its Modal closes over another', async function (assert) {
    const service = this.owner.lookup('service:carbon.notifications');
    const open = tracked(false);

    await render(
      <template>
        <Modal @open={{true}} @modalHeading="Edit" data-test-outer />
        <Modal @open={{open.value}} @modalHeading="Discard?" />
        <ToastNotificationList />
      </template>,
    );
    (document.activeElement as HTMLElement).blur();
    open.value = true;
    await settled();
    service.error({ title: 'Failed' });
    await settled();
    await focus('.cds--toast-notification button');
    open.value = false;
    await settled();

    assert.dom('[data-test-outer] .cds--toast-notification button').isFocused();
  });

  test('a toast that had focus as its Modal closed takes none later', async function (assert) {
    const service = this.owner.lookup('service:carbon.notifications');
    const open = tracked(false);

    await render(
      <template>
        <button type="button" data-test-page>Edit</button>
        <Modal @open={{open.value}} @modalHeading="Edit" />
        <ToastNotificationList />
      </template>,
    );
    await focus('[data-test-page]');
    open.value = true;
    await settled();
    service.error({ title: 'Older' });
    const newer = service.error({ title: 'Newer' });

    await waitUntil(() => find('dialog .cds--toast-notification'));
    findAll('.cds--toast-notification button').forEach(focusByKey);
    await focus('.cds--toast-notification button');
    open.value = false;
    await settled();
    assert.dom('[data-test-page]').isFocused();

    await blur('[data-test-page]');
    service.remove(newer);
    await settled();

    assert.strictEqual(document.activeElement, document.body);
  });

  test('a toast that lost focus takes it from nowhere when it goes', async function (assert) {
    const service = this.owner.lookup('service:carbon.notifications');

    await render(
      <template>
        <button type="button" data-test-page>Save</button>
        <ToastNotificationList />
      </template>,
    );

    const failed = service.error({ title: 'Failed' });

    await settled();
    await focus('[data-test-page]');
    await focus('.cds--toast-notification button');
    await blur('.cds--toast-notification button');
    service.remove(failed);
    await settled();

    assert.strictEqual(document.activeElement, document.body);
  });

  test('it stays put when the open Modal is in one of its toasts', async function (assert) {
    const content = <template><Modal @open={{true}} /></template>;

    await render(<template><ToastNotificationList /></template>);
    this.owner
      .lookup('service:carbon.notifications')
      .add({ title: 'Saved', content });
    await settled();

    assert.true(find('dialog')!.matches(':modal'));
    assert.true(
      find('.cds--ember-toast-notification-list')!.contains(find('dialog')),
    );
  });

  test('in an open Modal, it stays put when one of its toasts opens a Modal', async function (assert) {
    const open = tracked(false);
    const content = <template>
      <Modal @open={{open.value}} data-test-confirm />
    </template>;

    await render(
      <template>
        <ToastNotificationList />
        <Modal @open={{true}} data-test-page-modal />
      </template>,
    );
    this.owner
      .lookup('service:carbon.notifications')
      .add({ title: 'Saved', content });
    await settled();

    open.value = true;
    await settled();
    assert.true(find('[data-test-confirm]')!.matches(':modal'));
    assert.true(
      find('[data-test-page-modal]')!.contains(find('[data-test-confirm]')),
    );

    open.value = false;
    await settled();
    assert
      .dom('[data-test-page-modal] > .cds--ember-toast-notification-list')
      .exists();
  });

  test("a toast's Modal keeps the focus when the list goes back from a Modal that closes", async function (assert) {
    const open = tracked(true);
    const content = <template>
      <Modal @open={{true}} data-test-confirm>
        <input aria-label="Name" data-test-name />
      </Modal>
    </template>;

    await render(
      <template>
        <ToastNotificationList />
        <Modal @open={{open.value}} data-test-page-modal />
      </template>,
    );
    this.owner
      .lookup('service:carbon.notifications')
      .add({ title: 'Saved', content });
    await settled();
    await focus('[data-test-name]');

    open.value = false;
    await settled();
    assert.dom('[data-test-page-modal] [data-test-confirm]').doesNotExist();
    assert.true(find('[data-test-confirm]')!.matches(':modal'));
    assert.dom('[data-test-name]').isFocused();
  });
});
