import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  rerender,
  focus,
  blur,
  click,
  triggerEvent,
  triggerKeyEvent,
  waitUntil,
  settled,
  find,
} from '@ember/test-helpers';
import { modifier } from 'ember-modifier';
import { trackedObject } from '@ember/reactive/collections';
import Tooltip from '#src/components/tooltip.gts';
import * as carbonDarkStyle from '../styles/carbon-gray-90.scss?inline';
import { tracked } from '@glimmer/tracking';
import {
  getAllElementComputedStyles,
  getStylesDiff,
  waitForAnimationFrame,
  disableCarbonStyles,
  enableCarbonStyles,
  nonce,
} from '../helpers';

import type { RenderingTestContext } from '@ember/test-helpers/setup-rendering-context';

module('Integration | Component | Tooltip', (hooks) => {
  setupRenderingTest(hooks);

  test('white theme: should display tooltip', async function (this: RenderingTestContext, assert) {
    disableCarbonStyles();
    await render(
      <template>
        <Tooltip @label="Close" @defaultOpen={{true}}>
          <button type="button">Trigger</button>
        </Tooltip>
      </template>,
    );

    await waitForAnimationFrame();
    const styles = getAllElementComputedStyles(this.element.firstElementChild!);

    enableCarbonStyles();
    await waitForAnimationFrame();
    const withCarbonStyles = getAllElementComputedStyles(
      this.element.firstElementChild!,
    );

    const stylesDiff = getStylesDiff(styles, withCarbonStyles);

    assert.snapshot(stylesDiff, 'should have correct initial styles');
  });

  test('dark theme: should display tooltip', async function (this: RenderingTestContext, assert) {
    disableCarbonStyles();
    const darkStyleValue = tracked('');

    await render(
      <template>
        <Tooltip @label="Close" @defaultOpen={{true}}>
          <button type="button">Trigger</button>
        </Tooltip>
        <style nonce={{nonce}}>
          {{darkStyleValue.value}}
        </style>
      </template>,
    );

    await waitForAnimationFrame();
    const styles = getAllElementComputedStyles(this.element.firstElementChild!);

    enableCarbonStyles();
    darkStyleValue.value = carbonDarkStyle.default;
    await rerender();
    await waitForAnimationFrame();
    const withCarbonStyles = getAllElementComputedStyles(
      this.element.firstElementChild!,
    );

    const stylesDiff = getStylesDiff(styles, withCarbonStyles);

    assert.snapshot(stylesDiff, 'should correctly switch to dark styles');
  });

  test('renders trigger and tooltip content', async function (assert) {
    await render(
      <template>
        <Tooltip @label="Close">
          <button type="button">Trigger</button>
        </Tooltip>
      </template>,
    );

    assert.dom('.cds--tooltip').exists();
    assert.dom('.cds--tooltip').hasClass('cds--popover-container');
    assert.dom('.cds--tooltip').hasClass('cds--popover--caret');
    assert.dom('.cds--tooltip').hasClass('cds--popover--high-contrast');
    assert.dom('.cds--tooltip').hasClass('cds--popover--top');
    assert.dom('.cds--tooltip').doesNotHaveClass('cds--popover--open');
    assert.dom('.cds--tooltip-content').hasText('Close');
    assert.dom('.cds--tooltip-content').hasAttribute('role', 'tooltip');
    assert.dom('.cds--tooltip-content').hasAttribute('aria-hidden', 'true');
  });

  test('@defaultOpen renders the tooltip open', async function (assert) {
    await render(
      <template>
        <Tooltip @label="Close" @defaultOpen={{true}}>
          <button type="button">Trigger</button>
        </Tooltip>
      </template>,
    );

    assert.dom('.cds--tooltip').hasClass('cds--popover--open');
    assert.dom('.cds--tooltip-content').hasAttribute('aria-hidden', 'false');
  });

  test('@align sets the popover alignment class', async function (assert) {
    await render(
      <template>
        <Tooltip @label="Close" @align="right">
          <button type="button">Trigger</button>
        </Tooltip>
      </template>,
    );

    assert.dom('.cds--tooltip').hasClass('cds--popover--right');
  });

  test('@highContrast={{false}} and @dropShadow toggle classes', async function (assert) {
    await render(
      <template>
        <Tooltip @label="Close" @highContrast={{false}} @dropShadow={{true}}>
          <button type="button">Trigger</button>
        </Tooltip>
      </template>,
    );

    assert.dom('.cds--tooltip').doesNotHaveClass('cds--popover--high-contrast');
    assert.dom('.cds--tooltip').hasClass('cds--popover--drop-shadow');
  });

  test('@label names the trigger itself through aria-labelledby', async function (assert) {
    await render(
      <template>
        <Tooltip @label="Close">
          <button type="button" class="trigger"></button>
        </Tooltip>
      </template>,
    );

    const content = document.querySelector('.cds--tooltip-content')!;

    assert.dom('.trigger').hasAttribute('aria-labelledby', content.id);
    // The wrapper has no role, so ARIA naming attributes aren't allowed on it.
    assert
      .dom('.cds--tooltip-trigger__wrapper')
      .doesNotHaveAttribute('aria-labelledby')
      .doesNotHaveAttribute('aria-describedby');
  });

  test('@description describes the trigger through aria-describedby', async function (assert) {
    await render(
      <template>
        <Tooltip @description="Closes the dialog">
          <button type="button" class="trigger">Trigger</button>
        </Tooltip>
      </template>,
    );

    const content = document.querySelector('.cds--tooltip-content')!;

    assert.dom('.trigger').hasAttribute('aria-describedby', content.id);
    assert.dom('.trigger').doesNotHaveAttribute('aria-labelledby');
    assert.dom('.cds--tooltip-content').hasText('Closes the dialog');
  });

  test("a trigger's own aria-describedby wins, as in Carbon React", async function (assert) {
    const state = trackedObject({ withTooltip: true });

    await render(
      <template>
        {{#if state.withTooltip}}
          <Tooltip @description="Tooltip">
            <button
              type="button"
              class="trigger"
              aria-describedby="own-description"
            >Trigger</button>
          </Tooltip>
        {{/if}}
        <span id="own-description">Own</span>
      </template>,
    );

    const trigger = find('.trigger')!;

    assert.dom(trigger).hasAttribute('aria-describedby', 'own-description');

    state.withTooltip = false;
    await settled();
    assert.strictEqual(
      trigger.getAttribute('aria-describedby'),
      'own-description',
      'left as it was',
    );
  });

  test("the tooltip names the trigger once the trigger's own label goes, as in Carbon React", async function (assert) {
    const state = trackedObject<{ label?: string }>({ label: 'own-label' });

    await render(
      <template>
        <Tooltip @label="Close" as |trigger|>
          <button
            type="button"
            class="yielded"
            aria-labelledby={{state.label}}
            {{trigger}}
          >x</button>
        </Tooltip>
        <Tooltip @label="Close">
          <button
            type="button"
            class="first"
            aria-labelledby={{state.label}}
          >x</button>
        </Tooltip>
        <span id="own-label">Own</span>
      </template>,
    );
    const [yielded, first] = [
      ...document.querySelectorAll('.cds--tooltip-content'),
    ].map((content) => content.id);

    assert.dom('.yielded').hasAttribute('aria-labelledby', 'own-label');
    assert.dom('.first').hasAttribute('aria-labelledby', 'own-label');

    state.label = undefined;
    await settled();
    assert.dom('.yielded').hasAttribute('aria-labelledby', yielded!);
    assert.dom('.first').hasAttribute('aria-labelledby', first!);

    state.label = 'own-label';
    await settled();
    assert.dom('.yielded').hasAttribute('aria-labelledby', 'own-label');
    assert.dom('.first').hasAttribute('aria-labelledby', 'own-label');
  });

  test('the wrapper is a div, as in Carbon React', async function (assert) {
    await render(
      <template>
        <Tooltip @label="Close">
          <button type="button">Trigger</button>
        </Tooltip>
      </template>,
    );

    assert.dom('div.cds--tooltip-trigger__wrapper > button').exists();
  });

  test('the yielded trigger follows a trigger that is replaced', async function (assert) {
    const state = trackedObject({ link: true });

    await render(
      <template>
        <Tooltip @label="Close" @closeOnActivation={{true}} as |trigger|>
          {{#if state.link}}
            <a href="#" class="trigger" {{trigger}}>Link</a>
          {{else}}
            <button type="button" class="trigger" {{trigger}}>Button</button>
          {{/if}}
        </Tooltip>
      </template>,
    );
    const id = find('.cds--tooltip-content')!.id;

    assert.dom('a.trigger').hasAttribute('aria-labelledby', id);

    state.link = false;
    await settled();
    assert.dom('button.trigger').hasAttribute('aria-labelledby', id);

    await focus('button.trigger');
    assert.dom('.cds--tooltip').hasClass('cds--popover--open');
    await click('button.trigger');
    assert
      .dom('.cds--tooltip')
      .doesNotHaveClass('cds--popover--open', 'a click on it still closes it');
  });

  test('the yielded trigger can be any element in the block', async function (assert) {
    const state = trackedObject<{ shown: boolean; label?: string }>({
      shown: true,
      label: 'Close',
    });

    await render(
      <template>
        <Tooltip @label={{state.label}} @description="Close" as |trigger|>
          <span class="icon"></span>
          {{#if state.shown}}
            <button type="button" class="trigger" {{trigger}}>x</button>
          {{/if}}
        </Tooltip>
      </template>,
    );
    const id = find('.cds--tooltip-content')!.id;

    assert.dom('.icon').doesNotHaveAttribute('aria-labelledby');
    assert.dom('.trigger').hasAttribute('aria-labelledby', id);

    state.shown = false;
    await settled();
    assert
      .dom('.icon')
      .hasAttribute('aria-labelledby', id, 'without it, the first element');

    state.label = undefined;
    await settled();
    assert
      .dom('.icon')
      .doesNotHaveAttribute('aria-labelledby')
      .hasAttribute('aria-describedby', id);

    state.label = 'Close';
    state.shown = true;
    await settled();
    assert.dom('.icon').doesNotHaveAttribute('aria-labelledby');
    assert.dom('.trigger').hasAttribute('aria-labelledby', id);
  });

  test('a trigger that renders late takes over from the first element', async function (assert) {
    const state = trackedObject({ shown: false });

    await render(
      <template>
        <Tooltip @label="Close" as |trigger|>
          <span class="icon"></span>
          {{#if state.shown}}
            <button type="button" class="trigger" {{trigger}}>x</button>
          {{/if}}
        </Tooltip>
      </template>,
    );
    const id = find('.cds--tooltip-content')!.id;

    assert
      .dom('.icon')
      .hasAttribute('aria-labelledby', id, 'until then, the first element');

    state.shown = true;
    await settled();
    assert.dom('.icon').doesNotHaveAttribute('aria-labelledby');
    assert.dom('.trigger').hasAttribute('aria-labelledby', id);
  });

  test('opens on focus and closes on blur', async function (assert) {
    await render(
      <template>
        <Tooltip @label="Close">
          <button type="button">Trigger</button>
        </Tooltip>
      </template>,
    );

    await focus('button');
    assert.dom('.cds--tooltip').hasClass('cds--popover--open');

    await blur('button');
    assert.dom('.cds--tooltip').doesNotHaveClass('cds--popover--open');
  });

  test('closes when its focused trigger is removed', async function (assert) {
    const state = trackedObject({ shown: true });

    await render(
      <template>
        <Tooltip @label="Close">
          {{#if state.shown}}
            <button type="button">Trigger</button>
          {{/if}}
        </Tooltip>
      </template>,
    );

    await focus('button');
    assert.dom('.cds--tooltip').hasClass('cds--popover--open');

    // The browser blurs it in the middle of the render.
    state.shown = false;
    await settled();
    assert.dom('.cds--tooltip').doesNotHaveClass('cds--popover--open');
  });

  test("doesn't open on focus from a mouse press, as in Carbon React", async function (assert) {
    await render(
      <template>
        <Tooltip @label="Close">
          <button type="button">Trigger</button>
        </Tooltip>
      </template>,
    );

    await triggerEvent('button', 'mousedown');
    await focus('button');
    assert.dom('.cds--tooltip').doesNotHaveClass('cds--popover--open');

    await blur('button');
    await focus('button');
    assert
      .dom('.cds--tooltip')
      .hasClass('cds--popover--open', 'keyboard focus after a blur opens it');
  });

  test('a trigger that focuses itself on mousedown stays closed', async function (assert) {
    const focusSelf = (event: MouseEvent) =>
      (event.currentTarget as HTMLElement).focus();

    await render(
      <template>
        <Tooltip @label="Close">
          {{! eslint-disable-next-line ember/template-no-pointer-down-event-binding -- as ComboButton's trigger }}
          <button type="button" {{on "mousedown" focusSelf}}>Trigger</button>
        </Tooltip>
      </template>,
    );

    await triggerEvent('button', 'mousedown');
    assert.dom('button').isFocused();
    assert.dom('.cds--tooltip').doesNotHaveClass('cds--popover--open');
  });

  test('stops waiting for a press to end when it goes away', async function (assert) {
    const state = trackedObject({ shown: true });
    const removed: string[] = [];
    const remove = document.removeEventListener.bind(document);

    document.removeEventListener = ((
      type: string,
      ...rest: [
        EventListenerOrEventListenerObject,
        (boolean | EventListenerOptions)?,
      ]
    ) => {
      removed.push(type);
      remove(type, ...rest);
    }) as typeof document.removeEventListener;

    try {
      await render(
        <template>
          {{#if state.shown}}
            <Tooltip @label="Close">
              <button type="button">Trigger</button>
            </Tooltip>
          {{/if}}
        </template>,
      );

      await triggerEvent('button', 'mousedown');
      state.shown = false;
      await settled();

      assert.true(removed.includes('mouseup'));
    } finally {
      Reflect.deleteProperty(document, 'removeEventListener');
    }
  });

  test('a mouse press keeps a pending hover open', async function (assert) {
    await render(
      <template>
        <Tooltip @label="Close" @enterDelayMs={{50}}>
          <button type="button">Trigger</button>
        </Tooltip>
      </template>,
    );

    find('.cds--tooltip')!.dispatchEvent(new MouseEvent('mouseenter'));
    await click('button');
    assert.dom('.cds--tooltip').hasClass('cds--popover--open');
  });

  test('a mouse press that gives no focus leaves keyboard focus opening it', async function (assert) {
    await render(
      <template>
        <Tooltip @label="Close">
          <button type="button">Trigger</button>
        </Tooltip>
      </template>,
    );

    await triggerEvent('button', 'mousedown');
    await triggerEvent('button', 'mouseup');
    await focus('button');
    assert.dom('.cds--tooltip').hasClass('cds--popover--open');
  });

  test('a mouse press on the tooltip outside the trigger leaves focus opening it', async function (assert) {
    await render(
      <template>
        <Tooltip @label="Close">
          <button type="button">Trigger</button>
        </Tooltip>
      </template>,
    );

    await triggerEvent('.cds--tooltip-content', 'mousedown');
    await focus('button');
    assert.dom('.cds--tooltip').hasClass('cds--popover--open');
  });

  test('opens on mouseenter and closes on mouseleave', async function (assert) {
    await render(
      <template>
        <Tooltip @label="Close" @enterDelayMs={{0}} @leaveDelayMs={{0}}>
          <button type="button">Trigger</button>
        </Tooltip>
      </template>,
    );

    await triggerEvent('.cds--tooltip', 'mouseenter');
    await waitUntil(() =>
      document
        .querySelector('.cds--tooltip')!
        .classList.contains('cds--popover--open'),
    );
    assert.dom('.cds--tooltip').hasClass('cds--popover--open');

    await triggerEvent('.cds--tooltip', 'mouseleave');
    await waitUntil(
      () =>
        !document
          .querySelector('.cds--tooltip')!
          .classList.contains('cds--popover--open'),
    );
    assert.dom('.cds--tooltip').doesNotHaveClass('cds--popover--open');
  });

  test('stays open while a press drags the pointer off it, until the press ends', async function (assert) {
    await render(
      <template>
        <Tooltip
          @label="50"
          @defaultOpen={{true}}
          @enterDelayMs={{0}}
          @leaveDelayMs={{0}}
        >
          <button type="button">Trigger</button>
        </Tooltip>
      </template>,
    );

    await triggerEvent('.cds--tooltip', 'mouseleave', { buttons: 1 });
    assert.dom('.cds--tooltip').hasClass('cds--popover--open');
    await triggerEvent(document, 'mouseup');
    assert.dom('.cds--tooltip').doesNotHaveClass('cds--popover--open');

    await triggerEvent('.cds--tooltip', 'mouseenter', { buttons: 1 });
    await triggerEvent('.cds--tooltip', 'mouseleave', { buttons: 1 });
    await triggerEvent('.cds--tooltip', 'mouseenter', { buttons: 1 });
    await triggerEvent(document, 'mouseup');
    assert
      .dom('.cds--tooltip')
      .hasClass('cds--popover--open', 'the pointer is back over it');
  });

  test('closes on Escape', async function (assert) {
    await render(
      <template>
        <Tooltip @label="Close">
          <button type="button">Trigger</button>
        </Tooltip>
      </template>,
    );

    await focus('button');
    assert.dom('.cds--tooltip').hasClass('cds--popover--open');

    await triggerKeyEvent('button', 'keydown', 'Escape');
    assert.dom('.cds--tooltip').doesNotHaveClass('cds--popover--open');
  });

  test('closes on an Escape pressed anywhere', async function (assert) {
    await render(
      <template>
        <Tooltip @label="Close">
          <button type="button">Trigger</button>
        </Tooltip>
      </template>,
    );

    await triggerEvent('.cds--tooltip', 'mouseenter');
    assert.dom('.cds--tooltip').hasClass('cds--popover--open');

    await triggerKeyEvent(document.body, 'keydown', 'Escape');
    assert.dom('.cds--tooltip').doesNotHaveClass('cds--popover--open');
  });

  test('@closeOnActivation closes the tooltip on click', async function (assert) {
    await render(
      <template>
        <Tooltip @label="Close" @closeOnActivation={{true}}>
          <button type="button">Trigger</button>
        </Tooltip>
      </template>,
    );

    await focus('button');
    assert.dom('.cds--tooltip').hasClass('cds--popover--open');

    await click('button');
    assert.dom('.cds--tooltip').doesNotHaveClass('cds--popover--open');
  });

  test('@closeOnActivation closes the tooltip even when the trigger stops the click', async function (assert) {
    const stop = (event: MouseEvent) => event.stopPropagation();

    await render(
      <template>
        <Tooltip @label="Close" @closeOnActivation={{true}}>
          <button type="button" {{on "click" stop}}>Trigger</button>
        </Tooltip>
      </template>,
    );

    await focus('button');
    assert.dom('.cds--tooltip').hasClass('cds--popover--open');

    await click('button');
    assert.dom('.cds--tooltip').doesNotHaveClass('cds--popover--open');
  });

  test('@closeOnActivation closes the tooltip only on a click on the trigger', async function (assert) {
    await render(
      <template>
        <Tooltip
          class="yielded"
          @label="Close"
          @closeOnActivation={{true}}
          as |trigger|
        >
          <span class="other">Other</span>
          <button type="button" {{trigger}}>Trigger</button>
        </Tooltip>
        <Tooltip class="first" @label="Close" @closeOnActivation={{true}}>
          <button type="button">Trigger</button>
          <span class="other">Other</span>
        </Tooltip>
      </template>,
    );

    for (const tooltip of ['.yielded', '.first']) {
      await focus(`${tooltip} button`);
      await triggerEvent(`${tooltip} .other`, 'click');
      assert
        .dom(tooltip)
        .hasClass('cds--popover--open', 'a click beside the trigger');

      await click(`${tooltip} button`);
      assert.dom(tooltip).doesNotHaveClass('cds--popover--open');
    }
  });

  test('renders custom content via the content block', async function (assert) {
    await render(
      <template>
        <Tooltip @defaultOpen={{true}}>
          <:default><button type="button">Trigger</button></:default>
          <:content><span data-custom>Custom content</span></:content>
        </Tooltip>
      </template>,
    );

    assert.dom('.cds--tooltip-content [data-custom]').hasText('Custom content');
  });

  test('@autoAlign moves the tooltip to a side that fits within @autoAlignBoundary', async function (assert) {
    const boundary = tracked<HTMLElement | undefined>(undefined);
    const setBoundary = modifier((element: HTMLElement) => {
      boundary.value = element;
    });

    await render(
      <template>
        <style nonce={{nonce}}>
          .tooltip-flip-test__boundary {
            width: 16rem;
            height: 20rem;
          }
          .tooltip-flip-test__tooltip {
            display: block;
          }
          .tooltip-flip-test__trigger {
            display: block;
            width: 100%;
            height: 2rem;
          }
        </style>
        <div class="tooltip-flip-test__boundary" {{setBoundary}}>
          {{#if boundary.value}}
            <Tooltip
              class="tooltip-flip-test__tooltip"
              @label="Close"
              @align="top"
              @autoAlign={{true}}
              @autoAlignBoundary={{boundary.value}}
              @defaultOpen={{true}}
            >
              <button class="tooltip-flip-test__trigger" type="button">
                Trigger
              </button>
            </Tooltip>
          {{/if}}
        </div>
      </template>,
    );

    assert.dom('.cds--tooltip').hasClass('cds--popover--auto-align');
    assert.dom('.cds--tooltip').hasClass('cds--popover--bottom');
    assert.true(
      (find('.cds--tooltip-content') as HTMLElement).matches(':popover-open'),
    );
  });

  test('without @autoAlign the alignment class does not change', async function (assert) {
    await render(
      <template>
        <Tooltip @label="Close" @align="top" @defaultOpen={{true}}>
          <button type="button">Trigger</button>
        </Tooltip>
      </template>,
    );

    assert.dom('.cds--tooltip').hasClass('cds--popover--top');
    assert.dom('.cds--tooltip').doesNotHaveClass('cds--popover--auto-align');
  });

  test('keeps its defaults when args are passed as undefined', async function (assert) {
    await render(
      <template>
        <Tooltip
          @label="Close"
          @align={{undefined}}
          @dropShadow={{undefined}}
          @highContrast={{undefined}}
        >
          <button type="button">Trigger</button>
        </Tooltip>
      </template>,
    );

    assert
      .dom('.cds--tooltip')
      .hasClass('cds--popover--top')
      .hasClass('cds--popover--high-contrast')
      .doesNotHaveClass('cds--popover--drop-shadow');
  });

  test('maps deprecated alignments to the new names', async function (assert) {
    await render(
      <template>
        <Tooltip @label="Close" @align="top-left">
          <button type="button">Trigger</button>
        </Tooltip>
      </template>,
    );

    assert.dom('.cds--tooltip').hasClass('cds--popover--top-start');
  });

  test('passes through html attributes', async function (assert) {
    await render(
      <template>
        <Tooltip @label="Close" id="my-tooltip" class="custom-class">
          <button type="button">Trigger</button>
        </Tooltip>
      </template>,
    );

    assert.dom('#my-tooltip').exists();
    assert.dom('.cds--tooltip').hasClass('custom-class');
  });

  test('puts no whitespace around its trigger or its label', async function (assert) {
    await render(
      <template>
        <Tooltip @label="Close"><button type="button">x</button></Tooltip>
        <Tooltip @label="Open" @autoAlign={{true}}><button
            type="button"
          >y</button></Tooltip>
      </template>,
    );

    const [plain, autoAligned] = Array.from(
      document.querySelectorAll('.cds--tooltip'),
    );

    assert.strictEqual(
      plain!.querySelector('.cds--tooltip-trigger__wrapper')!.textContent,
      'x',
    );
    assert.strictEqual(
      plain!.querySelector('.cds--tooltip-content')!.textContent,
      'Close',
    );
    // The auto-align caret follows the label inside the content.
    assert.strictEqual(
      autoAligned!.querySelector('.cds--tooltip-content')!.textContent,
      'Open',
    );
  });

  test('@as renders the tooltip as another element', async function (assert) {
    await render(
      <template>
        <Tooltip @label="Close" @as="div"><button
            type="button"
          >x</button></Tooltip>
      </template>,
    );

    assert.dom('div.cds--tooltip').exists();
  });

  test('passes @border, @backgroundToken, @caret and @isTabTip to its Popover', async function (assert) {
    await render(
      <template>
        <Tooltip
          @label="Close"
          @border={{true}}
          @backgroundToken="background"
          @highContrast={{false}}
          @caret={{false}}
          @isTabTip={{true}}
        ><button type="button">x</button></Tooltip>
      </template>,
    );

    assert
      .dom('.cds--tooltip')
      .hasClass('cds--popover--border')
      .hasClass('cds--popover--background-token__background')
      .hasClass('cds--popover--tab-tip')
      .hasClass('cds--popover--bottom-start')
      .doesNotHaveClass('cds--popover--caret');
  });

  test('@alignmentAxisOffset reaches its Popover', async function (assert) {
    await render(
      <template>
        {{! Wide enough that the caret fits without shifting the content }}
        <style nonce={{nonce}}>
          .offset-test__trigger {
            display: block;
            width: 12rem;
          }
        </style>
        <Tooltip
          @label="Close"
          @align="bottom-start"
          @autoAlign={{true}}
          @alignmentAxisOffset={{20}}
          @defaultOpen={{true}}
        >
          <button type="button" class="offset-test__trigger">x</button>
        </Tooltip>
      </template>,
    );

    const content = find('.cds--tooltip-content')!.getBoundingClientRect();
    const trigger = find('.offset-test__trigger')!.getBoundingClientRect();

    assert.strictEqual(Math.round(content.left - trigger.left), 20);
  });

  test('@onRequestClose is called when focus leaves it', async function (assert) {
    const onRequestClose = () => assert.step('close');

    await render(
      <template>
        <button type="button" id="outside">outside</button>
        <Tooltip @label="Close" @onRequestClose={{onRequestClose}}><button
            type="button"
            id="trigger"
          >x</button></Tooltip>
      </template>,
    );

    await focus('#trigger');
    await focus('#outside');
    assert.verifySteps(['close']);
  });
});
