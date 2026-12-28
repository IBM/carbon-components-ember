import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { find, findAll, focus, render, settled } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import ChatPanel from '#src/components/ai-chat/chat-panel.gts';
import ChatShell from '#src/components/ai-chat/chat-shell.gts';
import Layer from '#src/components/layer.gts';
import { waitForAnimationFrame } from '../../helpers';
import style from 'ember-style-modifier';

const HISTORY = '.cds-aichat-shell__history';
const INLINE = '.cds-aichat-shell__workspace:not([hidden])';
const PANEL = '.cds-aichat-panel[data-internal-panel]';
const slot = (name: string) => `[data-panel-slot="${name}"]`;

class State {
  @tracked width = 900;
  @tracked history = false;
  @tracked workspace = false;
  @tracked animated = false;
  fallbacks = 0;

  focusFallback = () => {
    this.fallbacks++;
  };

  get inlineSize() {
    return `${this.width}px`;
  }

  get transition() {
    return this.animated ? 'inline-size 200ms linear' : 'none';
  }
}

async function set(state: State, values: Partial<State>) {
  Object.assign(state, values);
  await settled();
}

async function resize(state: State, width: number) {
  await set(state, { width });
  await waitForAnimationFrame();
  await settled();
}

const announced = () =>
  findAll('.cds-aichat-shell > [aria-live]')
    .map((region) => region.textContent)
    .join('');

module('Integration | Component | ai-chat/ChatShell layout', (hooks) => {
  setupRenderingTest(hooks);

  test('the history hides while it does not fit', async function (assert) {
    const state = new State();

    state.width = 639;
    state.history = true;
    await render(
      <template>
        <div {{style inlineSize=state.inlineSize}}>
          <ChatShell @showHistory={{state.history}}>
            <:history>history</:history>
            <:messages>messages</:messages>
          </ChatShell>
        </div>
      </template>,
    );
    assert.dom(HISTORY).doesNotExist();
    assert.strictEqual(announced(), '', 'not what it first shows');

    await resize(state, 640);
    assert.dom(HISTORY).hasText('history');
    assert.strictEqual(announced(), 'Conversation history is now visible');

    await resize(state, 500);
    assert.dom(HISTORY).doesNotExist();
    assert.strictEqual(announced(), 'Conversation history is now hidden');

    await set(state, { history: false });
    await resize(state, 640);
    assert.strictEqual(
      announced(),
      'Conversation history is now hidden',
      'nothing to announce without it',
    );
  });

  test('the custom properties set what fits, also as they change', async function (assert) {
    const historyWidth = tracked('320px');

    await render(
      <template>
        <div {{style inlineSize="700px"}}>
          <ChatShell
            @showHistory={{true}}
            {{style (hash --cds-aichat-history-width=historyWidth.value)}}
          >
            <:history>history</:history>
            <:messages>messages</:messages>
          </ChatShell>
        </div>
      </template>,
    );
    assert.dom(HISTORY).hasStyle({ width: '320px' });

    historyWidth.value = '400px';
    await settled();
    // The observer calls back in a microtask.
    await Promise.resolve();
    await settled();
    assert.dom(HISTORY).doesNotExist();

    historyWidth.value = '200px';
    await settled();
    await Promise.resolve();
    await settled();
    assert.dom(HISTORY).hasStyle({ width: '200px' });
  });

  test('@contentMaxWidth limits the input, not the messages', async function (assert) {
    const limited = tracked(true);

    await render(
      <template>
        <div {{style inlineSize="900px"}}>
          <ChatShell @contentMaxWidth={{limited.value}}>
            <:messages>messages</:messages>
            <:input>input</:input>
          </ChatShell>
        </div>
      </template>,
    );
    const column = '.cds-aichat-shell__input-and-messages';

    assert.dom(slot('messages')).hasStyle({ width: '900px' });
    assert.dom(slot('input')).hasStyle({ width: '672px' });
    assert.dom(column).doesNotHaveClass('at-max-width');

    limited.value = false;
    await settled();
    assert.dom(slot('input')).hasStyle({ width: '900px' });
    assert.dom(column).hasClass('at-max-width');
  });

  module('workspace', () => {
    const render900 = (state: State) =>
      render(
        <template>
          <Layer @level={{1}} @withBackground={{false}}>
            <div
              {{style inlineSize=state.inlineSize transition=state.transition}}
            >
              <ChatShell
                @showHistory={{state.history}}
                @showWorkspace={{state.workspace}}
                @workspaceAriaLabel="Workspace"
                @onPanelFocusFallback={{state.focusFallback}}
                {{style
                  (hash
                    --cds-aichat-workspace-min-width="300px"
                    --cds-aichat-messages-min-width="200px"
                    --cds-aichat-history-width="200px"
                  )
                }}
              >
                <:header>header</:header>
                <:messages><button
                    type="button"
                    data-test-trigger
                  >Open</button></:messages>
                <:history>history</:history>
                <:workspace>
                  <Layer data-test-layer>
                    <input aria-label="Notes" data-test-notes />
                  </Layer>
                </:workspace>
                <:panels><ChatPanel /></:panels>
              </ChatShell>
            </div>
          </Layer>
        </template>,
      );

    test('is beside the messages while it fits', async function (assert) {
      const state = new State();

      state.width = 500;
      await render900(state);
      assert.dom(PANEL).doesNotExist();

      await set(state, { workspace: true });
      assert.dom(INLINE).exists().hasAttribute('aria-label', 'Workspace');
      assert.dom(INLINE).doesNotHaveAttribute('inert');
      assert.dom(`${INLINE} [data-test-notes]`).exists();
      assert.dom(PANEL).hasClass('cds-aichat-panel--closed');
      assert.dom(slot('messages')).doesNotHaveAttribute('inert');
      assert.strictEqual(announced(), 'Workspace opened');

      await set(state, { workspace: false });
      assert.dom('[data-test-notes]').doesNotExist();
      assert.dom('.cds-aichat-shell__workspace').doesNotExist();
      assert.dom(PANEL).doesNotExist();
      assert.strictEqual(announced(), 'Workspace closed, returned to chat');
    });

    test('opens in a panel over the chat while it does not fit', async function (assert) {
      const state = new State();

      state.width = 499;
      await render900(state);
      await focus('[data-test-trigger]');
      await set(state, { workspace: true });

      assert.dom(INLINE).doesNotExist();
      assert.dom(PANEL).hasClass('cds-aichat-panel--open');
      assert
        .dom(`${PANEL} [role="dialog"]`)
        .hasAttribute('aria-label', 'Workspace');
      assert.dom(`${PANEL} [data-test-notes]`).exists();
      assert.dom(slot('messages')).hasAttribute('inert');
      assert.dom(slot('header')).doesNotHaveAttribute('inert');
      assert.strictEqual(announced(), 'Workspace opened', 'not the panel');

      await focus('[data-test-notes]');
      await set(state, { workspace: false });
      await waitForAnimationFrame();
      await settled();
      assert.dom('[data-test-notes]').doesNotExist();
      assert.dom(PANEL).doesNotExist();
      assert.dom(slot('messages')).doesNotHaveAttribute('inert');
      assert.dom('[data-test-trigger]').isFocused();
      assert.strictEqual(announced(), 'Workspace closed, returned to chat');
    });

    test('takes the focus its panel covers, and gives it back', async function (assert) {
      const state = new State();

      state.width = 400;
      await render900(state);
      await focus('[data-test-trigger]');
      await set(state, { workspace: true });
      assert.dom('[data-test-notes]').isFocused();

      await set(state, { workspace: false });
      await waitForAnimationFrame();
      await settled();
      assert.dom('[data-test-trigger]').isFocused();
    });

    test('takes no focus from outside what it covers', async function (assert) {
      const state = new State();

      state.width = 400;
      await render900(state);
      await set(state, { workspace: true });
      assert.dom('[data-test-notes]').isNotFocused('nothing had it');

      await set(state, { workspace: false });
      await resize(state, 500);
      await focus('[data-test-trigger]');
      await set(state, { workspace: true });
      assert.dom('[data-test-trigger]').isFocused('it covers nothing');
    });

    test('slides into its panel only as it opens', async function (assert) {
      const state = new State();
      const classes: string[] = [];

      state.width = 499;
      await render900(state);

      const observer = new MutationObserver(() => {
        const name = [...(find(PANEL)?.classList ?? [])].find((value) =>
          /--(opening|closing)-/.test(value),
        );

        if (name && classes.at(-1) !== name) {
          classes.push(name);
        }
      });

      observer.observe(find('.cds-aichat-shell')!, {
        attributeFilter: ['class'],
        subtree: true,
      });

      await set(state, { workspace: true });
      await set(state, { workspace: false });
      assert.deepEqual(classes, [
        'cds-aichat-panel--opening-slide-in-from-bottom',
        'cds-aichat-panel--closing-slide-out-to-bottom',
      ]);

      classes.length = 0;
      await set(state, { width: 600, workspace: true });
      await resize(state, 600);
      await resize(state, 400);
      assert.dom(PANEL).hasClass('cds-aichat-panel--open');
      await resize(state, 600);
      assert.dom(INLINE).exists();
      assert.deepEqual(classes, [], 'not as it moves there from the shell');
      observer.disconnect();
    });

    test('keeps its content as it moves, and announces nothing', async function (assert) {
      const state = new State();

      state.width = 600;
      state.workspace = true;
      await render900(state);
      assert.dom(INLINE).exists();
      assert.strictEqual(announced(), '', 'not what it first shows');

      const notes = find('[data-test-notes]') as HTMLInputElement;

      notes.value = 'draft';
      await focus(notes);

      await resize(state, 400);
      assert.strictEqual(find(`${PANEL} [data-test-notes]`), notes);
      assert.dom(INLINE).doesNotExist();

      await resize(state, 600);
      assert.strictEqual(find(`${INLINE} [data-test-notes]`), notes);
      assert.dom(PANEL).hasClass('cds-aichat-panel--closed');

      await set(state, { history: true });
      assert.dom(HISTORY).exists();
      assert
        .dom(`${PANEL} [data-test-notes]`)
        .exists('the history needs its room');
      assert.dom(notes).hasValue('draft');

      if ('moveBefore' in Element.prototype) {
        assert.dom(notes).isFocused();
      }

      assert.strictEqual(announced(), '');
    });

    test('stays put as the width changes', async function (assert) {
      const state = new State();

      state.width = 600;
      state.workspace = true;
      await render900(state);

      let moves = 0;
      const observer = new MutationObserver((records) => {
        moves += records.length;
      });

      observer.observe(find(INLINE)!, { childList: true });
      await resize(state, 700);
      await resize(state, 550);
      observer.disconnect();
      assert.strictEqual(moves, 0);
    });

    test('does nothing when @showWorkspace is set to what it was', async function (assert) {
      const state = new State();
      const regions = () =>
        findAll('.cds-aichat-shell > [aria-live]').map(
          (region) => region.textContent,
        );

      // Rendering can write the same classes again.
      const setAgain = async (message: string) => {
        const shell = find('.cds-aichat-shell')!;
        const classes = new Set([shell.className]);
        const announcements = regions();
        const observer = new MutationObserver(() => {
          classes.add(shell.className);
        });

        observer.observe(shell, { attributeFilter: ['class'] });
        await set(state, { workspace: state.workspace });
        observer.disconnect();
        assert.strictEqual(classes.size, 1, `${message}: moves nothing`);
        assert.deepEqual(regions(), announcements, `${message}: no news`);
      };

      await render900(state);
      await setAgain('closed');
      await set(state, { workspace: true });
      assert.deepEqual(regions(), ['Workspace opened', '']);
      await setAgain('open');
      await resize(state, 400);
      await setAgain('open in its panel');
    });

    test('asks for a fallback when it moved into its panel with focus', async function (assert) {
      const state = new State();

      state.width = 600;
      state.workspace = true;
      await render900(state);
      await focus('[data-test-notes]');
      await resize(state, 400);
      // It lost focus where the browser has no `moveBefore`.
      await focus('[data-test-notes]');
      await set(state, { workspace: false });
      await waitForAnimationFrame();
      await settled();

      assert.dom('[data-test-notes]').doesNotExist();
      assert.strictEqual(state.fallbacks, 1);
    });

    test('is in the context around the shell', async function (assert) {
      const state = new State();

      state.workspace = true;
      await render900(state);

      assert.dom('[data-test-layer]').hasClass('cds--layer-three');
    });

    test('waits for the width to settle', async function (assert) {
      const state = new State();
      const states: string[] = [];
      let sample = 0;

      state.width = 300;
      state.animated = true;
      await render900(state);

      const record = () => {
        const shell = find('.cds-aichat-shell')!;
        const name =
          [...shell.classList].find((value) =>
            /^workspace-(checking|opening|closing)/.test(value),
          ) ?? (find(INLINE) ? 'inline' : 'none');

        if (states.at(-1) !== name) {
          states.push(name);
        }

        sample = requestAnimationFrame(record);
      };

      record();
      await set(state, { workspace: true, width: 700 });
      await waitForAnimationFrame();
      assert.dom(`${INLINE} [data-test-notes]`).isVisible();
      assert.dom(INLINE).doesNotHaveAttribute('inert');

      await set(state, { workspace: false, width: 300 });
      await waitForAnimationFrame();
      cancelAnimationFrame(sample);
      assert.dom('[data-test-notes]').doesNotExist();
      assert.deepEqual(states, [
        'none',
        'workspace-checking',
        'workspace-opening',
        'inline',
        'workspace-checking-closing',
        'workspace-closing',
        'none',
      ]);
    });
  });

  test('there is space under the last input block, whichever it is, where the shell is wider than its messages', async function (assert) {
    const state = new State();

    state.width = 1200;
    await render(
      <template>
        <div {{style inlineSize=state.inlineSize}}>
          <ChatShell @contentMaxWidth={{true}}>
            <:input>the input</:input>
            <:inputAfter>after it</:inputAfter>
          </ChatShell>
          <ChatShell class="without-after" @contentMaxWidth={{true}}>
            <:input>the input</:input>
          </ChatShell>
        </div>
      </template>,
    );

    const space = (selector: string) =>
      getComputedStyle(find(selector)!).marginBlockEnd;

    assert.strictEqual(space(slot('input-after')), '32px');
    assert.strictEqual(space(slot('input')), '0px');
    assert.strictEqual(space(`.without-after ${slot('input')}`), '32px');
  });
});
