import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { find, render, settled } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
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
});
