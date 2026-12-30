import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  click,
  fillIn,
  find,
  focus,
  render,
  rerender,
  settled,
  triggerEvent,
  triggerKeyEvent,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { trackedObject } from '@ember/reactive/collections';
import { run } from '@ember/runloop';
import ComboBox from '#src/components/combo-box.gts';
import ComposedModal from '#src/components/composed-modal.gts';
import Modal from '#src/components/modal.gts';
import Portal from '#src/components/portal.gts';
import Tearsheet from '#src/components/tearsheet.gts';
import { pressEscape } from '../helpers';

import type { RenderingTestContext } from '@ember/test-helpers';
import type { ComponentLike } from '@glint/template';
import type { ModalSignature } from '#src/components/modal.gts';

type LaunchedModal = ComponentLike<{
  Args: Pick<ModalSignature['Args'], 'open' | 'launcherButtonRef'>;
}>;

const DIALOG = 'dialog.cds--modal';
const PRIMARY = '.cds--modal-footer .cds--btn--primary';

function spy<T = Event>() {
  const calls: T[] = [];

  return { calls, call: (value: T) => void calls.push(value) };
}

const dialog = () => find(DIALOG) as HTMLDialogElement;

// A click on the overlay, around the modal's box.
function clickOverlay({ pressInside = false } = {}) {
  const target = pressInside
    ? find('.cds--modal-content')!
    : (dialog() as Element);

  target.dispatchEvent(new PointerEvent('pointerdown', { bubbles: true }));
  dialog().dispatchEvent(
    new MouseEvent('click', { bubbles: true, cancelable: true, detail: 1 }),
  );

  return settled();
}

// What the browser fires on Escape: no synthetic keydown triggers it.
function cancel({ cancelable = true } = {}) {
  const event = new Event('cancel', { cancelable });

  dialog().dispatchEvent(event);

  return event;
}

module('Integration | Component | Modal', function (hooks) {
  setupRenderingTest(hooks);

  module('renders as expected', function () {
    test('should put class and other attributes on the dialog', async function (assert) {
      await render(
        <template>
          <Modal @open={{true}} class="custom-class" data-test-modal />
        </template>,
      );

      assert
        .dom(DIALOG)
        .hasClass('custom-class')
        .hasAttribute('data-test-modal');
    });

    test('should render @modalLabel and @modalHeading', async function (assert) {
      await render(
        <template>
          <Modal
            @open={{true}}
            @modalLabel="Account resources"
            @modalHeading="Add a custom domain"
          />
        </template>,
      );

      assert.dom('.cds--modal-header__label').hasText('Account resources');
      assert.dom('.cds--modal-header__heading').hasText('Add a custom domain');
      assert.dom(DIALOG).hasAttribute('aria-label', 'Account resources');
    });

    test('should not be a passive modal by default', async function (assert) {
      await render(<template><Modal @open={{true}} /></template>);

      assert.dom('.cds--modal-footer').exists();
      assert.dom(DIALOG).hasClass('cds--modal-tall');
    });

    test('should be a passive modal with @passiveModal', async function (assert) {
      await render(
        <template><Modal @open={{true}} @passiveModal={{true}} /></template>,
      );

      assert.dom('.cds--modal-footer').doesNotExist();
      assert.dom(DIALOG).doesNotHaveClass('cds--modal-tall');
    });

    test('should set @id on the dialog', async function (assert) {
      await render(<template><Modal @open={{true}} @id="modal-1" /></template>);

      assert.dom(DIALOG).hasAttribute('id', 'modal-1');
    });

    test('should keep the close icon out of the accessibility tree', async function (assert) {
      await render(<template><Modal @open={{true}} /></template>);

      assert.dom('.cds--modal-close__icon').hasAttribute('aria-hidden', 'true');
      assert.dom('.cds--modal-close').hasAttribute('aria-label', 'Close');
    });

    test('the close button is md with the v12 flag, as in Carbon React', async function (this: RenderingTestContext, assert) {
      await render(<template><Modal @open={{true}} /></template>);
      assert.dom('.cds--modal-close').doesNotHaveClass('cds--btn--md');

      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-release');
      await render(<template><Modal @open={{true}} /></template>);
      assert.dom('.cds--modal-close').hasClass('cds--btn--md');
    });

    test('@closeButtonLabel names the close button', async function (assert) {
      await render(
        <template>
          <Modal @open={{true}} @closeButtonLabel="Dismiss" />
        </template>,
      );

      assert.dom('.cds--modal-close').hasAttribute('aria-label', 'Dismiss');
    });

    test('enables the primary button by default, and @primaryButtonDisabled disables it', async function (assert) {
      const disabled = tracked(false);

      await render(
        <template>
          <Modal
            @open={{true}}
            @primaryButtonText="Add"
            @primaryButtonDisabled={{disabled.value}}
          />
        </template>,
      );

      assert.dom('.cds--modal-footer .cds--btn--primary').isNotDisabled();
      disabled.value = true;
      await settled();
      assert.dom('.cds--modal-footer .cds--btn--primary').isDisabled();
    });

    test('should render the button texts', async function (assert) {
      await render(
        <template>
          <Modal
            @open={{true}}
            @primaryButtonText="Add"
            @secondaryButtonText="Cancel"
          />
        </template>,
      );

      assert.dom('.cds--modal-footer .cds--btn--primary').hasText('Add');
      assert.dom('.cds--modal-footer .cds--btn--secondary').hasText('Cancel');
    });

    test('should support two secondary buttons', async function (assert) {
      const keep = spy<MouseEvent>();
      const rename = spy<MouseEvent>();
      const secondaryButtons = [
        { buttonText: 'Keep both', onClick: keep.call },
        { buttonText: 'Rename', onClick: rename.call },
      ];

      await render(
        <template>
          <Modal
            @open={{true}}
            @primaryButtonText="Replace"
            @secondaryButtons={{secondaryButtons}}
          />
        </template>,
      );

      assert
        .dom('.cds--modal-footer')
        .hasClass('cds--modal-footer--three-button');
      assert
        .dom('.cds--modal-footer .cds--btn--secondary')
        .exists({ count: 2 });
      await click('.cds--modal-footer .cds--btn--secondary:nth-child(2)');
      assert.strictEqual(rename.calls.length, 1);
      assert.strictEqual(keep.calls.length, 0);
    });

    test('an empty @secondaryButtons renders no secondary button, as Carbon React', async function (assert) {
      const secondaryButtons: [] = [];

      await render(
        <template>
          <Modal
            @open={{true}}
            @primaryButtonText="Add"
            @secondaryButtonText="Cancel"
            @secondaryButtons={{secondaryButtons}}
          />
        </template>,
      );

      assert.dom('.cds--btn--secondary').doesNotExist();
    });

    test('@alert makes it an alertdialog described by its body', async function (assert) {
      await render(
        <template><Modal @open={{true}} @alert={{true}} /></template>,
      );

      assert.dom(DIALOG).hasAttribute('role', 'alertdialog');
      const bodyId = find('.cds--modal-content')!.id;

      assert.dom(DIALOG).hasAttribute('aria-describedby', bodyId);
    });

    test('a passive @alert marks its container as an alert', async function (assert) {
      await render(
        <template>
          <Modal @open={{true}} @alert={{true}} @passiveModal={{true}} />
        </template>,
      );

      assert.dom(DIALOG).doesNotHaveAttribute('role');
      assert.dom('.cds--modal-container').hasAttribute('role', 'alert');
    });

    test('@danger renders a danger button and class', async function (assert) {
      await render(
        <template>
          <Modal @open={{true}} @danger={{true}} @primaryButtonText="Delete" />
        </template>,
      );

      assert.dom(DIALOG).hasClass('cds--modal--danger');
      assert
        .dom('.cds--modal-footer .cds--btn:last-child')
        .hasClass('cds--btn--danger');
    });

    test('a danger modal has no danger description unless given one', async function (assert) {
      const description = tracked<string | undefined>(undefined);

      await render(
        <template>
          <Modal
            @open={{true}}
            @danger={{true}}
            @primaryButtonText="Delete"
            @dangerDescription={{description.value}}
          />
        </template>,
      );

      assert.dom('.cds--modal-footer .cds--visually-hidden').doesNotExist();
      description.value = 'danger';
      await settled();
      const primary = find('.cds--btn--danger')!;
      const hidden = find('.cds--btn--danger .cds--visually-hidden')!;

      assert.dom(hidden).hasText('danger');
      assert.dom(primary).hasAttribute('aria-describedby', hidden.id);
    });

    test('an active @loadingStatus disables the buttons and shows the status', async function (assert) {
      await render(
        <template>
          <Modal
            @open={{true}}
            @primaryButtonText="Save"
            @secondaryButtonText="Cancel"
            @loadingStatus="active"
            @loadingDescription="Saving..."
          />
        </template>,
      );

      assert.dom('.cds--modal-footer').hasAttribute('aria-busy', 'true');
      assert
        .dom('.cds--modal-footer .cds--btn--primary')
        .isDisabled()
        .hasClass('cds--btn--loading');
      assert.dom('.cds--btn--secondary').isDisabled();
      assert
        .dom('.cds--modal-footer .cds--btn--primary .cds--inline-loading')
        .includesText('Saving...');
    });

    test('should render the decorator block', async function (assert) {
      await render(
        <template>
          <Modal @open={{true}}>
            <:decorator as |AILabel|><AILabel /></:decorator>
          </Modal>
        </template>,
      );

      assert.dom(DIALOG).hasClass('cds--modal--decorator');
      assert.dom('.cds--modal--inner__decorator .cds--ai-label').exists();
    });

    test('@size and @isFullWidth style the container', async function (assert) {
      await render(
        <template>
          <Modal @open={{true}} @size="sm" @isFullWidth={{true}} />
        </template>,
      );

      assert.dom('.cds--modal-container').hasClass('cds--modal-container--sm');
      assert
        .dom('.cds--modal-container')
        .hasClass('cds--modal-container--full-width');
    });

    test('@hasScrollingContent makes the content a labelled region', async function (assert) {
      await render(
        <template>
          <Modal
            @open={{true}}
            @modalHeading="Terms"
            @hasScrollingContent={{true}}
          />
        </template>,
      );

      const heading = find('.cds--modal-header__heading')!;

      assert
        .dom('.cds--modal-content')
        .hasClass('cds--modal-scroll-content')
        .hasAttribute('role', 'region')
        .hasAttribute('tabindex', '0')
        .hasAttribute('aria-labelledby', heading.id);
    });
  });

  module('opening and closing', function () {
    test('@open shows it as a modal dialog', async function (assert) {
      const open = tracked(false);

      await render(<template><Modal @open={{open.value}} /></template>);

      assert.false(dialog().open);
      assert.dom(DIALOG).doesNotHaveClass('is-visible');

      open.value = true;
      await settled();
      assert.true(dialog().open);
      assert.true(dialog().matches(':modal'), 'it is modal');
      assert.dom(DIALOG).hasClass('is-visible');

      open.value = false;
      await settled();
      assert.false(dialog().open);
      assert.dom(DIALOG).doesNotHaveClass('is-visible');
    });

    test('@open staying true as what it comes from changes leaves it open', async function (assert) {
      const editing = tracked(false);
      const creating = tracked(true);
      const closes: Event[] = [];
      const recordClose = (event: Event) => void closes.push(event);

      await render(
        <template>
          <Modal
            @open={{or editing.value creating.value}}
            @primaryButtonText="Add"
          />
        </template>,
      );

      const focused = document.activeElement;

      dialog().addEventListener('close', recordClose);
      editing.value = true;
      await settled();
      dialog().removeEventListener('close', recordClose);

      assert.strictEqual(closes.length, 0, 'it never closed');
      assert.true(dialog().open);
      assert.strictEqual(document.activeElement, focused);
    });

    test('@open staying true leaves a modal opened after it on top', async function (assert) {
      const editing = tracked(false);
      const creating = tracked(true);

      await render(
        <template>
          <Modal
            id="lower"
            @open={{or editing.value creating.value}}
            @passiveModal={{true}}
          />
          <Modal id="upper" @open={{true}} @passiveModal={{true}} />
          <Portal><button type="button" id="layer">Layer</button></Portal>
        </template>,
      );

      assert.dom('#upper #layer').exists('it renders into the top one');

      editing.value = true;
      await settled();

      assert.dom('#upper #layer').exists('it still renders into the top one');
    });

    test('the page does not scroll while it is open', async function (assert) {
      const open = tracked(true);

      await render(<template><Modal @open={{open.value}} /></template>);

      assert.strictEqual(
        getComputedStyle(document.documentElement).overflow,
        'hidden',
      );
      open.value = false;
      await settled();
      assert.notStrictEqual(
        getComputedStyle(document.documentElement).overflow,
        'hidden',
      );
    });

    test('focuses its primary button when it opens, as in Carbon React', async function (assert) {
      await render(
        <template>
          <Modal
            @open={{true}}
            @primaryButtonText="Add"
            @secondaryButtonText="Cancel"
          />
        </template>,
      );

      assert.dom(PRIMARY).isFocused();
    });

    test('focuses [data-modal-primary-focus] when there is one', async function (assert) {
      await render(
        <template>
          <Modal @open={{true}} @primaryButtonText="Add" @danger={{true}}>
            <input aria-label="Name" data-modal-primary-focus />
          </Modal>
        </template>,
      );

      assert.dom('input').isFocused();
    });

    test('a danger modal focuses its secondary button', async function (assert) {
      await render(
        <template>
          <Modal
            @open={{true}}
            @danger={{true}}
            @primaryButtonText="Delete"
            @secondaryButtonText="Cancel"
          />
        </template>,
      );

      assert.dom('.cds--btn--secondary').isFocused();
    });

    test('a passive modal focuses its close button', async function (assert) {
      await render(
        <template><Modal @open={{true}} @passiveModal={{true}} /></template>,
      );

      assert.dom('.cds--modal-close').isFocused();
    });

    test('a danger modal without a secondary button focuses its danger button', async function (assert) {
      await render(
        <template>
          <Modal @open={{true}} @danger={{true}} @primaryButtonText="Delete" />
        </template>,
      );

      assert.dom('.cds--modal-footer .cds--btn--danger').isFocused();
    });

    test('a lone primary button, or one after two @secondaryButtons, gets focus', async function (assert) {
      const secondaryButtons = [
        { buttonText: 'Keep both', onClick: () => {} },
        { buttonText: 'Rename', onClick: () => {} },
      ];

      await render(
        <template><Modal @open={{true}} @primaryButtonText="OK" /></template>,
      );

      assert.dom(PRIMARY).isFocused('lone');

      await render(
        <template>
          <Modal
            @open={{true}}
            @primaryButtonText="Replace"
            @secondaryButtons={{secondaryButtons}}
          />
        </template>,
      );

      assert.dom(PRIMARY).isFocused('after two secondary buttons');
    });

    test('a closed modal in its body does not take its primary button', async function (assert) {
      await render(
        <template>
          <Modal @open={{true}} @primaryButtonText="Add">
            <Modal @open={{false}} @primaryButtonText="Inner" />
          </Modal>
        </template>,
      );

      assert.dom(document.activeElement).hasText('Add');
    });

    test('with its primary button disabled, it focuses its container, not the close button', async function (assert) {
      await render(
        <template>
          <Modal
            @open={{true}}
            @primaryButtonText="Add"
            @secondaryButtonText="Cancel"
            @primaryButtonDisabled={{true}}
          />
        </template>,
      );

      assert.dom('.cds--modal-container').isFocused();
      assert.dom('.cds--modal-header .cds--popover--open').doesNotExist();
    });

    test('a disabled @selectorPrimaryFocus match, or secondary button, leaves focus on the container', async function (assert) {
      await render(
        <template>
          <Modal
            @open={{true}}
            @primaryButtonText="Add"
            @selectorPrimaryFocus="#name"
          >
            <input id="name" aria-label="Name" disabled />
          </Modal>
        </template>,
      );

      assert.dom('.cds--modal-container').isFocused('the selector');

      await render(
        <template>
          <Modal
            @open={{true}}
            @danger={{true}}
            @primaryButtonText="Delete"
            @secondaryButtonText="Cancel"
            @loadingStatus="active"
          />
        </template>,
      );

      assert.dom('.cds--modal-container').isFocused('a danger modal loading');
    });

    test('a danger modal focuses its own secondary button, not one in its body', async function (assert) {
      await render(
        <template>
          <Modal
            @open={{true}}
            @danger={{true}}
            @primaryButtonText="Delete"
            @secondaryButtonText="Cancel"
          >
            <Modal
              @open={{false}}
              @primaryButtonText="Inner"
              @secondaryButtonText="Inner cancel"
            />
          </Modal>
        </template>,
      );

      assert.dom(document.activeElement).hasText('Cancel');
    });

    test('turning @danger on while open focuses its secondary button', async function (assert) {
      const danger = tracked(false);

      await render(
        <template>
          <Modal
            @open={{true}}
            @danger={{danger.value}}
            @primaryButtonText="Next"
            @secondaryButtonText="Cancel"
          />
        </template>,
      );
      assert.dom(PRIMARY).isFocused();

      danger.value = true;
      await settled();
      assert.dom('.cds--btn--secondary').isFocused();
    });

    test('changing @selectorPrimaryFocus while open focuses its match', async function (assert) {
      const state = trackedObject({ selector: '#one', heading: 'Step 1' });

      await render(
        <template>
          <Modal
            @open={{true}}
            @modalHeading={{state.heading}}
            @selectorPrimaryFocus={{state.selector}}
            @primaryButtonText="Next"
          >
            <input id="one" aria-label="One" />
            <input id="two" aria-label="Two" />
          </Modal>
        </template>,
      );
      assert.dom('#one').isFocused();

      await focus(PRIMARY);
      state.heading = 'Step 2';
      await settled();
      assert.dom(PRIMARY).isFocused('any other change leaves focus alone');

      state.selector = '#two';
      await settled();
      assert.dom('#two').isFocused();
    });

    test('focus goes back to the launcher when it closes', async function (assert) {
      const open = tracked(false);
      const launch = () => (open.value = true);

      await render(
        <template>
          <button type="button" data-test-launch {{on "click" launch}}>
            Launch
          </button>
          <Modal @open={{open.value}} @primaryButtonText="Add" />
        </template>,
      );

      await click('[data-test-launch]');
      assert.dom(PRIMARY).isFocused();
      open.value = false;
      await settled();
      assert.dom('[data-test-launch]').isFocused();
    });

    test('focus goes back to the launcher when it goes away open', async function (assert) {
      const shown = tracked(false);
      const launch = () => (shown.value = true);

      await render(
        <template>
          <button type="button" data-test-launch {{on "click" launch}}>
            Launch
          </button>
          {{#if shown.value}}
            <Modal @open={{true}} @primaryButtonText="Add" />
          {{/if}}
        </template>,
      );

      await click('[data-test-launch]');
      assert.dom(PRIMARY).isFocused();
      shown.value = false;
      await settled();
      assert.dom(DIALOG).doesNotExist();
      assert.dom('[data-test-launch]').isFocused();
    });

    for (const [name, AnyModal] of Object.entries({
      Modal,
      ComposedModal,
      Tearsheet,
    } as Record<string, LaunchedModal>)) {
      test(`focus goes to @launcherButtonRef from a ${name} whose launcher is gone`, async function (assert) {
        const open = tracked(false);
        const launcher = tracked<HTMLElement | null>(null);
        const launch = () => (open.value = true);

        await render(
          <template>
            <div data-test-row><button type="button">Actions</button></div>
            {{#unless open.value}}
              <button type="button" data-test-launch {{on "click" launch}}>
                Launch
              </button>
            {{/unless}}
            <AnyModal
              @open={{open.value}}
              @launcherButtonRef={{launcher.value}}
            />
          </template>,
        );

        // An element with the button in it does too, as in Carbon React.
        for (const selector of ['[data-test-row] button', '[data-test-row]']) {
          launcher.value = find(selector) as HTMLElement;
          await click('[data-test-launch]');
          assert.dom('dialog').hasAttribute('open');

          open.value = false;
          await settled();
          assert.dom('[data-test-row] button').isFocused(selector);
        }
      });
    }

    test('focus goes to @launcherButtonRef when the browser closes it, too', async function (assert) {
      const open = tracked(false);
      const launcher = tracked<HTMLElement | null>(null);
      const launch = () => (open.value = true);
      const close = () => (open.value = false);

      await render(
        <template>
          <button type="button" data-test-actions>Actions</button>
          {{#unless open.value}}
            <button type="button" data-test-launch {{on "click" launch}}>
              Launch
            </button>
          {{/unless}}
          <Modal
            @open={{open.value}}
            @onRequestClose={{close}}
            @launcherButtonRef={{launcher.value}}
          />
        </template>,
      );

      launcher.value = find('[data-test-actions]') as HTMLElement;
      await click('[data-test-launch]');
      cancel({ cancelable: false });
      const closed = new Promise((resolve) =>
        dialog().addEventListener('close', resolve, { once: true }),
      );

      dialog().close();
      await closed;
      await settled();
      assert.false(open.value);
      assert.dom('[data-test-actions]').isFocused();
    });

    test('focus goes back to what had it when @launcherButtonRef is gone', async function (assert) {
      const shown = tracked(false);
      const gone = document.createElement('button');
      const launch = () => (shown.value = true);

      await render(
        <template>
          <button type="button" data-test-launch {{on "click" launch}}>
            Launch
          </button>
          {{#if shown.value}}
            <Modal @open={{true}} @launcherButtonRef={{gone}} />
          {{/if}}
        </template>,
      );

      await click('[data-test-launch]');
      shown.value = false;
      await settled();
      assert.dom('[data-test-launch]').isFocused();
    });
  });

  module('requests to close', function () {
    test('the close button asks to close', async function (assert) {
      const onRequestClose = spy();

      await render(
        <template>
          <Modal @open={{true}} @onRequestClose={{onRequestClose.call}} />
        </template>,
      );

      await click('.cds--modal-close');
      assert.strictEqual(onRequestClose.calls.length, 1);
    });

    test('the secondary button asks to close, unless @onSecondarySubmit is given', async function (assert) {
      const onRequestClose = spy();
      const onSecondarySubmit = spy<MouseEvent>();
      const secondary = tracked<((event: MouseEvent) => void) | undefined>(
        undefined,
      );

      await render(
        <template>
          <Modal
            @open={{true}}
            @secondaryButtonText="Cancel"
            @onRequestClose={{onRequestClose.call}}
            @onSecondarySubmit={{secondary.value}}
          />
        </template>,
      );

      await click('.cds--btn--secondary');
      assert.strictEqual(onRequestClose.calls.length, 1);

      secondary.value = onSecondarySubmit.call;
      await settled();
      await click('.cds--btn--secondary');
      assert.strictEqual(onSecondarySubmit.calls.length, 1);
      assert.strictEqual(onRequestClose.calls.length, 1);
    });

    test('the primary button submits', async function (assert) {
      const onRequestSubmit = spy();

      await render(
        <template>
          <Modal
            @open={{true}}
            @primaryButtonText="Add"
            @onRequestSubmit={{onRequestSubmit.call}}
          />
        </template>,
      );

      await click('.cds--modal-footer .cds--btn--primary');
      assert.strictEqual(onRequestSubmit.calls.length, 1);
    });

    test('Escape asks to close, and the modal stays open until @open changes', async function (assert) {
      const onRequestClose = spy();

      await render(
        <template>
          <Modal @open={{true}} @onRequestClose={{onRequestClose.call}} />
        </template>,
      );

      const event = cancel();

      assert.true(event.defaultPrevented, 'the browser does not close it');
      assert.strictEqual(onRequestClose.calls.length, 1);
      assert.true(dialog().open);
    });

    test('an Escape a component in the modal used does not ask to close', async function (assert) {
      const onRequestClose = spy();
      let open = true;

      // As an app's component might: it stops an Escape it uses without
      // preventing it, so the browser still sends a cancel.
      const closeOnEscape = (event: KeyboardEvent) => {
        if (event.key === 'Escape' && open) {
          open = false;
          event.stopPropagation();
        }
      };

      await render(
        <template>
          <Modal @open={{true}} @onRequestClose={{onRequestClose.call}}>
            <button type="button" id="part" {{on "keydown" closeOnEscape}}>
              Part
            </button>
          </Modal>
        </template>,
      );

      assert.strictEqual(await pressEscape('#part'), 1);
      assert.strictEqual(onRequestClose.calls.length, 0);

      // The next Escape, with nothing to close, reaches the modal.
      await pressEscape('#part');
      assert.strictEqual(onRequestClose.calls.length, 1);
    });

    test('an Escape that brought no cancel leaves the next one to the modal', async function (assert) {
      const onRequestClose = spy();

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
          <Modal @open={{true}} @onRequestClose={{onRequestClose.call}}>
            <button type="button" id="menu" {{on "keydown" useEscape}}>
              Menu
            </button>
          </Modal>
        </template>,
      );

      await triggerKeyEvent('#menu', 'keydown', 'Escape');
      await triggerKeyEvent('#menu', 'keyup', 'Escape');
      // A cancel with no Escape behind it, as requestClose() fires.
      cancel();
      assert.strictEqual(onRequestClose.calls.length, 1);
    });

    test('portals render into the topmost open modal', async function (assert) {
      const second = tracked(true);

      await render(
        <template>
          <Modal @open={{true}} id="first" />
          <Modal @open={{second.value}} id="second">
            <Portal><button type="button" id="layer">Layer</button></Portal>
          </Modal>
        </template>,
      );
      assert.strictEqual(find('#layer')?.parentElement, find('#second'));
      // Nothing outside the topmost modal dialog can take focus.
      const layer = find('#layer') as HTMLElement;

      layer.focus();
      assert.dom(layer).isFocused();

      second.value = false;
      await settled();
      assert.strictEqual(find('#layer')?.parentElement, find('#first'));
    });

    test('when the browser closes it anyway, it asks to close and reopens while @open stays true', async function (assert) {
      const onRequestClose = spy();

      await render(
        <template>
          <Modal @open={{true}} @onRequestClose={{onRequestClose.call}} />
        </template>,
      );

      // As on a second Escape, when `cancel` can't be prevented.
      cancel({ cancelable: false });
      assert.strictEqual(onRequestClose.calls.length, 0);
      const closed = new Promise((resolve) =>
        dialog().addEventListener('close', resolve, { once: true }),
      );

      dialog().close();
      await closed;
      await settled();
      assert.strictEqual(onRequestClose.calls.length, 1);
      assert.true(dialog().open, 'it opened again');
    });

    test('when the browser closes it anyway and @onRequestClose closes it, it stays closed', async function (assert) {
      const open = tracked(true);
      const onRequestClose = () => (open.value = false);

      await render(
        <template>
          <Modal @open={{open.value}} @onRequestClose={{onRequestClose}} />
        </template>,
      );

      cancel({ cancelable: false });
      const closed = new Promise((resolve) =>
        dialog().addEventListener('close', resolve, { once: true }),
      );

      dialog().close();
      await closed;
      await settled();
      assert.false(open.value);
      assert.false(dialog().open);
    });

    test('opening it again after the browser closed it puts focus back', async function (assert) {
      await render(
        <template>
          <Modal @open={{true}} @primaryButtonText="Add">
            <input aria-label="Name" />
          </Modal>
        </template>,
      );

      await focus('input');
      cancel({ cancelable: false });
      const closed = new Promise((resolve) =>
        dialog().addEventListener('close', resolve, { once: true }),
      );

      dialog().close();
      await closed;
      await settled();
      assert.true(dialog().open);
      assert.dom('input').isFocused();
    });

    test('closing it twice before the first close lands does not ask to close', async function (assert) {
      const open = tracked(true);
      const onRequestClose = spy();

      await render(
        <template>
          <Modal @open={{open.value}} @onRequestClose={{onRequestClose.call}} />
        </template>,
      );

      open.value = false;
      await rerender();
      open.value = true;
      await rerender();
      open.value = false;
      await settled();
      assert.false(dialog().open);
      assert.strictEqual(onRequestClose.calls.length, 0);
    });

    module('clicks outside the modal', function () {
      test('close a passive modal by default', async function (assert) {
        const onRequestClose = spy();

        await render(
          <template>
            <Modal
              @open={{true}}
              @passiveModal={{true}}
              @onRequestClose={{onRequestClose.call}}
            />
          </template>,
        );

        await clickOverlay();
        assert.strictEqual(onRequestClose.calls.length, 1);
      });

      test('do not close a passive modal with @preventCloseOnClickOutside', async function (assert) {
        const onRequestClose = spy();

        await render(
          <template>
            <Modal
              @open={{true}}
              @passiveModal={{true}}
              @preventCloseOnClickOutside={{true}}
              @onRequestClose={{onRequestClose.call}}
            />
          </template>,
        );

        await clickOverlay();
        assert.strictEqual(onRequestClose.calls.length, 0);
      });

      test('do not close a modal with buttons by default', async function (assert) {
        const onRequestClose = spy();

        await render(
          <template>
            <Modal @open={{true}} @onRequestClose={{onRequestClose.call}} />
          </template>,
        );

        await clickOverlay();
        assert.strictEqual(onRequestClose.calls.length, 0);
      });

      test('close a modal with buttons when @preventCloseOnClickOutside is false', async function (assert) {
        const onRequestClose = spy();

        await render(
          <template>
            <Modal
              @open={{true}}
              @preventCloseOnClickOutside={{false}}
              @onRequestClose={{onRequestClose.call}}
            />
          </template>,
        );

        await clickOverlay();
        assert.strictEqual(onRequestClose.calls.length, 1);
      });

      test('a drag that starts inside the modal is not one', async function (assert) {
        const onRequestClose = spy();

        await render(
          <template>
            <Modal
              @open={{true}}
              @passiveModal={{true}}
              @onRequestClose={{onRequestClose.call}}
            />
          </template>,
        );

        await clickOverlay({ pressInside: true });
        assert.strictEqual(onRequestClose.calls.length, 0);
      });

      test('a click in its content is not one', async function (assert) {
        const onRequestClose = spy();

        await render(
          <template>
            <Modal
              @open={{true}}
              @passiveModal={{true}}
              @onRequestClose={{onRequestClose.call}}
            >
              <p data-test-content>Content</p>
            </Modal>
          </template>,
        );

        await click('[data-test-content]');
        assert.strictEqual(onRequestClose.calls.length, 0);
      });

      test('a click in a layer rendered into it is not one', async function (assert) {
        const onRequestClose = spy();

        await render(
          <template>
            <Modal
              @open={{true}}
              @passiveModal={{true}}
              @onRequestClose={{onRequestClose.call}}
            >
              <Portal><button type="button" id="layer">Layer</button></Portal>
            </Modal>
          </template>,
        );

        await click('#layer');
        assert.strictEqual(onRequestClose.calls.length, 0);
      });

      // Ember renders between a real click's listeners, as `run` does here.
      test('a click on a button that goes away with it is not one', async function (assert) {
        const onRequestClose = spy();
        const expanded = tracked(false);
        // eslint-disable-next-line ember/no-runloop
        const expand = () => run(() => (expanded.value = true));

        await render(
          <template>
            <Modal
              @open={{true}}
              @passiveModal={{true}}
              @onRequestClose={{onRequestClose.call}}
            >
              {{#unless expanded.value}}
                <button type="button" id="more" {{on "click" expand}}>Show more</button>
              {{/unless}}
            </Modal>
          </template>,
        );

        // As by keyboard or a screen reader: no press before it.
        (find('#more') as HTMLButtonElement).click();
        await settled();
        assert.dom('#more').doesNotExist();
        assert.strictEqual(onRequestClose.calls.length, 0);
      });
    });

    test('@shouldSubmitOnEnter submits on Enter', async function (assert) {
      const onRequestSubmit = spy();

      await render(
        <template>
          <Modal
            @open={{true}}
            @primaryButtonText="Add"
            @shouldSubmitOnEnter={{true}}
            @onRequestSubmit={{onRequestSubmit.call}}
          >
            <input aria-label="Name" />
          </Modal>
        </template>,
      );

      await fillIn('input', 'GitHub.com');
      await triggerKeyEvent('input', 'keydown', 'Enter');
      assert.strictEqual(onRequestSubmit.calls.length, 1);

      // Enter on the primary button submits once, through its click.
      await focus('.cds--modal-footer .cds--btn--primary');
      await triggerKeyEvent(
        '.cds--modal-footer .cds--btn--primary',
        'keydown',
        'Enter',
      );
      assert.strictEqual(onRequestSubmit.calls.length, 1);
    });

    // As a browser submits a form. Carbon React submits.
    test('Enter does not submit while the primary button is disabled', async function (assert) {
      const onRequestSubmit = spy();
      const state = trackedObject<{
        disabled: boolean;
        loading: 'active' | 'inactive';
      }>({ disabled: true, loading: 'inactive' });

      await render(
        <template>
          <Modal
            @open={{true}}
            @primaryButtonText="Add"
            @primaryButtonDisabled={{state.disabled}}
            @loadingStatus={{state.loading}}
            @shouldSubmitOnEnter={{true}}
            @onRequestSubmit={{onRequestSubmit.call}}
          >
            <input aria-label="Name" />
          </Modal>
        </template>,
      );

      await triggerKeyEvent('input', 'keydown', 'Enter');
      assert.strictEqual(onRequestSubmit.calls.length, 0, 'disabled');

      state.disabled = false;
      state.loading = 'active';
      await settled();
      await triggerKeyEvent('input', 'keydown', 'Enter');
      assert.strictEqual(onRequestSubmit.calls.length, 0, 'loading');

      state.loading = 'inactive';
      await settled();
      await triggerKeyEvent('input', 'keydown', 'Enter');
      assert.strictEqual(onRequestSubmit.calls.length, 1, 'enabled again');
    });

    test('an Enter that something in it uses does not submit', async function (assert) {
      const onRequestSubmit = spy();
      const items = ['Apple', 'Banana'];

      await render(
        <template>
          <Modal
            @open={{true}}
            @primaryButtonText="Add"
            @shouldSubmitOnEnter={{true}}
            @onRequestSubmit={{onRequestSubmit.call}}
          >
            <ComboBox @items={{items}} @titleText="Fruit" as |item|>
              {{item}}
            </ComboBox>
          </Modal>
        </template>,
      );

      await click('input');
      await triggerKeyEvent('input', 'keydown', 'ArrowDown');
      await triggerKeyEvent('input', 'keydown', 'Enter');
      assert.dom('input').hasValue('Apple');
      assert.strictEqual(onRequestSubmit.calls.length, 0, 'picking an item');

      await triggerEvent('input', 'keydown', {
        key: 'Enter',
        isComposing: true,
      });
      await triggerEvent('input', 'keydown', { key: 'Enter', keyCode: 229 });
      assert.strictEqual(onRequestSubmit.calls.length, 0, 'composing text');
    });

    test('Enter in a layer rendered into it does not submit', async function (assert) {
      const onRequestSubmit = spy();

      await render(
        <template>
          <Modal
            @open={{true}}
            @primaryButtonText="Add"
            @shouldSubmitOnEnter={{true}}
            @onRequestSubmit={{onRequestSubmit.call}}
          >
            <Portal><input aria-label="Search" id="layer" /></Portal>
          </Modal>
        </template>,
      );

      await triggerKeyEvent('#layer', 'keydown', 'Enter');
      assert.strictEqual(onRequestSubmit.calls.length, 0);
    });

    test('Enter does not submit without @shouldSubmitOnEnter', async function (assert) {
      const onRequestSubmit = spy();

      await render(
        <template>
          <Modal
            @open={{true}}
            @primaryButtonText="Add"
            @onRequestSubmit={{onRequestSubmit.call}}
          >
            <input aria-label="Name" />
          </Modal>
        </template>,
      );

      await triggerKeyEvent('input', 'keydown', 'Enter');
      assert.strictEqual(onRequestSubmit.calls.length, 0);
    });
  });
});
