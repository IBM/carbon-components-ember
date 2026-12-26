import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  click,
  fillIn,
  find,
  findAll,
  render,
  rerender,
  settled,
  triggerEvent,
  triggerKeyEvent,
  waitUntil,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import Dialog from '#src/components/dialog.gts';
import DialogCloseButton from '#src/components/dialog/dialog-close-button.gts';
import DialogControls from '#src/components/dialog/dialog-controls.gts';
import DialogHeader from '#src/components/dialog/dialog-header.gts';
import Modal from '#src/components/modal.gts';
import Portal from '#src/components/portal.gts';
import { nonce, waitForAnimationFrame } from '../helpers/index.ts';

const DIALOG = 'dialog.cds--dialog';

const dialog = () => find(DIALOG) as HTMLDialogElement;

function spy<T = Event>() {
  const calls: T[] = [];

  return { calls, call: (value: T) => void calls.push(value) };
}

const capture = modifier(
  (element: HTMLElement, [state]: [{ launcher: HTMLElement | null }]) => {
    state.launcher = element;
  },
);

class State {
  @tracked open = true;
  @tracked modal = false;
  @tracked launcher: HTMLElement | null = null;
  @tracked titleId?: string = undefined;
  @tracked show = true;
  @tracked tall = true;
  @tracked finished = false;
}

// A body of a set height, so what it measures doesn't depend on the window.
// Its content box is measured, which the test root's scale doesn't shrink.
const STYLES = `
  .dialog-test__dialog { max-block-size: none; }
  .dialog-test__dialog .cds--dialog-container { max-block-size: none; }
  .dialog-test__body { block-size: 100px; }
  .dialog-test__body--tall { block-size: 500px; }
  .dialog-test__tall { block-size: 3000px; }
  .dialog-test__body--fit { max-block-size: 300px; }
`;

// The browser closing the dialog, as Escape does: no synthetic keydown
// triggers it.
async function closeNatively() {
  const closed = new Promise((resolve) =>
    dialog().addEventListener('close', resolve, { once: true }),
  );

  dialog().close();
  await closed;
  await settled();
}

module('Integration | Component | Dialog', function (hooks) {
  setupRenderingTest(hooks);

  module('renders as expected', function () {
    test('puts class and other attributes on the dialog', async function (assert) {
      await render(
        <template>
          <Dialog class="custom-class" data-test-dialog role="alertdialog" />
        </template>,
      );

      assert
        .dom(DIALOG)
        .hasClass('custom-class')
        .hasAttribute('data-test-dialog')
        .hasAttribute('role', 'alertdialog');
    });

    test('renders its content in a container', async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}}><p id="content">Test children</p></Dialog>
        </template>,
      );

      assert.dom(`${DIALOG} > .cds--dialog-container > #content`).isVisible();
    });

    test('@modal adds the modal class, and a non-modal dialog has none', async function (assert) {
      const state = new State();

      await render(<template><Dialog @modal={{state.modal}} /></template>);

      assert.dom(DIALOG).doesNotHaveClass('cds--dialog--modal');

      state.modal = true;
      await settled();
      assert.dom(DIALOG).hasClass('cds--dialog--modal');
    });

    test('yields its parts with their classes', async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.Header data-test-header>
              <D.Subtitle class="subtitle-class">Subtitle</D.Subtitle>
              <D.Title class="title-class">Title</D.Title>
              <D.Controls data-test-controls><D.CloseButton /></D.Controls>
            </D.Header>
            <D.Body data-test-body class="body-class">Body</D.Body>
            <D.Footer data-test-footer class="footer-class" />
          </Dialog>
        </template>,
      );

      assert.dom('[data-test-header]').hasClass('cds--dialog__header');
      assert
        .dom('[data-test-controls]')
        .hasClass('cds--dialog__header-controls');
      assert
        .dom('.cds--dialog-header__heading')
        .hasTagName('h2')
        .hasClass('title-class')
        .hasText('Title');
      assert
        .dom('.cds--dialog-header__label')
        .hasTagName('h2')
        .hasClass('subtitle-class')
        .hasText('Subtitle');
      assert
        .dom('[data-test-body]')
        .hasClass('cds--dialog-content')
        .hasClass('cds--layer-two')
        .hasClass('body-class');
      assert
        .dom('[data-test-footer]')
        .hasClass('cds--btn-set')
        .hasClass('cds--dialog-footer')
        .hasClass('footer-class');
    });

    test('the parts that need no dialog work on their own', async function (assert) {
      await render(
        <template>
          <DialogHeader data-test-header>
            <DialogControls data-test-controls>
              <DialogCloseButton />
            </DialogControls>
          </DialogHeader>
        </template>,
      );

      assert.dom('[data-test-header]').hasClass('cds--dialog__header');
      assert
        .dom('[data-test-controls] button')
        .hasClass('cds--dialog__close')
        .hasClass('cds--btn--ghost');
    });
  });

  module('opening and closing', function () {
    test('is closed by default', async function (assert) {
      await render(
        <template>
          <Dialog><p id="content">Test children</p></Dialog>
        </template>,
      );

      assert.false(dialog().open);
      assert.dom('#content').exists();
      assert.dom('#content').isNotVisible();
    });

    test('@open opens it as a non-modal dialog', async function (assert) {
      await render(<template><Dialog @open={{true}} /></template>);

      assert.true(dialog().open);
      assert.false(dialog().matches(':modal'));
    });

    test('@modal opens it as a modal dialog', async function (assert) {
      await render(
        <template><Dialog @open={{true}} @modal={{true}} /></template>,
      );

      assert.true(dialog().open);
      assert.true(dialog().matches(':modal'));
    });

    test('@open follows the argument both ways, modal or not', async function (assert) {
      const state = new State();

      state.open = false;
      state.modal = true;
      await render(
        <template>
          <Dialog @open={{state.open}} @modal={{state.modal}} />
        </template>,
      );
      assert.false(dialog().open);

      state.open = true;
      await settled();
      assert.true(dialog().matches(':modal'));

      state.open = false;
      await settled();
      assert.false(dialog().open);

      state.modal = false;
      state.open = true;
      await settled();
      assert.true(dialog().open);
      assert.false(dialog().matches(':modal'));

      state.open = false;
      await settled();
      assert.false(dialog().open);
    });

    test('changing @modal while it is open leaves it as it is', async function (assert) {
      const state = new State();

      await render(
        <template>
          <Dialog @open={{state.open}} @modal={{state.modal}} />
        </template>,
      );
      assert.false(dialog().matches(':modal'));

      state.modal = true;
      await settled();
      assert.true(dialog().open);
      assert.false(dialog().matches(':modal'), 'it cannot change while open');
    });

    test('the browser closing it leaves @open to the app, which can open it again', async function (assert) {
      const state = new State();

      await render(
        <template><Dialog @open={{state.open}} @modal={{true}} /></template>,
      );
      assert.true(dialog().open);

      await closeNatively();
      assert.false(dialog().open);

      state.open = false;
      await settled();
      state.open = true;
      await settled();
      assert.true(dialog().matches(':modal'));
    });

    test('Escape reaches {{on "cancel"}}, and the browser closing it reaches {{on "close"}}', async function (assert) {
      const state = new State();
      const onCancel = spy();
      const onClose = spy();

      const keepInStep = () => {
        state.open = false;
      };

      await render(
        <template>
          <Dialog
            @open={{state.open}}
            @modal={{true}}
            {{on "cancel" onCancel.call}}
            {{on "close" onClose.call}}
            {{on "close" keepInStep}}
          />
        </template>,
      );

      const cancel = new Event('cancel', { cancelable: true });

      dialog().dispatchEvent(cancel);
      assert.strictEqual(onCancel.calls.length, 1);
      assert.false(cancel.defaultPrevented, 'it leaves Escape to the browser');
      assert.true(
        dialog().open,
        'and the dialog open until the browser closes it',
      );

      await closeNatively();
      assert.strictEqual(onClose.calls.length, 1);
      assert.false(state.open);
      assert.false(dialog().open);
    });

    test('closing it holds the test until its close event', async function (assert) {
      const state = new State();
      const onClose = spy();

      await render(
        <template>
          <Dialog @open={{state.open}} {{on "close" onClose.call}} />
        </template>,
      );

      state.open = false;
      await settled();
      assert.strictEqual(onClose.calls.length, 1);
    });
  });

  module('backdrop clicks', function () {
    test('a click on a modal dialog around its container calls @onRequestClose', async function (assert) {
      const onRequestClose = spy();
      const onClick = spy();

      await render(
        <template>
          <Dialog
            @open={{true}}
            @modal={{true}}
            @onRequestClose={{onRequestClose.call}}
            {{on "click" onClick.call}}
          >
            <p id="inside">inside</p>
          </Dialog>
        </template>,
      );

      await click(dialog());
      await click('#inside');

      assert.strictEqual(onRequestClose.calls.length, 1);
      assert.strictEqual(
        onClick.calls.length,
        2,
        'every click reaches onClick',
      );
      assert.strictEqual(onRequestClose.calls[0]?.target, dialog());
    });

    test("asks to close before the dialog's own click handlers run", async function (assert) {
      const calls: string[] = [];
      const onRequestClose = () => calls.push('onRequestClose');
      const onClick = () => calls.push('click');

      await render(
        <template>
          <Dialog
            @open={{true}}
            @modal={{true}}
            @onRequestClose={{onRequestClose}}
            {{on "click" onClick}}
          />
        </template>,
      );

      await click(dialog());
      assert.deepEqual(calls, ['onRequestClose', 'click']);
    });

    test('a drag from its content that ends on the backdrop does not ask to close', async function (assert) {
      const onRequestClose = spy();

      await render(
        <template>
          <Dialog
            @open={{true}}
            @modal={{true}}
            @onRequestClose={{onRequestClose.call}}
          >
            <p id="inside">inside</p>
          </Dialog>
        </template>,
      );

      await triggerEvent('#inside', 'pointerdown');
      await triggerEvent(dialog(), 'click', { detail: 1 });
      assert.strictEqual(onRequestClose.calls.length, 0);

      // A press that never became a click, as in a touch scroll, doesn't
      // hold back one with no press of its own, as dialog.click() makes.
      await triggerEvent('#inside', 'pointerdown');
      dialog().click();
      assert.strictEqual(onRequestClose.calls.length, 1);
    });

    test('a non-modal dialog has no backdrop', async function (assert) {
      const onRequestClose = spy();

      await render(
        <template>
          <Dialog @open={{true}} @onRequestClose={{onRequestClose.call}} />
        </template>,
      );

      await click(dialog());
      assert.strictEqual(onRequestClose.calls.length, 0);
    });

    test('a closed dialog does not ask to close', async function (assert) {
      const onRequestClose = spy();

      await render(
        <template>
          <Dialog @modal={{true}} @onRequestClose={{onRequestClose.call}} />
        </template>,
      );

      dialog().dispatchEvent(new MouseEvent('click', { bubbles: true }));
      assert.strictEqual(onRequestClose.calls.length, 0);
    });

    test('it takes no handler to ask', async function (assert) {
      await render(
        <template><Dialog @open={{true}} @modal={{true}} /></template>,
      );

      await click(dialog());
      assert.true(dialog().open);
    });
  });

  module('menus and portals', function () {
    test('portals render into a modal dialog while it is open', async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} @modal={{true}} id="dialog">
            <Portal><button type="button" id="layer">Layer</button></Portal>
          </Dialog>
        </template>,
      );

      assert.strictEqual(find('#layer')?.parentElement, find('#dialog'));
      (find('#layer') as HTMLElement).focus();
      assert.dom('#layer').isFocused();
    });

    test('they stop rendering into it once it closes, however it closes', async function (assert) {
      const layers = this.owner.lookup('service:carbon.layers');
      const state = new State();

      await render(
        <template>
          {{#if state.show}}
            <Dialog @open={{state.open}} @modal={{true}} />
          {{/if}}
        </template>,
      );
      assert.strictEqual(layers.modal, dialog(), 'open');

      await closeNatively();
      assert.strictEqual(layers.modal, undefined, 'closed by the browser');

      state.open = false;
      await settled();
      state.open = true;
      await settled();
      assert.strictEqual(layers.modal, dialog(), 'open again');

      state.open = false;
      await settled();
      assert.strictEqual(layers.modal, undefined, 'closed by @open');

      state.open = true;
      await settled();
      state.show = false;
      await settled();
      assert.strictEqual(layers.modal, undefined, 'removed');
    });

    test('they render into it when it opens again before the browser reports it closed', async function (assert) {
      const layers = this.owner.lookup('service:carbon.layers');
      const state = new State();

      await render(
        <template><Dialog @open={{state.open}} @modal={{true}} /></template>,
      );

      state.open = false;
      await rerender();
      state.open = true;
      await rerender();
      // The first close's event.
      await settled();

      assert.true(dialog().open);
      assert.strictEqual(layers.modal, dialog());
    });

    test('they render into a Modal opened after it, also once @open is set again', async function (assert) {
      const layers = this.owner.lookup('service:carbon.layers');
      const state = new State();

      state.show = false;
      await render(
        <template>
          <Dialog @open={{state.open}} @modal={{true}} />
          {{#if state.show}}
            <Modal @open={{true}} @modalHeading="Sure?" data-test-modal />
          {{/if}}
        </template>,
      );
      state.show = true;
      await settled();
      assert.dom(layers.modal).hasAttribute('data-test-modal');

      state.open = true;
      await settled();
      assert.dom(layers.modal).hasAttribute('data-test-modal');

      state.show = false;
      await settled();
      assert.strictEqual(layers.modal, dialog());
    });

    test('an Escape a component in it used leaves it open', async function (assert) {
      const onCancel = spy();

      const stopEscape = (event: KeyboardEvent) => {
        if (event.key === 'Escape') {
          event.stopPropagation();
        }
      };

      await render(
        <template>
          <Dialog @open={{true}} @modal={{true}} {{on "cancel" onCancel.call}}>
            <button type="button" id="menu" {{on "keydown" stopEscape}}>
              Menu
            </button>
            <button type="button" id="plain">Plain</button>
          </Dialog>
        </template>,
      );

      // The browser's cancel follows the Escape, which no synthetic keydown
      // triggers.
      async function escapeFrom(selector: string) {
        await triggerKeyEvent(selector, 'keydown', 'Escape');
        const cancel = new Event('cancel', { cancelable: true });

        dialog().dispatchEvent(cancel);

        return cancel.defaultPrevented;
      }

      assert.true(await escapeFrom('#menu'), 'the menu used it');
      assert.strictEqual(onCancel.calls.length, 0);
      assert.false(await escapeFrom('#plain'), 'the dialog gets it');
      assert.strictEqual(onCancel.calls.length, 1);
    });

    test('an Escape that brought no cancel leaves the next one to the dialog', async function (assert) {
      const onCancel = spy();

      // As a Menu does, which keeps the browser from asking to close.
      const useEscape = (event: KeyboardEvent) => {
        if (event.key !== 'Escape') {
          return;
        }

        event.stopPropagation();
        event.preventDefault();
      };

      await render(
        <template>
          <Dialog @open={{true}} @modal={{true}} {{on "cancel" onCancel.call}}>
            <button type="button" id="menu" {{on "keydown" useEscape}}>
              Menu
            </button>
          </Dialog>
        </template>,
      );

      await triggerKeyEvent('#menu', 'keydown', 'Escape');
      await triggerKeyEvent('#menu', 'keyup', 'Escape');
      // A cancel with no Escape behind it, as requestClose() fires.
      const cancel = new Event('cancel', { cancelable: true });

      dialog().dispatchEvent(cancel);

      assert.false(cancel.defaultPrevented);
      assert.strictEqual(onCancel.calls.length, 1);
    });
  });

  module('focus', function () {
    test('returns to @focusAfterCloseRef once it closes', async function (assert) {
      const state = new State();

      await render(
        <template>
          <button type="button" id="launcher" {{capture state}}>Open</button>
          <Dialog
            @open={{state.open}}
            @modal={{true}}
            @focusAfterCloseRef={{state.launcher}}
          />
        </template>,
      );
      assert.dom('#launcher').isNotFocused();

      state.open = false;
      await settled();

      assert.dom('#launcher').isFocused();
    });

    test('goes to @focusAfterCloseRef when the app closes it after the browser did', async function (assert) {
      const state = new State();

      const keepInStep = () => {
        state.open = false;
      };

      await render(
        <template>
          <button type="button" id="launcher" {{capture state}}>Open</button>
          <Dialog
            @open={{state.open}}
            @modal={{true}}
            @focusAfterCloseRef={{state.launcher}}
            {{on "close" keepInStep}}
          />
        </template>,
      );

      await closeNatively();
      await waitUntil(() => document.activeElement?.id === 'launcher');
      assert.dom('#launcher').isFocused();
    });

    test('a dialog that starts closed leaves focus alone', async function (assert) {
      const state = new State();

      state.open = false;
      await render(
        <template>
          <button type="button" id="launcher" {{capture state}}>Open</button>
          <Dialog @open={{state.open}} @focusAfterCloseRef={{state.launcher}} />
        </template>,
      );

      assert.dom('#launcher').isNotFocused();
    });

    test('a danger footer focuses its secondary button when the dialog opens', async function (assert) {
      const state = new State();

      state.open = false;
      await render(
        <template>
          <Dialog @open={{state.open}} @modal={{true}} as |D|>
            <D.Header><D.Controls><D.CloseButton /></D.Controls></D.Header>
            <D.Footer @danger={{true}} @primaryButtonText="Delete" />
          </Dialog>
        </template>,
      );

      state.open = true;
      await settled();
      await waitUntil(() =>
        document.activeElement?.classList.contains('cds--btn--secondary'),
      );

      assert.dom('.cds--btn--secondary').isFocused();
      assert.dom('.cds--btn--danger').hasText('Delete');
    });

    test('typing keeps focus in a field in a danger dialog whose @open depends on it', async function (assert) {
      const state = new State();
      const reopen = () => (state.open = true);

      await render(
        <template>
          <Dialog @open={{state.open}} @modal={{true}} as |D|>
            <D.Body><input id="confirm" {{on "input" reopen}} /></D.Body>
            <D.Footer @danger={{true}} @primaryButtonText="Delete" />
          </Dialog>
        </template>,
      );
      await waitForAnimationFrame();
      assert.dom('.cds--btn--secondary').isFocused();

      await fillIn('#confirm', 'd');
      await waitForAnimationFrame();
      assert.dom('#confirm').isFocused();
    });

    test("a footer that is not for danger leaves focus on the browser's pick", async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} @modal={{true}} as |D|>
            <D.Header><D.Controls><D.CloseButton /></D.Controls></D.Header>
            <D.Footer />
          </Dialog>
        </template>,
      );
      // A frame, in which a danger footer would have moved it.
      await new Promise((resolve) => requestAnimationFrame(resolve));

      assert.dom('.cds--dialog__close').isFocused();
      assert.dom('.cds--btn--secondary').isNotFocused();
    });
  });

  module('names', function () {
    test('the title names the dialog', async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.Header><D.Title>Title</D.Title></D.Header>
          </Dialog>
        </template>,
      );

      const id = find('.cds--dialog-header__heading')!.id;

      assert.ok(id.startsWith('cds--dialog-header__heading--'));
      assert.dom(DIALOG).hasAttribute('aria-labelledby', id);
      assert.dom(DIALOG).doesNotHaveAttribute('aria-label');
    });

    test('the subtitle has an id of its own', async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.Header>
              <D.Subtitle>Subtitle</D.Subtitle>
              <D.Title>Title</D.Title>
            </D.Header>
          </Dialog>
        </template>,
      );

      const subtitle = find('.cds--dialog-header__label')!.id;

      assert.ok(subtitle.startsWith('cds--dialog-header__label--'));
      assert.notStrictEqual(subtitle, find('.cds--dialog-header__heading')!.id);
      assert
        .dom(DIALOG)
        .hasAttribute(
          'aria-labelledby',
          find('.cds--dialog-header__heading')!.id,
        );
    });

    test("@id sets the title's and the subtitle's ids", async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.Title @id="custom-title">Custom title</D.Title>
            <D.Subtitle @id="custom-subtitle">Custom subtitle</D.Subtitle>
          </Dialog>
        </template>,
      );

      assert
        .dom('.cds--dialog-header__heading')
        .hasAttribute('id', 'custom-title');
      assert
        .dom('.cds--dialog-header__label')
        .hasAttribute('id', 'custom-subtitle');
      assert.dom(DIALOG).hasAttribute('aria-labelledby', 'custom-title');
    });

    test('follows the title when its id changes, and lets go of it when it goes', async function (assert) {
      const state = new State();

      state.titleId = 'first';
      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            {{#if state.show}}
              <D.Title @id={{state.titleId}}>Title</D.Title>
            {{/if}}
          </Dialog>
        </template>,
      );
      assert.dom(DIALOG).hasAttribute('aria-labelledby', 'first');

      state.titleId = 'second';
      await settled();
      assert.dom(DIALOG).hasAttribute('aria-labelledby', 'second');

      state.show = false;
      await settled();
      assert.dom(DIALOG).doesNotHaveAttribute('aria-labelledby');
    });

    test('a dialog with no title is unnamed', async function (assert) {
      await render(<template><Dialog @open={{true}} /></template>);

      assert.dom(DIALOG).doesNotHaveAttribute('aria-labelledby');
      assert.dom(DIALOG).doesNotHaveAttribute('aria-label');
    });

    test('an aria-label of its own keeps the title from naming it', async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} aria-label="Settings" as |D|>
            <D.Title>Title</D.Title>
          </Dialog>
        </template>,
      );

      assert
        .dom(DIALOG)
        .hasAttribute('aria-label', 'Settings')
        .doesNotHaveAttribute('aria-labelledby');
    });

    test('an aria-labelledby of its own wins over the title', async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} aria-labelledby="external" as |D|>
            <D.Title>Title</D.Title>
          </Dialog>
        </template>,
      );

      assert.dom(DIALOG).hasAttribute('aria-labelledby', 'external');
    });

    test('an empty aria-label or aria-labelledby leaves the title to name it', async function (assert) {
      const empty = '';

      await render(
        <template>
          <Dialog
            @open={{true}}
            aria-label={{empty}}
            aria-labelledby={{empty}}
            as |D|
          >
            <D.Title>Title</D.Title>
          </Dialog>
        </template>,
      );
      const titleId = find('.cds--dialog-header__heading')!.id;

      assert.dom(DIALOG).hasAttribute('aria-labelledby', titleId);
    });

    test('the title names it whenever it has no name of its own', async function (assert) {
      const label = tracked<string | undefined>(undefined);
      const labelledBy = tracked<string | undefined>(undefined);
      const show = tracked(true);

      await render(
        <template>
          <Dialog
            @open={{true}}
            aria-label={{label.value}}
            aria-labelledby={{labelledBy.value}}
            as |D|
          >
            {{#if show.value}}<D.Title>Title</D.Title>{{/if}}
          </Dialog>
        </template>,
      );
      const titleId = find('.cds--dialog-header__heading')!.id;

      label.value = 'Settings';
      await settled();
      assert.dom(DIALOG).doesNotHaveAttribute('aria-labelledby', 'labelled');

      label.value = undefined;
      await settled();
      assert.dom(DIALOG).hasAttribute('aria-labelledby', titleId, 'unlabelled');

      labelledBy.value = 'external';
      await settled();
      assert.dom(DIALOG).hasAttribute('aria-labelledby', 'external');

      show.value = false;
      await settled();
      assert
        .dom(DIALOG)
        .hasAttribute('aria-labelledby', 'external', 'title removed');
    });

    test('an id attribute on the title or subtitle leaves what names them intact', async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.Header>
              <D.Subtitle id="settings-subtitle">Subtitle</D.Subtitle>
              <D.Title id="settings-title">Title</D.Title>
            </D.Header>
            <D.Body @hasScrollingContent={{true}}>Body</D.Body>
          </Dialog>
        </template>,
      );

      const title = dialog().getAttribute('aria-labelledby')!;
      const subtitle = find('.cds--dialog-content')!.getAttribute(
        'aria-labelledby',
      )!;

      assert.dom(`#${title}`).hasText('Title');
      assert.dom(`#${subtitle}`).hasText('Subtitle');
    });

    test('aria-describedby and role reach the dialog', async function (assert) {
      await render(
        <template>
          <Dialog
            @open={{true}}
            aria-describedby="description"
            role="alertdialog"
          />
        </template>,
      );

      assert
        .dom(DIALOG)
        .hasAttribute('aria-describedby', 'description')
        .hasAttribute('role', 'alertdialog');
    });
  });

  module('DialogCloseButton', function () {
    test('is a ghost icon button named Close', async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.Header><D.Controls><D.CloseButton /></D.Controls></D.Header>
          </Dialog>
        </template>,
      );

      assert
        .dom('.cds--dialog__header-controls button')
        .hasClass('cds--btn--ghost')
        .hasClass('cds--btn--icon-only')
        .hasClass('cds--dialog__close')
        .hasAttribute('type', 'button')
        .hasAttribute('title', 'Close')
        .hasAttribute('aria-label', 'Close');
      assert.dom('.cds--dialog__close svg').hasClass('cds--icon__close');
      assert.dom('.cds--dialog__close svg').hasAttribute('width', '20');
      assert.dom('.cds--tooltip-content').hasText('Close');
    });

    test('a click on it is a plain {{on "click"}}', async function (assert) {
      const onClick = spy<MouseEvent>();

      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.CloseButton {{on "click" onClick.call}} />
          </Dialog>
        </template>,
      );

      await click('.cds--dialog__close');
      assert.strictEqual(onClick.calls.length, 1);
      assert.true(dialog().open, 'it only reports the click');
    });

    test('@label renames it', async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.CloseButton @label="Fermer" />
          </Dialog>
        </template>,
      );

      assert
        .dom('.cds--dialog__close')
        .hasAttribute('title', 'Fermer')
        .hasAttribute('aria-label', 'Fermer');
      assert.dom('.cds--tooltip-content').hasText('Fermer');
    });

    test('a title or aria-label of its own wins', async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.CloseButton title="Dismiss" aria-label="Dismiss dialog" />
          </Dialog>
        </template>,
      );

      assert
        .dom('.cds--dialog__close')
        .hasAttribute('title', 'Dismiss')
        .hasAttribute('aria-label', 'Dismiss dialog');
    });
  });

  module('DialogBody', function () {
    test('@hasScrollingContent makes it a region named after the title', async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.Title>Title</D.Title>
            <D.Body @hasScrollingContent={{true}} class="body-class">
              Body
            </D.Body>
          </Dialog>
        </template>,
      );

      const body = find('.cds--dialog-content')!;

      assert
        .dom(body)
        .hasClass('cds--dialog-scroll-content')
        .hasClass('body-class')
        .hasAttribute('role', 'region')
        .hasAttribute('tabindex', '0')
        .hasAttribute(
          'aria-labelledby',
          find('.cds--dialog-header__heading')!.id,
        );
      assert.ok(body.id.startsWith('cds--dialog-body--'));
    });

    test('a subtitle names the region in place of the title', async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.Subtitle>Subtitle</D.Subtitle>
            <D.Title>Title</D.Title>
            <D.Body @hasScrollingContent={{true}}>Body</D.Body>
          </Dialog>
        </template>,
      );

      assert
        .dom('.cds--dialog-content')
        .hasAttribute(
          'aria-labelledby',
          find('.cds--dialog-header__label')!.id,
        );
    });

    test('its own attributes win', async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.Title>Title</D.Title>
            <D.Body @hasScrollingContent={{true}} aria-labelledby="custom">
              Body
            </D.Body>
          </Dialog>
        </template>,
      );

      assert
        .dom('.cds--dialog-content')
        .hasAttribute('aria-labelledby', 'custom');
    });

    test('content that fits is not a region', async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.Title>Title</D.Title>
            <D.Body>Body</D.Body>
          </Dialog>
        </template>,
      );

      assert
        .dom('.cds--dialog-content')
        .doesNotHaveClass('cds--dialog-scroll-content')
        .doesNotHaveAttribute('role')
        .doesNotHaveAttribute('tabindex')
        .doesNotHaveAttribute('aria-labelledby');
    });

    test('content taller than its box scrolls, and fades at the bottom only when the box is tall', async function (assert) {
      const state = new State();

      await render(
        <template>
          <style nonce={{nonce}}>{{STYLES}}</style>
          <Dialog @open={{true}} class="dialog-test__dialog" as |D|>
            <D.Title>Title</D.Title>
            <D.Body
              class="dialog-test__body
                {{if state.tall 'dialog-test__body--tall'}}"
            >
              <div class="dialog-test__tall">Tall</div>
            </D.Body>
          </Dialog>
        </template>,
      );
      const body = find('.cds--dialog-content') as HTMLElement;

      await waitUntil(() =>
        body.classList.contains('cds--dialog-scroll-content'),
      );
      assert
        .dom(body)
        .hasAttribute('role', 'region')
        .hasAttribute('tabindex', '0')
        .doesNotHaveClass('cds--dialog-scroll-content--no-fade');

      state.tall = false;
      await waitUntil(() =>
        body.classList.contains('cds--dialog-scroll-content--no-fade'),
      );
      assert.dom(body).hasClass('cds--dialog-scroll-content');
    });

    test('content that fits again stops scrolling', async function (assert) {
      const tall = tracked(true);

      await render(
        <template>
          <style nonce={{nonce}}>{{STYLES}}</style>
          <Dialog @open={{true}} class="dialog-test__dialog" as |D|>
            <D.Title>Title</D.Title>
            <D.Body class="dialog-test__body--fit">
              {{#if tall.value}}
                <div class="dialog-test__tall">Tall</div>
              {{else}}
                Short
              {{/if}}
            </D.Body>
          </Dialog>
        </template>,
      );
      const body = find('.cds--dialog-content') as HTMLElement;

      await waitUntil(() =>
        body.classList.contains('cds--dialog-scroll-content'),
      );

      tall.value = false;
      await waitUntil(
        () => !body.classList.contains('cds--dialog-scroll-content'),
      );
      assert
        .dom(body)
        .doesNotHaveAttribute('role')
        .doesNotHaveAttribute('tabindex');
    });
  });

  module('DialogFooter', function () {
    test('has a secondary Cancel and a primary Save button', async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} as |D|><D.Footer /></Dialog>
        </template>,
      );

      assert.dom('.cds--dialog-footer').hasAttribute('aria-busy', 'false');
      assert
        .dom('.cds--dialog-footer .cds--btn--secondary')
        .hasText('Cancel')
        .hasAttribute('type', 'button')
        .isNotDisabled();
      assert
        .dom('.cds--dialog-footer .cds--btn--primary')
        .hasText('Save')
        .hasAttribute('type', 'button')
        .isNotDisabled();
      assert
        .dom('.cds--dialog-footer')
        .doesNotHaveClass('cds--dialog-footer--three-button');
    });

    test('@primaryButtonText and @secondaryButtonText name the buttons', async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.Footer @primaryButtonText="Add" @secondaryButtonText="Back" />
          </Dialog>
        </template>,
      );

      assert.dom('.cds--btn--primary').hasText('Add');
      assert.dom('.cds--btn--secondary').hasText('Back');
    });

    test('an empty @secondaryButtonText leaves out the secondary button', async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.Footer @secondaryButtonText="" />
          </Dialog>
        </template>,
      );

      assert.dom('.cds--btn--secondary').doesNotExist();
      assert.dom('.cds--btn--primary').exists();
    });

    test('@primaryButtonDisabled disables the primary button only', async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.Footer @primaryButtonDisabled={{true}} />
          </Dialog>
        </template>,
      );

      assert.dom('.cds--btn--primary').isDisabled();
      assert.dom('.cds--btn--secondary').isNotDisabled();
    });

    test('the primary button calls @onRequestSubmit', async function (assert) {
      const onRequestSubmit = spy<MouseEvent>();

      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.Footer @onRequestSubmit={{onRequestSubmit.call}} />
          </Dialog>
        </template>,
      );

      await click('.cds--btn--primary');
      assert.strictEqual(onRequestSubmit.calls.length, 1);
      assert.true(dialog().open, 'it only reports the click');
    });

    test('the secondary button calls @onRequestClose', async function (assert) {
      const onRequestClose = spy<MouseEvent>();

      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.Footer @onRequestClose={{onRequestClose.call}} />
          </Dialog>
        </template>,
      );

      await click('.cds--btn--secondary');
      assert.strictEqual(onRequestClose.calls.length, 1);
    });

    test('@onSecondarySubmit takes the secondary button in place of @onRequestClose', async function (assert) {
      const onRequestClose = spy<MouseEvent>();
      const onSecondarySubmit = spy<MouseEvent>();

      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.Footer
              @secondaryButtonText="Back"
              @onRequestClose={{onRequestClose.call}}
              @onSecondarySubmit={{onSecondarySubmit.call}}
            />
          </Dialog>
        </template>,
      );

      await click('.cds--btn--secondary');
      assert.strictEqual(onSecondarySubmit.calls.length, 1);
      assert.strictEqual(onRequestClose.calls.length, 0);
    });

    test('@secondaryButtons replace the secondary button, with a layout for three', async function (assert) {
      const first = spy<MouseEvent>();
      const second = spy<MouseEvent>();
      const onRequestSubmit = spy<MouseEvent>();
      const onRequestClose = spy<MouseEvent>();
      const buttons = [
        { buttonText: 'One', onClick: first.call },
        { buttonText: 'Two', onClick: second.call },
      ];

      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.Footer
              @secondaryButtons={{buttons}}
              @secondaryButtonText="Ignored"
              @onRequestSubmit={{onRequestSubmit.call}}
              @onRequestClose={{onRequestClose.call}}
            />
          </Dialog>
        </template>,
      );

      assert
        .dom('.cds--dialog-footer')
        .hasClass('cds--dialog-footer--three-button');
      assert.dom('.cds--btn--secondary').exists({ count: 2 });
      assert.dom('.cds--dialog-footer .cds--btn').exists({ count: 3 });

      const [one, two] = findAll('.cds--btn--secondary');

      await click(one!);
      await click(two!);
      await click('.cds--btn--primary');

      assert.strictEqual(first.calls.length, 1);
      assert.strictEqual(second.calls.length, 1);
      assert.strictEqual(onRequestSubmit.calls.length, 1);
      assert.strictEqual(onRequestClose.calls.length, 0);
    });

    test('an empty @secondaryButtons leaves the secondary button out, and one button replaces it', async function (assert) {
      const buttons = tracked<{ buttonText: string; onClick: () => void }[]>(
        [],
      );

      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.Footer @secondaryButtons={{buttons.value}} />
          </Dialog>
        </template>,
      );

      assert.dom('.cds--btn--secondary').doesNotExist();
      assert.dom('.cds--dialog-footer .cds--btn').exists({ count: 1 });

      buttons.value = [{ buttonText: 'One', onClick: () => {} }];
      await settled();

      assert.dom('.cds--btn--secondary').exists({ count: 1 }).hasText('One');
      assert
        .dom('.cds--dialog-footer')
        .doesNotHaveClass('cds--dialog-footer--three-button');
    });

    test('children replace its buttons', async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.Footer @primaryButtonText="Add" class="custom">
              <button type="button">Custom action</button>
            </D.Footer>
          </Dialog>
        </template>,
      );

      assert
        .dom('.cds--dialog-footer')
        .hasClass('cds--btn-set')
        .hasClass('custom')
        .doesNotHaveAttribute('aria-busy');
      assert.dom('.cds--dialog-footer button').exists({ count: 1 });
      assert.dom('.cds--dialog-footer button').hasText('Custom action');
    });

    test('a loading status disables both buttons and shows the status', async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.Footer
              @loadingStatus="active"
              @loadingDescription="Saving"
              @loadingIconDescription="Saving icon"
            />
          </Dialog>
        </template>,
      );

      assert.dom('.cds--dialog-footer').hasAttribute('aria-busy', 'true');
      assert
        .dom('.cds--btn--primary')
        .isDisabled()
        .hasClass('cds--btn--loading');
      assert.dom('.cds--btn--secondary').isDisabled().hasText('Cancel');
      assert.dom('.cds--inline-loading--btn').exists();
      assert.dom('.cds--inline-loading__text').hasText('Saving');
      assert
        .dom('.cds--loading__svg')
        .hasAttribute('aria-label', 'Saving icon');
      assert.dom('.cds--btn--primary').includesText('Saving');
    });

    test('an inactive status shows no loading', async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.Footer @loadingStatus="inactive" />
          </Dialog>
        </template>,
      );

      assert.dom('.cds--inline-loading').doesNotExist();
      assert.dom('.cds--btn--primary').doesNotHaveClass('cds--btn--loading');
    });

    test('@onLoadingSuccess is called once loading has finished', async function (assert) {
      const onLoadingSuccess = spy<void>();
      const state = new State();

      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.Footer
              @loadingStatus={{if state.finished "finished" "active"}}
              @onLoadingSuccess={{onLoadingSuccess.call}}
            />
          </Dialog>
        </template>,
      );
      assert.strictEqual(onLoadingSuccess.calls.length, 0);

      state.finished = true;
      await settled();
      assert.strictEqual(onLoadingSuccess.calls.length, 1);
    });

    test('@danger makes the primary button a danger button, described by @dangerDescription', async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.Footer
              @danger={{true}}
              @primaryButtonText="Delete"
              @dangerDescription="Deletes the domain"
            />
          </Dialog>
        </template>,
      );

      const description = find('.cds--btn--danger .cds--visually-hidden')!;

      assert.dom(description).hasText('Deletes the domain');
      assert
        .dom('.cds--btn--danger')
        .hasAttribute('aria-describedby', description.id);
      assert.dom('.cds--btn--primary').doesNotExist();
    });

    test('a danger button has no description of its own', async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} as |D|>
            <D.Footer @danger={{true}} @primaryButtonText="Delete" />
          </Dialog>
        </template>,
      );

      assert
        .dom('.cds--btn--danger')
        .hasText('Delete')
        .doesNotHaveAttribute('aria-describedby');
    });
  });
});
