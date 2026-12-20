import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, settled } from '@ember/test-helpers';
import { trackedArray, trackedObject } from '@ember/reactive/collections';
import { tracked } from '@glimmer/tracking';
import Layer from '#src/components/layer.gts';
import ComposedModal from '#src/components/composed-modal.gts';
import Modal from '#src/components/modal.gts';
import Portal from '#src/components/portal.gts';
import Theme from '#src/components/theme.gts';

module('Integration | Component | Layer', (hooks) => {
  setupRenderingTest(hooks);

  test('renders as layer-two by default (one level of implicit nesting)', async function (assert) {
    await render(
      <template>
        <Layer>
          <span>Content</span>
        </Layer>
      </template>,
    );

    assert.dom('div').hasClass('cds--layer-two');
  });

  test('@level overrides the rendered level', async function (assert) {
    await render(
      <template>
        <Layer @level={{0}}>
          <span>Content</span>
        </Layer>
      </template>,
    );

    assert.dom('div').hasClass('cds--layer-one');
  });

  test('yields a Layer bound to the next level for correct nesting', async function (assert) {
    await render(
      <template>
        <Layer data-test-outer as |L|>
          <L data-test-inner>
            <span>Content</span>
          </L>
        </Layer>
      </template>,
    );

    assert.dom('[data-test-outer]').hasClass('cds--layer-two');
    assert.dom('[data-test-inner]').hasClass('cds--layer-three');
  });

  test('a Layer inside another is one level up, as in Carbon React', async function (assert) {
    await render(
      <template>
        <Layer data-test-outer>
          <div>
            <Layer data-test-inner>
              <section><Layer data-test-deep /></section>
            </Layer>
          </div>
        </Layer>
      </template>,
    );

    assert.dom('[data-test-outer]').hasClass('cds--layer-two');
    assert.dom('[data-test-inner]').hasClass('cds--layer-three');
    assert.dom('[data-test-deep]').hasClass('cds--layer-three');
  });

  test('a Layer after another is at the same level', async function (assert) {
    await render(
      <template>
        <Layer data-test-first>
          <Layer data-test-a />
          <Layer data-test-b />
        </Layer>
        <Layer data-test-second />
      </template>,
    );

    assert.dom('[data-test-first]').hasClass('cds--layer-two');
    assert.dom('[data-test-a]').hasClass('cds--layer-three');
    assert.dom('[data-test-b]').hasClass('cds--layer-three');
    assert.dom('[data-test-second]').hasClass('cds--layer-two');
  });

  test('@level sets the level of the Layers inside', async function (assert) {
    const state = trackedObject<{ level: 0 | 1 }>({ level: 0 });

    await render(
      <template>
        <Layer @level={{state.level}}>
          <Layer data-test-inner />
        </Layer>
      </template>,
    );

    assert.dom('[data-test-inner]').hasClass('cds--layer-two');

    state.level = 1;
    await settled();

    assert.dom('[data-test-inner]').hasClass('cds--layer-three');
  });

  test('a Layer rendered later inside another is one level up', async function (assert) {
    const state = trackedObject({ shown: false });
    const items = trackedArray<string>([]);

    await render(
      <template>
        <Layer>
          {{#if state.shown}}<Layer data-test-shown />{{/if}}
          {{#each items as |item|}}<Layer data-test-item={{item}} />{{/each}}
        </Layer>
      </template>,
    );

    state.shown = true;
    items.push('a', 'b');
    await settled();

    assert.dom('[data-test-shown]').hasClass('cds--layer-three');
    assert.dom('[data-test-item="a"]').hasClass('cds--layer-three');
    assert.dom('[data-test-item="b"]').hasClass('cds--layer-three');
  });

  test('Theme starts the Layers inside again from the page level', async function (assert) {
    await render(
      <template>
        <Layer>
          <Layer>
            <Theme @theme="g10"><Layer data-test-inner /></Theme>
          </Layer>
        </Layer>
      </template>,
    );

    assert.dom('[data-test-inner]').hasClass('cds--layer-two');
  });

  test('a Layer in a Portal is one level up from the Layer around the Portal', async function (assert) {
    const open = tracked(true);

    await render(
      <template>
        <Layer>
          <Portal><Layer data-test-inner /></Portal>
        </Layer>
        <Modal @open={{open.value}} />
      </template>,
    );

    assert.dom('dialog [data-test-inner]').hasClass('cds--layer-three');

    // Out of the modal, it renders again.
    open.value = false;
    await settled();

    assert.dom('dialog [data-test-inner]').doesNotExist();
    assert.dom('[data-test-inner]', document.body).hasClass('cds--layer-three');
  });

  test("a Layer after a Portal's content isn't in the Layer around that Portal", async function (assert) {
    const container = document.createElement('div');

    document.body.append(container);

    try {
      await render(
        <template>
          <Portal @container={{container}}>
            <Layer data-test-a>
              <Portal @container={{container}}><span /></Portal>
            </Layer>
            <Layer data-test-b />
          </Portal>
        </template>,
      );

      assert.dom('[data-test-a]', container).hasClass('cds--layer-two');
      assert.dom('[data-test-b]', container).hasClass('cds--layer-two');
    } finally {
      container.remove();
    }
  });

  test('nesting past three levels clamps at layer-three', async function (assert) {
    await render(
      <template>
        <Layer as |L1|>
          <L1 as |L2|>
            <L2 data-test-deep as |L3|>
              <L3 data-test-deepest>
                <span>Content</span>
              </L3>
            </L2>
          </L1>
        </Layer>
      </template>,
    );

    assert.dom('[data-test-deep]').hasClass('cds--layer-three');
    assert.dom('[data-test-deepest]').hasClass('cds--layer-three');
  });

  test('@withBackground applies the background modifier class', async function (assert) {
    await render(
      <template>
        <Layer @withBackground={{true}}>
          <span>Content</span>
        </Layer>
      </template>,
    );

    assert.dom('div').hasClass('cds--layer__with-background');
  });

  test('@as renders a custom element type', async function (assert) {
    await render(
      <template>
        <Layer @as="section">
          <span>Content</span>
        </Layer>
      </template>,
    );

    assert.dom('div').doesNotExist();
    assert.dom('section').hasClass('cds--layer-two');
  });

  test('passes through html attributes', async function (assert) {
    await render(
      <template>
        <Layer id="my-layer" class="custom-class">
          <span>Content</span>
        </Layer>
      </template>,
    );

    assert.dom('#my-layer').exists();
    assert.dom('div').hasClass('custom-class');
    assert.dom('div').hasClass('cds--layer-two');
  });
  test('a Layer in a Modal is the second layer, and in its body the third, as in Carbon React', async function (assert) {
    await render(
      <template>
        <Modal @open={{true}} @modalHeading="Edit">
          <Layer data-test-modal-body />
        </Modal>
        <ComposedModal @open={{true}} as |ModalHeader ModalBody|>
          <ModalHeader @title="Edit" />
          <Layer data-test-composed />
          <ModalBody><Layer data-test-composed-body /></ModalBody>
        </ComposedModal>
      </template>,
    );

    assert.dom('[data-test-modal-body]').hasClass('cds--layer-three');
    assert.dom('[data-test-composed]').hasClass('cds--layer-two');
    assert.dom('[data-test-composed-body]').hasClass('cds--layer-three');
  });

  test("ModalBody's @level sets its level and the level of the Layers inside", async function (assert) {
    await render(
      <template>
        <ComposedModal @open={{true}} as |ModalHeader ModalBody|>
          <ModalHeader @title="Edit" />
          <ModalBody @level={{0}} data-test-body>
            <Layer data-test-inside />
          </ModalBody>
        </ComposedModal>
      </template>,
    );

    assert.dom('[data-test-body]').hasClass('cds--layer-one');
    assert.dom('[data-test-body]').doesNotHaveClass('cds--layer-two');
    assert.dom('[data-test-inside]').hasClass('cds--layer-two');
  });
});
