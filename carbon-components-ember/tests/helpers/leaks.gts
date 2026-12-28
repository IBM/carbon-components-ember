import * as QUnit from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { clearRender, getContext, render } from '@ember/test-helpers';
import { modifier } from 'ember-modifier';
import { isDirectionRTL } from '#src/utils/direction.ts';

/** Something a test started that nothing has stopped yet. */
interface Held {
  what: string;
  stack: string;
}

type Callback = (...args: unknown[]) => void;

const held = new Set<Held>();
const rendered: { test: string; element: WeakRef<Element> }[] = [];

function hold(what: string): Held {
  // Without the frames of this file's own functions.
  const stack = new Error().stack?.split('\n').slice(3, 12).join('\n') ?? '';
  const item = { what, stack };

  held.add(item);

  return item;
}

function describe(target: EventTarget) {
  if (target instanceof Element) {
    return (target.cloneNode() as Element).outerHTML.slice(0, 200);
  }

  return target === window ? 'window' : target.constructor.name;
}

/**
 * Whether `target` stays once what a test rendered is gone, and keeps its
 * listeners' callbacks. What's on a rendered element goes with it.
 */
function outlivesTest(target: EventTarget) {
  return target instanceof Node
    ? target.contains(document.getElementById('ember-testing'))
    : target === window ||
        target === window.visualViewport ||
        target === document.fonts ||
        target instanceof MediaQueryList;
}

/** `addEventListener`'s options, which can be a boolean, or null. */
function listenerOptions(options: unknown): AddEventListenerOptions {
  return typeof options === 'object'
    ? (options ?? {})
    : { capture: Boolean(options) };
}

function trackListeners() {
  // eslint-disable-next-line @typescript-eslint/unbound-method -- called with `call`
  const { addEventListener, removeEventListener } = EventTarget.prototype;
  const listeners = new WeakMap<
    EventTarget,
    { key: unknown[]; drop: () => void }[]
  >();
  const find = (target: EventTarget, key: unknown[]) =>
    listeners
      .get(target)
      ?.find((listener) => listener.key.every((part, i) => part === key[i]));

  EventTarget.prototype.addEventListener = function (type, callback, options) {
    // A bare call has no `this`.
    const target = this ?? window;
    const { capture = false, once, signal } = listenerOptions(options);
    const key = [type, callback, capture];

    if (
      !callback ||
      signal?.aborted ||
      !outlivesTest(target) ||
      find(target, key)
    ) {
      addEventListener.call(target, type, callback, options);

      return;
    }

    const item = hold(`a "${type}" listener on ${describe(target)}`);
    const own = listeners.get(target) ?? [];
    const listener = {
      key,
      drop: () => {
        held.delete(item);
        own.splice(own.indexOf(listener), 1);
        removeEventListener.call(target, type, listener.drop, options);
      },
    };

    own.push(listener);
    listeners.set(target, own);

    if (once) {
      // First, as the callback can stop the event.
      addEventListener.call(target, type, listener.drop, options);
    }

    if (signal) {
      addEventListener.call(signal, 'abort', listener.drop, { once: true });
    }

    addEventListener.call(target, type, callback, options);
  };

  EventTarget.prototype.removeEventListener = function (
    type,
    callback,
    options,
  ) {
    // A bare call has no `this`.
    const target = this ?? window;

    const { capture = false } = listenerOptions(options);

    find(target, [type, callback, capture])?.drop();
    removeEventListener.call(target, type, callback, options);
  };
}

function trackObserver(
  name: 'IntersectionObserver' | 'MutationObserver' | 'ResizeObserver',
) {
  const prototype = window[name].prototype as {
    observe: (this: object, target: Node, options?: object) => void;
    unobserve?: (this: object, target: Node) => void;
    disconnect: (this: object) => void;
  };
  const { observe, unobserve, disconnect } = prototype;
  const observed = new WeakMap<object, Map<Node, Held>>();

  const drop = (observer: object, target: Node) => {
    const targets = observed.get(observer);
    const item = targets?.get(target);

    if (item) {
      held.delete(item);
      targets?.delete(target);
    }
  };

  prototype.observe = function (target, options) {
    observe.call(this, target, options);

    // A MutationObserver goes with the elements it observes, unlike the others.
    if (name === 'MutationObserver' && !outlivesTest(target)) {
      return;
    }

    const targets = observed.get(this) ?? new Map<Node, Held>();

    observed.set(this, targets);

    if (!targets.has(target)) {
      targets.set(target, hold(`a ${name} on ${describe(target)}`));
    }
  };

  if (unobserve) {
    prototype.unobserve = function (target) {
      drop(this, target);
      unobserve.call(this, target);
    };
  }

  prototype.disconnect = function () {
    [...(observed.get(this)?.keys() ?? [])].forEach((target) =>
      drop(this, target),
    );
    disconnect.call(this);
  };
}

function trackTimer(
  start: 'requestAnimationFrame' | 'setInterval' | 'setTimeout',
  stop: 'cancelAnimationFrame' | 'clearInterval' | 'clearTimeout',
  timers = new Map<unknown, Held>(),
) {
  const globals = window as unknown as Record<
    string,
    (...args: unknown[]) => unknown
  >;
  const original = globals[start]!.bind(window);
  const cancel = globals[stop]!.bind(window);

  const drop = (id: unknown) => {
    const item = timers.get(id);

    if (item) {
      held.delete(item);
      timers.delete(id);
    }
  };

  globals[start] = (callback, ...rest) => {
    const id = original(
      (...args: unknown[]) => {
        if (start !== 'setInterval') {
          drop(id);
        }

        (callback as Callback)(...args);
      },
      ...rest,
    );
    const delay = typeof rest[0] === 'number' ? ` of ${rest[0]}ms` : '';

    timers.set(id, hold(`a ${start}${delay}`));

    return id;
  };

  globals[stop] = (id) => {
    drop(id);
    cancel(id);
  };
}

/**
 * The console keeps what's logged, and an error's stack keeps the functions
 * on it until something reads it, so this does.
 */
function readLoggedStacks() {
  for (const method of ['error', 'warn'] as const) {
    const log = console[method].bind(console);

    console[method] = (...args: unknown[]) => {
      args.forEach((arg) => arg instanceof Error && arg.stack);
      log(...args);
    };
  }
}

const nextFrame = () =>
  new Promise((resolve) => requestAnimationFrame(resolve));

/**
 * How many frames to give something to finish. An interval gets longer, as
 * d3's goes once the animation of a removed chart ends.
 */
const patience = ({ what }: Held) => (what.includes('setInterval') ? 90 : 10);

const elementsOnPage = () => [
  ...document.body.children,
  ...document.getElementById('ember-testing')!.children,
];

/** What's held and on the page now, to compare with later. */
function snapshot() {
  const before = new Set<unknown>([...held, ...elementsOnPage()]);
  const added = (): Held[] => [
    ...[...held].filter((item) => !before.has(item)),
    ...elementsOnPage()
      .filter((element) => !before.has(element))
      .map((element) => ({ what: describe(element), stack: '' })),
  ];

  return {
    /** What wasn't there then, and doesn't go by itself. */
    async added() {
      for (let i = 0; added().some((item) => i < patience(item)); i++) {
        await nextFrame();
      }

      return added();
    },
  };
}

function fail(assert: Assert, message: string, items: Held[]) {
  for (const { what, stack } of items) {
    assert.pushResult({
      result: false,
      actual: `${what}\n${stack}`,
      expected: undefined,
      message,
    });
  }
}

/**
 * Runs a test, then removes what it rendered while its app still runs, as an
 * app does when it leaves a page. Returns what stays behind.
 */
async function leftByRendering(test: string, run: () => unknown) {
  const start = snapshot();
  const before = elementsOnPage();

  await run();

  // A test that renders nothing has no element.
  if (!(getContext() as { element?: Element } | undefined)?.element) {
    return [];
  }

  for (const root of elementsOnPage()) {
    if (!before.includes(root)) {
      for (const element of [root, ...root.querySelectorAll('*')]) {
        rendered.push({ test, element: new WeakRef(element) });
      }
    }
  }

  try {
    // Ember keeps the last render's first and last nodes until the next one.
    await render(<template><hr /></template>);
    await clearRender();
  } catch (error) {
    // An application test's routes render, not the test.
    if (String(error).includes('setupRenderingContext')) {
      return [];
    }

    throw error;
  }

  // The theme service listens to one for as long as the app lives.
  return (await start.added()).filter(
    ({ what }) => !what.endsWith('MediaQueryList'),
  );
}

/**
 * Fails each test that leaves a listener, observer, timer or element behind,
 * both when what it rendered is removed and when its app is destroyed.
 */
export function failOnLeaks() {
  // This observes the page's direction for as long as the page lives.
  isDirectionRTL();

  trackListeners();
  trackObserver('IntersectionObserver');
  trackObserver('MutationObserver');
  trackObserver('ResizeObserver');
  // These share their ids: either `clear` stops either.
  const timers = new Map<unknown, Held>();

  trackTimer('setTimeout', 'clearTimeout', timers);
  trackTimer('setInterval', 'clearInterval', timers);
  trackTimer('requestAnimationFrame', 'cancelAnimationFrame');
  readLoggedStacks();

  let start = snapshot();
  let reported: Held[] = [];

  QUnit.hooks.beforeEach(() => {
    start = snapshot();
    reported = [];

    const current = QUnit.config.current as {
      callback: (this: unknown, assert: Assert) => unknown;
      module: { name: string };
      testName: string;
    };
    const { callback, module, testName } = current;

    // Not in `afterEach`, which runs once the test's app is gone.
    current.callback = async function (assert) {
      reported = await leftByRendering(`${module.name}: ${testName}`, () =>
        callback.call(this, assert),
      );
      fail(assert, 'Left behind by what the test rendered', reported);
    };
  });

  QUnit.hooks.afterEach(async (assert) => {
    const left = await start.added();

    fail(
      assert,
      'Left behind by the test',
      left.filter((item) => !reported.some(({ what }) => what === item.what)),
    );
  });
}

/**
 * Adds a module that runs last, whichever tests were asked for: two tests
 * that leaks are found, and one that fails for each test whose elements are
 * still in memory. Call it once the tests are loaded. The last needs
 * Chrome's `--js-flags=--expose-gc`; `?leaks=gc` fails without it.
 */
export function addLeakTests() {
  const { filter, module, moduleId, testId, testFilter } = QUnit.config;
  const hasGc = 'gc' in globalThis;
  const needsGc = new URLSearchParams(location.search).get('leaks') === 'gc';

  Object.assign(QUnit.config, {
    filter: undefined,
    module: undefined,
    moduleId: undefined,
    testId: undefined,
    testFilter: undefined,
    // Otherwise a test that failed the last time runs first.
    reorder: false,
  });
  QUnit.module('Leaks', (hooks) => {
    setupRenderingTest(hooks);

    QUnit.test('what a test leaves behind is found', findsLeaks);
    QUnit.test('what a component leaves behind is found', findsComponentLeaks);
    QUnit.test.if(
      'nothing the tests rendered is still in memory',
      hasGc || needsGc,
      freesElements,
    );
  });
  Object.assign(QUnit.config, { filter, module, moduleId, testId, testFilter });
}

const whats = (items: Held[]) => items.map(({ what }) => what);

async function findsLeaks(assert: Assert) {
  const start = snapshot();

  const listener = () => {};

  const stopEvent = (event: Event) => event.stopImmediatePropagation();
  const controller = new AbortController();
  const element = document.createElement('hr');
  const inContainer = document.createElement('br');
  const observers = [
    new ResizeObserver(listener),
    new IntersectionObserver(listener),
    new MutationObserver(listener),
  ];
  let frame = 0;

  const loop = () => {
    frame = requestAnimationFrame(loop);
  };

  document.addEventListener('leak', listener, { capture: true });
  document.addEventListener('leak-once', stopEvent, { once: true });
  window.addEventListener('leak', listener, { signal: controller.signal });
  observers[0]!.observe(element);
  observers[1]!.observe(element);
  observers[2]!.observe(document.body, { childList: true });
  const timeout = setTimeout(listener, 60_000);
  const interval = setInterval(listener, 60_000);

  loop();
  document.body.append(element);
  document.getElementById('ember-testing')!.append(inContainer);

  assert.deepEqual(whats(await start.added()).sort(), [
    '<br>',
    '<hr>',
    'a "leak" listener on HTMLDocument',
    'a "leak" listener on window',
    'a "leak-once" listener on HTMLDocument',
    `a IntersectionObserver on <hr>`,
    `a MutationObserver on ${describe(document.body)}`,
    'a ResizeObserver on <hr>',
    'a requestAnimationFrame',
    'a setInterval of 60000ms',
    'a setTimeout of 60000ms',
  ]);

  document.removeEventListener('leak', listener, true);
  document.dispatchEvent(new Event('leak-once'));
  controller.abort();
  observers.forEach((observer) => observer.disconnect());
  clearTimeout(timeout);
  // Either `clear` stops either.
  clearTimeout(interval);
  cancelAnimationFrame(frame);
  element.remove();
  inContainer.remove();
  assert.deepEqual(whats(await start.added()), []);
}

async function findsComponentLeaks(assert: Assert) {
  const listener = () => {};

  const listen = modifier(() => {
    document.addEventListener('leak', listener);
  });
  const left = await leftByRendering('a test', () =>
    render(<template><hr {{listen}} /></template>),
  );

  assert.deepEqual(whats(left), ['a "leak" listener on HTMLDocument']);
  document.removeEventListener('leak', listener);

  // For the next test, which checks that this one's elements were recorded.
  await render(<template><hr /></template>);
}

/**
 * The tests whose elements are still in memory, with a description of what
 * is: holding the elements themselves would keep them there.
 */
function survivors() {
  const tests = new Map<string, string[]>();

  for (const { test, element } of rendered) {
    const alive = element.deref();

    if (alive) {
      tests.set(test, [...(tests.get(test) ?? []), describe(alive)]);
    }
  }

  // prosemirror-history keeps the last rich PromptLine's editor, until the
  // next one's replaces it.
  const editors = [...tests].filter(([, elements]) =>
    elements.some((element) => /"cds-aichat-prompt-line\s/.test(element)),
  );

  if (editors.length === 1) {
    tests.delete(editors[0]![0]);
  }

  return tests;
}

async function freesElements(assert: Assert) {
  const { gc } = globalThis as unknown as {
    gc: (options: { type: 'major'; execution: 'async' }) => Promise<void>;
  };

  assert.true(
    'gc' in globalThis,
    'Chrome was started with --js-flags=--expose-gc',
  );
  assert.true(
    rendered.some(({ test }) => test.startsWith('Leaks: ')),
    'what the tests render is recorded',
  );

  let kept = survivors();

  // One collection can miss some, so it tries again while any are left.
  for (let i = 0; i < 10 && kept.size; i++) {
    await new Promise((resolve) => setTimeout(resolve, 50));
    await gc({ type: 'major', execution: 'async' });
    kept = survivors();
  }

  for (const [test, elements] of kept) {
    assert.pushResult({
      result: false,
      actual: `${elements.length} elements, such as ${elements[0]}`,
      expected: undefined,
      message: `Still in memory from "${test}"`,
    });
  }

  assert.strictEqual(kept.size, 0, `of ${rendered.length} elements`);
}
