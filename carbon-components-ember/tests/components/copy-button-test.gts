import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  find,
  waitUntil,
  click,
  rerender,
  settled,
  triggerEvent,
} from '@ember/test-helpers';
import CopyButton from '#src/components/copy-button.gts';
import Add from '#src/components/icons/add.ts';
import copyToClipboard from '#src/modifiers/copy-to-clipboard.ts';
import { setupClipboard } from '../helpers';

const BUTTON = 'button.cds--copy';

module('Integration | Component | CopyButton', (hooks) => {
  setupRenderingTest(hooks);
  const clipboard = setupClipboard(hooks);

  // The tooltip names the button, as in Carbon React.
  const label = () =>
    find(
      `#${find(BUTTON)?.getAttribute('aria-labelledby')}`,
    )?.textContent?.trim();
  const copiedLabel = () => label() !== 'Copy to clipboard';

  // Waits only for the feedback, rather than the `click()` test helper's full
  // `settled()`, which would also wait out the feedback timeout and observe
  // the reverted state.
  // Cancelable, so a handler can prevent it, and dispatched: click()'s
  // settled() would wait out the feedback.
  const press = () =>
    find(BUTTON)!.dispatchEvent(
      new MouseEvent('click', { bubbles: true, cancelable: true }),
    );

  const clickForFeedback = async () => {
    find(BUTTON)!.dispatchEvent(new MouseEvent('click', { bubbles: true }));
    await waitUntil(copiedLabel);
  };

  test('should render with the default icon description', async function (assert) {
    await render(<template><CopyButton /></template>);

    assert.strictEqual(label(), 'Copy to clipboard');
    assert.dom(`${BUTTON} svg.cds--snippet__icon`).exists();
  });

  test('it has no kind class unless given @kind, so it keeps its own colors', async function (assert) {
    await render(
      <template>
        <CopyButton id="plain" />
        <CopyButton id="ghost" @kind="ghost" />
      </template>,
    );

    assert.dom('#plain').hasClass('cds--copy-btn');
    assert.dom('#plain').doesNotHaveClass('cds--btn--primary');
    assert.dom('#ghost').hasClass('cds--btn--ghost');
  });

  test('@badgeCount shows a badge on the button', async function (assert) {
    await render(
      <template>
        <CopyButton @kind="ghost" @size="lg" @badgeCount={{2}} />
      </template>,
    );

    assert.dom(`${BUTTON} .cds--badge-indicator`).hasText('2');
  });

  test('it passes the IconButton args on', async function (assert) {
    await render(
      <template>
        <CopyButton id="link" @href="#top" @kind="ghost" />
        <CopyButton id="selected" @kind="ghost" @isSelected={{true}} />
        <CopyButton id="expressive" @isExpressive={{true}} />
        <CopyButton
          id="danger"
          @kind="danger"
          @dangerDescription="Deletes the copy"
        />
        <CopyButton id="icon" @renderIcon={{Add}} />
        <CopyButton id="as" @as="span" />
      </template>,
    );

    assert.dom('a#link.cds--copy-btn').hasAttribute('href', '#top');
    assert.dom('#selected').hasClass('cds--btn--selected');
    assert.dom('#expressive').hasClass('cds--btn--expressive');
    assert.dom('#danger').hasClass('cds--btn--danger');
    assert.dom('#danger .cds--visually-hidden').hasText('Deletes the copy');
    assert.dom('#icon .cds--btn__icon').exists();
    assert.dom('span#as.cds--copy-btn').exists();
  });

  test('a click shows the feedback without copying anything', async function (assert) {
    await render(<template><CopyButton /></template>);
    await clickForFeedback();

    assert.strictEqual(label(), 'Copied!');
    assert.deepEqual(clipboard.copied, []);
  });

  test('the copyToClipboard modifier copies its text, and the click shows the feedback', async function (assert) {
    await render(
      <template><CopyButton {{copyToClipboard text="copy me"}} /></template>,
    );
    await clickForFeedback();

    assert.strictEqual(label(), 'Copied!');
    assert.deepEqual(clipboard.copied, ['copy me']);
  });

  test('should support a custom feedback message', async function (assert) {
    await render(<template><CopyButton @feedback="Done!" /></template>);
    await clickForFeedback();

    assert.strictEqual(label(), 'Done!');
  });

  test('an async click handler does not put the button into a loading state', async function (assert) {
    const onClick = () => new Promise<void>(() => {});

    await render(<template><CopyButton {{on "click" onClick}} /></template>);
    await clickForFeedback();

    assert.dom(BUTTON).isNotDisabled();
    assert.dom(`${BUTTON} .cds--inline-loading`).doesNotExist();
  });

  test('a click handler that prevents the default skips the feedback and the copy', async function (assert) {
    const preventDefault = (event: MouseEvent) => event.preventDefault();

    await render(
      <template>
        <CopyButton
          {{on "click" preventDefault}}
          {{copyToClipboard text="copy me"}}
        />
      </template>,
    );

    press();
    await rerender();

    assert.strictEqual(label(), 'Copy to clipboard');

    await settled();

    assert.deepEqual(clipboard.copied, []);
  });

  test('a click handler after the modifier that prevents the default skips only the feedback', async function (assert) {
    const preventDefault = (event: MouseEvent) => event.preventDefault();

    await render(
      <template>
        <CopyButton
          {{copyToClipboard text="copy me"}}
          {{on "click" preventDefault}}
        />
      </template>,
    );

    press();
    await waitUntil(() => clipboard.copied.length > 0);
    await rerender();

    assert.strictEqual(label(), 'Copy to clipboard');
    assert.deepEqual(clipboard.copied, ['copy me']);
  });

  test('the feedback shows even when the copy fails, as in Carbon React', async function (assert) {
    clipboard.denied = true;

    await render(
      <template><CopyButton {{copyToClipboard text="copy me"}} /></template>,
    );
    await clickForFeedback();

    assert.strictEqual(label(), 'Copied!');
  });

  test('should support a custom iconDescription', async function (assert) {
    await render(
      <template><CopyButton @iconDescription="Duplicate" /></template>,
    );

    assert.strictEqual(label(), 'Duplicate');
  });

  test('calls a click handler', async function (assert) {
    let called = 0;
    const onClick = () => called++;

    await render(<template><CopyButton {{on "click" onClick}} /></template>);
    await click(BUTTON);

    assert.strictEqual(called, 1);
  });

  test('should support the disabled arg', async function (assert) {
    await render(<template><CopyButton @disabled={{true}} /></template>);

    assert.dom(BUTTON).isDisabled();
  });

  test('should support the align arg', async function (assert) {
    await render(<template><CopyButton @align="top" /></template>);

    assert.dom('.cds--popover-container').hasClass('cds--popover--top');
  });

  test('the tooltip keeps the feedback up for @feedbackTimeout after the pointer leaves', async function (assert) {
    await render(<template><CopyButton @feedbackTimeout={{1000}} /></template>);
    await triggerEvent('.cds--tooltip', 'mouseenter');
    assert.dom('.cds--tooltip').hasClass('cds--popover--open');

    await clickForFeedback();
    find('.cds--tooltip')!.dispatchEvent(new MouseEvent('mouseleave'));
    // Longer than the 100ms it waits to close without feedback.
    const left = performance.now();

    await waitUntil(() => performance.now() - left > 200);
    assert.dom('.cds--tooltip').hasClass('cds--popover--open');
    assert.strictEqual(label(), 'Copied!');

    await settled();
    assert.dom('.cds--tooltip').doesNotHaveClass('cds--popover--open');
    assert.strictEqual(label(), 'Copy to clipboard');
  });
});
