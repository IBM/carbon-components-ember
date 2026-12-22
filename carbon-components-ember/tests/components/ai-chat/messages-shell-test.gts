import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  find,
  findAll,
  focus,
  render,
  settled,
  triggerEvent,
  triggerKeyEvent,
  waitUntil,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import style from 'ember-style-modifier';
import MessagesShell from '#src/components/ai-chat/messages-shell.gts';
import SidePanel from '#src/components/side-panel.gts';
import { waitForAnimationFrame } from '../../helpers';

import type {
  MessagesShellApi,
  MessagesShellScrollDetail,
} from '#src/components/ai-chat/messages-shell.gts';

const BLOCK = 'cds-aichat-messages-shell';
const SCROLLER = `.${BLOCK}__scroller`;
const HANDLE = `.${BLOCK}__scroll-handle`;
const BUTTON = `.${BLOCK}__scroll-down-button`;
const ROW_HEIGHT_600 = { blockSize: '600px' };
const BOX = { blockSize: '200px', inlineSize: '200px' };

const scroller = () => find(SCROLLER) as HTMLElement;

/** The scroll-down button's visibility updates on a trailing throttle. */
async function scrollTo(top: number) {
  scroller().scrollTop = top;
  await triggerEvent(scroller(), 'scroll');
}

module('Integration | Component | ai-chat/MessagesShell', (hooks) => {
  setupRenderingTest(hooks);

  module('layout', () => {
    test('it renders every block in its place', async function (assert) {
      await render(
        <template>
          <MessagesShell>
            <:notifications><p class="n">N</p></:notifications>
            <:default><p class="d">D</p></:default>
            <:processing><p class="p">P</p></:processing>
            <:scrollDown><p class="s">S</p></:scrollDown>
            <:error><p class="e">E</p></:error>
          </MessagesShell>
        </template>,
      );

      assert.dom(`.${BLOCK}__notifications .n`).exists();
      assert.dom(`${SCROLLER} .${BLOCK}__content > .d`).exists();
      assert.dom(`${SCROLLER} .${BLOCK}__processing .p`).exists();
      assert.dom(`${SCROLLER} .${BLOCK}__spacer`).exists();
      assert.dom(`${SCROLLER} .${BLOCK}__scroll-down .s`).exists();
      assert.dom(`.${BLOCK}__error .e`).exists();

      const order = [...find(`.${BLOCK}`)!.children].map((child) =>
        child.className.replace(`${BLOCK}__`, ''),
      );

      assert.true(
        order.indexOf('notifications') < order.indexOf('scroller'),
        'notifications are above the scroller',
      );
      assert.true(
        order.indexOf('error') > order.indexOf('scroller'),
        'the error is below the scroller',
      );
    });

    test('it renders without any block', async function (assert) {
      await render(<template><MessagesShell /></template>);

      assert.dom(`.${BLOCK}__notifications`).exists();
      assert.dom(`.${BLOCK}__error`).exists();
      assert.dom(`.${BLOCK}__content`).hasNoText();
    });

    test('it spreads attributes on its root', async function (assert) {
      await render(
        <template><MessagesShell data-test-shell class="extra" /></template>,
      );

      assert.dom(`.${BLOCK}[data-test-shell]`).hasClass('extra');
    });

    test('the processing block keeps its height when its content is hidden', async function (assert) {
      await render(
        <template>
          <MessagesShell>
            <:processing>
              <div {{style visibility="hidden"}}>Typing</div>
            </:processing>
          </MessagesShell>
        </template>,
      );

      const height = find(`.${BLOCK}__processing`)!.getBoundingClientRect()
        .height;

      assert.true(height > 0, `${height}px`);
    });

    test('the scroll-down block stays inside the scroller while it scrolls', async function (assert) {
      await render(
        <template>
          <div {{style BOX}}>
            <MessagesShell>
              <:default><div {{style ROW_HEIGHT_600}}></div></:default>
              <:scrollDown>
                <div class="control" {{style blockSize="20px"}}>Down</div>
              </:scrollDown>
            </MessagesShell>
          </div>
        </template>,
      );

      // Past the first 200px too, the height the content box measures.
      for (const top of [150, 380]) {
        scroller().scrollTop = top;

        const scrollerRect = scroller().getBoundingClientRect();
        const controlRect = find('.control')!.getBoundingClientRect();

        // A sticky control stays in view; one that isn't would be further up.
        assert.true(
          controlRect.bottom <= scrollerRect.bottom,
          `above the bottom at ${top}`,
        );
        assert.true(
          controlRect.top >= scrollerRect.top,
          `below the top at ${top}`,
        );
      }
    });
  });

  module('scroll handles', () => {
    test('it renders handles with the supplied labels', async function (assert) {
      await render(
        <template>
          <MessagesShell @topHandleLabel="Top" @bottomHandleLabel="Bottom" />
        </template>,
      );

      const handles = findAll(HANDLE);

      assert.strictEqual(handles.length, 2);
      assert.dom(handles[0]).hasAttribute('aria-label', 'Top').hasText('Top');
      assert
        .dom(handles[1])
        .hasAttribute('aria-label', 'Bottom')
        .hasText('Bottom');
    });

    test('it renders no handles when the labels are empty', async function (assert) {
      await render(
        <template>
          <MessagesShell @topHandleLabel="" @bottomHandleLabel="" />
        </template>,
      );

      assert.dom(HANDLE).doesNotExist();
    });

    test('without labels, it renders no handles or scroll-down button', async function (assert) {
      await render(<template><MessagesShell /></template>);

      assert.dom(HANDLE).doesNotExist();
      assert.dom(BUTTON).doesNotExist();
    });

    test('the top handle is before the scroller and the bottom handle after it', async function (assert) {
      await render(
        <template>
          <MessagesShell @topHandleLabel="Top" @bottomHandleLabel="Bottom" />
        </template>,
      );

      const children = [...find(`.${BLOCK}`)!.children];
      const [top, bottom] = findAll(HANDLE);
      const at = children.indexOf(scroller());

      assert.true(children.indexOf(top!) < at, 'top');
      assert.true(children.indexOf(bottom!) > at, 'bottom');
    });

    test('the scroller has the focus ring while a handle has focus', async function (assert) {
      await render(
        <template>
          <MessagesShell @topHandleLabel="Top" @bottomHandleLabel="Bottom" />
        </template>,
      );

      const ring = `${BLOCK}__scroller--handle-focused`;

      await focus(HANDLE);
      assert.dom(SCROLLER).hasClass(ring);

      (find(HANDLE) as HTMLElement).blur();
      assert.dom(SCROLLER).doesNotHaveClass(ring);
    });

    for (const [index, position] of ['top', 'bottom'].entries()) {
      test(`the full ${position} handle label is visible when it has focus`, async function (assert) {
        const label =
          'Chat history begin. Select this button to focus the first message then use the arrow keys to move between messages. Press escape to exit the message list. Press the keyboard shortcut to toggle between the message list and the input field.';
        const box = { blockSize: '400px', inlineSize: '600px' };
        const tall = { blockSize: '600px' };

        await render(
          <template>
            <div {{style box}}>
              <MessagesShell
                @topHandleLabel={{label}}
                @bottomHandleLabel={{label}}
              >
                <div {{style tall}}>Messages</div>
              </MessagesShell>
            </div>
          </template>,
        );

        const handle = findAll(HANDLE)[index] as HTMLElement;

        handle.focus();

        assert.true(handle.matches(':focus-visible'), 'focus-visible');
        assert.true(handle.clientHeight >= handle.scrollHeight, 'whole label');
      });
    }

    test('Escape blurs a handle', async function (assert) {
      await render(
        <template><MessagesShell @topHandleLabel="Top" /></template>,
      );

      await focus(HANDLE);
      assert.dom(HANDLE).isFocused();

      await triggerKeyEvent(HANDLE, 'keydown', 'Escape');
      assert.dom(HANDLE).isNotFocused();
    });

    test('Escape on a handle leaves a SidePanel it is in open', async function (assert) {
      let requests = 0;
      const requestClose = () => void requests++;

      await render(
        <template>
          <SidePanel
            @open={{true}}
            @title="Chat"
            @onRequestClose={{requestClose}}
          >
            <MessagesShell @topHandleLabel="Top" />
          </SidePanel>
        </template>,
      );

      await focus(HANDLE);
      await triggerKeyEvent(HANDLE, 'keydown', 'Escape');
      assert.dom(HANDLE).isNotFocused();
      assert.strictEqual(requests, 0);
    });
  });

  module('@onScroll', () => {
    test('it reports scroll position, geometry and scrollability', async function (assert) {
      const details: MessagesShellScrollDetail[] = [];
      const onScroll = (detail: MessagesShellScrollDetail) =>
        details.push(detail);

      await render(
        <template>
          <div {{style BOX}}>
            <MessagesShell @onScroll={{onScroll}}>
              <div {{style ROW_HEIGHT_600}}></div>
            </MessagesShell>
          </div>
        </template>,
      );

      scroller().scrollTop = 50;
      await waitUntil(() => details.length > 0);

      const [detail] = details;

      assert.strictEqual(detail?.scrollTop, 50);
      assert.strictEqual(detail?.scrollHeight, scroller().scrollHeight);
      assert.strictEqual(detail?.clientHeight, scroller().clientHeight);
      assert.true(detail?.isScrollable);
      assert.false(detail?.isAtBottom);
    });

    test('it reports isAtBottom at the bottom', async function (assert) {
      const details: MessagesShellScrollDetail[] = [];
      const onScroll = (detail: MessagesShellScrollDetail) =>
        details.push(detail);

      await render(
        <template>
          <div {{style BOX}}>
            <MessagesShell @onScroll={{onScroll}}>
              <div {{style ROW_HEIGHT_600}}></div>
            </MessagesShell>
          </div>
        </template>,
      );

      scroller().scrollTop = scroller().scrollHeight - scroller().clientHeight;
      await waitUntil(() => details.length > 0);

      assert.true(details[0]?.isScrollable);
      assert.true(details[0]?.isAtBottom);
    });

    test('it reports isScrollable as false when the content fits', async function (assert) {
      const details: MessagesShellScrollDetail[] = [];
      const onScroll = (detail: MessagesShellScrollDetail) =>
        details.push(detail);

      await render(
        <template>
          <div {{style BOX}}>
            <MessagesShell @onScroll={{onScroll}}>
              <div {{style blockSize="20px"}}></div>
            </MessagesShell>
          </div>
        </template>,
      );

      // Nothing can scroll, so send the event by hand.
      await triggerEvent(scroller(), 'scroll');

      assert.false(details[0]?.isScrollable);
      assert.true(details[0]?.isAtBottom);
    });
  });

  module('autoscroll engine', () => {
    test('the scroll-down button is hidden at the bottom and shown when scrolled away', async function (assert) {
      await render(
        <template>
          <div {{style BOX}}>
            <MessagesShell @scrollDownButtonLabel="Scroll to bottom" as |row|>
              <div id="row1" {{row}} {{style ROW_HEIGHT_600}}></div>
            </MessagesShell>
          </div>
        </template>,
      );

      await scrollTo(scroller().scrollHeight - scroller().clientHeight);
      assert.dom(BUTTON).hasAttribute('hidden');
      assert.strictEqual(getComputedStyle(find(BUTTON)!).display, 'none');

      await scrollTo(0);
      assert.dom(BUTTON).doesNotHaveAttribute('hidden');
      assert.strictEqual(getComputedStyle(find(BUTTON)!).display, 'block');

      await scrollTo(scroller().scrollHeight - scroller().clientHeight);
      assert.dom(BUTTON).hasAttribute('hidden');
    });

    test('it renders no scroll-down button when the label is empty', async function (assert) {
      await render(
        <template><MessagesShell @scrollDownButtonLabel="" /></template>,
      );

      assert.dom(BUTTON).doesNotExist();
    });

    test('the scroll-down button is hidden while a handle has focus', async function (assert) {
      await render(
        <template>
          <div {{style BOX}}>
            <MessagesShell
              @topHandleLabel="Top"
              @scrollDownButtonLabel="Scroll to bottom"
              as |row|
            >
              <div id="row1" {{row}} {{style ROW_HEIGHT_600}}></div>
            </MessagesShell>
          </div>
        </template>,
      );

      await scrollTo(0);
      assert.dom(BUTTON).doesNotHaveAttribute('hidden');

      await focus(HANDLE);

      assert.dom(BUTTON).hasAttribute('hidden');
    });

    test('clicking the scroll-down button scrolls the list to the bottom', async function (assert) {
      await render(
        <template>
          <div {{style BOX}}>
            <MessagesShell @scrollDownButtonLabel="Scroll to bottom" as |row|>
              <div id="row1" {{row}} {{style ROW_HEIGHT_600}}></div>
            </MessagesShell>
          </div>
        </template>,
      );

      await scrollTo(0);
      await triggerEvent(BUTTON, 'click');

      const max = () => scroller().scrollHeight - scroller().clientHeight;

      // The scroll is smooth, and may not finish in a headless browser.
      await waitUntil(() => scroller().scrollTop > max() / 2);
      assert.true(scroller().scrollTop > max() / 2, `${scroller().scrollTop}`);
    });

    test('the scroll-down button follows the panel resizing after an explicit scroll', async function (assert) {
      const apis: MessagesShellApi[] = [];
      const onReady = (api: MessagesShellApi) => apis.push(api);
      const height = tracked('200px');

      await render(
        <template>
          <div {{style blockSize=height.value inlineSize="200px"}}>
            <MessagesShell
              @scrollDownButtonLabel="Scroll to bottom"
              @onReady={{onReady}}
              as |row|
            >
              <div {{row}} {{style ROW_HEIGHT_600}}></div>
            </MessagesShell>
          </div>
        </template>,
      );

      apis[0]?.doAutoScroll({ scrollToTop: 0 });
      await scrollTo(0);
      assert.dom(BUTTON).doesNotHaveAttribute('hidden');

      // Nothing scrolls as the list comes to fit, so only the resize can tell.
      height.value = '1000px';
      await waitUntil(() => find(BUTTON)?.hasAttribute('hidden'), {
        timeout: 2000,
      });
      assert.dom(BUTTON).hasAttribute('hidden');
    });

    test('the scroll-down button shows when a row grows past the panel', async function (assert) {
      const height = tracked('100px');

      await render(
        <template>
          <div {{style BOX}}>
            <MessagesShell @scrollDownButtonLabel="Scroll to bottom" as |row|>
              <div {{row}} {{style blockSize=height.value}}></div>
            </MessagesShell>
          </div>
        </template>,
      );

      // The panel's first resize callback comes a frame later.
      await waitForAnimationFrame();
      await settled();
      assert.dom(BUTTON).hasAttribute('hidden');

      // None of the row's arguments change, and nothing scrolls.
      height.value = '600px';
      await waitUntil(() => !find(BUTTON)?.hasAttribute('hidden'), {
        timeout: 2000,
      });
      assert.dom(BUTTON).doesNotHaveAttribute('hidden');
    });

    test('scrolling to a row puts it at the top, in a positioned wrapper too', async function (assert) {
      const apis: MessagesShellApi[] = [];
      const onReady = (api: MessagesShellApi) => apis.push(api);

      await render(
        <template>
          <div {{style BOX}}>
            <MessagesShell @onReady={{onReady}} as |row|>
              <div {{row}} {{style ROW_HEIGHT_600}}></div>
              <div {{style position="relative" borderBlockStart="10px solid"}}>
                <div {{row}} {{style ROW_HEIGHT_600}}></div>
                <div id="target" {{row}} {{style ROW_HEIGHT_600}}></div>
              </div>
              <div {{row}} {{style ROW_HEIGHT_600}}></div>
            </MessagesShell>
          </div>
        </template>,
      );

      const target = find('#target') as HTMLElement;

      apis[0]?.doScrollToMessageElement(target);
      await settled();
      assert.strictEqual(
        target.getBoundingClientRect().top,
        scroller().getBoundingClientRect().top,
      );
    });

    test('@onReady hands over the scroll API once', async function (assert) {
      const apis: MessagesShellApi[] = [];
      const onReady = (api: MessagesShellApi) => apis.push(api);

      await render(
        <template>
          <div {{style BOX}}>
            <MessagesShell @onReady={{onReady}} as |row|>
              <div {{row}} {{style ROW_HEIGHT_600}}></div>
            </MessagesShell>
          </div>
        </template>,
      );

      const [api] = apis;

      assert.strictEqual(apis.length, 1);
      scroller().scrollTop = scroller().scrollHeight;
      assert.false(api?.isScrolledAwayFromBottom());

      scroller().scrollTop = 0;
      assert.true(api?.isScrolledAwayFromBottom());
      assert.strictEqual(
        api?.getContainerScrollBottom(),
        scroller().scrollHeight - scroller().offsetHeight,
      );

      api?.doAutoScroll({ scrollToBottom: 0 });
      await waitUntil(() => api?.getContainerScrollBottom() === 0);
      assert.strictEqual(api?.getContainerScrollBottom(), 0);
    });

    test('@onReady runs once, though it reads state that changes', async function (assert) {
      const apis: MessagesShellApi[] = [];
      const pending = tracked(false);

      const onReady = (api: MessagesShellApi) => {
        apis.push(api);

        if (pending.value) {
          api.doAutoScroll();
        }
      };

      await render(<template><MessagesShell @onReady={{onReady}} /></template>);

      pending.value = true;
      await settled();

      assert.strictEqual(apis.length, 1);
    });

    test('the scroll API is safe once the shell is gone', async function (assert) {
      const apis: MessagesShellApi[] = [];
      const onReady = (api: MessagesShellApi) => apis.push(api);
      const show = tracked(true);

      await render(
        <template>
          {{#if show.value}}
            <div {{style BOX}}>
              <MessagesShell @onReady={{onReady}}>
                <div {{style ROW_HEIGHT_600}}></div>
              </MessagesShell>
            </div>
          {{/if}}
        </template>,
      );

      await scrollTo(0);
      show.value = false;
      await settled();

      assert.strictEqual(apis[0]?.getContainerScrollBottom(), 0);
      assert.false(apis[0]?.isScrolledAwayFromBottom());
      assert.deepEqual(apis[0]?.getMessages(), []);
    });

    test('it builds the message list from the rows', async function (assert) {
      const apis: MessagesShellApi[] = [];
      const onReady = (api: MessagesShellApi) => apis.push(api);

      await render(
        <template>
          <MessagesShell @onReady={{onReady}} as |row|>
            <div id="msg1" {{row messageId="owner1" pinnable=true}}></div>
            <div id="msg2" {{row response=true}}></div>
            <p>Not a row</p>
          </MessagesShell>
        </template>,
      );

      const messages = apis[0]!.getMessages();

      assert.strictEqual(messages.length, 2, 'only rows with row on them');
      assert.strictEqual(messages[0]?.id, 'msg1');
      assert.strictEqual(messages[0]?.messageId, 'owner1');
      assert.true(messages[0]?.isPinnable);
      assert.false(messages[0]?.isStreaming);
      assert.strictEqual(messages[1]?.messageId, 'msg2');
      assert.true(messages[1]?.isResponse);
      assert.true(apis[0]?.hasMessage('owner1'));
      assert.false(apis[0]?.hasMessage('unknown'));
    });

    test('the message list follows rows added and removed', async function (assert) {
      const apis: MessagesShellApi[] = [];
      const onReady = (api: MessagesShellApi) => apis.push(api);
      const state = tracked(['a']);

      await render(
        <template>
          <MessagesShell @onReady={{onReady}} as |row|>
            {{#each state.value as |id|}}

              <div id={{id}} {{row}}></div>
            {{/each}}
          </MessagesShell>
        </template>,
      );

      assert.deepEqual(
        apis[0]?.getMessages().map(({ id }) => id),
        ['a'],
      );

      state.value = ['a', 'b'];
      await settled();
      assert.deepEqual(
        apis[0]?.getMessages().map(({ id }) => id),
        ['a', 'b'],
      );

      state.value = ['c', 'a', 'b'];
      await settled();
      assert.deepEqual(
        apis[0]?.getMessages().map(({ id }) => id),
        ['c', 'a', 'b'],
        'in document order, not the order they came in',
      );

      state.value = ['b'];
      await settled();
      assert.deepEqual(
        apis[0]?.getMessages().map(({ id }) => id),
        ['b'],
      );
    });

    for (const wrapped of [false, true]) {
      test(`the message list follows rows reordered in place${wrapped ? ', in wrappers' : ''}`, async function (assert) {
        const apis: MessagesShellApi[] = [];
        const onReady = (api: MessagesShellApi) => apis.push(api);
        const state = tracked(['a', 'b', 'c']);

        await render(
          <template>
            <MessagesShell @onReady={{onReady}} as |row|>
              {{#each state.value as |id|}}
                {{#if wrapped}}
                  <div><div id={{id}} {{row}}></div></div>
                {{else}}
                  <div id={{id}} {{row}}></div>
                {{/if}}
              {{/each}}
            </MessagesShell>
          </template>,
        );

        // A keyed each moves the rows without running their modifiers again.
        state.value = ['c', 'a', 'b'];
        await settled();
        assert.deepEqual(
          apis[0]?.getMessages().map(({ id }) => id),
          ['c', 'a', 'b'],
        );
      });
    }

    test('it sees the streaming flag change on an existing row', async function (assert) {
      const apis: MessagesShellApi[] = [];
      const onReady = (api: MessagesShellApi) => apis.push(api);
      const streaming = tracked(false);

      await render(
        <template>
          <MessagesShell @onReady={{onReady}} as |row|>
            <div id="row1" {{row streaming=streaming.value}}></div>
          </MessagesShell>
        </template>,
      );

      assert.false(apis[0]?.getMessages()[0]?.isStreaming);

      streaming.value = true;
      await settled();
      await waitUntil(() => apis[0]?.getMessages()[0]?.isStreaming);
      assert.true(apis[0]?.getMessages()[0]?.isStreaming);

      streaming.value = false;
      await settled();
      await waitUntil(() => !apis[0]?.getMessages()[0]?.isStreaming);
      assert.false(apis[0]?.getMessages()[0]?.isStreaming);
    });

    test('it pins a new request near the top and gives the spacer room', async function (assert) {
      const rows = tracked<string[]>([]);
      const tall = { blockSize: '100px' };

      await render(
        <template>
          <div {{style BOX}}>
            <MessagesShell as |row|>
              {{#each rows.value as |id|}}
                <div id={{id}} {{row pinnable=true}} {{style tall}}></div>
              {{/each}}
            </MessagesShell>
          </div>
        </template>,
      );

      rows.value = ['one', 'two', 'three'];
      await settled();
      await waitUntil(
        () =>
          getComputedStyle(find(`.${BLOCK}__spacer`)!).minBlockSize !== '0px',
      );

      assert.dom(`.${BLOCK}__spacer`).exists();
      assert.true(
        scroller().scrollTop > 0,
        `scrolled to the request: ${scroller().scrollTop}`,
      );
    });
  });
});
