import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  click,
  fillIn,
  find,
  findAll,
  triggerEvent,
  triggerKeyEvent,
  settled,
  clearRender,
  waitUntil,
  focus,
} from '@ember/test-helpers';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { registerDestructor } from '@ember/destroyable';
import { trackedObject } from '@ember/reactive/collections';
import { service } from '@ember/service';
import { resetCodeMirrorRuntimeForTests } from '#src/components/ai-chat/-code-snippet/codemirror-loader.ts';
import SessionShell from '#src/components/ai-chat/session-shell.gts';
import { findButton, waitForAnimationFrame } from '../../helpers';
import style from 'ember-style-modifier';

import type { SessionShellSignature } from '#src/components/ai-chat/session-shell.gts';
import type { TestContext } from '@ember/test-helpers';
import type Owner from '@ember/owner';
import type ChatSessionService from '#src/services/ai-chat-session.ts';

const CHATS = [
  { id: '1', name: 'Trip planning' },
  { id: '2', name: 'Recipe ideas' },
];

const PICTURE =
  'data:image/gif;base64,R0lGODlhAQABAAAAACH5BAEKAAEALAAAAAABAAEAAAICTAEAOw==';

// Without the sender's name.
const textOf = (role: 'user' | 'assistant') =>
  `.cds-aichat-session-shell__message--${role} .cds-aichat-message-item-shell__content`;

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

    assert.dom(textOf('user')).hasText('hello there');
    assert.strictEqual(session(this).draft, '');
  });

  test('the send button in the shell sends the current draft', async function (assert) {
    const svc = session(this);

    svc.open = true;
    await render(<template><SessionShell /></template>);

    await fillIn('.cds-aichat-prompt-line__field', 'via button');
    await click(findButton('Send'));

    assert.dom(textOf('user')).hasText('via button');
    assert.dom(findButton('Send')).isDisabled('there is nothing left to send');
    assert.dom('.cds-aichat-prompt-line__field').isFocused();
  });

  test('a streaming assistant message shows the Processing indicator until its text arrives', async function (assert) {
    const svc = session(this);

    svc.open = true;
    await render(<template><SessionShell /></template>);

    const message = svc.receive('', { streaming: true });

    await settled();

    assert.dom('.cds-aichat-processing').exists();

    svc.appendChunk(message.id, 'Hello');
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
    assert.dom(textOf('assistant')).hasText('hello there');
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
    assert
      .dom('.cds-aichat-session-shell__stopped')
      .hasText('Response stopped');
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

  test('@showFrame and @cornerAll are forwarded to ChatShell', async function (assert) {
    session(this).open = true;
    await render(
      <template>
        <SessionShell @showFrame={{true}} @cornerAll="round" />
      </template>,
    );

    assert
      .dom('.cds-aichat-shell')
      .doesNotHaveClass('frameless')
      .hasClass('round-start-start');
  });

  test('@showHistory and @showWorkspace are forwarded to ChatShell', async function (assert) {
    const svc = session(this);

    svc.open = true;
    svc.showHistory = true;
    svc.showWorkspace = true;
    await render(<template><SessionShell @historyItems={{CHATS}} /></template>);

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
      .dom(`[data-test-widget="support"] ${textOf('user')}`)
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

  test('messages are Markdown, with who sent them', async function (assert) {
    const svc = session(this);

    svc.open = true;
    svc.send('Is it **sunny**?');
    svc.receive('Yes, *very*.');

    const state = trackedObject<SessionShellSignature['Args']>({});

    await render(
      <template>
        <SessionShell
          @assistantName={{state.assistantName}}
          @assistantAvatarUrl={{state.assistantAvatarUrl}}
        />
      </template>,
    );

    assert.dom('[class*="message--user"] strong').hasText('sunny');
    assert.dom('[class*="message--assistant"] em').hasText('very');
    assert
      .dom('[class*="message--assistant"] .cds-aichat-message-byline__label')
      .hasText('Assistant');
    assert.dom('.cds-aichat-session-shell__avatar').exists();

    state.assistantName = 'Weather';
    state.assistantAvatarUrl = PICTURE;
    await settled();

    assert
      .dom('[class*="message--assistant"] .cds-aichat-message-byline__label')
      .hasText('Weather');
    assert
      .dom('.cds-aichat-message-byline__avatar img')
      .hasAttribute('src', PICTURE);
  });

  test('a <:message> block draws the messages', async function (assert) {
    const svc = session(this);

    svc.open = true;
    svc.send('Hi');

    const answer = svc.receive('', { streaming: true });

    await render(
      <template>
        <SessionShell>
          <:message as |message Message|>
            {{#if (eq message.role "assistant")}}
              <Message data-test-answer>
                <:reasoning><button type="button">Steps</button></:reasoning>
                <:default><p data-test-text>{{message.text}}!</p></:default>
                <:footer>Was this helpful?</:footer>
              </Message>
            {{else}}
              <Message />
            {{/if}}
          </:message>
        </SessionShell>
      </template>,
    );

    const text = find('[data-test-text]');

    assert.dom(textOf('user')).hasText('Hi');
    assert
      .dom('[data-test-answer] .cds-aichat-message-byline__reasoning')
      .hasText('|Steps');
    assert
      .dom('.cds-aichat-message-item-shell__footer', find('[data-test-answer]'))
      .hasText('Was this helpful?');

    svc.appendChunk(answer.id, 'Hello');
    await settled();

    assert.dom('[data-test-text]').hasText('Hello!');
    assert.strictEqual(find('[data-test-text]'), text, 'updated in place');

    svc.cancelStreaming();
    await settled();

    assert
      .dom('[data-test-answer] .cds-aichat-session-shell__stopped')
      .exists('a stopped answer says so');
  });

  test('a <:homeScreen> block shows until the first message', async function (assert) {
    const svc = session(this);

    svc.open = true;
    await render(
      <template>
        <SessionShell>
          <:homeScreen as |send|>
            <button
              type="button"
              data-test-starter
              {{on "click" (fn send "What can you do?")}}
            >What can you do?</button>
          </:homeScreen>
        </SessionShell>
      </template>,
    );

    assert.dom('.cds-aichat-messages-shell').doesNotExist();

    await focus('[data-test-starter]');
    await click('[data-test-starter]');

    assert.dom('[data-test-starter]').doesNotExist();
    assert.dom(textOf('user')).hasText('What can you do?');
    assert.dom('.cds-aichat-prompt-line__field').isFocused();

    svc.restart();
    await settled();

    assert.dom('[data-test-starter]').exists('a new chat starts with it');
  });

  test('the arrow keys move between the messages', async function (assert) {
    const svc = session(this);

    svc.open = true;
    svc.send('Hi');
    svc.receive('Hello');
    svc.receive('How can I help?');
    await render(<template><SessionShell /></template>);

    const handles = findAll('.cds-aichat-session-shell__message-handle');

    assert.deepEqual(
      handles.map((handle) => (handle as HTMLElement).tabIndex),
      [-1, -1, 0],
      'the newest one is a tab stop',
    );

    await focus(handles[2]!);
    await triggerKeyEvent(handles[2]!, 'keydown', 'ArrowDown');
    assert.dom(handles[2]).isFocused('there is none after it');
    assert.dom(handles[2]).hasAria('label', 'Assistant said');
    assert
      .dom(`#${handles[2]!.getAttribute('aria-describedby')}`)
      .hasText('How can I help?');
    await triggerKeyEvent(handles[2]!, 'keydown', 'ArrowUp');
    assert.dom(handles[1]).isFocused();
    await triggerKeyEvent(handles[1]!, 'keydown', 'Home');
    assert.dom(handles[0]).isFocused();
    await triggerKeyEvent(handles[0]!, 'keydown', 'End');
    assert.dom(handles[2]).isFocused();

    await click(handles[0]!);
    assert
      .dom('.cds-aichat-session-shell > [aria-live]:nth-of-type(2)')
      .hasText('You said Hi', 'read again');

    await triggerKeyEvent(handles[0]!, 'keydown', 'Escape');
    assert.dom('.cds-aichat-prompt-line__field').isFocused();

    svc.receive('Anything else?');
    await settled();
    assert.dom(handles[2]).hasAttribute('tabindex', '-1');
    assert
      .dom(findAll('.cds-aichat-session-shell__message-handle').at(-1))
      .hasAttribute('tabindex', '0', 'the new one is the tab stop');

    svc.isReadonly = true;
    await settled();
    await focus(handles[0]!);
    await triggerKeyEvent(handles[0]!, 'keydown', 'Escape');
    assert
      .dom(findButton('Close chat'))
      .isFocused("a read-only chat's input can't take it");
  });

  module('what screen readers hear', () => {
    const said = () =>
      findAll('.cds-aichat-session-shell > [aria-live="polite"]')
        .map((region) => region.textContent)
        .join('');

    test('each answer once, when it is done', async function (assert) {
      const svc = session(this);

      svc.open = true;
      await render(<template><SessionShell @assistantName="Ada" /></template>);

      svc.send('Hi');
      await settled();
      assert.strictEqual(said(), '', 'not what the user sent');

      const answer = svc.receive('', { streaming: true });

      svc.appendChunk(answer.id, 'It is **sunny**\n\n');
      await settled();
      assert.strictEqual(said(), '', 'nothing while it streams');

      svc.appendChunk(answer.id, '- today');
      svc.finalizeStreaming(answer.id);
      await settled();
      assert.strictEqual(said(), 'Ada said It is sunny today');

      svc.send('Thanks');
      await settled();
      svc.receive('It is sunny today');
      await settled();
      assert.strictEqual(said(), 'Ada said It is sunny today', 'said again');
      assert
        .dom('.cds-aichat-session-shell > [aria-live]:nth-of-type(2)')
        .hasText('Ada said It is sunny today', 'in another region');
    });

    test('an answer that came while the chat was closed, as it opens', async function (assert) {
      session(this).receive('Welcome');
      await render(<template><SessionShell /></template>);
      assert.strictEqual(said(), '');

      await click('.cds-aichat-launcher__button');
      assert.strictEqual(said(), 'Assistant said Welcome');

      await click(findButton('Close chat'));
      await click('.cds-aichat-launcher__button');
      assert
        .dom('.cds-aichat-session-shell > [aria-live]:nth-of-type(1)')
        .hasText('Assistant said Welcome', 'not said again');
    });

    test('that an answer was stopped, and no restored ones', async function (assert) {
      const svc = session(this);
      const storage = new Map([
        [
          'chat',
          JSON.stringify({
            version: 1,
            messages: [{ id: 'old', role: 'assistant', text: 'Old' }],
            draft: '',
            open: true,
          }),
        ],
      ]);

      svc.enablePersistence(
        {
          getItem: (key) => storage.get(key) ?? null,
          setItem: () => {},
          removeItem: () => {},
        },
        'chat',
      );
      await render(<template><SessionShell /></template>);
      assert.dom(textOf('assistant')).hasText('Old');
      assert.strictEqual(said(), '');

      svc.receive('It', { streaming: true });
      svc.cancelStreaming();
      await settled();
      assert.strictEqual(said(), 'Assistant said It Response stopped');
    });

    test('the code in an answer, and nothing for an empty one', async function (assert) {
      const svc = session(this);

      resetCodeMirrorRuntimeForTests();
      svc.open = true;
      await render(<template><SessionShell /></template>);

      svc.receive('');
      await settled();
      assert.strictEqual(said(), '');

      svc.receive('Run this:\n\n```js\nstart();\n```');
      await settled();
      assert.true(
        /^Assistant said Run this: .* start \( \) ;$/.test(said()),
        said(),
      );
    });

    test('an answer once, in two shells with the same session', async function (assert) {
      const svc = session(this);

      svc.open = true;
      await render(
        <template>
          <SessionShell />
          <SessionShell />
        </template>,
      );
      svc.receive('Hello');
      await settled();

      const ids = findAll('.cds-aichat-session-shell__message').map(
        ({ id }) => id,
      );

      assert.strictEqual(said(), 'Assistant said Hello');
      assert.strictEqual(new Set(ids).size, 2, "each message's id is unique");
    });
  });

  test('opening and closing the chat keep the focus in it', async function (assert) {
    await render(<template><SessionShell /></template>);

    await focus('.cds-aichat-launcher__button');
    await click('.cds-aichat-launcher__button');

    assert.dom('.cds-aichat-prompt-line__field').isFocused();

    await click(findButton('Close chat'));

    assert.dom('.cds-aichat-launcher__button').isFocused();
  });

  test('a read-only chat that opens focuses the history button, else the close button', async function (assert) {
    const items = tracked<typeof CHATS | undefined>(CHATS);

    session(this).isReadonly = true;
    await render(
      <template><SessionShell @historyItems={{items.value}} /></template>,
    );

    for (const name of ['Chat history', 'Close chat']) {
      await focus('.cds-aichat-launcher__button');
      await click('.cds-aichat-launcher__button');

      assert.dom(findButton(name)).isFocused();

      await click(findButton('Close chat'));
      items.value = undefined;
      await settled();
    }
  });

  test('its buttons are in the header, which a <:header> block gives a title', async function (assert) {
    session(this).open = true;
    await render(
      <template>
        <div {{style inlineSize="390px" blockSize="500px"}}>
          <SessionShell @historyItems={{CHATS}}>
            <:header as |Header|>
              <Header @headerTitle="Operations" @headerName="Assistant" />
            </:header>
          </SessionShell>
        </div>
      </template>,
    );

    const actions = find('.cds-aichat-toolbar__fixed-actions')!;
    const title = find(
      '.cds-aichat-toolbar__title .cds-aichat-truncated-text',
    )!;

    assert.true(actions.contains(findButton('Chat history')));
    assert.true(actions.contains(findButton('Close chat')));
    assert.dom(title).includesText('Assistant');
    assert.true(
      [title, ...title.querySelectorAll('*')].every(
        (element) => element.scrollWidth <= element.clientWidth + 1,
      ),
      'the title fits on a phone',
    );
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

  module('files', () => {
    const LOG = new File(['line'], 'app.log', { type: 'text/plain' });

    const addFiles = (...files: File[]) =>
      triggerEvent('input[type="file"]', 'change', { files });

    const chips = () =>
      findAll(
        '.cds-aichat-prompt-line-shell__file-uploads .cds--file-filename',
      ).map((name) => name.textContent.trim());

    test('there is no button for them without @upload', async function (assert) {
      session(this).open = true;
      await render(<template><SessionShell /></template>);

      assert.dom('input[type="file"]').doesNotExist();
      assert
        .dom('.cds-aichat-prompt-line-shell__file-uploads')
        .hasStyle({ marginTop: '0px' });
    });

    test('the button opens the file picker, which takes what @upload says', async function (assert) {
      const upload = {
        accept: '.log',
        maxFiles: 1,
        onFileUpload: () => Promise.resolve(),
      };

      session(this).open = true;
      await render(<template><SessionShell @upload={{upload}} /></template>);

      const picker = find('input[type="file"]') as HTMLInputElement;

      picker.addEventListener('click', (event) => {
        assert.step('open');
        event.preventDefault();
      });
      await click(findButton('Add files to upload'));

      assert.verifySteps(['open']);
      assert
        .dom(picker)
        .hasAttribute('accept', '.log')
        .doesNotHaveAttribute('multiple');

      await addFiles(LOG);

      assert.dom(findButton('Add files to upload')).isDisabled();
      assert
        .dom('.cds-aichat-prompt-line__field')
        .isFocused('as the button that had it is disabled');
    });

    test('sends the files with the message, which lists them', async function (assert) {
      let finish!: () => void;
      const upload = {
        onFileUpload: () =>
          new Promise<void>((resolve) => {
            finish = resolve;
          }),
      };

      session(this).open = true;
      await render(<template><SessionShell @upload={{upload}} /></template>);
      await addFiles(LOG);

      assert.deepEqual(chips(), ['app.log']);
      assert.dom(findButton('Send')).isDisabled('it is still uploading');

      finish();
      await settled();
      await click(findButton('Send'));

      assert.deepEqual(chips(), []);
      assert
        .dom(
          '.cds-aichat-session-shell__message--user [aria-label="Attachments"]',
        )
        .hasText('app.log');
      assert
        .dom(`${textOf('user')} .cds-aichat-user-message-content`)
        .doesNotExist('it has no text');
      assert
        .dom('.cds-aichat-session-shell__message-handle')
        .hasAttribute(
          'aria-describedby',
          new RegExp(
            `-content ${find('[aria-label="Attachments"]')?.parentElement?.id}$`,
          ),
        );
    });

    test('says why a file failed, until it is removed', async function (assert) {
      const upload = {
        onFileUpload: () => Promise.reject(new Error('The disk is full.')),
      };

      session(this).open = true;
      await render(<template><SessionShell @upload={{upload}} /></template>);
      await fillIn('.cds-aichat-prompt-line__field', 'Here');
      await addFiles(LOG);

      assert
        .dom('.cds-aichat-error-message')
        .hasText(
          'File upload error: app.logThe disk is full. Remove the attachment and try again.',
        );
      assert
        .dom('.cds-aichat-prompt-line-shell')
        .hasClass('cds-aichat-prompt-line-shell--has-error');
      assert
        .dom('.cds-aichat-prompt-line-shell__file-uploads')
        .includesText(
          'File upload error. The disk is full. Remove the attachment and try again.',
          'and tells screen readers',
        );
      assert.dom(findButton('Send')).isDisabled();

      await click(findButton('Remove app.log'));

      assert.dom('.cds-aichat-error-message').doesNotExist();
      assert.dom(findButton('Send')).isEnabled();
      assert.dom('.cds-aichat-prompt-line__field').isFocused();
    });

    test("says which files don't fit, once, until the user goes on", async function (assert) {
      const upload = {
        accept: '.log',
        maxFileSizeBytes: 2048,
        maxFiles: 1,
        onFileUpload: () => Promise.resolve(),
      };

      session(this).open = true;
      await render(<template><SessionShell @upload={{upload}} /></template>);
      await addFiles(
        new File(['x'], 'run.exe'),
        new File(['x'.repeat(2049)], 'large.log'),
        LOG,
        new File(['x'], 'b.log'),
        new File(['x'], 'c.log'),
      );

      const refusal =
        'run.exe is not a supported file type. large.log is larger than 2 kB. You can attach at most 1 file.';

      assert.deepEqual(chips(), ['app.log']);
      assert
        .dom('.cds-aichat-error-message')
        .hasText(`File upload error${refusal}`);
      assert.true(
        findAll('.cds-aichat-session-shell > [aria-live="assertive"]').some(
          (region) => region.textContent === refusal,
        ),
        'screen readers hear it',
      );

      await click(findButton('Send'));

      assert.dom('.cds-aichat-error-message').doesNotExist();
    });

    test('says what an app adds without @upload has to fit', async function (assert) {
      const chat = session(this);

      chat.open = true;
      await render(<template><SessionShell /></template>);
      chat.addFiles([LOG, LOG, LOG], {
        maxFiles: 2,
        onFileUpload: () => Promise.resolve(),
      });
      await settled();

      assert
        .dom('.cds-aichat-error-message')
        .hasText('File upload errorYou can attach at most 2 files.');
    });

    test('a read-only chat takes none', async function (assert) {
      const upload = { onFileUpload: () => Promise.resolve() };

      session(this).open = true;
      session(this).isReadonly = true;
      await render(<template><SessionShell @upload={{upload}} /></template>);

      assert.dom(findButton('Add files to upload')).isDisabled();
    });

    test('an <:attachment> block replaces them', async function (assert) {
      const chat = session(this);

      chat.open = true;
      chat.addFiles([LOG], { onFileUpload: () => Promise.resolve() });
      await settled();
      chat.send();
      await render(
        <template>
          <SessionShell>
            <:message as |message Message|>
              <Message>
                <:attachment>
                  <span data-test-count>{{message.attachments.length}}</span>
                </:attachment>
              </Message>
            </:message>
          </SessionShell>
        </template>,
      );

      assert.dom('[data-test-count]').hasText('1');
      assert
        .dom('.cds-aichat-session-shell__message-handle')
        .hasAttribute(
          'aria-describedby',
          new RegExp(
            `-content ${find('[data-test-count]')?.parentElement?.id}$`,
          ),
        );
      assert.dom('.cds-aichat-file-upload-item').doesNotExist();
    });
  });

  test('closing the workspace over the chat focuses the input when nothing else can take it', async function (assert) {
    const chat = session(this);
    const showButton = tracked(true);

    chat.open = true;
    await render(
      <template>
        <div {{style inlineSize="400px" blockSize="500px"}}>
          <SessionShell>
            <:homeScreen>
              {{#if showButton.value}}
                <button type="button" data-test-open>Open</button>
              {{/if}}
            </:homeScreen>
            <:workspace>
              <button type="button" data-test-close>Close</button>
            </:workspace>
          </SessionShell>
        </div>
      </template>,
    );
    await focus('[data-test-open]');
    chat.toggleWorkspace();
    await settled();
    assert.dom('[data-test-close]').isFocused();

    showButton.value = false;
    chat.toggleWorkspace();
    await settled();
    await waitForAnimationFrame();
    await settled();
    assert.dom('.cds-aichat-prompt-line__field').isFocused();
  });

  module('<:history> integration', () => {
    test('there is none without past chats', async function (assert) {
      const items = tracked<typeof CHATS | undefined>(undefined);
      const names = () =>
        findAll('.cds-aichat-toolbar button').map((button) =>
          document
            .getElementById(button.getAttribute('aria-labelledby')!)
            ?.textContent.trim(),
        );

      session(this).open = true;
      session(this).showHistory = true;
      await render(
        <template><SessionShell @historyItems={{items.value}} /></template>,
      );

      assert.deepEqual(names(), ['Close chat']);
      assert.dom('.cds-aichat-history-shell').doesNotExist();

      items.value = [];
      await settled();

      assert.deepEqual(names(), ['Chat history', 'Close chat']);
      assert
        .dom('.cds-aichat-history-shell')
        .exists('an app can start with none');
    });

    test('closing the history beside the messages focuses its button', async function (assert) {
      session(this).open = true;
      session(this).showHistory = true;
      await render(
        <template>
          <div {{style inlineSize="900px" blockSize="500px"}}>
            <SessionShell @historyItems={{CHATS}} />
          </div>
        </template>,
      );

      await waitUntil(() => find('.cds-aichat-history-shell'));
      await click(findButton('Close chat history'));

      assert.dom(findButton('Chat history')).isFocused();
    });

    for (const [place, inlineSize] of [
      ['beside the messages', '900px'],
      ['in a panel', '400px'],
    ] as const) {
      test(`New chat focuses the input, with the history ${place}`, async function (assert) {
        const svc = session(this);
        const kept: string[] = [];
        const keepChat = tracked<(() => void) | undefined>(undefined);

        svc.open = true;
        await render(
          <template>
            <div {{style inlineSize=inlineSize blockSize="500px"}}>
              <SessionShell
                @historyItems={{CHATS}}
                @onNewChat={{keepChat.value}}
              />
            </div>
          </template>,
        );

        for (const message of ['First', 'Second']) {
          svc.send(message);
          svc.showHistory = true;
          await settled();
          await waitUntil(() => find('.cds-aichat-history-toolbar__new-chat'));
          await click('.cds-aichat-history-toolbar__new-chat');

          assert.dom('.cds-aichat-prompt-line__field').isFocused(message);
          assert.strictEqual(svc.showHistory, inlineSize === '900px');

          keepChat.value = () => {
            kept.push(...svc.messages.map(({ text }) => text));
          };

          await settled();
        }

        assert.deepEqual(kept, ['Second'], 'the first one restarted the chat');
        assert.strictEqual(svc.messages.length, 1, 'the app restarts it');
      });
    }

    test('searching lists the chats whose name has the text', async function (assert) {
      const names = () =>
        findAll('.cds-aichat-history-panel .cds--side-nav__link-text').map(
          (name) => name.textContent.trim(),
        );
      const count = '.cds-aichat-history-content__results-count';
      const field = '.cds-aichat-history-toolbar input';

      session(this).open = true;
      session(this).showHistory = true;
      await render(
        <template><SessionShell @historyItems={{CHATS}} /></template>,
      );

      assert.dom(count).doesNotExist();

      await fillIn(field, 'PLAN');
      assert.deepEqual(names(), ['Trip planning']);
      assert.dom(count).hasText('Results: 1');

      await fillIn(field, 'taxes');
      assert.deepEqual(names(), ['No available chats']);

      await click(findButton('Clear search'));
      assert.deepEqual(names(), ['Trip planning', 'Recipe ideas']);
      assert.dom(count).doesNotExist();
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
      await render(
        <template><SessionShell @historyItems={{CHATS}} /></template>,
      );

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

    test('the header close button closes the history panel without closing the whole shell', async function (assert) {
      const svc = session(this);

      svc.open = true;
      svc.showHistory = true;
      await render(
        <template><SessionShell @historyItems={{CHATS}} /></template>,
      );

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

    test('selecting a chat closes the panel, but not a history beside the messages', async function (assert) {
      const svc = session(this);
      const width = tracked('900px');
      const calls: string[] = [];
      const onSelect = (id: string) => calls.push(id);

      svc.open = true;
      svc.showHistory = true;
      await render(
        <template>
          <div {{style inlineSize=width.value blockSize="500px"}}>
            <SessionShell
              @historyItems={{CHATS}}
              @onHistoryItemSelect={{onSelect}}
            />
          </div>
        </template>,
      );

      await waitUntil(() => find('.cds-aichat-history-shell'));
      assert.dom('.cds-aichat-history-shell').hasStyle({ borderWidth: '1px' });
      await click('.cds--side-nav__link');
      assert.true(svc.showHistory);

      width.value = '400px';
      await settled();
      await waitForAnimationFrame();
      await settled();
      assert
        .dom('.cds-aichat-history-shell')
        .hasStyle({ borderWidth: '0px' }, 'the shell has one');
      await click('.cds--side-nav__link');
      assert.false(svc.showHistory);
      assert.deepEqual(calls, ['1', '1']);
      assert.dom(findButton('Chat history')).isFocused();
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

      await render(
        <template>
          <SessionShell>
            <:history><div class="custom-history">Custom history content</div></:history>
          </SessionShell>
        </template>,
      );
      await click(findButton('Chat history'));

      assert.dom('.custom-history').hasText('Custom history content');
      assert.dom('.cds-aichat-history-shell').doesNotExist();
    });
  });
});
