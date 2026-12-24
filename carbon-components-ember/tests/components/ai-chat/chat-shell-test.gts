import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, find, settled } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import ChatShell from '#src/components/ai-chat/chat-shell.gts';

module('Integration | Component | ai-chat/ChatShell', (hooks) => {
  setupRenderingTest(hooks);

  test('it renders only the blocks the caller passed', async function (assert) {
    await render(
      <template>
        <ChatShell>
          <:messages>the conversation</:messages>
          <:input>the input</:input>
        </ChatShell>
      </template>,
    );

    assert.dom('[data-panel-slot="messages"]').hasText('the conversation');
    assert.dom('[data-panel-slot="input"]').hasText('the input');
    assert.dom('[data-panel-slot="header"]').doesNotExist();
    assert.dom('[data-panel-slot="footer"]').doesNotExist();
    assert.dom('[data-panel-slot="input-before"]').doesNotExist();
    assert.dom('[data-panel-slot="input-after"]').doesNotExist();
  });

  test('it renders header and header-after blocks', async function (assert) {
    await render(
      <template>
        <ChatShell>
          <:header>my header</:header>
          <:headerAfter>after header</:headerAfter>
          <:messages></:messages>
        </ChatShell>
      </template>,
    );

    assert.dom('[data-panel-slot="header"]').hasText('my header');
    assert.dom('[data-panel-slot="header-after"]').hasText('after header');
  });

  test('the history block does not render by default', async function (assert) {
    await render(
      <template>
        <ChatShell>
          <:history>history content</:history>
          <:messages></:messages>
        </ChatShell>
      </template>,
    );

    assert.dom('[data-panel-slot="history"]').doesNotExist();
  });

  test('the history block renders when @showHistory is true', async function (assert) {
    await render(
      <template>
        <ChatShell @showHistory={{true}}>
          <:history>history content</:history>
          <:messages></:messages>
        </ChatShell>
      </template>,
    );

    assert.dom('[data-panel-slot="history"]').hasText('history content');
    assert.dom('.cds-aichat-shell').hasAttribute('history-location', 'start');
    assert.dom('.cds-aichat-shell').hasClass('show-history');
  });

  test('the workspace block does not render by default', async function (assert) {
    await render(
      <template>
        <ChatShell>
          <:workspace>workspace content</:workspace>
          <:messages></:messages>
        </ChatShell>
      </template>,
    );

    assert.dom('[data-panel-slot="messages"]').exists();
    assert.dom('.cds-aichat-shell__workspace').doesNotExist();
  });

  test('the workspace block renders when @showWorkspace is true', async function (assert) {
    await render(
      <template>
        <ChatShell @showWorkspace={{true}} @workspaceLocation="end">
          <:workspace>workspace content</:workspace>
          <:messages></:messages>
        </ChatShell>
      </template>,
    );

    assert.dom('.cds-aichat-shell__workspace').hasText('workspace content');
    assert.dom('.cds-aichat-shell').hasAttribute('workspace-location', 'end');
  });

  test('it applies aiEnabled/showFrame/rounded modifier classes', async function (assert) {
    await render(
      <template>
        <ChatShell @aiEnabled={{true}} @showFrame={{true}} @cornerAll="round">
          <:messages></:messages>
        </ChatShell>
      </template>,
    );

    assert.dom('.cds-aichat-shell').hasClass('ai-theme');
    assert.dom('.cds-aichat-shell').hasClass('rounded');
    assert.dom('.cds-aichat-shell').doesNotHaveClass('frameless');
  });

  test('each corner has its own style, over @cornerAll', async function (assert) {
    const frame = tracked(true);

    await render(
      <template>
        <ChatShell
          @showFrame={{frame.value}}
          @cornerAll="round"
          @cornerStartEnd="square"
          @cornerEndStart="square"
        >
          <:header>header</:header>
          <:messages>messages</:messages>
          <:footer>footer</:footer>
        </ChatShell>
      </template>,
    );

    const radii = (selector: string) => {
      const styles = getComputedStyle(find(selector)!);

      return [
        styles.borderStartStartRadius,
        styles.borderStartEndRadius,
        styles.borderEndStartRadius,
        styles.borderEndEndRadius,
      ];
    };

    assert.deepEqual(radii('.cds-aichat-shell'), ['8px', '0px', '0px', '8px']);
    assert.deepEqual(
      radii('[data-panel-slot="header"]'),
      ['8px', '0px', '0px', '0px'],
      'the header has the top ones',
    );
    assert.deepEqual(
      radii('[data-panel-slot="footer"]'),
      ['0px', '0px', '0px', '8px'],
      'the footer has the bottom ones',
    );

    frame.value = false;
    await settled();
    assert.deepEqual(
      radii('.cds-aichat-shell'),
      ['0px', '0px', '0px', '0px'],
      'none without a frame',
    );
  });

  test('it defaults to frameless and square corners', async function (assert) {
    await render(
      <template>
        <ChatShell>
          <:messages></:messages>
        </ChatShell>
      </template>,
    );

    assert.dom('.cds-aichat-shell').hasClass('frameless');
    assert.dom('.cds-aichat-shell').doesNotHaveClass('rounded');
  });

  test('it uses the aria-label args for the region roles', async function (assert) {
    await render(
      <template>
        <ChatShell
          @showHistory={{true}}
          @historyAriaLabel="Custom history"
          @messagesAriaLabel="Custom messages"
        >
          <:history></:history>
          <:messages></:messages>
        </ChatShell>
      </template>,
    );

    assert.dom('[role="region"][aria-label="Custom history"]').exists();
    assert.dom('[role="region"][aria-label="Custom messages"]').exists();
  });

  test('it applies the messages-max-width class to input slots when @contentMaxWidth is true', async function (assert) {
    await render(
      <template>
        <ChatShell @contentMaxWidth={{true}}>
          <:messages></:messages>
          <:input>the input</:input>
        </ChatShell>
      </template>,
    );

    assert.dom('[data-panel-slot="input"]').hasClass('messages-max-width');
  });

  test('the panels block renders arbitrary caller content', async function (assert) {
    await render(
      <template>
        <ChatShell>
          <:messages></:messages>
          <:panels><div data-test-custom-panel>a panel</div></:panels>
        </ChatShell>
      </template>,
    );

    assert.dom('[data-test-custom-panel]').hasText('a panel');
  });

  test('hides the panels container without a panels block', async function (assert) {
    await render(
      <template>
        <ChatShell>
          <:messages>the conversation</:messages>
        </ChatShell>
      </template>,
    );

    // Its CSS hides it while it's :empty.
    const element = find('[data-panel-slot="panels"]')!;

    assert.true(element.matches(':empty'));
    assert.strictEqual(getComputedStyle(element).display, 'none');
  });
});
