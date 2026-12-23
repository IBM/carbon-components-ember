import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, settled, triggerEvent, waitUntil } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import style from 'ember-style-modifier';
import ChatPanel from '#src/components/ai-chat/chat-panel.gts';
import { waitForAnimationFrame } from '../../helpers';

import type { ChatPanelBodyScroll } from '#src/components/ai-chat/chat-panel.gts';

const PANEL = '.cds-aichat-panel';
const DIALOG = '.cds-aichat-panel__content';
const WIDE = { position: 'relative', 'inline-size': '800px' };
const SHORT = { position: 'relative', 'block-size': '40px' };
const TALL = { 'block-size': '200px' };

function recorder() {
  const calls: string[] = [];

  return {
    calls,
    openStart: () => calls.push('openStart'),
    openEnd: ({ isReactivation }: { isReactivation: boolean }) =>
      calls.push(`openEnd ${isReactivation}`),
    closeStart: () => calls.push('closeStart'),
    closeEnd: () => calls.push('closeEnd'),
  };
}

module('Integration | Component | ai-chat/ChatPanel', (hooks) => {
  setupRenderingTest(hooks);

  test('is a closed, nonmodal dialog by default', async function (assert) {
    await render(<template><ChatPanel /></template>);

    assert.dom(PANEL).hasClass('cds-aichat-panel--closed').isNotVisible();
    assert.dom(PANEL).doesNotHaveAttribute('inert');
    assert.dom(DIALOG).hasAttribute('role', 'dialog');
    assert.dom(DIALOG).hasAttribute('aria-label', 'Panel');
    assert.dom(DIALOG).hasAttribute('aria-hidden', 'true');
    assert.dom(DIALOG).doesNotHaveAttribute('aria-modal');
    assert.dom('.has-content').doesNotExist();
  });

  test('renders its blocks and applies its arguments', async function (assert) {
    const applied = tracked(false);

    await render(
      <template>
        <ChatPanel
          @open={{true}}
          @fullWidth={{applied.value}}
          @noScroll={{applied.value}}
          @showChatHeader={{applied.value}}
          @showFrame={{applied.value}}
          @aiEnabled={{applied.value}}
          @bodyNoPadding={{applied.value}}
          @panelAriaLabel="Confirm"
          @panelAriaLabelledby="heading"
        >
          <:header><h4 id="heading">Header</h4></:header>
          <:body>Body</:body>
          <:footer>Footer</:footer>
        </ChatPanel>
      </template>,
    );
    const classes = [
      'full-width',
      'no-scroll',
      'with-chat-header',
      'with-frame',
      'ai-theme',
      'body-no-padding',
    ].map((name) => `cds-aichat-panel--${name}`);

    assert.dom(PANEL).hasClass('cds-aichat-panel--open').isVisible();
    assert.dom(DIALOG).hasAttribute('aria-hidden', 'false');
    assert.dom(DIALOG).hasAttribute('aria-label', 'Confirm');
    assert.dom(DIALOG).hasAttribute('aria-labelledby', 'heading');

    for (const part of ['header', 'body', 'footer']) {
      assert.dom(`.cds-aichat-panel__${part}`).hasClass('has-content');
    }

    for (const name of classes) {
      assert.dom(PANEL).doesNotHaveClass(name);
    }

    applied.value = true;
    await settled();

    for (const name of classes) {
      assert.dom(PANEL).hasClass(name);
    }

    assert.dom(DIALOG).doesNotHaveAttribute('aria-modal');
  });

  test('an open panel renders open, without callbacks', async function (assert) {
    const events = recorder();

    await render(
      <template>
        <ChatPanel
          @open={{true}}
          @animationOnOpen="fade-in"
          @onOpenStart={{events.openStart}}
          @onOpenEnd={{events.openEnd}}
        />
      </template>,
    );

    assert.dom(PANEL).hasClass('cds-aichat-panel--open');
    assert.deepEqual(events.calls, []);
  });

  test('animates opening and closing, calling back at the start and end', async function (assert) {
    const open = tracked(false);
    const events = recorder();

    await render(
      <template>
        <ChatPanel
          @open={{open.value}}
          @animationOnOpen="slide-in-from-bottom"
          @animationOnClose="slide-out-to-bottom"
          @onOpenStart={{events.openStart}}
          @onOpenEnd={{events.openEnd}}
          @onCloseStart={{events.closeStart}}
          @onCloseEnd={{events.closeEnd}}
        />
      </template>,
    );

    open.value = true;
    await waitUntil(() =>
      document.querySelector('.cds-aichat-panel--animating'),
    );
    assert
      .dom(PANEL)
      .hasClass('cds-aichat-panel--opening-slide-in-from-bottom');
    assert.deepEqual(events.calls, ['openStart']);

    await settled();
    assert.dom(PANEL).hasClass('cds-aichat-panel--open');
    assert.dom(PANEL).doesNotHaveClass('cds-aichat-panel--animating');

    open.value = false;
    await waitUntil(() =>
      document.querySelector('.cds-aichat-panel--animating'),
    );
    assert.dom(PANEL).hasClass('cds-aichat-panel--closing-slide-out-to-bottom');

    await settled();
    assert.dom(PANEL).hasClass('cds-aichat-panel--closed');
    assert.deepEqual(events.calls, [
      'openStart',
      'openEnd false',
      'closeStart',
      'closeEnd',
    ]);
  });

  test('@inert keeps it closed, and closes it while open', async function (assert) {
    const open = tracked(false);
    const inert = tracked(true);

    await render(
      <template>
        <ChatPanel @open={{open.value}} @inert={{inert.value}} />
      </template>,
    );
    open.value = true;
    await settled();
    assert.dom(PANEL).hasClass('cds-aichat-panel--closed');
    assert.dom(PANEL).hasAttribute('inert');

    inert.value = false;
    await settled();
    assert.dom(PANEL).hasClass('cds-aichat-panel--open');

    inert.value = true;
    await settled();
    assert.dom(PANEL).hasClass('cds-aichat-panel--closed');
  });

  test('onOpenEnd tells showing again from opening again', async function (assert) {
    const open = tracked(false);
    const inert = tracked(false);
    const events = recorder();

    await render(
      <template>
        <ChatPanel
          @open={{open.value}}
          @inert={{inert.value}}
          @onOpenEnd={{events.openEnd}}
        />
      </template>,
    );

    const set = async (values: { open?: boolean; inert?: boolean }) => {
      open.value = values.open ?? open.value;
      inert.value = values.inert ?? inert.value;
      await settled();
    };

    await set({ open: true });
    await set({ inert: true });
    await set({ inert: false });
    await set({ inert: true });
    await set({ open: false });
    await set({ open: true });
    await set({ inert: false });

    assert.deepEqual(events.calls, [
      'openEnd false',
      'openEnd true',
      'openEnd false',
    ]);
  });

  test('a panel mounted open shows again as a reactivation', async function (assert) {
    const inert = tracked(false);
    const events = recorder();

    await render(
      <template>
        <ChatPanel
          @open={{true}}
          @inert={{inert.value}}
          @onOpenEnd={{events.openEnd}}
        />
      </template>,
    );
    inert.value = true;
    await settled();
    inert.value = false;
    await settled();

    assert.deepEqual(events.calls, ['openEnd true']);
  });

  test('marks a panel no wider than the messages', async function (assert) {
    await render(
      <template>
        <div {{style WIDE}}><ChatPanel @open={{true}} /></div>
      </template>,
    );
    await waitForAnimationFrame();
    assert.dom(PANEL).doesNotHaveClass('cds-aichat-panel--narrow');

    document
      .querySelector<HTMLElement>(PANEL)!
      .style.setProperty('--cds-aichat-messages-max-width', '900px');
    document.querySelector<HTMLElement>(PANEL)!.style.inlineSize = '799px';
    await waitForAnimationFrame();
    assert.dom(PANEL).hasClass('cds-aichat-panel--narrow');
  });

  test('reports the body scrolling', async function (assert) {
    let detail: ChatPanelBodyScroll | undefined;
    const scrolled = (value: ChatPanelBodyScroll) => (detail = value);

    await render(
      <template>
        <div {{style SHORT}}>
          <ChatPanel @open={{true}} @onBodyScroll={{scrolled}}>
            <:body><div {{style TALL}}></div></:body>
          </ChatPanel>
        </div>
      </template>,
    );
    await triggerEvent('.cds-aichat-panel__body', 'scroll');

    assert.strictEqual(detail?.scrollTop, 0);
    assert.true(detail?.isScrollable);
    assert.false(detail?.isAtBottom);
    assert.strictEqual(detail?.scrollBottom, detail?.clientHeight);
  });
});
