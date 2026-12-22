import { module, test } from 'qunit';
import { rawTimeout } from 'ember-concurrency';
import { MessagesScrollController } from '#src/components/ai-chat/-messages-shell/messages-scroll-controller.ts';

import type {
  PortableMessage,
  ScrollHost,
} from '#src/components/ai-chat/-messages-shell/messages-scroll-controller.ts';

/**
 * Creates a controllable container mock attached to document.body so isConnected is true.
 */
function createFakeContainer(
  geom: Partial<{
    scrollTop: number;
    clientHeight: number;
    scrollHeight: number;
    offsetHeight: number;
    rectTop: number;
  }> = {},
) {
  const {
    scrollTop = 0,
    clientHeight = 500,
    scrollHeight = 2000,
    offsetHeight = 500,
    rectTop = 0,
  } = geom;

  const el = document.createElement('div');
  let currentScrollTop = scrollTop;

  Object.defineProperty(el, 'scrollTop', {
    configurable: true,
    get: () => currentScrollTop,
    set: (v: number) => {
      currentScrollTop = v;
    },
  });
  Object.defineProperty(el, 'clientHeight', {
    configurable: true,
    get: () => clientHeight,
  });
  Object.defineProperty(el, 'scrollHeight', {
    configurable: true,
    get: () => scrollHeight,
  });
  Object.defineProperty(el, 'offsetHeight', {
    configurable: true,
    get: () => offsetHeight,
  });

  el.getBoundingClientRect = () =>
    ({
      top: rectTop,
      height: clientHeight,
      bottom: rectTop + clientHeight,
    }) as DOMRect;

  document.body.appendChild(el);

  return el;
}

/**
 * Creates a minimal spacer element mock whose rect reflects container scroll.
 */
function createMockSpacer(container: HTMLElement, rectTop = 400): HTMLElement {
  return {
    getBoundingClientRect: () =>
      ({
        top: rectTop - container.scrollTop,
        bottom: rectTop - container.scrollTop + 10,
        height: 10,
      }) as DOMRect,
  } as unknown as HTMLElement;
}

/**
 * Creates a fake PortableMessage object.
 */
function createPortableMessage(
  overrides: Partial<PortableMessage> & { id: string },
): PortableMessage {
  return {
    messageId: overrides.id,
    element: null,
    isPinnable: false,
    isStreaming: false,
    isResponse: false,
    ...overrides,
  };
}

/**
 * Creates a pinnable message backed by a real detached HTMLElement whose rect
 * top is relative to container scroll.
 */
function createRealPinnableMessage(
  container: HTMLElement,
  id: string,
  rectTop: number,
  rectHeight: number,
): PortableMessage {
  const element = document.createElement('div');

  element.getBoundingClientRect = () => {
    const top = rectTop - container.scrollTop;

    return {
      top,
      height: rectHeight,
      bottom: top + rectHeight,
    } as DOMRect;
  };

  return createPortableMessage({ id, element, isPinnable: true });
}

/** Flush a single animation frame. */
function flushRaf(): Promise<void> {
  return new Promise<void>((resolve) => requestAnimationFrame(() => resolve()));
}

/** Flush several animation frames for async pin/scroll chains to settle. */
async function flushFrames(count = 8): Promise<void> {
  for (let i = 0; i < count; i++) {
    await flushRaf();
  }
}

/**
 * A controllable ScrollHost test harness with recorded calls and a swappable message list.
 */
function createHarness(geom?: Parameters<typeof createFakeContainer>[0]) {
  const container = createFakeContainer(geom);
  const spacer = createMockSpacer(container, 400);
  const spacerHeights: number[] = [];
  const floorHeights: number[] = [];
  let messages: PortableMessage[] = [];
  let retainedMessageIds: string[] = [];

  const host: ScrollHost = {
    getScrollContainer: () => container,
    getSpacer: () => spacer,
    setSpacerHeight: (px: number) => {
      spacerHeights.push(px);
    },
    setScrollHeightFloor: (px: number) => {
      floorHeights.push(px);
    },
    getMessages: () => messages,
    hasMessage: (id: string) =>
      retainedMessageIds.includes(id) ||
      messages.some((item) => item.messageId === id),
    onScrollGeometryChanged: () => {},
  };

  return {
    container,
    spacer,
    spacerHeights,
    floorHeights,
    host,
    setMessages: (next: PortableMessage[]) => {
      messages = next;
    },
    retainMessages: (ids: string[]) => {
      retainedMessageIds = ids;
    },
    cleanup: () => {
      container.remove();
    },
  };
}

module('Unit | ai-chat/MessagesScrollController', function (hooks) {
  let harnesses: ReturnType<typeof createHarness>[] = [];

  function makeHarness(geom?: Parameters<typeof createFakeContainer>[0]) {
    const h = createHarness(geom);

    harnesses.push(h);

    return h;
  }

  hooks.afterEach(function () {
    for (const h of harnesses) {
      h.cleanup();
    }

    harnesses = [];
  });

  module('geometry and scroll queries', function () {
    test('isScrolledAwayFromBottom() reflects distance from bottom', function (assert) {
      // scrollHeight 2000, clientHeight 500, scrollTop 0: remaining = 1500 > 60.
      const away = makeHarness({
        scrollHeight: 2000,
        clientHeight: 500,
        scrollTop: 0,
      });

      assert.true(
        new MessagesScrollController(away.host).isScrolledAwayFromBottom(),
      );

      // At the bottom: scrollTop 1500 -> remaining = 0 <= 60.
      const atBottom = makeHarness({
        scrollHeight: 2000,
        clientHeight: 500,
        scrollTop: 1500,
      });

      assert.false(
        new MessagesScrollController(atBottom.host).isScrolledAwayFromBottom(),
      );
    });

    test('isScrolledAwayFromBottom() returns false when there is no scroll container', function (assert) {
      const host: ScrollHost = {
        getScrollContainer: () => null,
        getSpacer: () => null,
        setSpacerHeight: () => {},
        setScrollHeightFloor: () => {},
        getMessages: () => [],
        hasMessage: () => false,
        onScrollGeometryChanged: () => {},
      };

      assert.false(
        new MessagesScrollController(host).isScrolledAwayFromBottom(),
      );
    });

    test('getContainerScrollBottom() computes scrollHeight - offsetHeight - scrollTop', function (assert) {
      const h = makeHarness({
        scrollHeight: 2000,
        offsetHeight: 500,
        scrollTop: 300,
      });

      assert.strictEqual(
        new MessagesScrollController(h.host).getContainerScrollBottom(),
        1200,
      );
    });
  });

  module('scrolling actions', function () {
    test("doScrollToMessageElement(element, animate) sets scrollTop toward element's offsetTop", function (assert) {
      const h = makeHarness({ scrollTop: 0 });
      const controller = new MessagesScrollController(h.host);
      const messageElement = document.createElement('div');

      Object.defineProperty(messageElement, 'offsetTop', {
        configurable: true,
        get: () => 777,
      });

      controller.doScrollToMessageElement(messageElement, false);
      assert.strictEqual(h.container.scrollTop, 777);
    });

    test('doScrollToMessageElement(null) is a safe no-op', function (assert) {
      const h = makeHarness({ scrollTop: 42 });
      const controller = new MessagesScrollController(h.host);

      controller.doScrollToMessageElement(null);
      assert.strictEqual(h.container.scrollTop, 42);
    });

    test('doAutoScroll({ scrollToTop }) scrolls to the specified top offset', async function (assert) {
      const h = makeHarness({ scrollTop: 500 });

      h.setMessages([createPortableMessage({ id: 'msg1' })]);
      const controller = new MessagesScrollController(h.host);

      controller.connect();
      await rawTimeout(250);

      controller.doAutoScroll({ scrollToTop: 100 });
      await flushFrames();

      assert.strictEqual(h.container.scrollTop, 100);
      controller.disconnect();
    });

    test('doAutoScroll({ scrollToBottom }) scrolls to bottom minus offset', async function (assert) {
      const h = makeHarness({
        scrollHeight: 2000,
        clientHeight: 500,
        offsetHeight: 500,
        scrollTop: 0,
      });

      h.setMessages([createPortableMessage({ id: 'msg1' })]);
      const controller = new MessagesScrollController(h.host);

      controller.connect();
      await rawTimeout(250);

      // maxScrollTop = 2000 - 500 = 1500; with scrollToBottom = 50 -> 1450.
      controller.doAutoScroll({ scrollToBottom: 50 });
      await flushFrames();

      assert.strictEqual(h.container.scrollTop, 1450);
      controller.disconnect();
    });

    test('scrollElementIntoView scrolls the container when the element is below the visible area', async function (assert) {
      const h = makeHarness({
        scrollTop: 0,
        clientHeight: 500,
        offsetHeight: 500,
        scrollHeight: 2000,
      });
      const controller = new MessagesScrollController(h.host);
      const target = document.createElement('div');

      target.getBoundingClientRect = () =>
        ({ top: 600, bottom: 700, height: 100 }) as DOMRect;
      Object.defineProperty(target, 'offsetHeight', {
        configurable: true,
        get: () => 100,
      });

      controller.scrollElementIntoView(target);
      await flushFrames();

      assert.true(h.container.scrollTop > 0);
    });
  });

  module('auto-scroll and pinning lifecycle', function () {
    test('onHostUpdated pin flow: pins the last pinnable message, writing the spacer and moving scrollTop', async function (assert) {
      const h = makeHarness({
        scrollTop: 0,
        clientHeight: 500,
        scrollHeight: 1000,
        offsetHeight: 500,
        rectTop: 0,
      });
      const pinnable = createRealPinnableMessage(h.container, 'req-1', 200, 80);
      const placeholder = createPortableMessage({ id: 'ui-0' });
      const controller = new MessagesScrollController(h.host);

      h.setMessages([]);
      controller.connect();

      // The host updates with a placeholder and a pinnable request message.
      h.setMessages([placeholder, pinnable]);
      controller.onHostUpdated(null);
      await flushFrames();

      // The spacer includes the deficit of 240, and the container is at the pin.
      assert.true(h.spacerHeights.includes(240), h.spacerHeights.join());
      assert.strictEqual(h.container.scrollTop, 140);

      controller.disconnect();
    });

    test('restart: replacing all messages resets the pin, zeroes the spacer and scrolls to the top', async function (assert) {
      const h = makeHarness({
        scrollTop: 0,
        clientHeight: 500,
        scrollHeight: 1000,
        offsetHeight: 500,
        rectTop: 0,
      });
      const pinnable = createRealPinnableMessage(h.container, 'req-1', 200, 80);
      const placeholder = createPortableMessage({ id: 'ui-0' });
      const controller = new MessagesScrollController(h.host);

      h.setMessages([]);
      controller.connect();

      h.setMessages([placeholder, pinnable]);
      controller.onHostUpdated(null);
      await flushFrames();
      assert.strictEqual(h.container.scrollTop, 140);

      // The conversation restarts with only a welcome message.
      h.spacerHeights.length = 0;
      h.setMessages([createPortableMessage({ id: 'welcome' })]);
      controller.onHostUpdated(null);
      await flushFrames();

      assert.strictEqual(h.container.scrollTop, 0);
      assert.strictEqual(h.spacerHeights[h.spacerHeights.length - 1], 0);

      controller.disconnect();
    });

    test('disconnect stops active operations and allows a clean reconnect', function (assert) {
      const h = makeHarness({ scrollTop: 0 });
      const controller = new MessagesScrollController(h.host);

      controller.connect();
      controller.disconnect();

      // Calls after disconnect are safe no-ops.
      controller.onHostUpdated(null);
      controller.connect();
      controller.disconnect();
      assert.ok(true, 'nothing threw');
    });
  });
});
