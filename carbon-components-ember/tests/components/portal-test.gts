import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, find, render, settled } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { trackedObject } from '@ember/reactive/collections';
import { modifier } from 'ember-modifier';
import Modal from '#src/components/modal.gts';
import Portal from '#src/components/portal.gts';

import type { RenderingTestContext } from '@ember/test-helpers';

module('Integration | Component | Portal', (hooks) => {
  setupRenderingTest(hooks);

  test('it renders its content into a custom container', async function (this: RenderingTestContext, assert) {
    const container = document.createElement('div');

    document.body.appendChild(container);

    await render(
      <template>
        <Portal @container={{container}}>
          <span data-test-portal-content>Hello</span>
        </Portal>
      </template>,
    );

    const content = container.querySelector('[data-test-portal-content]');

    assert.dom(content).exists();
    assert.dom(content).hasText('Hello');
    assert.notOk(
      this.element.querySelector('[data-test-portal-content]'),
      'content is not rendered in place',
    );

    container.remove();
  });

  test('it keeps what is already in the container', async function (assert) {
    const container = document.createElement('div');

    container.innerHTML = '<p data-test-existing>Existing</p>';
    document.body.appendChild(container);

    await render(
      <template>
        <Portal @container={{container}}>
          <span data-test-portal-content>Hello</span>
        </Portal>
      </template>,
    );

    assert.dom('[data-test-existing]', container).hasText('Existing');
    assert.dom('[data-test-portal-content]', container).hasText('Hello');
    container.remove();
  });

  test('without @container it renders into an open Modal, and back', async function (assert) {
    const open = tracked(true);

    await render(
      <template>
        <Portal><span data-test-layer>Layer</span></Portal>
        <Modal @open={{open.value}} />
      </template>,
    );
    assert.strictEqual(
      document.querySelector('[data-test-layer]')?.parentElement,
      find('dialog'),
    );

    open.value = false;
    await settled();
    assert.strictEqual(
      document.querySelector('[data-test-layer]')?.parentElement,
      document.body,
    );
  });

  test('without @container it appends to document.body', async function (assert) {
    await render(
      <template>
        <Portal>
          <span data-test-body-portal>In body</span>
        </Portal>
      </template>,
    );

    const content = document.querySelector('[data-test-body-portal]');

    assert.strictEqual(content?.parentElement, document.body);
    assert.ok(
      document.getElementById('qunit-fixture'),
      'the rest of the page is left in place',
    );
  });

  test("without @container it renders into the carbon.layers service's root", async function (this: RenderingTestContext, assert) {
    const root = document.querySelector('#ember-testing');

    this.owner.lookup('service:carbon.layers').root = root;

    await render(
      <template>
        <Portal><span data-test-root-portal>In root</span></Portal>
      </template>,
    );

    assert.strictEqual(
      document.querySelector('[data-test-root-portal]')?.parentElement,
      root,
    );
  });

  test('a Modal in its block opens once, where it is, as with createPortal in React', async function (assert) {
    let inserts = 0;
    const count = modifier(() => {
      inserts++;
    });
    const open = tracked(false);

    await render(
      <template>
        <Portal>
          <Modal @open={{open.value}} @modalHeading="Portaled">
            <span {{count}}>body</span>
          </Modal>
          <span data-test-layer>Layer</span>
        </Portal>
      </template>,
    );
    open.value = true;
    await settled();

    const dialog = document.querySelector<HTMLDialogElement>('dialog')!;

    assert.true(dialog.matches(':modal'), 'the modal is open');
    assert.strictEqual(inserts, 1, 'and rendered once');
    assert.strictEqual(dialog.parentElement, document.body);
    assert.strictEqual(
      this.owner.lookup('service:carbon.layers').target,
      dialog,
      'other layers render into it',
    );

    open.value = false;
    await settled();
    assert.false(dialog.open);
    assert.strictEqual(inserts, 1);
  });

  test('a Modal in a Portal that renders later in its block opens once too', async function (assert) {
    let inserts = 0;
    const count = modifier(() => {
      inserts++;
    });
    const state = trackedObject({ inner: false, open: false });

    await render(
      <template>
        <Portal>
          <span {{count}}>outer</span>
          {{#if state.inner}}
            <Portal>
              <Modal @open={{state.open}} @modalHeading="Portaled" />
            </Portal>
          {{/if}}
        </Portal>
      </template>,
    );
    state.inner = true;
    await settled();
    state.open = true;
    await settled();

    const dialog = document.querySelector<HTMLDialogElement>('dialog')!;

    assert.true(dialog.matches(':modal'));
    assert.strictEqual(dialog.parentElement, document.body);
    assert.strictEqual(inserts, 1);
  });

  test('a Modal opened after the one in its block stays on top of it', async function (assert) {
    let inserts = 0;
    const count = modifier(() => {
      inserts++;
    });
    const confirming = tracked(false);
    const confirm = () => (confirming.value = true);

    await render(
      <template>
        <Portal>
          <Modal @open={{true}} @modalHeading="Portaled">
            <button type="button" id="delete" {{on "click" confirm}} {{count}}>
              Delete
            </button>
          </Modal>
        </Portal>
        <Modal @open={{confirming.value}} @modalHeading="Confirm" />
      </template>,
    );
    await click(document.querySelector('#delete')!);

    const [confirmation, portaled] = ['Confirm', 'Portaled'].map((heading) =>
      [...document.querySelectorAll('dialog')].find((dialog) =>
        dialog.textContent?.includes(heading),
      ),
    );

    assert.false(portaled!.contains(confirmation!));
    assert.false(confirmation!.contains(portaled!));
    assert.true(confirmation!.matches(':modal'));
    assert.strictEqual(inserts, 1, 'the portaled modal is not rendered again');
  });
});
