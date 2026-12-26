import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, triggerKeyEvent, waitUntil } from '@ember/test-helpers';
import Resizer from '#src/components/resizer.gts';
import { tracked } from '@glimmer/tracking';
import './resizer-test.css';
import style from 'ember-style-modifier';

import type { RenderingTestContext } from '@ember/test-helpers';

function mouseEvent(type: string, options: MouseEventInit = {}) {
  return new MouseEvent(type, {
    bubbles: true,
    cancelable: true,
    button: 0,
    ...options,
  });
}

module('Integration | Component | Resizer', (hooks) => {
  setupRenderingTest(hooks);

  test('it renders with the correct role, orientation and classes', async function (this: RenderingTestContext, assert) {
    await render(<template><Resizer @orientation="horizontal" /></template>);

    const resizer = this.element.querySelector('[role="separator"]');

    assert.dom(resizer).exists();
    assert.dom(resizer).hasAttribute('aria-orientation', 'horizontal');
    assert.dom(resizer).hasAttribute('aria-live', 'assertive');
    assert.dom(resizer).hasAttribute('tabindex', '0');
    assert.dom(resizer).hasClass('cds--resizer');
    assert.dom(resizer).hasClass('cds--resizer--horizontal');
  });

  test('it applies the vertical orientation class', async function (this: RenderingTestContext, assert) {
    await render(<template><Resizer @orientation="vertical" /></template>);

    assert.dom('[role="separator"]').hasClass('cds--resizer--vertical');
  });

  test('it defaults the handle thickness to 4px', async function (this: RenderingTestContext, assert) {
    await render(<template><Resizer @orientation="horizontal" /></template>);

    const resizer = this.element.querySelector(
      '[role="separator"]',
    ) as HTMLElement;

    assert.strictEqual(resizer.style.blockSize, '0.25rem');
  });

  test('it accepts a custom thickness', async function (this: RenderingTestContext, assert) {
    await render(
      <template><Resizer @orientation="vertical" @thickness={{8}} /></template>,
    );

    const resizer = this.element.querySelector(
      '[role="separator"]',
    ) as HTMLElement;

    assert.strictEqual(resizer.style.inlineSize, '0.5rem');
  });

  test('it yields block content into the handle', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <Resizer @orientation="horizontal">
          <span data-test-handle-icon>::</span>
        </Resizer>
      </template>,
    );

    assert.dom('[role="separator"] [data-test-handle-icon]').exists();
  });

  test('dragging resizes the previous and next siblings by default', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <div class="resizer-test__pane"></div>
        <Resizer @orientation="horizontal" />
        <div class="resizer-test__pane"></div>
      </template>,
    );

    const resizer = this.element.querySelector(
      '[role="separator"]',
    ) as HTMLElement;
    const prev = resizer.previousElementSibling as HTMLElement;
    const next = resizer.nextElementSibling as HTMLElement;
    const prevHeight = prev.getBoundingClientRect().height;
    const nextHeight = next.getBoundingClientRect().height;

    resizer.dispatchEvent(mouseEvent('mousedown', { clientX: 0, clientY: 0 }));
    window.dispatchEvent(mouseEvent('mousemove', { clientX: 0, clientY: 20 }));
    window.dispatchEvent(mouseEvent('mouseup', { clientX: 0, clientY: 20 }));

    assert.strictEqual(prev.style.height, `${prevHeight + 20}px`);
    assert.strictEqual(next.style.height, `${nextHeight - 20}px`);
  });

  test('@onResize makes the component fully controlled', async function (this: RenderingTestContext, assert) {
    const deltas: number[] = [];
    const onResize = (_event: MouseEvent | KeyboardEvent, delta: number) =>
      deltas.push(delta);

    await render(
      <template>
        <div class="resizer-test__pane"></div>
        <Resizer @orientation="horizontal" @onResize={{onResize}} />
        <div class="resizer-test__pane"></div>
      </template>,
    );

    const resizer = this.element.querySelector(
      '[role="separator"]',
    ) as HTMLElement;
    const prev = resizer.previousElementSibling as HTMLElement;
    const next = resizer.nextElementSibling as HTMLElement;

    resizer.dispatchEvent(mouseEvent('mousedown', { clientX: 0, clientY: 0 }));
    window.dispatchEvent(mouseEvent('mousemove', { clientX: 0, clientY: 15 }));
    window.dispatchEvent(mouseEvent('mouseup', { clientX: 0, clientY: 15 }));

    assert.deepEqual(deltas, [15]);
    assert.strictEqual(
      prev.style.height,
      '',
      'siblings are not auto-resized when controlled',
    );
    assert.strictEqual(
      next.style.height,
      '',
      'siblings are not auto-resized when controlled',
    );
  });

  test('@onResizeEnd is called on mouse-up with the resizer element', async function (this: RenderingTestContext, assert) {
    const calls: unknown[] = [];
    const onResizeEnd = (
      _event: MouseEvent | KeyboardEvent,
      element: HTMLDivElement,
    ) => calls.push(element);

    await render(
      <template>
        <div></div>
        <Resizer @orientation="horizontal" @onResizeEnd={{onResizeEnd}} />
        <div></div>
      </template>,
    );

    const resizer = this.element.querySelector(
      '[role="separator"]',
    ) as HTMLElement;

    resizer.dispatchEvent(mouseEvent('mousedown', { clientX: 0, clientY: 0 }));
    window.dispatchEvent(mouseEvent('mouseup', { clientX: 0, clientY: 0 }));

    assert.strictEqual(calls.length, 1);
    assert.strictEqual(calls[0], resizer);
  });

  test("it reports the previous pane's share as aria-valuenow", async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <div class="resizer-test__pane"></div>
        <Resizer @orientation="horizontal" />
        <div class="resizer-test__pane"></div>
      </template>,
    );

    const resizer = this.element.querySelector(
      '[role="separator"]',
    ) as HTMLElement;

    assert.dom(resizer).hasAttribute('aria-valuemin', '0');
    assert.dom(resizer).hasAttribute('aria-valuemax', '100');
    assert.dom(resizer).hasAttribute('aria-valuenow', '50');

    await triggerKeyEvent(resizer, 'keydown', 'Home');
    await waitUntil(() => resizer.getAttribute('aria-valuenow') === '0');
    assert.dom(resizer).hasAttribute('aria-valuenow', '0');
  });

  test('arrow keys resize by 5px, and by 25px with Shift', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <div class="resizer-test__pane"></div>
        <Resizer @orientation="horizontal" />
        <div class="resizer-test__pane"></div>
      </template>,
    );

    const resizer = this.element.querySelector(
      '[role="separator"]',
    ) as HTMLElement;
    const prev = resizer.previousElementSibling as HTMLElement;

    const beforeFirstPress = prev.getBoundingClientRect().height;

    await triggerKeyEvent(resizer, 'keydown', 'ArrowDown');
    assert.strictEqual(prev.style.height, `${beforeFirstPress + 5}px`);

    const beforeSecondPress = prev.getBoundingClientRect().height;

    await triggerKeyEvent(resizer, 'keydown', 'ArrowDown', { shiftKey: true });
    assert.strictEqual(prev.style.height, `${beforeSecondPress + 25}px`);
  });

  test('Home key collapses the previous sibling to 0 and expands the next sibling', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <div class="resizer-test__pane"></div>
        <Resizer @orientation="horizontal" />
        <div class="resizer-test__pane"></div>
      </template>,
    );

    const resizer = this.element.querySelector(
      '[role="separator"]',
    ) as HTMLElement;
    const prev = resizer.previousElementSibling as HTMLElement;
    const next = resizer.nextElementSibling as HTMLElement;
    const prevHeight = prev.getBoundingClientRect().height;
    const nextHeight = next.getBoundingClientRect().height;

    await triggerKeyEvent(resizer, 'keydown', 'Home');

    assert.strictEqual(prev.style.height, '0px');
    assert.strictEqual(next.style.height, `${nextHeight + prevHeight}px`);
  });

  test('End key collapses the next sibling to 0 and expands the previous sibling', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <div class="resizer-test__pane"></div>
        <Resizer @orientation="horizontal" />
        <div class="resizer-test__pane"></div>
      </template>,
    );

    const resizer = this.element.querySelector(
      '[role="separator"]',
    ) as HTMLElement;
    const prev = resizer.previousElementSibling as HTMLElement;
    const next = resizer.nextElementSibling as HTMLElement;
    const prevHeight = prev.getBoundingClientRect().height;
    const nextHeight = next.getBoundingClientRect().height;

    await triggerKeyEvent(resizer, 'keydown', 'End');

    assert.strictEqual(next.style.height, '0px');
    assert.strictEqual(prev.style.height, `${prevHeight + nextHeight}px`);
  });

  test('@onResizeEnd fires (debounced) after a key-driven resize', async function (this: RenderingTestContext, assert) {
    let called = false;
    const onResizeEnd = () => (called = true);

    await render(
      <template>
        <div></div>
        <Resizer @orientation="horizontal" @onResizeEnd={{onResizeEnd}} />
        <div></div>
      </template>,
    );

    const resizer = this.element.querySelector(
      '[role="separator"]',
    ) as HTMLElement;

    // `triggerKeyEvent` awaits Ember's settledness, which includes the
    // ember-concurrency debounce task, so the call has already landed by
    // the time this resolves — this asserts it fires at all, not its timing.
    await triggerKeyEvent(resizer, 'keydown', 'ArrowDown');

    assert.ok(called);
  });

  test('double-click resets siblings to their initial size', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <div class="resizer-test__pane"></div>
        <Resizer @orientation="horizontal" />
        <div class="resizer-test__pane"></div>
      </template>,
    );

    const resizer = this.element.querySelector(
      '[role="separator"]',
    ) as HTMLElement;
    const prev = resizer.previousElementSibling as HTMLElement;
    const initialHeight = prev.getBoundingClientRect().height;

    resizer.dispatchEvent(mouseEvent('mousedown', { clientX: 0, clientY: 0 }));
    window.dispatchEvent(mouseEvent('mousemove', { clientX: 0, clientY: 30 }));
    window.dispatchEvent(mouseEvent('mouseup', { clientX: 0, clientY: 30 }));
    assert.strictEqual(prev.style.height, `${initialHeight + 30}px`);

    resizer.dispatchEvent(mouseEvent('dblclick'));
    assert.strictEqual(prev.style.height, `${initialHeight}px`);
  });

  test('double-click restores sizes the siblings got from their own modifiers', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <div {{style height="100px"}}></div>
        <Resizer @orientation="horizontal" />
        <div {{style height="100px"}}></div>
      </template>,
    );

    const resizer = this.element.querySelector(
      '[role="separator"]',
    ) as HTMLElement;
    const next = resizer.nextElementSibling as HTMLElement;

    await waitUntil(() => resizer.getAttribute('aria-valuenow') === '50');
    const nextHeight = next.getBoundingClientRect().height;

    resizer.dispatchEvent(mouseEvent('mousedown', { clientX: 0, clientY: 0 }));
    window.dispatchEvent(mouseEvent('mousemove', { clientX: 0, clientY: 30 }));
    window.dispatchEvent(mouseEvent('mouseup', { clientX: 0, clientY: 30 }));
    assert.strictEqual(next.style.height, `${nextHeight - 30}px`);

    resizer.dispatchEvent(mouseEvent('dblclick'));
    assert.strictEqual(next.style.height, `${nextHeight}px`);
  });

  test('@onDoubleClick suppresses the default reset behavior', async function (this: RenderingTestContext, assert) {
    const called = tracked(false);
    const onDoubleClick = () => (called.value = true);

    await render(
      <template>
        <div class="resizer-test__pane"></div>
        <Resizer @orientation="horizontal" @onDoubleClick={{onDoubleClick}} />
        <div class="resizer-test__pane"></div>
      </template>,
    );

    const resizer = this.element.querySelector(
      '[role="separator"]',
    ) as HTMLElement;
    const prev = resizer.previousElementSibling as HTMLElement;
    const initialHeight = prev.getBoundingClientRect().height;

    resizer.dispatchEvent(mouseEvent('mousedown', { clientX: 0, clientY: 0 }));
    window.dispatchEvent(mouseEvent('mousemove', { clientX: 0, clientY: 30 }));
    window.dispatchEvent(mouseEvent('mouseup', { clientX: 0, clientY: 30 }));

    resizer.dispatchEvent(mouseEvent('dblclick'));

    assert.true(called.value);
    assert.strictEqual(
      prev.style.height,
      `${initialHeight + 30}px`,
      'default reset is suppressed',
    );
  });

  test('right to left, the handle follows the pointer and the arrow keys', async function (this: RenderingTestContext, assert) {
    const deltas: number[] = [];
    const onResize = (_event: MouseEvent | KeyboardEvent, delta: number) =>
      deltas.push(delta);

    await render(
      <template>
        <div dir="rtl">
          <div {{style width="200px"}}></div>
          <Resizer @orientation="vertical" />
          <div {{style width="200px"}}></div>
          <Resizer @orientation="vertical" @onResize={{onResize}} />
          <Resizer @orientation="horizontal" @onResize={{onResize}} />
        </div>
      </template>,
    );

    const [sizing, vertical, horizontal] =
      this.element.querySelectorAll('[role="separator"]');
    const prev = sizing!.previousElementSibling as HTMLElement;
    // The test container is scaled, so read the width the resizer reads.
    const width = () => prev.getBoundingClientRect().width;
    let before = width();

    sizing!.dispatchEvent(mouseEvent('mousedown', { clientX: 0 }));
    window.dispatchEvent(mouseEvent('mousemove', { clientX: 20 }));
    window.dispatchEvent(mouseEvent('mouseup', { clientX: 20 }));
    assert.strictEqual(prev.style.width, `${before - 20}px`);
    before = width();

    await triggerKeyEvent(sizing!, 'keydown', 'ArrowRight');
    assert.strictEqual(prev.style.width, `${before - 5}px`);

    vertical!.dispatchEvent(mouseEvent('mousedown', { clientX: 0 }));
    window.dispatchEvent(mouseEvent('mousemove', { clientX: 20 }));
    window.dispatchEvent(mouseEvent('mouseup', { clientX: 20 }));
    await triggerKeyEvent(vertical!, 'keydown', 'ArrowLeft');

    horizontal!.dispatchEvent(mouseEvent('mousedown', { clientY: 0 }));
    window.dispatchEvent(mouseEvent('mousemove', { clientY: 20 }));
    window.dispatchEvent(mouseEvent('mouseup', { clientY: 20 }));
    await triggerKeyEvent(horizontal!, 'keydown', 'ArrowDown');

    assert.deepEqual(deltas, [-20, 5, 20, 5]);
  });
});
