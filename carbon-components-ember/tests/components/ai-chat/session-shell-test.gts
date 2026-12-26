import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  click,
  fillIn,
  find,
  findAll,
  triggerKeyEvent,
  settled,
  clearRender,
  waitUntil,
  focus,
} from '@ember/test-helpers';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { registerDestructor } from '@ember/destroyable';
import { service } from '@ember/service';
import SessionShell from '#src/components/ai-chat/session-shell.gts';
import { findButton, waitForAnimationFrame } from '../../helpers';
import style from 'ember-style-modifier';

import type { TestContext } from '@ember/test-helpers';
import type Owner from '@ember/owner';
import type ChatSessionService from '#src/services/ai-chat-session.ts';

module('Integration | Component | ai-chat/SessionShell', (hooks) => {
  setupRenderingTest(hooks);

  function registry(context: TestContext) {
    return context.owner.lookup('service:carbon.ai-chat-session');
  }

  // Every pre-existing test below drives a single, unnamed <SessionShell />
  // (no @instanceId), which resolves the same default session as before
  // multi-instance isolation - see the "multi-instance isolation" tests
  // further down for @instanceId-scoped behavior itself.
  function session(context: TestContext) {
    return registry(context).default;
  }

  test('renders the Launcher while closed, and ChatShell once opened', async function (assert) {
    await render(
      <template><SessionShell @closedLabel="Open chat" /></template>,
    );

    assert.dom('.cds-aichat-launcher').exists();
    assert.dom('.cds-aichat-shell').doesNotExist();

    await click('.cds-aichat-launcher__button');

    assert.dom('.cds-aichat-launcher').doesNotExist();
    assert.dom('.cds-aichat-shell').exists();
    assert.true(session(this).open);
  });

  test('the shell close button toggles back to the launcher', async function (assert) {
    session(this).open = true;
    await render(<template><SessionShell /></template>);

    await click(findButton('Close chat'));

    assert.dom('.cds-aichat-launcher').exists();
    assert.false(session(this).open);
  });

  test('typing and pressing Enter sends a message through the service and clears the draft', async function (assert) {
    session(this).open = true;
    await render(<template><SessionShell /></template>);

    await fillIn('.cds-aichat-prompt-line__field', 'hello there');
    await triggerKeyEvent('.cds-aichat-prompt-line__field', 'keydown', 'Enter');

    assert
      .dom('.cds-aichat-session-shell__message--user')
      .hasText('hello there');
    assert.strictEqual(session(this).draft, '');
  });

  test('the send button in the shell sends the current draft', async function (assert) {
    const svc = session(this);

    svc.open = true;
    await render(<template><SessionShell /></template>);

    await fillIn('.cds-aichat-prompt-line__field', 'via button');
    await click(findButton('Send'));

    assert
      .dom('.cds-aichat-session-shell__message--user')
      .hasText('via button');
    assert.dom(findButton('Send')).isDisabled('there is nothing left to send');
    assert.dom('.cds-aichat-prompt-line__field').isFocused();
  });

  test('a streaming assistant message shows the Processing indicator until finalized', async function (assert) {
    const svc = session(this);

    svc.open = true;
    await render(<template><SessionShell /></template>);

    const message = svc.receive('', { streaming: true });

    await settled();

    assert.dom('.cds-aichat-processing').exists();

    svc.finalizeStreaming(message.id);
    await settled();

    assert.dom('.cds-aichat-processing').doesNotExist();
  });

  test('a streaming message keeps its DOM node identity across appendChunk calls', async function (assert) {
    const svc = session(this);

    svc.open = true;
    await render(<template><SessionShell /></template>);

    const message = svc.receive('', { streaming: true });

    await settled();

    const nodeBefore = document.querySelector(
      '.cds-aichat-session-shell__message--assistant',
    );

    assert.ok(nodeBefore, 'the streaming bubble is rendered');

    svc.appendChunk(message.id, 'hello');
    await settled();
    const nodeAfterChunk1 = document.querySelector(
      '.cds-aichat-session-shell__message--assistant',
    );

    assert.strictEqual(
      nodeAfterChunk1,
      nodeBefore,
      'the DOM node survives the first appendChunk call',
    );

    svc.appendChunk(message.id, ' there');
    await settled();
    const nodeAfterChunk2 = document.querySelector(
      '.cds-aichat-session-shell__message--assistant',
    );

    assert.strictEqual(
      nodeAfterChunk2,
      nodeBefore,
      'the DOM node survives a second appendChunk call',
    );
    assert
      .dom('.cds-aichat-session-shell__message--assistant')
      .hasText('hello there');
  });

  test('the stop button cancels the active stream and hides once cancelled', async function (assert) {
    const svc = session(this);

    svc.open = true;
    await render(<template><SessionShell /></template>);

    const message = svc.receive('', { streaming: true });

    await settled();

    assert.dom('.cds-aichat-processing').exists();

    await click(findButton('Stop response'));

    assert
      .dom('.cds-aichat-processing')
      .doesNotExist('the Processing indicator disappears once cancelled');
    assert.dom(findButton('Send')).exists('the send button is back');
    assert.dom('.cds-aichat-prompt-line__field').isFocused();
    assert.strictEqual(
      svc.messages.find((m) => m.id === message.id)?.cancelled,
      true,
    );
    assert.dom('.cds-aichat-session-shell__stopped-label').exists();
  });

  test('@messagesAriaLabel and @aiEnabled are forwarded to ChatShell', async function (assert) {
    session(this).open = true;
    await render(
      <template>
        <SessionShell @messagesAriaLabel="Conversation" @aiEnabled={{true}} />
      </template>,
    );

    assert.dom('[aria-label="Conversation"]').exists();
    assert.dom('.cds-aichat-shell.ai-theme').exists();
  });

  test('@showHistory and @showWorkspace are forwarded to ChatShell', async function (assert) {
    const svc = session(this);

    svc.open = true;
    svc.showHistory = true;
    svc.showWorkspace = true;
    await render(<template><SessionShell /></template>);

    assert.dom('.cds-aichat-shell.show-history').exists();
    assert.dom('.cds-aichat-shell.show-workspace').exists();
  });

  test('isReadonly disables the send button and prevents sending', async function (assert) {
    const svc = session(this);

    svc.open = true;
    svc.isReadonly = true;
    await render(<template><SessionShell /></template>);

    assert.dom(findButton('Send')).isDisabled();

    svc.draft = 'should not send';
    await settled();
    assert.dom('.cds-aichat-prompt-line__field').isDisabled();
    // A disabled field takes no key events from a user; send one anyway.
    find('.cds-aichat-prompt-line__field')!.dispatchEvent(
      new KeyboardEvent('keydown', { key: 'Enter', bubbles: true }),
    );
    await settled();

    assert.strictEqual(
      svc.messages.length,
      0,
      'no message was added while readonly',
    );
    assert.dom('.cds-aichat-session-shell__message--user').doesNotExist();
  });

  test('a host component following the docs demo pattern (restart() + registerDestructor cleanup) does not leak a send listener across a remount', async function (assert) {
    // Mirrors session-shell.gjs.md's SessionShellDemo: seed via restart() so
    // a remount is idempotent, and unregister the 'send' listener on
    // teardown via registerDestructor, since carbon.ai-chat-session is an
    // app-wide singleton and on()/off() are manual by design.
    let replyCount = 0;

    class Host extends Component {
      @service('carbon.ai-chat-session') declare sessions: ChatSessionService;

      get session() {
        return this.sessions.default;
      }

      constructor(owner: Owner, args: object) {
        super(owner, args);
        this.session.restart();
        this.session.on('send', this.reply);
        registerDestructor(this, () => this.session.off('send', this.reply));
      }

      reply = () => {
        replyCount += 1;
      };

      <template><SessionShell /></template>
    }

    await render(<template><Host /></template>);
    session(this).open = true;
    await settled();

    await fillIn('.cds-aichat-prompt-line__field', 'first mount');
    await triggerKeyEvent('.cds-aichat-prompt-line__field', 'keydown', 'Enter');
    assert.strictEqual(
      replyCount,
      1,
      'listener fires once for the first mount',
    );

    await clearRender();
    await render(<template><Host /></template>);
    session(this).open = true;
    await settled();

    await fillIn('.cds-aichat-prompt-line__field', 'second mount');
    await triggerKeyEvent('.cds-aichat-prompt-line__field', 'keydown', 'Enter');
    assert.strictEqual(
      replyCount,
      2,
      'listener still fires exactly once per send after a remount - not twice from a leaked first-mount listener',
    );
  });

  test('two SessionShells with different @instanceId drive fully isolated conversations', async function (assert) {
    const support = registry(this).for('support');
    const sales = registry(this).for('sales');

    support.open = true;
    sales.open = true;

    await render(
      <template>
        <div data-test-widget="support">
          <SessionShell @instanceId="support" />
        </div>
        <div data-test-widget="sales">
          <SessionShell @instanceId="sales" />
        </div>
      </template>,
    );

    await fillIn(
      '[data-test-widget="support"] .cds-aichat-prompt-line__field',
      'support question',
    );
    await triggerKeyEvent(
      '[data-test-widget="support"] .cds-aichat-prompt-line__field',
      'keydown',
      'Enter',
    );

    assert
      .dom(
        '[data-test-widget="support"] .cds-aichat-session-shell__message--user',
      )
      .hasText('support question');
    assert
      .dom(
        '[data-test-widget="sales"] .cds-aichat-session-shell__message--user',
      )
      .doesNotExist(
        'sending in the support widget left the sales widget untouched',
      );
    assert.strictEqual(support.messages.length, 1);
    assert.strictEqual(sales.messages.length, 0);
  });

  test("omitting @instanceId resolves the same default session as the registry's .default", async function (assert) {
    const svc = registry(this).default;

    svc.open = true;
    await render(<template><SessionShell /></template>);

    assert.dom('.cds-aichat-shell').exists();

    await fillIn('.cds-aichat-prompt-line__field', 'no instance id');
    await triggerKeyEvent('.cds-aichat-prompt-line__field', 'keydown', 'Enter');

    assert.strictEqual(svc.messages.length, 1);
    assert.strictEqual(svc.messages[0]?.text, 'no instance id');
  });

  test('opening and closing the chat keep the focus in it', async function (assert) {
    await render(<template><SessionShell /></template>);

    await focus('.cds-aichat-launcher__button');
    await click('.cds-aichat-launcher__button');

    assert.dom('.cds-aichat-prompt-line__field').isFocused();

    await click(findButton('Close chat'));

    assert.dom('.cds-aichat-launcher__button').isFocused();
  });

  test('a read-only chat that opens focuses the history button', async function (assert) {
    session(this).isReadonly = true;
    await render(<template><SessionShell /></template>);

    await focus('.cds-aichat-launcher__button');
    await click('.cds-aichat-launcher__button');

    assert.dom(findButton('Chat history')).isFocused();
  });

  test('opening or closing the chat from outside it leaves the focus alone', async function (assert) {
    await render(
      <template>
        <button type="button" data-test-outside>Outside</button>
        <SessionShell />
      </template>,
    );
    await focus('[data-test-outside]');

    session(this).toggleOpen();
    await settled();

    assert.dom('[data-test-outside]').isFocused('as it opens');

    session(this).toggleOpen();
    await settled();

    assert.dom('[data-test-outside]').isFocused('as it closes');
  });

  module('<:history> integration', () => {
    test('closing the history beside the messages focuses its button', async function (assert) {
      session(this).open = true;
      session(this).showHistory = true;
      await render(
        <template>
          <div {{style inlineSize="900px" blockSize="500px"}}>
            <SessionShell />
          </div>
        </template>,
      );

      for (const name of ['Close chat history', 'New chat']) {
        if (!session(this).showHistory) {
          await click(findButton('Chat history'));
        }

        await waitUntil(() => find('.cds-aichat-history-shell'));
        await click(findButton(name));

        assert.dom(findButton('Chat history')).isFocused(name);
      }
    });

    test('cancelling or confirming a delete keeps the focus in the history', async function (assert) {
      const items = tracked([
        { id: '1', name: 'One' },
        { id: '2', name: 'Two' },
        { id: '3', name: 'Three' },
      ]);

      const onDelete = (id: string) => {
        items.value = items.value.filter((item) => item.id !== id);
      };

      session(this).open = true;
      session(this).showHistory = true;
      await render(
        <template>
          <div {{style inlineSize="900px" blockSize="500px"}}>
            <SessionShell
              @historyItems={{items.value}}
              @onHistoryItemDelete={{onDelete}}
            />
          </div>
        </template>,
      );
      await waitUntil(() => find('.cds-aichat-history-shell'));

      const panel = '.cds-aichat-history-delete-panel';

      const askToDelete = async (name: string) => {
        const row = findAll('.cds--side-nav__link-text')
          .find((text) => text.textContent?.trim() === name)!
          .closest('li')!;

        await click(row.querySelector('.cds--overflow-menu')!);
        await click('.cds--overflow-menu-options__option:last-child button');
      };

      await askToDelete('Two');
      await click(`${panel} button:first-child`);

      assert.strictEqual(
        document.activeElement,
        findAll('.cds--overflow-menu')[1],
        'Cancel goes back to the menu button',
      );

      for (const [name, next] of [
        ['Two', 'Three'],
        ['Three', 'One'],
      ] as const) {
        await askToDelete(name);
        await click(`${panel} button:last-child`);

        assert.dom(document.activeElement).hasText(next, `after ${name}`);
      }

      await askToDelete('One');
      await click(`${panel} button:last-child`);

      assert
        .dom('.cds-aichat-history-toolbar__new-chat')
        .isFocused('with none left');
    });

    test('the header history button toggles the panel open and closed', async function (assert) {
      session(this).open = true;
      await render(<template><SessionShell /></template>);

      assert.dom('.cds-aichat-shell__history').doesNotExist();

      await click(findButton('Chat history'));
      assert.dom('.cds-aichat-shell__history').exists();
      assert.true(session(this).showHistory);

      await click(findButton('Chat history'));
      assert.dom('.cds-aichat-shell__history').doesNotExist();
    });

    test('the default assembly renders @historyItems and forwards selection', async function (assert) {
      const svc = session(this);

      svc.open = true;
      svc.showHistory = true;
      const calls: string[] = [];
      const items = [
        { id: '1', name: 'Trip planning' },
        { id: '2', name: 'Recipe ideas' },
      ];
      const onSelect = (id: string) => calls.push(id);

      await render(
        <template>
          <SessionShell
            @historyItems={{items}}
            @selectedHistoryItemId="1"
            @onHistoryItemSelect={{onSelect}}
          />
        </template>,
      );

      assert.dom('.cds-aichat-history-panel-item').exists({ count: 2 });
      assert.dom('.cds--side-nav__link--current').hasText('Trip planning');

      await click('.cds--side-nav__link:not(.cds--side-nav__link--current)');
      assert.deepEqual(calls, ['2']);
    });

    test('the toolbar new-chat action restarts the session and closes the history panel', async function (assert) {
      const svc = session(this);

      svc.open = true;
      svc.showHistory = true;
      svc.send('leftover message');
      await render(<template><SessionShell /></template>);

      await click('.cds-aichat-history-toolbar__new-chat');

      assert.strictEqual(
        svc.messages.length,
        0,
        'restart() cleared the conversation',
      );
      assert.false(
        svc.showHistory,
        'the history panel closed back to the live conversation',
      );
    });

    test('the header close button closes the history panel without closing the whole shell', async function (assert) {
      const svc = session(this);

      svc.open = true;
      svc.showHistory = true;
      await render(<template><SessionShell /></template>);

      await click('.cds-aichat-history-header__close-button');

      assert.false(svc.showHistory);
      assert.true(svc.open, 'the shell itself stays open');
    });

    test('rename and delete forward to @onHistoryItemRename/@onHistoryItemDelete', async function (assert) {
      const svc = session(this);

      svc.open = true;
      svc.showHistory = true;
      const renameCalls: Array<[string, string]> = [];
      const deleteCalls: string[] = [];
      const items = [{ id: '1', name: 'Trip planning' }];
      const onRename = (id: string, name: string) =>
        renameCalls.push([id, name]);
      const onDelete = (id: string) => deleteCalls.push(id);

      await render(
        <template>
          <SessionShell
            @historyItems={{items}}
            @onHistoryItemRename={{onRename}}
            @onHistoryItemDelete={{onDelete}}
          />
        </template>,
      );

      await click('.cds--overflow-menu');
      await click('.cds--overflow-menu-options__option:first-child button');
      assert
        .dom('.cds-aichat-history-panel-item-input')
        .exists('menu action switched the item into rename mode');

      await fillIn(
        '.cds-aichat-history-panel-item-input input',
        'Renamed chat',
      );
      await click('.cds-aichat-history-panel-item-input__save');
      assert.deepEqual(renameCalls, [['1', 'Renamed chat']]);

      await click('.cds--overflow-menu');
      await click('.cds--overflow-menu-options__option:last-child button');
      assert
        .dom('.cds-aichat-history-delete-panel')
        .exists('menu action opened the delete-confirm overlay');

      await click('.cds-aichat-history-delete-panel button:last-child');
      assert.deepEqual(deleteCalls, ['1']);
      assert.dom('.cds-aichat-history-delete-panel').doesNotExist();
    });

    test("rename and delete work in the app's language, which they follow", async function (assert) {
      const svc = session(this);
      const language = tracked('de');
      const german: Record<string, string> = {
        'carbon.ai-chat.session-shell.rename': 'Umbenennen',
        'carbon.ai-chat.session-shell.delete': 'Löschen',
      };

      this.owner.lookup('service:carbon.i18n').configure({
        translate: (id) => (language.value === 'de' ? german[id] : undefined),
      });
      svc.open = true;
      svc.showHistory = true;
      const items = [{ id: '1', name: 'Trip planning' }];
      const actions = () =>
        findAll('.cds--overflow-menu-options__option').map((option) =>
          option.textContent.trim(),
        );

      await render(
        <template><SessionShell @historyItems={{items}} /></template>,
      );

      await click('.cds--overflow-menu');
      assert.deepEqual(actions(), ['Umbenennen', 'Löschen']);
      await click('.cds--overflow-menu-options__option:last-child button');
      assert.dom('.cds-aichat-history-delete-panel').exists();
      await click('.cds-aichat-history-delete-panel button');

      language.value = 'en';
      await settled();
      await click('.cds--overflow-menu');
      assert.deepEqual(actions(), ['Rename', 'Delete']);
      await click('.cds--overflow-menu-options__option:first-child button');
      assert.dom('.cds-aichat-history-panel-item-input').exists();
    });

    test('closing the panel via the header toggle (not Cancel/Confirm) resets a pending delete so reopening does not resurrect it', async function (assert) {
      const svc = session(this);

      svc.open = true;
      svc.showHistory = true;
      const items = [{ id: '1', name: 'Trip planning' }];

      await render(
        <template><SessionShell @historyItems={{items}} /></template>,
      );

      await click('.cds--overflow-menu');
      await click('.cds--overflow-menu-options__option:last-child button');
      assert
        .dom('.cds-aichat-history-delete-panel')
        .exists('delete-confirm overlay opened');

      // Leave via the header's history toggle instead of Cancel/Confirm.
      await click(findButton('Chat history'));
      assert.dom('.cds-aichat-shell__history').doesNotExist();

      await click(findButton('Chat history'));
      assert.dom('.cds-aichat-shell__history').exists();
      assert
        .dom('.cds-aichat-history-delete-panel')
        .doesNotExist(
          'reopening the panel does not resurrect the stale delete-confirm overlay',
        );
    });

    test('closing the whole shell while mid-rename resets it so reopening the panel starts clean', async function (assert) {
      const svc = session(this);

      svc.open = true;
      svc.showHistory = true;
      const items = [{ id: '1', name: 'Trip planning' }];

      await render(
        <template><SessionShell @historyItems={{items}} /></template>,
      );

      await click('.cds--overflow-menu');
      await click('.cds--overflow-menu-options__option:first-child button');
      assert
        .dom('.cds-aichat-history-panel-item-input')
        .exists('menu action switched the item into rename mode');

      // Close the whole shell via the service directly (not a real click on
      // a different element) so the rename input's own blur-triggered
      // auto-cancel - a real click elsewhere would naturally shift focus
      // and trigger that unrelated path first - can't mask whether
      // `renamingId` itself actually got reset on teardown.
      svc.toggleOpen();
      await settled();
      assert.dom('.cds-aichat-launcher').exists();

      // Reopening leaves `showHistory` as it was (the session doesn't reset
      // it), so the history panel - and, without the fix, the stale rename
      // input inside it - is visible again immediately.
      svc.toggleOpen();
      await settled();
      assert.dom('.cds-aichat-shell__history').exists();
      assert
        .dom('.cds-aichat-history-panel-item-input')
        .doesNotExist('reopening does not resurrect the stale rename input');
    });

    test('shows the history in a panel while it does not fit', async function (assert) {
      const svc = session(this);
      const width = tracked('400px');
      const items = [{ id: '1', name: 'Trip planning' }];
      const panel = '.cds-aichat-panel:not([data-internal-panel])';
      const announced = () =>
        findAll('.cds-aichat-shell > [aria-live]')
          .map((region) => region.textContent)
          .join('');

      svc.open = true;
      await render(
        <template>
          <div {{style inlineSize=width.value blockSize="400px"}}>
            <SessionShell @historyItems={{items}} />
          </div>
        </template>,
      );
      assert.dom(panel).hasClass('cds-aichat-panel--closed');

      await click(findButton('Chat history'));
      assert.dom('.cds-aichat-shell__history').doesNotExist();
      assert.dom(panel).hasClass('cds-aichat-panel--open');
      assert
        .dom(`${panel} [role="dialog"]`)
        .hasAttribute('aria-label', 'Chat history');
      assert.dom(`${panel} .cds-aichat-history-panel-item`).exists();
      assert
        .dom('.cds-aichat-shell')
        .hasStyle({ height: '400px' }, 'the shell fills its frame');
      assert
        .dom('.cds-aichat-history-shell')
        .hasStyle({ borderEndEndRadius: '8px', borderStartEndRadius: '0px' });

      await click('.cds--overflow-menu');
      await click('.cds--overflow-menu-options__option:last-child button');
      assert.dom('.cds-aichat-history-delete-panel').exists();

      await click('.cds-aichat-history-header__close-button');
      assert.false(svc.showHistory);
      assert.dom(panel).hasClass('cds-aichat-panel--closed');
      assert.dom('.cds-aichat-history-panel-item').doesNotExist();

      await click(findButton('Chat history'));
      assert.dom('.cds-aichat-history-delete-panel').doesNotExist();
      assert.strictEqual(announced(), 'Panel opened');

      width.value = '700px';
      await settled();
      await waitForAnimationFrame();
      await settled();
      assert.dom('.cds-aichat-shell__history').exists();
      assert.dom('.cds-aichat-history-panel-item').exists({ count: 1 });
      assert.dom(panel).hasClass('cds-aichat-panel--closed');

      width.value = '400px';
      await settled();
      await waitForAnimationFrame();
      await settled();
      assert.dom('.cds-aichat-shell__history').doesNotExist();
      assert.dom(`${panel} .cds-aichat-history-panel-item`).exists();
      assert.notStrictEqual(
        announced(),
        'Conversation history is now hidden',
        'it still shows',
      );
    });

    test('a history that already shows is open at once in its panel', async function (assert) {
      const svc = session(this);
      const panel = '.cds-aichat-panel:not([data-internal-panel])';
      const items = [{ id: '1', name: 'Trip planning' }];
      const announced = () =>
        findAll('.cds-aichat-shell > [aria-live]')
          .map((region) => region.textContent)
          .join('');
      const opening: string[] = [];
      const closing: number[] = [];
      const observer = new MutationObserver(() => {
        const name = find(panel)?.className ?? '';

        if (name.includes('--opening')) {
          opening.push(name);
        } else if (name.includes('--closing')) {
          closing.push(findAll('.cds-aichat-history-panel-item').length);
        }
      });

      observer.observe(document.querySelector('#ember-testing')!, {
        attributeFilter: ['class'],
        childList: true,
        subtree: true,
      });

      svc.open = true;
      svc.showHistory = true;
      await render(
        <template>
          <div {{style inlineSize="400px" blockSize="400px"}}>
            <SessionShell @historyItems={{items}} />
          </div>
        </template>,
      );
      assert.dom(panel).hasClass('cds-aichat-panel--open');
      assert.dom('.cds-aichat-history-panel-item').exists({ count: 1 });
      assert.strictEqual(announced(), '');

      await click(findButton('Close chat'));
      await click('.cds-aichat-launcher__button');
      assert.dom(panel).hasClass('cds-aichat-panel--open');
      assert.strictEqual(announced(), '');
      assert.deepEqual(opening, []);

      await click('.cds-aichat-history-header__close-button');
      assert.dom(panel).hasClass('cds-aichat-panel--closed');
      assert.dom('.cds-aichat-history-panel-item').doesNotExist();
      assert.strictEqual(announced(), 'Panel closed');
      assert.strictEqual(closing[0], 1, 'it slides out with its content');
      observer.disconnect();
    });

    test('a <:history> block overrides the default assembly entirely', async function (assert) {
      session(this).open = true;
      session(this).showHistory = true;

      await render(
        <template>
          <SessionShell
            @historyItems={{array (hash id="1" name="Trip planning")}}
          >
            <:history><div class="custom-history">Custom history content</div></:history>
          </SessionShell>
        </template>,
      );

      assert.dom('.custom-history').hasText('Custom history content');
      assert.dom('.cds-aichat-history-shell').doesNotExist();
    });
  });
});
