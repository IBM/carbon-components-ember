import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  click,
  find,
  focus,
  blur,
  settled,
  triggerEvent,
  triggerKeyEvent,
  waitUntil,
} from '@ember/test-helpers';
import Button from '#src/components/button.gts';
import DatePicker from '#src/components/date-picker.gts';
import Dialog from '#src/components/dialog.gts';
import Modal from '#src/components/modal.gts';
import Popover from '#src/components/popover.gts';
import Toggletip from '#src/components/toggletip.gts';
import { tracked } from '@glimmer/tracking';
import { run } from '@ember/runloop';
import { modifier } from 'ember-modifier';
import { nonce } from '../helpers';

import type { PopoverSignature } from '#src/components/popover.gts';

const noop = () => {};

const isOnTop = (selector: string) => {
  const element = find(selector)!;
  const { x, y, width, height } = element.getBoundingClientRect();
  const hit = document.elementFromPoint(x + width / 2, y + height / 2);

  return element.contains(hit);
};

module('Integration | Component | Popover', (hooks) => {
  setupRenderingTest(hooks);

  test('renders the container and content', async function (assert) {
    await render(
      <template>
        <Popover @open={{true}} as |PopoverContent trigger|>
          <button type="button" {{trigger}}>Trigger</button>
          <PopoverContent>Content</PopoverContent>
        </Popover>
      </template>,
    );

    assert.dom('.cds--popover-container').exists();
    assert.dom('.cds--popover-container').hasClass('cds--popover--open');
    assert.dom('.cds--popover').exists();
    assert.dom('.cds--popover-content').hasText('Content');
    assert.dom('.cds--popover-caret').exists();
  });

  test('@open={{false}} does not add the open class', async function (assert) {
    await render(
      <template>
        <Popover @open={{false}} as |PopoverContent trigger|>
          <button type="button" {{trigger}}>Trigger</button>
          <PopoverContent>Content</PopoverContent>
        </Popover>
      </template>,
    );

    assert
      .dom('.cds--popover-container')
      .doesNotHaveClass('cds--popover--open');
  });

  test('defaults to bottom alignment and caret enabled', async function (assert) {
    await render(
      <template>
        <Popover @open={{true}} as |PopoverContent trigger|>
          <button type="button" {{trigger}}>Trigger</button>
          <PopoverContent>Content</PopoverContent>
        </Popover>
      </template>,
    );

    assert.dom('.cds--popover-container').hasClass('cds--popover--bottom');
    assert.dom('.cds--popover-container').hasClass('cds--popover--caret');
    assert.dom('.cds--popover-container').hasClass('cds--popover--drop-shadow');
  });

  test('@align maps deprecated values to the new alignment classes', async function (assert) {
    await render(
      <template>
        <Popover @open={{true}} @align="top-left" as |PopoverContent trigger|>
          <button type="button" {{trigger}}>Trigger</button>
          <PopoverContent>Content</PopoverContent>
        </Popover>
      </template>,
    );

    assert.dom('.cds--popover-container').hasClass('cds--popover--top-start');
  });

  test('@caret={{false}} removes the caret class', async function (assert) {
    await render(
      <template>
        <Popover @open={{true}} @caret={{false}} as |PopoverContent trigger|>
          <button type="button" {{trigger}}>Trigger</button>
          <PopoverContent>Content</PopoverContent>
        </Popover>
      </template>,
    );

    assert
      .dom('.cds--popover-container')
      .doesNotHaveClass('cds--popover--caret');
  });

  test('@dropShadow={{false}} removes the drop shadow class', async function (assert) {
    await render(
      <template>
        <Popover
          @open={{true}}
          @dropShadow={{false}}
          as |PopoverContent trigger|
        >
          <button type="button" {{trigger}}>Trigger</button>
          <PopoverContent>Content</PopoverContent>
        </Popover>
      </template>,
    );

    assert
      .dom('.cds--popover-container')
      .doesNotHaveClass('cds--popover--drop-shadow');
  });

  test('@border adds the border class', async function (assert) {
    await render(
      <template>
        <Popover @open={{true}} @border={{true}} as |PopoverContent trigger|>
          <button type="button" {{trigger}}>Trigger</button>
          <PopoverContent>Content</PopoverContent>
        </Popover>
      </template>,
    );

    assert.dom('.cds--popover-container').hasClass('cds--popover--border');
  });

  test('@highContrast adds the high-contrast class', async function (assert) {
    await render(
      <template>
        <Popover
          @open={{true}}
          @highContrast={{true}}
          as |PopoverContent trigger|
        >
          <button type="button" {{trigger}}>Trigger</button>
          <PopoverContent>Content</PopoverContent>
        </Popover>
      </template>,
    );

    assert
      .dom('.cds--popover-container')
      .hasClass('cds--popover--high-contrast');
  });

  test('@backgroundToken="background" adds the background-token class', async function (assert) {
    await render(
      <template>
        <Popover
          @open={{true}}
          @backgroundToken="background"
          as |PopoverContent trigger|
        >
          <button type="button" {{trigger}}>Trigger</button>
          <PopoverContent>Content</PopoverContent>
        </Popover>
      </template>,
    );

    assert
      .dom('.cds--popover-container')
      .hasClass('cds--popover--background-token__background');
  });

  test('@isTabTip adds the tab-tip class and defaults to bottom-start alignment', async function (assert) {
    await render(
      <template>
        <Popover @open={{true}} @isTabTip={{true}} as |PopoverContent trigger|>
          <button type="button" {{trigger}}>Trigger</button>
          <PopoverContent>Content</PopoverContent>
        </Popover>
      </template>,
    );

    assert.dom('.cds--popover-container').hasClass('cds--popover--tab-tip');
    assert
      .dom('.cds--popover-container')
      .hasClass('cds--popover--bottom-start');
    assert.dom('button').hasClass('cds--popover--tab-tip__button');
  });

  test('@isTabTip opens below, at its end only when @align asks for it, as in Carbon React', async function (assert) {
    const align = tracked<PopoverSignature['Args']['align']>('top');

    await render(
      <template>
        <Popover
          @open={{true}}
          @isTabTip={{true}}
          @align={{align.value}}
          as |PopoverContent trigger|
        >
          <button type="button" {{trigger}}>Trigger</button>
          <PopoverContent>Content</PopoverContent>
        </Popover>
      </template>,
    );

    assert
      .dom('.cds--popover-container')
      .hasClass('cds--popover--bottom-start')
      .doesNotHaveClass('cds--popover--top');

    align.value = 'bottom-right';
    await settled();

    assert.dom('.cds--popover-container').hasClass('cds--popover--bottom-end');
  });

  test('@isTabTip styles the element the yielded trigger marks, and follows @isTabTip', async function (assert) {
    const isTabTip = tracked(true);

    await render(
      <template>
        <Popover
          @open={{true}}
          @isTabTip={{isTabTip.value}}
          as |PopoverContent trigger|
        >
          <span class="tab-tip-test__before">Before</span>
          <button type="button" {{trigger}}>Trigger</button>
          <PopoverContent>Content</PopoverContent>
        </Popover>
      </template>,
    );

    assert.dom('button').hasClass('cds--popover--tab-tip__button');
    assert
      .dom('.tab-tip-test__before')
      .doesNotHaveClass('cds--popover--tab-tip__button');

    isTabTip.value = false;
    await settled();
    assert.dom('button').doesNotHaveClass('cds--popover--tab-tip__button');
  });

  test('@isTabTip leaves a ToggletipButton and a non-button trigger unmarked', async function (assert) {
    await render(
      <template>
        <Toggletip @isTabTip={{true}} as |t|>
          <t.Button @label="Info">i</t.Button>
          <t.Content>Content</t.Content>
        </Toggletip>
        <Popover @open={{true}} @isTabTip={{true}} as |PopoverContent trigger|>
          <a href="#x" {{trigger}}>Link</a>
          <PopoverContent>Content</PopoverContent>
        </Popover>
        <Popover @open={{true}} @isTabTip={{true}} as |PopoverContent trigger|>
          <Button id="carbon-button" {{trigger}}>Button</Button>
          <PopoverContent>Content</PopoverContent>
        </Popover>
      </template>,
    );

    assert
      .dom('.cds--toggletip-button')
      .doesNotHaveClass('cds--popover--tab-tip__button');
    assert.dom('a').doesNotHaveClass('cds--popover--tab-tip__button');
    assert
      .dom('#carbon-button')
      .doesNotHaveClass('cds--popover--tab-tip__button');
  });

  test('a tab tip trigger keeps its styles as its own class changes', async function (assert) {
    const name = tracked('closed');

    await render(
      <template>
        <Popover @open={{true}} @isTabTip={{true}} as |PopoverContent trigger|>
          <button
            type="button"
            class={{name.value}}
            {{trigger}}
          >Settings</button>
          <PopoverContent>Content</PopoverContent>
        </Popover>
      </template>,
    );

    name.value = 'opened';
    await settled();
    assert
      .dom('button')
      .hasClass('opened')
      .hasClass('cds--popover--tab-tip__button');
  });

  test('@as renders a custom element type', async function (assert) {
    await render(
      <template>
        <Popover @open={{true}} @as="div" as |PopoverContent trigger|>
          <button type="button" {{trigger}}>Trigger</button>
          <PopoverContent>Content</PopoverContent>
        </Popover>
      </template>,
    );

    assert.dom('div.cds--popover-container').exists();
    assert.dom('span.cds--popover-container').doesNotExist();
  });

  test('clicking outside the popover calls onRequestClose', async function (assert) {
    const open = tracked(true);
    const onRequestClose = () => (open.value = false);

    await render(
      <template>
        <div id="outside">outside</div>
        <Popover
          @open={{open.value}}
          @onRequestClose={{onRequestClose}}
          as |PopoverContent trigger|
        >
          <button type="button" {{trigger}}>Trigger</button>
          <PopoverContent>Content</PopoverContent>
        </Popover>
      </template>,
    );

    assert.true(open.value);
    await click('#outside');
    assert.false(open.value);
  });

  test('a click outside with focus inside calls onRequestClose once', async function (assert) {
    const open = tracked(true);

    const onRequestClose = () => {
      assert.step('close');
      open.value = false;
    };

    await render(
      <template>
        <button type="button" id="outside">outside</button>
        <Popover
          @open={{open.value}}
          @onRequestClose={{onRequestClose}}
          as |PopoverContent trigger|
        >
          <button type="button" {{trigger}}>Trigger</button>
          <PopoverContent>
            <button type="button" id="inner">Inner</button>
          </PopoverContent>
        </Popover>
      </template>,
    );

    await focus('#inner');
    await click('#outside');
    assert.verifySteps(
      ['close'],
      'focus leaving asks, and the click sees it closed',
    );
  });

  test('clicking inside the popover content does not call onRequestClose', async function (assert) {
    const open = tracked(true);
    const onRequestClose = () => (open.value = false);

    await render(
      <template>
        <Popover
          @open={{open.value}}
          @onRequestClose={{onRequestClose}}
          as |PopoverContent trigger|
        >
          <button type="button" {{trigger}}>Trigger</button>
          <PopoverContent>Content</PopoverContent>
        </Popover>
      </template>,
    );

    await click('.cds--popover-content');
    assert.true(open.value);
  });

  test('clicking a part of the trigger that opening it replaces keeps it open', async function (assert) {
    const open = tracked(false);
    // The browser runs microtasks between a real click's listeners, so Ember
    // renders before the document's, as `run` does here.
    // eslint-disable-next-line ember/no-runloop
    const toggle = () => run(() => (open.value = !open.value));
    const close = () => (open.value = false);

    await render(
      <template>
        <Popover
          @open={{open.value}}
          @onRequestClose={{close}}
          as |PopoverContent trigger|
        >
          <button type="button" {{trigger}} {{on "click" toggle}}>
            {{#if open.value}}
              <span data-test-up>Up</span>
            {{else}}
              <span data-test-down>Down</span>
            {{/if}}
          </button>
          <PopoverContent>Content</PopoverContent>
        </Popover>
      </template>,
    );

    await click('[data-test-down]');
    assert.true(open.value);

    await click('[data-test-up]');
    assert.false(open.value);
  });

  test('a drag from the content to outside does not call onRequestClose', async function (assert) {
    const open = tracked(true);
    const onRequestClose = () => (open.value = false);

    await render(
      <template>
        <div id="outside">outside</div>
        <Popover
          @open={{open.value}}
          @onRequestClose={{onRequestClose}}
          as |PopoverContent trigger|
        >
          <button type="button" {{trigger}}>Trigger</button>
          <PopoverContent>Content</PopoverContent>
        </Popover>
      </template>,
    );

    await triggerEvent('.cds--popover-content', 'pointerdown');
    await triggerEvent('#outside', 'click', { detail: 1 });
    assert.true(open.value);

    await triggerEvent('#outside', 'pointerdown');
    await triggerEvent('#outside', 'click', { detail: 1 });
    assert.false(open.value);
  });

  test('a keyboard click outside after a press inside calls onRequestClose', async function (assert) {
    const open = tracked(true);
    const onRequestClose = () => (open.value = false);

    await render(
      <template>
        <button type="button" id="outside">outside</button>
        <Popover
          @open={{open.value}}
          @onRequestClose={{onRequestClose}}
          as |PopoverContent trigger|
        >
          <button type="button" {{trigger}}>Trigger</button>
          <PopoverContent>Content</PopoverContent>
        </Popover>
      </template>,
    );

    await triggerEvent('.cds--popover-content', 'pointerdown');
    await triggerEvent('#outside', 'click', { detail: 0 });
    assert.false(open.value);
  });

  test('pressing Escape while focus is inside the content calls onRequestClose once', async function (assert) {
    const open = tracked(true);

    const onRequestClose = () => {
      assert.step('close');
      open.value = false;
    };

    await render(
      <template>
        <Popover
          @open={{open.value}}
          @onRequestClose={{onRequestClose}}
          as |PopoverContent trigger|
        >
          <button type="button" {{trigger}}>Trigger</button>
          <PopoverContent>
            <button type="button" id="inner">Inner</button>
          </PopoverContent>
        </Popover>
      </template>,
    );

    await focus('#inner');
    await triggerKeyEvent('#inner', 'keydown', 'Escape');
    assert.false(open.value);
    assert.dom('button', find('.cds--popover-container')).isFocused();
    assert.verifySteps(['close'], 'focus moving to the trigger asks nothing');
  });

  test('Escape puts focus back on a link or input trigger', async function (assert) {
    await render(
      <template>
        <Popover
          @open={{true}}
          @onRequestClose={{noop}}
          as |PopoverContent trigger|
        >
          <a href="#details" {{trigger}}>Details</a>
          <PopoverContent>
            <button type="button" data-test-in-link>Inside</button>
          </PopoverContent>
        </Popover>
        <Popover
          @open={{true}}
          @onRequestClose={{noop}}
          as |PopoverContent trigger|
        >
          <input aria-label="Filter" {{trigger}} />
          <PopoverContent>
            <button type="button" data-test-in-input>Inside</button>
          </PopoverContent>
        </Popover>
      </template>,
    );

    await focus('[data-test-in-link]');
    await triggerKeyEvent('[data-test-in-link]', 'keydown', 'Escape');
    assert.dom('a[href="#details"]').isFocused();

    await focus('[data-test-in-input]');
    await triggerKeyEvent('[data-test-in-input]', 'keydown', 'Escape');
    assert.dom('input').isFocused();
  });

  test('focus leaving the popover calls onRequestClose', async function (assert) {
    const open = tracked(true);
    const onRequestClose = () => (open.value = false);

    await render(
      <template>
        <button type="button" id="outside">outside</button>
        <Popover
          @open={{open.value}}
          @onRequestClose={{onRequestClose}}
          as |PopoverContent trigger|
        >
          <button type="button" id="trigger" {{trigger}}>Trigger</button>
          <PopoverContent>
            <button type="button" id="inner">Inner</button>
          </PopoverContent>
        </Popover>
      </template>,
    );

    await focus('#trigger');
    await focus('#inner');
    assert.true(open.value, 'focus moving inside stays open');

    await focus('#outside');
    assert.false(open.value);
  });

  test('focus blurring to nothing calls onRequestClose, unless the content was pressed', async function (assert) {
    const open = tracked(true);
    const onRequestClose = () => (open.value = false);

    await render(
      <template>
        <Popover
          @open={{open.value}}
          @onRequestClose={{onRequestClose}}
          as |PopoverContent trigger|
        >
          <button type="button" id="trigger" {{trigger}}>Trigger</button>
          <PopoverContent>Content</PopoverContent>
        </Popover>
      </template>,
    );

    await focus('#trigger');
    // A press and its blur come in one task, before the press is forgotten.
    find('.cds--popover-content')!.dispatchEvent(
      new MouseEvent('mousedown', { bubbles: true }),
    );
    (find('#trigger') as HTMLElement).blur();
    await settled();
    assert.true(open.value, 'a press on the content keeps it open');

    await focus('#trigger');
    await blur('#trigger');
    assert.false(open.value);
  });

  test('a press on content written out by hand keeps it open too', async function (assert) {
    const open = tracked(true);
    const onRequestClose = () => (open.value = false);

    await render(
      <template>
        <Popover
          @open={{open.value}}
          @onRequestClose={{onRequestClose}}
          as |_PopoverContent trigger|
        >
          <button type="button" id="trigger" {{trigger}}>Trigger</button>
          <span class="cds--popover">
            <span class="cds--popover-content">Content</span>
          </span>
        </Popover>
      </template>,
    );

    await focus('#trigger');
    find('.cds--popover-content')!.dispatchEvent(
      new MouseEvent('mousedown', { bubbles: true }),
    );
    (find('#trigger') as HTMLElement).blur();
    await settled();
    assert.true(open.value);
  });

  test('focus moving to the floating content does not call onRequestClose', async function (assert) {
    const open = tracked(true);
    const onRequestClose = () => (open.value = false);

    await render(
      <template>
        <Popover
          @open={{open.value}}
          @autoAlign={{true}}
          @onRequestClose={{onRequestClose}}
          as |PopoverContent trigger|
        >
          <button type="button" id="trigger" {{trigger}}>Trigger</button>
          <PopoverContent>
            <button type="button" id="inner">Inner</button>
          </PopoverContent>
        </Popover>
      </template>,
    );

    await focus('#trigger');
    await focus('#inner');
    assert.true(open.value);
  });

  test('focus moving to a focusable ancestor keeps the popover open', async function (assert) {
    const open = tracked(true);
    const onRequestClose = () => (open.value = false);

    await render(
      <template>
        <div id="card" tabindex="-1">
          <Popover
            @open={{open.value}}
            @onRequestClose={{onRequestClose}}
            as |PopoverContent trigger|
          >
            <button type="button" id="trigger" {{trigger}}>Trigger</button>
            <PopoverContent>Content</PopoverContent>
          </Popover>
        </div>
      </template>,
    );

    await focus('#trigger');
    await focus('#card');
    assert.true(open.value);
  });

  test('focus leaving a closed popover still calls onRequestClose, as in Carbon React', async function (assert) {
    const calls = tracked(0);
    const onRequestClose = () => calls.value++;

    await render(
      <template>
        <Popover
          @open={{false}}
          @onRequestClose={{onRequestClose}}
          as |PopoverContent trigger|
        >
          <button type="button" id="trigger" {{trigger}}>Trigger</button>
          <PopoverContent>Content</PopoverContent>
        </Popover>
        <button type="button" id="outside">Outside</button>
      </template>,
    );

    await focus('#trigger');
    await focus('#outside');
    assert.strictEqual(calls.value, 1);
  });

  test('a focused element a render removes asks the popover to close after that render', async function (assert) {
    const open = tracked(true);
    const inner = tracked(true);
    const onRequestClose = () => (open.value = false);

    await render(
      <template>
        <Popover
          @open={{open.value}}
          @onRequestClose={{onRequestClose}}
          as |PopoverContent trigger|
        >
          <button type="button" {{trigger}}>Trigger</button>
          <PopoverContent>
            {{#if inner.value}}
              <button type="button" id="inner">Inner</button>
            {{/if}}
          </PopoverContent>
        </Popover>
      </template>,
    );

    await focus('#inner');
    inner.value = false;
    await settled();

    assert.false(open.value);
    assert
      .dom('.cds--popover-container')
      .doesNotHaveClass('cds--popover--open');
  });

  test("a DatePicker's calendar mounted elsewhere counts as inside, as in Carbon React", async function (assert) {
    const open = tracked(true);
    const onRequestClose = () => (open.value = false);
    const elsewhere = document.createElement('div');

    document.body.appendChild(elsewhere);

    try {
      await render(
        <template>
          <Popover
            @open={{open.value}}
            @onRequestClose={{onRequestClose}}
            as |PopoverContent trigger|
          >
            <button type="button" {{trigger}}>Trigger</button>
            <PopoverContent>
              <DatePicker
                @datePickerType="single"
                @appendTo={{elsewhere}}
                as |Input|
              >
                <Input @labelText="Date" />
              </DatePicker>
            </PopoverContent>
          </Popover>
        </template>,
      );

      await click('input.cds--date-picker__input');
      // A hidden day can't take focus, and Carbon's days fade in.
      await waitUntil(() => {
        const day = elsewhere.querySelector('.flatpickr-day');

        return day && getComputedStyle(day).visibility === 'visible';
      });

      const day = elsewhere.querySelector<HTMLElement>('.flatpickr-day')!;

      await focus(day);
      assert.strictEqual(document.activeElement, day);
      assert.true(open.value, 'focus moving into the calendar keeps it open');

      await click(elsewhere.querySelector('.flatpickr-weekdays')!);
      assert.true(open.value, 'a click in the calendar keeps it open');

      // flatpickr makes the calendar focusable, so a press on its header
      // moves focus from the field to the calendar, not to nowhere.
      await focus('input.cds--date-picker__input');
      await click(elsewhere.querySelector('.flatpickr-month')!);
      assert.true(
        open.value,
        "a click on the calendar's header from the field keeps it open",
      );
    } finally {
      elsewhere.remove();
    }
  });

  test('Escape closes only the innermost Popover', async function (assert) {
    const outer = tracked(true);
    const inner = tracked(true);
    const closeOuter = () => (outer.value = false);
    const closeInner = () => (inner.value = false);

    await render(
      <template>
        <Popover
          @open={{outer.value}}
          @onRequestClose={{closeOuter}}
          as |PopoverContent trigger|
        >
          <button type="button" {{trigger}}>Outer</button>
          <PopoverContent>
            <Popover
              @open={{inner.value}}
              @onRequestClose={{closeInner}}
              as |PopoverContent trigger|
            >
              <button type="button" {{trigger}}>Inner</button>
              <PopoverContent>
                <button type="button" id="inner">Inside</button>
              </PopoverContent>
            </Popover>
          </PopoverContent>
        </Popover>
      </template>,
    );

    await triggerKeyEvent('#inner', 'keydown', 'Escape');
    assert.false(inner.value);
    assert.true(outer.value);
  });

  test('listens on the document only while open with @onRequestClose', async function (assert) {
    const listening = new Map<string, number>();
    const count = (type: string) => listening.get(type) ?? 0;
    // Only ever called with .apply(document, …).
    // eslint-disable-next-line @typescript-eslint/unbound-method
    const { addEventListener, removeEventListener } = document;

    document.addEventListener = (
      ...args: Parameters<typeof addEventListener>
    ) => {
      listening.set(args[0], count(args[0]) + 1);
      addEventListener.apply(document, args);
    };

    document.removeEventListener = (
      ...args: Parameters<typeof removeEventListener>
    ) => {
      listening.set(args[0], count(args[0]) - 1);
      removeEventListener.apply(document, args);
    };

    const open = tracked(true);
    const onRequestClose = () => (open.value = false);
    const closable = tracked(false);

    try {
      await render(
        <template>
          <Popover
            @open={{open.value}}
            @onRequestClose={{if closable.value onRequestClose}}
            as |PopoverContent trigger|
          >
            <button type="button" {{trigger}}>Trigger</button>
            <PopoverContent>Content</PopoverContent>
          </Popover>
        </template>,
      );
      assert.strictEqual(count('click'), 0, 'no @onRequestClose');

      closable.value = true;
      await settled();
      assert.strictEqual(count('click'), 1);
      assert.strictEqual(count('keydown'), 0, 'Escape is heard on the popover');

      open.value = false;
      await settled();
      assert.strictEqual(count('click'), 0, 'closed');
    } finally {
      document.addEventListener = addEventListener;
      document.removeEventListener = removeEventListener;
    }
  });

  module('floating mode (@autoAlign)', () => {
    test('adds the auto-align classes and puts the caret inside the content', async function (assert) {
      await render(
        <template>
          <Popover
            @open={{false}}
            @autoAlign={{true}}
            as |PopoverContent trigger|
          >
            <button type="button" {{trigger}}>Trigger</button>
            <PopoverContent>Content</PopoverContent>
          </Popover>
        </template>,
      );

      assert
        .dom('.cds--popover-container')
        .hasClass('cds--popover--auto-align')
        .hasClass('cds--autoalign');
      assert
        .dom('.cds--popover-content > .cds--popover-caret')
        .hasClass('cds--popover--auto-align');
      assert.dom('.cds--popover > .cds--popover-caret').doesNotExist();
    });

    test('positions once its trigger renders after it opens', async function (assert) {
      const showTrigger = tracked(false);

      await render(
        <template>
          <Popover
            @open={{true}}
            @autoAlign={{true}}
            as |PopoverContent trigger|
          >
            {{#if showTrigger.value}}
              <button type="button" {{trigger}}>Trigger</button>
            {{/if}}
            <PopoverContent>Content</PopoverContent>
          </Popover>
        </template>,
      );

      const content = find('.cds--popover-content') as HTMLElement;

      assert.false(content.matches(':popover-open'), 'nothing to anchor to');

      showTrigger.value = true;
      await settled();
      assert.true(content.matches(':popover-open'));
      assert.true(
        content.getBoundingClientRect().top >
          find('button')!.getBoundingClientRect().bottom,
      );
    });

    test('positions against the element the yielded trigger marks, not the first child', async function (assert) {
      await render(
        <template>
          <style nonce={{nonce}}>
            .trigger-test__before {
              display: inline-block;
              width: 20rem;
            }
          </style>
          <Popover
            @open={{true}}
            @autoAlign={{true}}
            as |PopoverContent trigger|
          >
            <span class="trigger-test__before">Before</span>
            <button type="button" {{trigger}}>Trigger</button>
            <PopoverContent>Content</PopoverContent>
          </Popover>
        </template>,
      );

      const content = (
        find('.cds--popover-content') as HTMLElement
      ).getBoundingClientRect();
      const trigger = find('button')!.getBoundingClientRect();
      const centre = (rect: DOMRect) => rect.left + rect.width / 2;

      assert.true(
        Math.abs(centre(content) - centre(trigger)) < 2,
        'the content is centred under the trigger',
      );
    });

    test('renders the open content in the top layer, below the trigger', async function (assert) {
      await render(
        <template>
          <Popover
            @open={{true}}
            @autoAlign={{true}}
            as |PopoverContent trigger|
          >
            <button type="button" {{trigger}}>Trigger</button>
            <PopoverContent>Content</PopoverContent>
          </Popover>
        </template>,
      );

      const content = find('.cds--popover-content') as HTMLElement;
      const trigger = find('button')!;

      assert.true(content.matches(':popover-open'));
      assert.strictEqual(content.style.position, 'fixed');
      assert.dom('.cds--popover-container').hasClass('cds--popover--bottom');
      assert.true(
        content.getBoundingClientRect().top >
          trigger.getBoundingClientRect().bottom,
      );
      const caret = find(
        '.cds--popover-content > .cds--popover-caret',
      ) as HTMLElement;

      assert.strictEqual(caret.style.top, '-6px', 'caret sits on the top edge');
      assert.notStrictEqual(
        caret.style.left,
        '',
        'caret is centred by Floating UI',
      );
    });

    test('@alignmentAxisOffset shifts aligned placements', async function (assert) {
      await render(
        <template>
          {{! Wide enough that the caret fits without shifting the content }}
          <style nonce={{nonce}}>
            .offset-test__trigger {
              width: 12rem;
            }
          </style>
          <Popover
            @open={{true}}
            @align="bottom-start"
            @autoAlign={{true}}
            @alignmentAxisOffset={{20}}
            as |PopoverContent trigger|
          >
            <button
              class="offset-test__trigger"
              type="button"
              {{trigger}}
            >Trigger</button>
            <PopoverContent>Content</PopoverContent>
          </Popover>
        </template>,
      );

      const content = find('.cds--popover-content')!.getBoundingClientRect();
      const trigger = find('button')!.getBoundingClientRect();

      assert.strictEqual(Math.round(content.left - trigger.left), 20);
    });

    test('hides the content while the trigger is scrolled out of its scroll container', async function (assert) {
      await render(
        <template>
          <style nonce={{nonce}}>
            .hide-test__scroller {
              height: 4rem;
              overflow: auto;
            }
            .hide-test__spacer {
              height: 40rem;
            }
          </style>
          <div class="hide-test__scroller">
            <div class="hide-test__spacer"></div>
            <Popover
              @open={{true}}
              @autoAlign={{true}}
              as |PopoverContent trigger|
            >
              <button type="button" {{trigger}}>Trigger</button>
              <PopoverContent>Content</PopoverContent>
            </Popover>
          </div>
        </template>,
      );

      const trigger = find('button')!.getBoundingClientRect();
      const scroller = find('.hide-test__scroller')!.getBoundingClientRect();

      assert.true(trigger.top > scroller.bottom, 'clipped by the scroller');
      assert.true(trigger.bottom < window.innerHeight, 'inside the viewport');
      assert.strictEqual(
        (find('.cds--popover-content') as HTMLElement).style.visibility,
        'hidden',
      );
    });

    test('stays shown in a Modal that a transformed, clipped box holds', async function (assert) {
      await render(
        <template>
          {{! The top layer escapes the box, though its transform makes it
              hold the fixed dialog for Floating UI. }}
          <style nonce={{nonce}}>
            .hide-test__clip {
              position: fixed;
              inset-block-end: 0;
              inset-inline-end: 0;
              inline-size: 1px;
              block-size: 1px;
              overflow: hidden;
              transform: translateZ(0);
            }
          </style>
          <div class="hide-test__clip">
            <Modal @open={{true}}>
              <Popover
                @open={{true}}
                @autoAlign={{true}}
                as |PopoverContent trigger|
              >
                <button
                  type="button"
                  data-test-trigger
                  {{trigger}}
                >Trigger</button>
                <PopoverContent data-test-content>Content</PopoverContent>
              </Popover>
            </Modal>
          </div>
        </template>,
      );

      const content = find('[data-test-content]') as HTMLElement;

      assert.true(content.matches(':popover-open'));
      assert.notStrictEqual(content.style.visibility, 'hidden');
    });

    test('in a Modal, still hides while the trigger is scrolled out of a scroll container there', async function (assert) {
      await render(
        <template>
          <style nonce={{nonce}}>
            .hide-test__scroller {
              height: 4rem;
              overflow: auto;
            }
            .hide-test__spacer {
              height: 40rem;
            }
          </style>
          <Modal @open={{true}}>
            <div class="hide-test__scroller">
              <div class="hide-test__spacer"></div>
              <Popover
                @open={{true}}
                @autoAlign={{true}}
                as |PopoverContent trigger|
              >
                <button
                  type="button"
                  data-test-trigger
                  {{trigger}}
                >Trigger</button>
                <PopoverContent data-test-content>Content</PopoverContent>
              </Popover>
            </div>
          </Modal>
        </template>,
      );

      const trigger = find('[data-test-trigger]')!.getBoundingClientRect();
      const scroller = find('.hide-test__scroller')!.getBoundingClientRect();

      assert.true(trigger.top > scroller.bottom, 'clipped by the scroller');
      assert.strictEqual(
        (find('[data-test-content]') as HTMLElement).style.visibility,
        'hidden',
      );
    });

    test('is above the Modal it is in, also one that opens after it', async function (assert) {
      const open = tracked(true);

      await render(
        <template>
          <Modal @open={{open.value}}>
            <Popover
              @open={{true}}
              @autoAlign={{true}}
              as |PopoverContent trigger|
            >
              <button type="button" {{trigger}}>Trigger</button>
              <PopoverContent>
                <div data-test-content>Popover content</div>
              </PopoverContent>
            </Popover>
          </Modal>
        </template>,
      );
      assert.true(isOnTop('[data-test-content]'), 'both open at once');

      open.value = false;
      await settled();
      open.value = true;
      await settled();
      assert.true(isOnTop('[data-test-content]'), 'the Modal opened again');

      // As an Escape the page can't prevent does, with @open still true.
      (find('dialog') as HTMLDialogElement).close();
      await waitUntil(() => find('dialog')!.matches(':modal'));
      assert.true(
        isOnTop('[data-test-content]'),
        'the Modal open again after the browser closed it',
      );
    });

    test('is above the modal Dialog it is in', async function (assert) {
      await render(
        <template>
          <Dialog @open={{true}} @modal={{true}}>
            <Popover
              @open={{true}}
              @autoAlign={{true}}
              as |PopoverContent trigger|
            >
              <button type="button" {{trigger}}>Trigger</button>
              <PopoverContent>
                <div data-test-content>Popover content</div>
              </PopoverContent>
            </Popover>
          </Dialog>
        </template>,
      );

      assert.true(isOnTop('[data-test-content]'));
    });

    test("leaves an app's own popover in it alone", async function (assert) {
      const align = tracked<PopoverSignature['Args']['align']>('bottom');
      const states: string[] = [];

      const recordToggle = (event: Event) => {
        states.push((event as ToggleEvent).newState);
      };

      await render(
        <template>
          <Popover
            @open={{true}}
            @autoAlign={{true}}
            @align={{align.value}}
            as |PopoverContent trigger|
          >
            <button type="button" {{trigger}}>Trigger</button>
            <PopoverContent>
              <div
                popover="manual"
                data-test-own
                {{on "beforetoggle" recordToggle}}
              >
                The app's
              </div>
            </PopoverContent>
          </Popover>
        </template>,
      );
      (find('[data-test-own]') as HTMLElement).showPopover();

      align.value = 'top';
      await settled();

      assert.deepEqual(states, ['open']);
    });

    test('is above the Popover it is in when both open at once', async function (assert) {
      await render(
        <template>
          <Popover
            @open={{true}}
            @autoAlign={{true}}
            @align="bottom-start"
            as |PopoverContent trigger|
          >
            <button type="button" {{trigger}}>Outer</button>
            <PopoverContent>
              <Popover
                @open={{true}}
                @autoAlign={{true}}
                @align="bottom-start"
                as |PopoverContent trigger|
              >
                <button type="button" data-test-inner {{trigger}}>Inner</button>
                <PopoverContent>
                  <div data-test-content>Inner content</div>
                </PopoverContent>
              </Popover>
              <p>Text under the inner trigger.</p>
              <p>More text under the inner trigger.</p>
              <p>And more.</p>
            </PopoverContent>
          </Popover>
        </template>,
      );

      // Floating UI follows the inner trigger as the outer content moves into
      // place, which `settled` doesn't wait for.
      await waitUntil(
        () =>
          find('[data-test-content]')!.getBoundingClientRect().top >=
          find('[data-test-inner]')!.getBoundingClientRect().bottom,
      );
      assert.true(isOnTop('[data-test-content]'));
    });

    test('leaves the top layer when it closes', async function (assert) {
      const open = tracked(true);

      await render(
        <template>
          <Popover
            @open={{open.value}}
            @autoAlign={{true}}
            as |PopoverContent trigger|
          >
            <button type="button" {{trigger}}>Trigger</button>
            <PopoverContent>Content</PopoverContent>
          </Popover>
        </template>,
      );

      open.value = false;
      await settled();

      assert.dom('.cds--popover-content').doesNotHaveAttribute('popover');
      assert.strictEqual(
        (find('.cds--popover-content') as HTMLElement).style.position,
        '',
      );
    });

    test('flips to a side that fits within @autoAlignBoundary', async function (assert) {
      const boundary = tracked<HTMLElement | undefined>(undefined);
      const setBoundary = modifier((element: HTMLElement) => {
        boundary.value = element;
      });

      await render(
        <template>
          <style nonce={{nonce}}>
            .flip-test__boundary {
              width: 16rem;
              height: 20rem;
            }
            .flip-test__popover {
              display: block;
            }
            .flip-test__trigger {
              display: block;
              width: 100%;
              height: 2rem;
            }
            .flip-test__content {
              width: 4rem;
              height: 4rem;
            }
          </style>
          <div class="flip-test__boundary" {{setBoundary}}>
            {{#if boundary.value}}
              <Popover
                class="flip-test__popover"
                @open={{true}}
                @align="top"
                @autoAlign={{true}}
                @autoAlignBoundary={{boundary.value}}
                as |PopoverContent trigger|
              >
                <button
                  class="flip-test__trigger"
                  type="button"
                  {{trigger}}
                >Trigger</button>
                <PopoverContent class="flip-test__content">
                  Content
                </PopoverContent>
              </Popover>
            {{/if}}
          </div>
        </template>,
      );

      assert.dom('.cds--popover-container').hasClass('cds--popover--bottom');
    });

    test('connects content rendered after the popover', async function (assert) {
      const show = tracked(false);

      await render(
        <template>
          <Popover
            @open={{true}}
            @autoAlign={{true}}
            as |PopoverContent trigger|
          >
            <button type="button" {{trigger}}>Trigger</button>
            {{#if show.value}}
              <PopoverContent>Content</PopoverContent>
            {{/if}}
          </Popover>
        </template>,
      );

      show.value = true;
      await settled();

      const content = find('.cds--popover-content') as HTMLElement;

      assert.dom('.cds--popover-content > .cds--popover-caret').exists();
      assert.true(content.matches(':popover-open'));
      assert.strictEqual(content.style.position, 'fixed');
    });

    test('positions content that replaces the previous one while open', async function (assert) {
      const first = tracked(true);

      await render(
        <template>
          <Popover
            @open={{true}}
            @autoAlign={{true}}
            as |PopoverContent trigger|
          >
            <button type="button" {{trigger}}>Trigger</button>
            {{#if first.value}}
              <PopoverContent id="first">First</PopoverContent>
            {{else}}
              <PopoverContent id="second">Second</PopoverContent>
            {{/if}}
          </Popover>
        </template>,
      );

      first.value = false;
      await settled();

      const content = find('#second') as HTMLElement;

      assert.true(content.matches(':popover-open'));
      assert.strictEqual(content.style.position, 'fixed');
    });

    test('moves the caret back when @autoAlign is turned off', async function (assert) {
      const autoAlign = tracked(true);

      await render(
        <template>
          <Popover
            @open={{true}}
            @autoAlign={{autoAlign.value}}
            as |PopoverContent trigger|
          >
            <button type="button" {{trigger}}>Trigger</button>
            <PopoverContent>Content</PopoverContent>
          </Popover>
        </template>,
      );

      autoAlign.value = false;
      await settled();

      assert
        .dom('.cds--popover-container')
        .doesNotHaveClass('cds--popover--auto-align');
      assert.dom('.cds--popover > .cds--popover-caret').exists();
      assert.dom('.cds--popover-content').doesNotHaveAttribute('popover');
    });
  });

  module('v12 feature flags', () => {
    test('enable-v12-autoalign floats it unless @autoAlign is false', async function (assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-autoalign');
      const autoAlign = tracked<boolean | undefined>(undefined);

      await render(
        <template>
          <Popover
            @open={{true}}
            @autoAlign={{autoAlign.value}}
            as |PopoverContent trigger|
          >
            <button type="button" {{trigger}}>Trigger</button>
            <PopoverContent>Content</PopoverContent>
          </Popover>
        </template>,
      );
      assert
        .dom('.cds--popover-container')
        .hasClass('cds--popover--auto-align');
      assert.true(find('.cds--popover-content')!.matches(':popover-open'));

      autoAlign.value = false;
      await settled();
      assert
        .dom('.cds--popover-container')
        .doesNotHaveClass('cds--popover--auto-align');
    });

    test('enable-v12-dynamic-floating-styles floats it without auto-aligning', async function (assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-dynamic-floating-styles');
      await render(
        <template>
          <Popover @open={{true}} as |PopoverContent trigger|>
            <button type="button" {{trigger}}>Trigger</button>
            <PopoverContent>Content</PopoverContent>
          </Popover>
        </template>,
      );
      assert
        .dom('.cds--popover-container')
        .hasClass('cds--popover--auto-align')
        .hasClass('cds--popover--caret');
      assert.true(find('.cds--popover-content')!.matches(':popover-open'));
    });

    test('enable-v12-release drops the caret', async function (assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-release');
      await render(
        <template>
          <Popover @open={{true}} @caret={{true}} as |PopoverContent trigger|>
            <button type="button" {{trigger}}>Trigger</button>
            <PopoverContent>Content</PopoverContent>
          </Popover>
        </template>,
      );
      assert
        .dom('.cds--popover-container')
        .doesNotHaveClass('cds--popover--caret');
    });

    test('floats without flipping under enable-v12-dynamic-floating-styles', async function (assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-dynamic-floating-styles');
      const boundary = tracked<HTMLElement | undefined>(undefined);
      const setBoundary = modifier((element: HTMLElement) => {
        boundary.value = element;
      });

      await render(
        <template>
          <style nonce={{nonce}}>
            .flip-test__boundary {
              width: 16rem;
              height: 20rem;
            }
            .flip-test__popover {
              display: block;
            }
            .flip-test__trigger {
              display: block;
              width: 100%;
              height: 2rem;
            }
            .flip-test__content {
              width: 4rem;
              height: 4rem;
            }
          </style>
          <div class="flip-test__boundary" {{setBoundary}}>
            {{#if boundary.value}}
              <Popover
                class="flip-test__popover"
                @open={{true}}
                @align="top"
                @autoAlignBoundary={{boundary.value}}
                as |PopoverContent trigger|
              >
                <button
                  class="flip-test__trigger"
                  type="button"
                  {{trigger}}
                >Trigger</button>
                <PopoverContent class="flip-test__content">
                  Content
                </PopoverContent>
              </Popover>
            {{/if}}
          </div>
        </template>,
      );

      assert
        .dom('.cds--popover-container')
        .hasClass('cds--popover--auto-align')
        .hasClass('cds--popover--top');
    });

    test('@autoAlign={{false}} floats without flipping under enable-v12-release', async function (assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-release');
      const boundary = tracked<HTMLElement | undefined>(undefined);
      const setBoundary = modifier((element: HTMLElement) => {
        boundary.value = element;
      });

      await render(
        <template>
          <style nonce={{nonce}}>
            .flip-test__boundary {
              width: 16rem;
              height: 20rem;
            }
            .flip-test__popover {
              display: block;
            }
            .flip-test__trigger {
              display: block;
              width: 100%;
              height: 2rem;
            }
            .flip-test__content {
              width: 4rem;
              height: 4rem;
            }
          </style>
          <div class="flip-test__boundary" {{setBoundary}}>
            {{#if boundary.value}}
              <Popover
                class="flip-test__popover"
                @open={{true}}
                @align="top"
                @autoAlign={{false}}
                @autoAlignBoundary={{boundary.value}}
                as |PopoverContent trigger|
              >
                <button
                  class="flip-test__trigger"
                  type="button"
                  {{trigger}}
                >Trigger</button>
                <PopoverContent class="flip-test__content">
                  Content
                </PopoverContent>
              </Popover>
            {{/if}}
          </div>
        </template>,
      );

      assert
        .dom('.cds--popover-container')
        .hasClass('cds--popover--auto-align')
        .hasClass('cds--popover--top');
    });

    test('floats against its first child when no trigger is marked', async function (assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-dynamic-floating-styles');
      await render(
        <template>
          <Popover @open={{true}} as |PopoverContent|>
            <button type="button">Trigger</button>
            <PopoverContent>Content</PopoverContent>
          </Popover>
        </template>,
      );

      const content = find('.cds--popover-content') as HTMLElement;

      assert.true(content.matches(':popover-open'));
      assert.true(
        content.getBoundingClientRect().top >=
          find('button')!.getBoundingClientRect().bottom,
      );
    });

    test('follows a flag turned on after it renders', async function (assert) {
      await render(
        <template>
          <Popover @open={{true}} as |PopoverContent trigger|>
            <button type="button" {{trigger}}>Trigger</button>
            <PopoverContent>Content</PopoverContent>
          </Popover>
        </template>,
      );
      assert.false(find('.cds--popover-content')!.matches(':popover-open'));

      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-dynamic-floating-styles');
      await settled();
      assert
        .dom('.cds--popover-container')
        .hasClass('cds--popover--auto-align');
      assert.true(find('.cds--popover-content')!.matches(':popover-open'));
    });

    test('a floating tab tip sits 4px below its trigger under enable-v12-release', async function (assert) {
      const flags = this.owner.lookup('service:carbon.feature-flags');

      flags.enable('enable-v12-dynamic-floating-styles');
      await render(
        <template>
          <Popover
            @open={{true}}
            @isTabTip={{true}}
            as |PopoverContent trigger|
          >
            <button type="button" {{trigger}}>Trigger</button>
            <PopoverContent>Content</PopoverContent>
          </Popover>
        </template>,
      );
      const gap = () =>
        Math.round(
          find('.cds--popover-content')!.getBoundingClientRect().top -
            find('button')!.getBoundingClientRect().bottom,
        );

      assert.strictEqual(gap(), 0);

      flags.enable('enable-v12-release');
      await settled();
      assert.strictEqual(gap(), 4);
    });
  });
});
