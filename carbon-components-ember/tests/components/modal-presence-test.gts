import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  click,
  find,
  findAll,
  focus,
  render,
  rerender,
  settled,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { trackedObject } from '@ember/reactive/collections';
import ComposedModal from '#src/components/composed-modal.gts';
import ComposedModalPresence from '#src/components/composed-modal-presence.gts';
import FeatureFlags from '#src/components/feature-flags.gts';
import Modal from '#src/components/modal.gts';
import ModalPresence from '#src/components/modal-presence.gts';
import Portal from '#src/components/portal.gts';

const DIALOG = 'dialog.cds--modal';

const dialog = () => find(DIALOG) as HTMLDialogElement;

// As a second Escape or a form with `method="dialog"` does. Its `close` event
// comes in a task of its own, which `settled()` doesn't wait for.
const closeFromBrowser = () => {
  const closed = new Promise((resolve) =>
    dialog().addEventListener('close', resolve, { once: true }),
  );

  dialog().close();

  return closed;
};

// Steps "open" each time the modal is opened.
const stepOnOpen = (assert: Assert) => {
  const element = dialog();
  const showModal = element.showModal.bind(element);

  element.showModal = () => {
    assert.step('open');
    showModal();
  };
};

module('Integration | Component | ModalPresence', function (hooks) {
  setupRenderingTest(hooks);

  test('renders its modal only while open, and through its exit animation', async function (assert) {
    const open = tracked(false);

    await render(
      <template>
        <ModalPresence @open={{open.value}}>
          <Modal @modalHeading="Add a custom domain" @passiveModal={{true}} />
        </ModalPresence>
      </template>,
    );

    assert.dom(DIALOG).doesNotExist('closed, it renders nothing');

    open.value = true;
    await settled();

    assert.true(dialog().open);
    assert
      .dom(DIALOG)
      .hasClass('is-visible')
      .hasClass('cds--modal--enable-presence')
      .doesNotHaveAttribute('data-exiting');

    open.value = false;
    await rerender();

    assert.true(dialog().open, 'it stays open as it leaves');
    assert.dom(DIALOG).hasAttribute('data-exiting', 'true');
    assert.true(
      dialog()
        .getAnimations({ subtree: true })
        .some(
          (animation) =>
            animation instanceof CSSAnimation &&
            animation.animationName === 'cds--presence-modal__exit',
        ),
      'it plays the exit animation',
    );

    await settled();

    assert.dom(DIALOG).doesNotExist('it goes once the animation ends');
  });

  test('focus goes back to where it was once the modal goes', async function (assert) {
    const open = tracked(false);

    await render(
      <template>
        <button type="button">Launch modal</button>
        <ModalPresence @open={{open.value}}>
          <Modal @modalHeading="Add a custom domain" @passiveModal={{true}} />
        </ModalPresence>
      </template>,
    );

    await focus('button');
    open.value = true;
    await settled();

    assert.dom('.cds--modal-close').isFocused();

    open.value = false;
    await settled();

    assert.dom(DIALOG).doesNotExist();
    assert.dom('button').isFocused();
  });

  test('opening it again as it leaves keeps it', async function (assert) {
    const open = tracked(true);

    await render(
      <template>
        <ModalPresence @open={{open.value}}>
          <Modal @modalHeading="Add a custom domain" @passiveModal={{true}} />
        </ModalPresence>
      </template>,
    );

    open.value = false;
    await rerender();

    assert.dom(DIALOG).hasAttribute('data-exiting');

    open.value = true;
    await settled();

    assert.true(dialog().open);
    assert.dom(DIALOG).doesNotHaveAttribute('data-exiting');

    open.value = false;
    await settled();

    assert.dom(DIALOG).doesNotExist('the next close plays its exit');
  });

  test('Escape asks to close, and the modal leaves when @open does', async function (assert) {
    const open = tracked(true);
    const close = () => (open.value = false);

    await render(
      <template>
        <ModalPresence @open={{open.value}}>
          <Modal
            @modalHeading="Add a custom domain"
            @passiveModal={{true}}
            @onRequestClose={{close}}
          />
        </ModalPresence>
      </template>,
    );

    // What the browser fires on Escape: no synthetic keydown triggers it.
    dialog().dispatchEvent(new Event('cancel', { cancelable: true }));
    await rerender();

    assert.dom(DIALOG).hasAttribute('data-exiting', 'true');

    await settled();

    assert.dom(DIALOG).doesNotExist();
  });

  test('the browser closing it as it leaves does not open it again', async function (assert) {
    const open = tracked(true);
    const close = () => (open.value = false);

    await render(
      <template>
        <ModalPresence @open={{open.value}}>
          <Modal
            @modalHeading="Add a custom domain"
            @passiveModal={{true}}
            @onRequestClose={{close}}
          />
        </ModalPresence>
      </template>,
    );

    open.value = false;
    await rerender();

    assert.dom(DIALOG).hasAttribute('data-exiting');

    await closeFromBrowser();

    assert.false(dialog().open, 'it stays closed');

    await settled();

    assert.dom(DIALOG).doesNotExist();
  });

  test('removing it as it leaves ends the exit', async function (assert) {
    const open = tracked(true);
    const shown = tracked(true);

    await render(
      <template>
        {{#if shown.value}}
          <ModalPresence @open={{open.value}}>
            <Modal @modalHeading="Add a custom domain" @passiveModal={{true}} />
          </ModalPresence>
        {{/if}}
      </template>,
    );

    open.value = false;
    await rerender();

    assert.dom(DIALOG).hasAttribute('data-exiting');

    shown.value = false;
    await settled();

    assert.dom(DIALOG).doesNotExist('nothing waits on the exit');
  });

  test('removing its modal as it leaves ends the exit', async function (assert) {
    const open = tracked(true);
    const shown = tracked(true);

    await render(
      <template>
        <ModalPresence @open={{open.value}}>
          <p class="present">Present</p>
          {{#if shown.value}}
            <Modal @modalHeading="Add a custom domain" @passiveModal={{true}} />
          {{/if}}
        </ModalPresence>
      </template>,
    );

    open.value = false;
    await rerender();

    assert.dom(DIALOG).hasAttribute('data-exiting');

    shown.value = false;
    await settled();

    assert.dom('.present').doesNotExist();

    open.value = true;
    shown.value = true;
    await settled();

    assert.true(dialog().open);

    // Removed in the render that closes it, before any exit starts.
    open.value = false;
    shown.value = false;
    await settled();

    assert.dom('.present').doesNotExist('also as it closes');
  });

  test('closing it once its modal is gone ends it', async function (assert) {
    const open = tracked(true);
    const shown = tracked(false);

    await render(
      <template>
        <ModalPresence @open={{open.value}}>
          <p class="present">Present</p>
          {{#if shown.value}}
            <Modal @modalHeading="Add a custom domain" @passiveModal={{true}} />
          {{/if}}
        </ModalPresence>
      </template>,
    );

    open.value = false;
    await settled();

    assert.dom('.present').doesNotExist('with none rendered yet');

    open.value = true;
    shown.value = true;
    await settled();
    shown.value = false;
    await settled();

    assert.dom('.present').exists('it stays while open');

    open.value = false;
    await settled();

    assert.dom('.present').doesNotExist('with its modal removed while open');

    open.value = true;
    await settled();
    shown.value = true;
    await settled();
    open.value = false;
    await rerender();

    assert
      .dom(DIALOG)
      .hasAttribute(
        'data-exiting',
        'true',
        'one rendered again plays its exit',
      );
  });

  test('a second modal in it has a presence of its own', async function (assert) {
    const open = tracked(true);
    const second = tracked(false);

    await render(
      <template>
        <ModalPresence @open={{open.value}}>
          <Modal @modalHeading="First" @passiveModal={{true}} />
          <Modal
            @open={{second.value}}
            @modalHeading="Second"
            @passiveModal={{true}}
          />
        </ModalPresence>
      </template>,
    );

    assert.strictEqual(findAll(DIALOG).length, 1, 'only the first is open');

    second.value = true;
    await settled();

    const dialogs = findAll(DIALOG);

    assert.strictEqual(dialogs.length, 2);
    assert.dom(dialogs[1]).hasClass('cds--modal--enable-presence');

    second.value = false;
    await settled();

    assert.strictEqual(findAll(DIALOG).length, 1, 'the second goes alone');
  });

  test('a Modal taking the place of another in it opens', async function (assert) {
    const editing = tracked(false);

    await render(
      <template>
        <ModalPresence @open={{true}}>
          {{#if editing.value}}
            <Modal @modalHeading="Edit" />
          {{else}}
            <Modal @modalHeading="Loading" @passiveModal={{true}} />
          {{/if}}
        </ModalPresence>
      </template>,
    );
    editing.value = true;
    await settled();

    assert.dom(DIALOG).exists({ count: 1 });
    assert.dom(DIALOG).hasAria('label', 'Edit');
    assert.true(dialog().open);
  });

  test('a second modal in it keeps its own presence once the first is gone', async function (assert) {
    const first = tracked(true);
    const second = tracked(false);

    await render(
      <template>
        <ModalPresence @open={{true}}>
          {{#if first.value}}
            <Modal @modalHeading="First" @passiveModal={{true}} />
          {{/if}}
          <Modal
            @open={{second.value}}
            @modalHeading="Second"
            @passiveModal={{true}}
          />
        </ModalPresence>
      </template>,
    );

    first.value = false;
    await settled();
    assert.dom(DIALOG).doesNotExist('its @open decides');

    second.value = true;
    await settled();
    assert.dom(DIALOG).exists({ count: 1 }).hasAria('label', 'Second');
  });

  test('of two Modals taking the place of another in it, the first opens', async function (assert) {
    const editing = tracked(false);

    await render(
      <template>
        <ModalPresence @open={{true}}>
          {{#if editing.value}}
            <Modal @modalHeading="Edit" />
            <Modal @modalHeading="Confirm" />
          {{else}}
            <Modal @modalHeading="Loading" @passiveModal={{true}} />
          {{/if}}
        </ModalPresence>
      </template>,
    );
    editing.value = true;
    await settled();

    assert.dom(DIALOG).exists({ count: 1 }).hasAria('label', 'Edit');
  });

  test('changing @danger as it closes leaves focus alone', async function (assert) {
    const state = trackedObject({ open: true, danger: true });

    await render(
      <template>
        <ModalPresence @open={{state.open}}>
          <Modal
            @danger={{state.danger}}
            @primaryButtonText="Delete"
            @secondaryButtonText="Cancel"
          />
        </ModalPresence>
      </template>,
    );
    assert.dom('.cds--btn--secondary').isFocused();

    state.open = false;
    state.danger = false;
    await rerender();
    assert.dom(DIALOG).hasAttribute('data-exiting');
    assert.dom('.cds--btn--secondary').isFocused();
    await settled();
  });

  test('with the enable-presence flag, a Modal renders only while open', async function (assert) {
    const open = tracked(false);

    await render(
      <template>
        <FeatureFlags @enablePresence={{true}}>
          <Modal
            @open={{open.value}}
            @modalHeading="Add a custom domain"
            @passiveModal={{true}}
          />
        </FeatureFlags>
      </template>,
    );

    assert.dom(DIALOG).doesNotExist();

    open.value = true;
    await settled();

    assert.true(dialog().open);
    // Carbon's styles animate it only with their own `enable-presence` flag.
    assert.dom(DIALOG).doesNotHaveClass('cds--modal--enable-presence');

    open.value = false;
    await settled();

    assert.dom(DIALOG).doesNotExist();

    open.value = true;
    await settled();

    assert.true(dialog().open, 'it opens again');
  });

  test('with the enable-presence flag, a Modal opened again holds portals and asks to close', async function (assert) {
    const open = tracked(true);

    const close = () => {
      assert.step('close');
      open.value = false;
    };

    await render(
      <template>
        <FeatureFlags @enablePresence={{true}}>
          <Modal
            @open={{open.value}}
            @modalHeading="Add a custom domain"
            @passiveModal={{true}}
            @onRequestClose={{close}}
          >
            <Portal><p class="portaled">Portaled</p></Portal>
          </Modal>
        </FeatureFlags>
      </template>,
    );

    open.value = false;
    await settled();
    open.value = true;
    await settled();

    assert.dom(`${DIALOG} .portaled`).exists('a portal renders in it');

    await closeFromBrowser();
    await settled();

    assert.verifySteps(['close']);
    assert.dom(DIALOG).doesNotExist();
  });

  test('turning the enable-presence flag on once a Modal closed without it leaves it closed', async function (assert) {
    const open = tracked(true);
    const flag = tracked(false);

    await render(
      <template>
        <FeatureFlags @enablePresence={{flag.value}}>
          <Modal
            @open={{open.value}}
            @modalHeading="Add a custom domain"
            @passiveModal={{true}}
          />
        </FeatureFlags>
      </template>,
    );

    open.value = false;
    await settled();
    stepOnOpen(assert);
    flag.value = true;
    await settled();

    assert.dom(DIALOG).doesNotExist();
    assert.verifySteps([], 'it never opened');

    open.value = true;
    await settled();
    flag.value = false;
    await settled();
    open.value = false;
    await settled();
    stepOnOpen(assert);
    flag.value = true;
    await settled();

    assert.dom(DIALOG).doesNotExist();
    assert.verifySteps([], 'also once it was open with the flag');
  });
});

module('Integration | Component | ComposedModalPresence', function (hooks) {
  setupRenderingTest(hooks);

  test('renders its modal only while open, and closing itself ends it', async function (assert) {
    const open = tracked(false);

    await render(
      <template>
        <ComposedModalPresence @open={{open.value}}>
          <ComposedModal as |ModalHeader ModalBody|>
            <ModalHeader @title="Add a custom domain" />
            <ModalBody>Custom domains direct requests.</ModalBody>
          </ComposedModal>
        </ComposedModalPresence>
      </template>,
    );

    assert.dom(DIALOG).doesNotExist();

    open.value = true;
    await settled();

    assert.true(dialog().open);
    assert.dom(DIALOG).hasClass('cds--modal--enable-presence');

    await click('.cds--modal-close');

    assert.dom(DIALOG).doesNotExist('it closed itself and left');

    open.value = false;
    await settled();
    open.value = true;
    await settled();

    assert.true(dialog().open, '@open changing opens it again');
  });

  test('closing itself plays its exit', async function (assert) {
    await render(
      <template>
        <ComposedModalPresence @open={{true}}>
          <ComposedModal as |ModalHeader|>
            <ModalHeader @title="Add a custom domain" />
          </ComposedModal>
        </ComposedModalPresence>
      </template>,
    );

    // A click that doesn't wait for it to settle, which waits out the exit.
    (find('.cds--modal-close') as HTMLButtonElement).click();
    await rerender();

    assert.true(dialog().open, 'it stays open as it leaves');
    assert.dom(DIALOG).hasAttribute('data-exiting', 'true');

    await settled();

    assert.dom(DIALOG).doesNotExist();
  });

  test('a second ComposedModal in it closes itself, also once the first is gone', async function (assert) {
    const first = tracked(true);

    await render(
      <template>
        <ComposedModalPresence @open={{true}}>
          {{#if first.value}}
            <ComposedModal as |ModalHeader|>
              <ModalHeader @title="First" />
            </ComposedModal>
          {{/if}}
          <ComposedModal @open={{true}} as |ModalHeader|>
            <ModalHeader @title="Second" />
          </ComposedModal>
        </ComposedModalPresence>
      </template>,
    );

    assert.strictEqual(findAll(DIALOG).length, 2);

    first.value = false;
    await settled();

    assert.strictEqual(findAll(DIALOG).length, 1, 'the second is left');

    await click('.cds--modal-close');

    assert.dom(DIALOG).doesNotExist('the second closed itself and left');
  });

  test('a ComposedModal taking the place of another in it opens', async function (assert) {
    const editing = tracked(false);

    await render(
      <template>
        <ComposedModalPresence @open={{true}}>
          {{#if editing.value}}
            <ComposedModal as |Header|><Header @title="Edit" /></ComposedModal>
          {{else}}
            <ComposedModal as |Header|><Header
                @title="Loading"
              /></ComposedModal>
          {{/if}}
        </ComposedModalPresence>
      </template>,
    );
    editing.value = true;
    await settled();

    assert.dom(DIALOG).exists({ count: 1 });
    assert.dom(DIALOG).hasAria('label', 'Edit');
    assert.true(dialog().open);
  });

  test('@onClose returning false keeps it', async function (assert) {
    const keepOpen = () => false;

    await render(
      <template>
        <ComposedModalPresence @open={{true}}>
          <ComposedModal @onClose={{keepOpen}} as |ModalHeader|>
            <ModalHeader @title="Add a custom domain" />
          </ComposedModal>
        </ComposedModalPresence>
      </template>,
    );

    await click('.cds--modal-close');

    assert.true(dialog().open);
    assert.dom(DIALOG).doesNotHaveAttribute('data-exiting');
  });

  test('with the enable-presence flag, a ComposedModal renders only while open', async function (assert) {
    const open = tracked(false);

    await render(
      <template>
        <FeatureFlags @enablePresence={{true}}>
          <ComposedModal @open={{open.value}} as |ModalHeader|>
            <ModalHeader @title="Add a custom domain" />
          </ComposedModal>
        </FeatureFlags>
      </template>,
    );

    assert.dom(DIALOG).doesNotExist();

    open.value = true;
    await settled();

    assert.true(dialog().open);
    assert.dom(DIALOG).doesNotHaveClass('cds--modal--enable-presence');

    await click('.cds--modal-close');

    assert.dom(DIALOG).doesNotExist('it closed itself and left');
  });

  test('with the enable-presence flag, a ComposedModal opened again holds portals and closes', async function (assert) {
    const open = tracked(true);

    await render(
      <template>
        <FeatureFlags @enablePresence={{true}}>
          <ComposedModal @open={{open.value}} as |ModalHeader ModalBody|>
            <ModalHeader @title="Add a custom domain" />
            <ModalBody>
              <Portal><p class="portaled">Portaled</p></Portal>
            </ModalBody>
          </ComposedModal>
        </FeatureFlags>
      </template>,
    );

    open.value = false;
    await settled();
    open.value = true;
    await settled();

    assert.dom(`${DIALOG} .portaled`).exists('a portal renders in it');

    await closeFromBrowser();
    await settled();

    assert.dom(DIALOG).doesNotExist('it closed itself and left');
  });

  test('turning the enable-presence flag on once a ComposedModal closed itself without it leaves it closed', async function (assert) {
    const flag = tracked(false);

    await render(
      <template>
        <FeatureFlags @enablePresence={{flag.value}}>
          <ComposedModal @open={{true}} as |ModalHeader|>
            <ModalHeader @title="Add a custom domain" />
          </ComposedModal>
        </FeatureFlags>
      </template>,
    );

    await click('.cds--modal-close');
    stepOnOpen(assert);
    flag.value = true;
    await settled();

    assert.dom(DIALOG).doesNotExist();
    assert.verifySteps([], 'it never opened');
  });
});
