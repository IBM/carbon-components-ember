import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, render, rerender } from '@ember/test-helpers';
import { trackedObject } from '@ember/reactive/collections';
import ChatButton from '#src/components/chat-button.gts';
import Add from '#src/components/icons/add.ts';

import type { ChatButtonSignature } from '#src/components/chat-button.gts';

module('Integration | Component | ChatButton', (hooks) => {
  setupRenderingTest(hooks);

  test('renders its block in a chat button, with the caller’s class', async function (assert) {
    await render(
      <template>
        <ChatButton class="custom-class"><span>child</span></ChatButton>
      </template>,
    );

    assert
      .dom('button')
      .hasClass('cds--btn')
      .hasClass('cds--chat-btn')
      .hasClass('cds--btn--primary')
      .hasClass('custom-class')
      .doesNotHaveClass('cds--chat-btn--with-icon')
      .doesNotHaveClass('cds--chat-btn--quick-action')
      .doesNotHaveClass('cds--chat-btn--quick-action--selected');
    assert.dom('button span').hasText('child');
  });

  test('takes @disabled', async function (assert) {
    const state = trackedObject({ disabled: false });

    await render(
      <template>
        <ChatButton @disabled={{state.disabled}}>Ask AI</ChatButton>
      </template>,
    );

    assert.dom('button').isEnabled();

    state.disabled = true;
    await rerender();

    assert.dom('button').isDisabled();
  });

  test('takes @kind and @size', async function (assert) {
    const state = trackedObject<ChatButtonSignature['Args']>({});

    await render(
      <template>
        <ChatButton @kind={{state.kind}} @size={{state.size}}>Ask AI</ChatButton>
      </template>,
    );

    for (const kind of [
      'primary',
      'secondary',
      'ghost',
      'danger',
      'tertiary',
    ] as const) {
      state.kind = kind;
      await rerender();

      assert.dom('button').hasClass(`cds--btn--${kind}`, kind);
    }

    for (const size of ['sm', 'md', 'lg'] as const) {
      state.size = size;
      await rerender();

      assert
        .dom('button')
        .hasClass(`cds--btn--${size}`, size)
        .hasClass(`cds--layout--size-${size}`, size);
    }
  });

  test('falls back to lg for a size it doesn’t take, as Carbon React does', async function (assert) {
    // An untyped caller's.
    const size = 'xl' as ChatButtonSignature['Args']['size'];

    await render(
      <template>
        <ChatButton @size={{size}}>Ask AI</ChatButton>
      </template>,
    );

    assert
      .dom('button')
      .hasClass('cds--btn--lg')
      .hasClass('cds--layout--size-lg')
      .doesNotHaveClass('cds--btn--xl');
  });

  test('a quick action is a small ghost button, whatever @kind and @size say', async function (assert) {
    const state = trackedObject({ isQuickAction: true, isSelected: false });

    await render(
      <template>
        <ChatButton
          @isQuickAction={{state.isQuickAction}}
          @isSelected={{state.isSelected}}
          @kind="primary"
          @size="lg"
        >Ask AI</ChatButton>
      </template>,
    );

    assert
      .dom('button')
      .hasClass('cds--chat-btn--quick-action')
      .hasClass('cds--btn--ghost')
      .hasClass('cds--btn--sm')
      .doesNotHaveClass('cds--btn--primary')
      .doesNotHaveClass('cds--btn--lg')
      .doesNotHaveClass('cds--chat-btn--quick-action--selected');

    state.isSelected = true;
    await rerender();

    assert.dom('button').hasClass('cds--chat-btn--quick-action--selected');

    state.isQuickAction = false;
    await rerender();

    assert
      .dom('button')
      .doesNotHaveClass('cds--chat-btn--quick-action')
      .hasClass('cds--btn--primary')
      .hasClass('cds--btn--lg');
  });

  test('@renderIcon shows an icon after the label', async function (assert) {
    await render(
      <template>
        <ChatButton @renderIcon={{Add}}>Ask AI</ChatButton>
      </template>,
    );

    assert.dom('button').hasClass('cds--chat-btn--with-icon');
    assert.dom('button > svg.cds--btn__icon:last-child').exists();
  });

  test('handles clicks through {{on}}', async function (assert) {
    let clicks = 0;
    const onClick = () => clicks++;

    await render(
      <template>
        <ChatButton {{on "click" onClick}}>Ask AI</ChatButton>
      </template>,
    );
    await click('button');

    assert.strictEqual(clicks, 1);
  });
});
