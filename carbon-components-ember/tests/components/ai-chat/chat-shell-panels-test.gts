import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  click,
  find,
  findAll,
  focus,
  render,
  settled,
  waitFor,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import ChatPanel from '#src/components/ai-chat/chat-panel.gts';
import ChatShell from '#src/components/ai-chat/chat-shell.gts';
import { waitForAnimationFrame } from '../../helpers';
import style from 'ember-style-modifier';

const SLOTS = [
  'header',
  'header-after',
  'history',
  'workspace',
  'messages',
  'input-before',
  'input',
  'input-after',
  'footer',
];

const slot = (name: string) => `[data-panel-slot="${name}"]`;
const panel = (name: string) => `[data-test-${name}]`;

class State {
  @tracked lower = false;
  @tracked top = false;
  @tracked lowerAction = true;
  @tracked lowerRendered = true;
  @tracked trigger: 'on' | 'disabled' | 'removed' = 'on';
  @tracked extra = false;
}

const isDisabled = (state: State['trigger']) => state === 'disabled';
const isRendered = (state: State['trigger']) => state !== 'removed';

async function open(state: State, values: Partial<State>) {
  Object.assign(state, values);
  await settled();
}

module('Integration | Component | ai-chat/ChatShell panels', (hooks) => {
  setupRenderingTest(hooks);

  test('makes what a panel covers inert', async function (assert) {
    const header = tracked(false);
    const isOpen = tracked(false);

    await render(
      <template>
        <ChatShell
          @showHistory={{true}}
          @showWorkspace={{true}}
          {{style (hash --cds-aichat-workspace-min-width="1px")}}
        >
          <:header>header</:header>
          <:headerAfter>after</:headerAfter>
          <:messages>messages</:messages>
          <:inputBefore>before</:inputBefore>
          <:input>input</:input>
          <:inputAfter>after</:inputAfter>
          <:footer>footer</:footer>
          <:history>history</:history>
          <:workspace>workspace</:workspace>
          <:panels>
            <ChatPanel
              @open={{isOpen.value}}
              @showChatHeader={{header.value}}
            />
          </:panels>
        </ChatShell>
      </template>,
    );
    const inert = () =>
      SLOTS.filter((name) => find(slot(name))!.hasAttribute('inert'));

    assert.deepEqual(inert(), []);
    assert.dom(slot('panels')).doesNotHaveAttribute('inert');

    isOpen.value = true;
    await settled();
    assert.deepEqual(inert(), SLOTS);

    header.value = true;
    await settled();
    assert.deepEqual(inert(), SLOTS.slice(2), 'the chat header stays');

    isOpen.value = false;
    await settled();
    assert.deepEqual(inert(), []);
  });

  test('a panel the caller made inert blocks nothing', async function (assert) {
    await render(
      <template>
        <ChatShell>
          <:messages>messages</:messages>
          <:panels>
            <ChatPanel @open={{true}} @inert={{true}} />
          </:panels>
        </ChatShell>
      </template>,
    );

    assert.dom(slot('messages')).doesNotHaveAttribute('inert');
  });

  test('shows the highest priority, then the last in the page', async function (assert) {
    const state = new State();

    await render(
      <template>
        <ChatShell>
          <:messages></:messages>
          <:panels>
            <ChatPanel @open={{state.top}} @priority={{2}} data-test-top />
            <ChatPanel @open={{state.lower}} data-test-lower />
            <ChatPanel @open={{state.extra}} data-test-extra />
          </:panels>
        </ChatShell>
      </template>,
    );
    const showing = () =>
      findAll('.cds-aichat-panel--open').map((element) =>
        element
          .getAttributeNames()
          .find((name) => name.startsWith('data-test-')),
      );

    await open(state, { extra: true });
    await open(state, { lower: true });
    assert.deepEqual(showing(), ['data-test-extra'], 'not the last opened');
    assert.dom(panel('lower')).hasAttribute('inert');

    await open(state, { top: true });
    assert.deepEqual(showing(), ['data-test-top']);

    await open(state, { top: false, extra: false });
    assert.deepEqual(showing(), ['data-test-lower']);
    assert.dom(panel('lower')).doesNotHaveAttribute('inert');
  });

  test('of two panels opened at once, only the one on top opens', async function (assert) {
    const isOpen = tracked(false);
    const isInert = tracked(false);
    const step = (event: string) => () => assert.step(event);

    await render(
      <template>
        <ChatShell>
          <:messages></:messages>
          <:panels>
            <ChatPanel
              @open={{isOpen.value}}
              @inert={{isInert.value}}
              @onOpenStart={{step "lower opens"}}
              @onCloseStart={{step "lower closes"}}
            />
            <ChatPanel
              @open={{isOpen.value}}
              @inert={{isInert.value}}
              @priority={{1}}
              @onOpenStart={{step "top opens"}}
              @onCloseStart={{step "top closes"}}
            />
          </:panels>
        </ChatShell>
      </template>,
    );

    isOpen.value = true;
    await settled();
    assert.verifySteps(['top opens']);

    isInert.value = true;
    await settled();
    assert.verifySteps(['top closes']);

    isInert.value = false;
    await settled();
    assert.verifySteps(['top opens']);
  });

  test('a panel added open takes over from the one it covers', async function (assert) {
    const isAdded = tracked(false);
    const step = (event: string) => () => assert.step(event);

    await render(
      <template>
        <ChatShell>
          <:messages></:messages>
          <:panels>
            <ChatPanel
              @open={{true}}
              @onCloseStart={{step "lower closes"}}
              data-test-lower
            />
            {{#if isAdded.value}}
              <ChatPanel
                @open={{true}}
                @priority={{1}}
                @onCloseStart={{step "top closes"}}
                data-test-top
              />
            {{/if}}
          </:panels>
        </ChatShell>
      </template>,
    );

    isAdded.value = true;
    await settled();
    assert.verifySteps(['lower closes']);
    assert.dom(panel('top')).hasClass('cds-aichat-panel--open');
    assert.dom(panel('lower')).hasClass('cds-aichat-panel--closed');
  });

  test('announces panels opening and closing', async function (assert) {
    const state = new State();
    const announced: string[] = [];
    const watch = modifier((element: HTMLElement) => {
      const observer = new MutationObserver(() => {
        for (const region of element.querySelectorAll('[aria-live]')) {
          const text = region.textContent.trim();

          if (text && !announced.includes(text)) {
            announced.push(text);
          }
        }
      });

      observer.observe(element, {
        subtree: true,
        childList: true,
        characterData: true,
      });

      return () => observer.disconnect();
    });

    await render(
      <template>
        <ChatShell @panelClosedAnnouncement="Gone" {{watch}}>
          <:messages></:messages>
          <:panels><ChatPanel @open={{state.lower}} /></:panels>
        </ChatShell>
      </template>,
    );

    await open(state, { lower: true });
    await open(state, { lower: false });

    assert.deepEqual(announced, ['Panel opened', 'Gone']);
    assert.dom('[aria-live]').exists({ count: 2 });
  });

  test('gives panels the header height', async function (assert) {
    await render(
      <template>
        <ChatShell>
          <:header>header</:header>
          <:messages></:messages>
        </ChatShell>
      </template>,
    );
    await waitForAnimationFrame();
    const header = find('.cds-aichat-shell__header-with-header-after')!;

    assert.strictEqual(
      find('.cds-aichat-shell')!
        .computedStyleMap()
        .get('--cds-aichat-header-height')
        ?.toString()
        .trim(),
      `${(header as HTMLElement).offsetHeight}px`,
    );
  });
});

module('Integration | Component | ai-chat/ChatShell panel focus', (hooks) => {
  setupRenderingTest(hooks);

  async function setup(onCloseStart?: () => void) {
    const state = new State();
    const fallbacks: true[] = [];
    const fallback = () => fallbacks.push(true);

    await render(
      <template>
        <button type="button" data-test-outside>Outside</button>
        <ChatShell @onPanelFocusFallback={{fallback}}>
          <:messages>
            {{#if (isRendered state.trigger)}}
              <button
                type="button"
                disabled={{isDisabled state.trigger}}
                data-test-trigger
              >Open panel</button>
            {{/if}}
          </:messages>
          <:panels>
            {{#if state.lowerRendered}}
              <ChatPanel
                @open={{state.lower}}
                @onCloseStart={{onCloseStart}}
                data-test-lower
              >
                <:body>
                  {{#if state.lowerAction}}
                    <button type="button" data-test-action>Cancel</button>
                  {{/if}}
                  {{#if state.extra}}
                    <button type="button" data-test-other>Other</button>
                  {{/if}}
                </:body>
              </ChatPanel>
            {{/if}}
            <ChatPanel @open={{state.top}} @priority={{10}} data-test-top>
              <:body>
                <button type="button" data-test-decline>Decline</button>
              </:body>
            </ChatPanel>
          </:panels>
        </ChatShell>
      </template>,
    );
    // Restoring waits for a frame, which `settled()` does too.
    await focus('[data-test-trigger]');
    await open(state, { lower: true });
    await focus('[data-test-action]');

    return { state, fallbacks };
  }

  test('restores the trigger when the focused panel closes', async function (assert) {
    const { state, fallbacks } = await setup();

    await open(state, { lower: false });

    assert.dom('[data-test-trigger]').isFocused();
    assert.strictEqual(fallbacks.length, 0);
  });

  test('leaves focus that left the panel', async function (assert) {
    const { state, fallbacks } = await setup();

    await focus('[data-test-outside]');
    await open(state, { lower: false });

    assert.dom('[data-test-outside]').isFocused();
    assert.strictEqual(fallbacks.length, 0);
  });

  test('leaves focus moved outside while restoring is pending', async function (assert) {
    const move = () =>
      (find('[data-test-outside]') as HTMLButtonElement).focus();
    const { state, fallbacks } = await setup(move);

    await open(state, { lower: false });

    assert.dom('[data-test-outside]').isFocused();
    assert.strictEqual(fallbacks.length, 0);
  });

  for (const trigger of ['disabled', 'removed'] as const) {
    test(`asks for a fallback when the trigger is ${trigger}`, async function (assert) {
      const { state, fallbacks } = await setup();

      await open(state, { trigger });
      await open(state, { lower: false });

      assert.strictEqual(fallbacks.length, 1);
    });
  }

  test('restores focus when the focused panel is removed', async function (assert) {
    const { state } = await setup();

    await open(state, { lowerRendered: false });

    assert.dom('[data-test-trigger]').isFocused();
    assert.dom(slot('messages')).doesNotHaveAttribute('inert');
  });

  test('keeps the trigger across a higher-priority panel', async function (assert) {
    const { state, fallbacks } = await setup();

    await open(state, { top: true });
    assert.dom(panel('lower')).hasAttribute('inert');
    assert.strictEqual(fallbacks.length, 0);

    await click('[data-test-decline]');
    await focus('[data-test-decline]');
    await open(state, { top: false });
    assert.dom('[data-test-action]').isFocused();

    await open(state, { lower: false });
    assert.dom('[data-test-trigger]').isFocused();
  });

  test('focuses a remaining action when the trigger in the lower panel is disabled', async function (assert) {
    const { state } = await setup();

    await open(state, { top: true });
    await focus('[data-test-decline]');
    find('[data-test-action]')!.setAttribute('disabled', '');
    state.extra = true;
    await settled();
    await open(state, { top: false });

    assert.dom('[data-test-other]').isFocused();
  });

  test('focuses the dialog when the lower panel has no controls left', async function (assert) {
    const { state } = await setup();

    await open(state, { top: true });
    await focus('[data-test-decline]');
    await open(state, { lowerAction: false });
    await open(state, { top: false });

    assert.dom('[data-test-lower] [role="dialog"]').isFocused();
    assert
      .dom('[data-test-lower] [role="dialog"]')
      .hasAttribute('tabindex', '-1');
  });

  test('restores a trigger inside a shadow root', async function (assert) {
    const state = new State();
    const host = document.createElement('div');
    const root = host.attachShadow({ mode: 'open' });
    const attach = modifier((element: HTMLElement) => {
      element.append(host);
    });

    await render(
      <template>
        <ChatShell>
          <:messages>
            <div {{attach}}></div>
            {{#in-element root}}
              <button type="button">Open</button>
            {{/in-element}}
          </:messages>
          <:panels>
            <ChatPanel @open={{state.lower}}>
              <:body>
                <button type="button" data-test-action>Cancel</button>
              </:body>
            </ChatPanel>
          </:panels>
        </ChatShell>
      </template>,
    );
    const trigger = root.querySelector('button')!;

    trigger.focus();
    await open(state, { lower: true });
    await focus('[data-test-action]');
    await open(state, { lower: false });

    assert.strictEqual(root.activeElement, trigger);
  });

  test("a panel takes a rounded shell's corners", async function (assert) {
    await render(
      <template>
        <ChatShell @cornerAll="round" @showFrame={{true}}>
          <:panels>
            <ChatPanel
              @open={{true}}
              @showFrame={{true}}
              @showChatHeader={{true}}
            />
          </:panels>
        </ChatShell>
      </template>,
    );

    const corner = (selector: string) =>
      getComputedStyle(document.querySelector(selector)!).borderEndEndRadius;

    assert.notStrictEqual(corner('.cds-aichat-shell'), '0px');
    document
      .querySelector('.cds-aichat-panel')!
      .classList.remove('cds-aichat-panel--narrow');
    assert.strictEqual(
      corner('.cds-aichat-panel'),
      corner('.cds-aichat-shell'),
    );
  });

  test('focus comes back when the revealed panel closes before it has opened', async function (assert) {
    const lower = tracked(false);
    const upper = tracked(false);
    let fallbacks = 0;
    const fallback = () => (fallbacks += 1);

    await render(
      <template>
        <ChatShell @onPanelFocusFallback={{fallback}}>
          <:panels>
            <ChatPanel
              id="lower"
              @open={{lower.value}}
              @animationOnOpen="slide-in-from-bottom"
            />
            <ChatPanel @open={{upper.value}} @priority={{1}}>
              <:body><button type="button" id="in-upper">in</button></:body>
            </ChatPanel>
          </:panels>
        </ChatShell>
      </template>,
    );

    lower.value = true;
    await settled();
    upper.value = true;
    await settled();
    await focus('#in-upper');

    upper.value = false;
    await waitFor('#lower.cds-aichat-panel--opening-slide-in-from-bottom');
    await waitForAnimationFrame();
    await waitForAnimationFrame();
    assert.strictEqual(fallbacks, 0, 'it waits for the panel to open');

    lower.value = false;
    await settled();
    assert.strictEqual(fallbacks, 1);
  });

  test('a panel slides out to the top', async function (assert) {
    const open = tracked(true);

    await render(
      <template>
        <ChatPanel @open={{open.value}} @animationOnClose="slide-out-to-top" />
      </template>,
    );
    open.value = false;
    await waitFor('.cds-aichat-panel--closing-slide-out-to-top');
    assert.strictEqual(find('.cds-aichat-panel')!.getAnimations().length, 1);
    await settled();
    assert.dom('.cds-aichat-panel').hasClass('cds-aichat-panel--closed');
  });
});
