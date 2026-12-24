import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click } from '@ember/test-helpers';
import Add from '#src/components/icons/add.ts';
import ChatButton from '#src/components/ai-chat/chat-button.gts';
import ChatButtonSkeleton from '#src/components/ai-chat/chat-button-skeleton.gts';
import style from 'ember-style-modifier';

module('Integration | Component | ai-chat/ChatButton', (hooks) => {
  setupRenderingTest(hooks);

  test('renders a primary button by default', async function (assert) {
    await render(
      <template>
        <ChatButton>Click me</ChatButton>
      </template>,
    );

    assert.dom('.cds-aichat-button').hasClass('cds--btn--primary');
    assert.dom('.cds-aichat-button').hasText('Click me');
  });

  test('it and its skeleton fit a container narrower than their 19rem', async function (assert) {
    await render(
      <template>
        <div class="box" {{style inlineSize="80px"}}>
          <ChatButton>A response option longer than its container</ChatButton>
          <ChatButtonSkeleton />
        </div>
      </template>,
    );

    const box = document.querySelector('.box')!.getBoundingClientRect().width;

    for (const selector of [
      '.cds-aichat-button',
      '.cds-aichat-button-skeleton',
    ]) {
      const { width } = document
        .querySelector(selector)!
        .getBoundingClientRect();

      assert.true(width <= box, `${selector}: ${width}px of ${box}px`);
    }
  });

  test('@isQuickAction forces sm size and ghost kind by default', async function (assert) {
    await render(
      <template>
        <ChatButton @isQuickAction={{true}}>Option</ChatButton>
      </template>,
    );

    assert
      .dom('.cds-aichat-button')
      .hasClass('cds-aichat-button--quick-action');
    assert.dom('.cds-aichat-button').hasClass('cds--btn--ghost');
    assert.dom('.cds-aichat-button').hasClass('cds--layout--size-sm');
  });

  test('@isSelected on a quick action blocks clicks and marks data-is-selected', async function (assert) {
    let clicks = 0;
    const onClick = () => clicks++;

    await render(
      <template>
        <ChatButton
          @isQuickAction={{true}}
          @isSelected={{true}}
          {{on "click" onClick}}
        >Option</ChatButton>
      </template>,
    );

    assert.dom('.cds-aichat-button').hasAttribute('data-is-selected');
    assert.dom('.cds-aichat-button').hasAttribute('inert');

    await click('.cds-aichat-button');
    assert.strictEqual(clicks, 0, 'click was blocked');
  });

  test('@isSelected does not block a button that is not a quick action', async function (assert) {
    let clicks = 0;
    const onClick = () => clicks++;

    await render(
      <template>
        <ChatButton @isSelected={{true}} {{on "click" onClick}}>Go</ChatButton>
      </template>,
    );

    assert.dom('.cds-aichat-button').doesNotHaveAttribute('inert');

    await click('.cds-aichat-button');
    assert.strictEqual(clicks, 1);
  });

  test('an explicit @kind is respected even for a quick action', async function (assert) {
    await render(
      <template>
        <ChatButton
          @isQuickAction={{true}}
          @kind="secondary"
        >Option</ChatButton>
      </template>,
    );

    assert.dom('.cds-aichat-button').hasClass('cds--btn--secondary');
  });

  test('@kind="danger" renders as a danger button', async function (assert) {
    await render(
      <template>
        <ChatButton @kind="danger">Delete</ChatButton>
      </template>,
    );

    assert.dom('.cds-aichat-button').hasClass('cds--btn--danger');
    assert.dom('.cds-aichat-button').doesNotHaveClass('cds--btn--primary');
    assert.dom('.cds-aichat-button').doesNotHaveClass('cds--btn--secondary');
  });

  test('@renderIcon and no block make an icon-only button named by @tooltipText', async function (assert) {
    await render(
      <template>
        <ChatButton
          @renderIcon={{Add}}
          @tooltipText="Add a file"
          @tooltipPosition="bottom"
          @tooltipAlignment="start"
        />
      </template>,
    );

    assert.dom('.cds-aichat-button').hasClass('cds--btn--icon-only');
    assert.dom('.cds-aichat-button svg').exists();
    assert
      .dom('.cds--popover-container')
      .hasClass('cds--popover--bottom-start');
    assert.dom('.cds--popover-content').hasText('Add a file');
  });

  test('with a block, @renderIcon goes after the text', async function (assert) {
    await render(
      <template>
        <ChatButton @renderIcon={{Add}}>Add a file</ChatButton>
      </template>,
    );

    assert.dom('.cds-aichat-button').doesNotHaveClass('cds--btn--icon-only');
    assert.dom('.cds-aichat-button').hasText('Add a file');
    assert.dom('.cds-aichat-button .cds--btn__icon').exists();
  });

  test('@isSelected presses an icon-only ghost button, which still takes clicks', async function (assert) {
    let clicks = 0;
    const onClick = () => clicks++;

    await render(
      <template>
        <ChatButton
          @kind="ghost"
          @renderIcon={{Add}}
          @tooltipText="Add"
          @isSelected={{true}}
          {{on "click" onClick}}
        />
      </template>,
    );

    assert.dom('.cds-aichat-button').hasAria('pressed', 'true');
    assert.dom('.cds-aichat-button').hasClass('cds--btn--selected');

    await click('.cds-aichat-button');

    assert.strictEqual(clicks, 1);
  });

  test('@dangerDescription describes a danger button', async function (assert) {
    await render(
      <template>
        <ChatButton
          @kind="danger"
          @dangerDescription="Deletes the chat"
        >Delete</ChatButton>
      </template>,
    );

    const id = document
      .querySelector('.cds-aichat-button')!
      .getAttribute('aria-describedby');

    assert.dom(`#${id}`).hasText('Deletes the chat');
  });

  test('@href renders a link styled as a chat button', async function (assert) {
    await render(
      <template>
        <ChatButton @href="/docs" @isExpressive={{true}}>Docs</ChatButton>
      </template>,
    );

    assert.dom('a.cds-aichat-button').hasAttribute('href', '/docs');
    assert.dom('a.cds-aichat-button').hasClass('cds--btn--expressive');
  });

  test('@isSelected on an icon-only quick action blocks it without pressing it', async function (assert) {
    await render(
      <template>
        <ChatButton
          @isQuickAction={{true}}
          @isSelected={{true}}
          @renderIcon={{Add}}
          @tooltipText="Add"
        />
      </template>,
    );

    assert.dom('.cds-aichat-button').hasAttribute('inert');
    assert.dom('.cds-aichat-button').doesNotHaveAria('pressed');
    assert.dom('.cds-aichat-button').doesNotHaveClass('cds--btn--selected');
  });

  test('@dangerDescription describes a danger icon-only button', async function (assert) {
    await render(
      <template>
        <ChatButton
          @kind="danger"
          @renderIcon={{Add}}
          @tooltipText="Delete"
          @dangerDescription="Deletes the chat"
        />
      </template>,
    );

    const ids = document
      .querySelector('.cds-aichat-button')!
      .getAttribute('aria-describedby')!
      .split(' ');

    assert.true(
      ids.some(
        (id) => document.getElementById(id)?.textContent === 'Deletes the chat',
      ),
    );
  });

  test('without an icon, the padding after the text matches the padding before it', async function (assert) {
    await render(
      <template>
        <ChatButton data-test-text>Text</ChatButton>
        <ChatButton @renderIcon={{Add}} data-test-icon>Icon</ChatButton>
      </template>,
    );

    const padding = (selector: string) => {
      const style = getComputedStyle(document.querySelector(selector)!);

      return [style.paddingInlineStart, style.paddingInlineEnd];
    };

    const [textStart, textEnd] = padding('[data-test-text]');
    const [iconStart, iconEnd] = padding('[data-test-icon]');

    assert.strictEqual(textEnd, textStart);
    assert.notStrictEqual(iconEnd, iconStart, 'it leaves room for the icon');
  });
});
