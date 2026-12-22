import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  blur,
  find,
  focus,
  render,
  settled,
  triggerKeyEvent,
} from '@ember/test-helpers';
import { trackedObject } from '@ember/reactive/collections';
import ContextMenu from '#src/components/context-menu.gts';
import Modal from '#src/components/modal.gts';
import { waitForAnimationFrame } from '../helpers';

const rightClick = (element: Element, clientX: number, clientY: number) => {
  const event = new MouseEvent('contextmenu', {
    bubbles: true,
    cancelable: true,
    clientX,
    clientY,
  });

  element.dispatchEvent(event);

  return event;
};

// Right-clicks, then waits for the Menu to open and position itself.
const openAt = async (element: Element, clientX: number, clientY: number) => {
  const event = rightClick(element, clientX, clientY);

  await settled();
  await waitForAnimationFrame();

  return event;
};

const position = (element: Element) => {
  const { left, top } = element.getBoundingClientRect();

  return [left, top];
};

interface Context {
  container: HTMLElement;
}

module('Integration | Component | ContextMenu', (hooks) => {
  setupRenderingTest(hooks);

  // The Menu renders into a container of the test's own, outside the
  // rendering-test root, as the Menu tests explain.
  hooks.beforeEach(function (this: Context) {
    this.container = document.createElement('div');
    document.body.appendChild(this.container);
  });

  hooks.afterEach(function (this: Context) {
    this.container.remove();
  });

  test("opens the Menu where its element is right-clicked, instead of the browser's", async function (this: Context, assert) {
    const target = this.container;

    await render(
      <template>
        <ContextMenu as |Menu trigger|>
          <div id="trigger" {{trigger}}>Files</div>
          <Menu @label="Actions" @target={{target}} as |MenuItem|>
            <MenuItem @label="Rename" />
          </Menu>
        </ContextMenu>
        <p id="outside">Elsewhere</p>
      </template>,
    );

    const outside = await openAt(find('#outside')!, 10, 10);

    assert.false(outside.defaultPrevented, 'elsewhere, the browser opens its');
    assert.dom('[role="menu"]', target).doesNotExist();

    const event = await openAt(find('#trigger')!, 30, 40);

    assert.true(event.defaultPrevented, "the browser's menu doesn't open");
    assert.deepEqual(
      position(target.querySelector('[role="menu"]')!),
      [30, 40],
    );
    assert.dom('.cds--menu-item', target).isFocused();
  });

  test('opens at the pointer in a @target that moves its containing block', async function (this: Context, assert) {
    const target = this.container;

    // The transform makes the target the menu's containing block.
    Object.assign(target.style, {
      position: 'fixed',
      left: '100px',
      top: '50px',
      transform: 'translate(0)',
    });

    await render(
      <template>
        <ContextMenu as |Menu trigger|>
          <div id="trigger" {{trigger}}>Files</div>
          <Menu @label="Actions" @target={{target}} as |MenuItem|>
            <MenuItem @label="Rename" />
          </Menu>
        </ContextMenu>
      </template>,
    );

    await openAt(find('#trigger')!, 130, 140);

    assert.deepEqual(
      position(target.querySelector('[role="menu"]')!),
      [130, 140],
    );
  });

  test('Escape closes it and gives focus back, as when the menu key opened it', async function (this: Context, assert) {
    const target = this.container;
    let closed = 0;
    const onClose = () => closed++;

    await render(
      <template>
        <ContextMenu @onClose={{onClose}} as |Menu trigger|>
          <div {{trigger}}>
            <button id="file" type="button">notes.txt</button>
          </div>
          <Menu @label="Actions" @target={{target}} as |MenuItem|>
            <MenuItem @label="Rename" />
          </Menu>
        </ContextMenu>
      </template>,
    );

    await focus('#file');
    await openAt(find('#file')!, 30, 40);
    await triggerKeyEvent(
      target.querySelector('[role="menu"]')!,
      'keydown',
      'Escape',
    );

    assert.dom('[role="menu"]', target).doesNotExist();
    assert.dom('#file').isFocused();
    assert.strictEqual(closed, 1, 'its @onClose is called');
  });

  test('the Menu takes none of the arguments ContextMenu sets', async function (assert) {
    const noop = () => undefined;

    await render(
      <template>
        <ContextMenu as |Menu|>
          {{! @glint-expect-error: ContextMenu closes it; @onClose goes on ContextMenu }}
          <Menu @label="Actions" @onClose={{noop}} />
        </ContextMenu>
      </template>,
    );

    assert.dom('[role="menu"]').doesNotExist();
  });

  test('a right-click elsewhere closes it, and the next one opens it there', async function (this: Context, assert) {
    const target = this.container;

    await render(
      <template>
        <ContextMenu as |Menu trigger|>
          <div id="trigger" {{trigger}}>Files</div>
          <Menu @label="Actions" @target={{target}} as |MenuItem|>
            <MenuItem @label="Rename" />
          </Menu>
        </ContextMenu>
      </template>,
    );

    await openAt(find('#trigger')!, 30, 40);
    // Pressing the button down moves focus out of the menu first.
    await blur(target.querySelector('.cds--menu-item')!);

    assert.dom('[role="menu"]', target).doesNotExist();

    await openAt(find('#trigger')!, 60, 80);

    assert.deepEqual(
      position(target.querySelector('[role="menu"]')!),
      [60, 80],
    );
  });

  test('its trigger can go on several elements, SVG ones too', async function (this: Context, assert) {
    const target = this.container;

    await render(
      <template>
        <ContextMenu as |Menu trigger|>
          <div id="list" {{trigger}}>Files</div>
          <svg id="chart" width="100" height="50" {{trigger}}>
            <rect width="100" height="50" />
          </svg>
          <Menu @label="Actions" @target={{target}} as |MenuItem|>
            <MenuItem @label="Rename" />
          </Menu>
        </ContextMenu>
      </template>,
    );

    await openAt(find('#chart rect')!, 30, 40);

    assert.deepEqual(
      position(target.querySelector('[role="menu"]')!),
      [30, 40],
    );

    await triggerKeyEvent(
      target.querySelector('[role="menu"]')!,
      'keydown',
      'Escape',
    );
    await openAt(find('#list')!, 60, 80);

    assert.deepEqual(
      position(target.querySelector('[role="menu"]')!),
      [60, 80],
    );
  });

  test('inside another one, only its own menu opens', async function (this: Context, assert) {
    const target = this.container;

    await render(
      <template>
        <ContextMenu as |TableMenu tableTrigger|>
          <div {{tableTrigger}}>
            <ContextMenu as |RowMenu rowTrigger|>
              <div id="row" {{rowTrigger}}>Row</div>
              <RowMenu @label="Row" @target={{target}} as |MenuItem|>
                <MenuItem @label="Edit row" />
              </RowMenu>
            </ContextMenu>
          </div>
          <TableMenu @label="Table" @target={{target}} as |MenuItem|>
            <MenuItem @label="Add row" />
          </TableMenu>
        </ContextMenu>
      </template>,
    );

    await openAt(find('#row')!, 30, 40);

    assert.dom('[role="menu"][aria-label="Row"]', target).exists();
    assert.dom('[role="menu"][aria-label="Table"]', target).doesNotExist();
  });

  test("with @page, it leaves another one's trigger to that one", async function (this: Context, assert) {
    const target = this.container;

    await render(
      <template>
        <ContextMenu @page={{true}} as |PageMenu|>
          <PageMenu @label="Page" @target={{target}} as |MenuItem|>
            <MenuItem @label="Reload" />
          </PageMenu>
        </ContextMenu>
        <ContextMenu as |RowMenu trigger|>
          <div id="row" {{trigger}}>Row</div>
          <RowMenu @label="Row" @target={{target}} as |MenuItem|>
            <MenuItem @label="Edit row" />
          </RowMenu>
        </ContextMenu>
      </template>,
    );

    await openAt(find('#row')!, 30, 40);

    assert.dom('[role="menu"][aria-label="Row"]', target).exists();
    assert.dom('[role="menu"][aria-label="Page"]', target).doesNotExist();
  });

  test('stops listening once its element is gone', async function (this: Context, assert) {
    const target = this.container;
    const state = trackedObject({ shown: true });

    await render(
      <template>
        <ContextMenu as |Menu trigger|>
          {{#if state.shown}}
            <div id="trigger" {{trigger}}>Files</div>
          {{/if}}
          <Menu @label="Actions" @target={{target}} as |MenuItem|>
            <MenuItem @label="Rename" />
          </Menu>
        </ContextMenu>
      </template>,
    );

    const element = find('#trigger')!;

    state.shown = false;
    await settled();

    assert.false((await openAt(element, 30, 40)).defaultPrevented);
    assert.dom('[role="menu"]', target).doesNotExist();
  });

  test('with @page, opens wherever the page is right-clicked', async function (this: Context, assert) {
    const target = this.container;
    const state = trackedObject({ page: true, shown: true });

    await render(
      <template>
        {{#if state.shown}}
          <ContextMenu @page={{state.page}} as |Menu|>
            <Menu @label="Page" @target={{target}} as |MenuItem|>
              <MenuItem @label="Reload" />
            </Menu>
          </ContextMenu>
        {{/if}}
      </template>,
    );

    const event = await openAt(document.body, 30, 40);
    const menu = target.querySelector('[role="menu"]')!;

    assert.true(event.defaultPrevented);
    assert.deepEqual(position(menu), [30, 40]);

    await triggerKeyEvent(menu, 'keydown', 'Escape');
    state.page = false;
    await settled();

    assert.false(
      (await openAt(document.body, 30, 40)).defaultPrevented,
      'without it, the page is left alone',
    );

    state.page = true;
    state.shown = false;
    await settled();

    assert.false(
      (await openAt(document.body, 30, 40)).defaultPrevented,
      'nor once it is gone',
    );
  });

  test('in a Modal, opens over it where right-clicked', async function (assert) {
    await render(
      <template>
        <Modal @open={{true}} @modalHeading="Files" @passiveModal={{true}}>
          <ContextMenu as |Menu trigger|>
            <div id="trigger" {{trigger}}>Files</div>
            <Menu @label="Actions" as |MenuItem|>
              <MenuItem @label="Rename" />
            </Menu>
          </ContextMenu>
        </Modal>
      </template>,
    );

    await openAt(find('#trigger')!, 30, 40);

    const element = document.querySelector('[role="menu"]')!;

    assert.strictEqual(element.parentElement, document.querySelector('dialog'));
    assert.deepEqual(position(element), [30, 40]);
    assert.dom('.cds--menu-item', element).isFocused();
  });
});
