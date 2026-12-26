import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  rerender,
  fillIn,
  blur,
  focus,
  triggerEvent,
  triggerKeyEvent,
  find,
  findAll,
} from '@ember/test-helpers';
import Slider from '#src/components/slider.gts';
import SliderSkeleton from '#src/components/slider-skeleton.gts';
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

module('Integration | Component | Slider', (hooks) => {
  setupRenderingTest(hooks);

  test('white theme: should display slider', async function (this: RenderingTestContext, assert) {
    disableCarbonStyles();
    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{50}}
        />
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

  test('dark theme: should display slider', async function (this: RenderingTestContext, assert) {
    disableCarbonStyles();
    const darkStyleValue = tracked('');

    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{50}}
        />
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

  test('renders label, range labels and current value', async function (assert) {
    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{50}}
        />
      </template>,
    );

    assert.dom('.cds--label').hasText('Slider label');
    assert.dom('.cds--slider__range-label').exists({ count: 2 });
    assert.dom('input.cds--slider-text-input').hasValue('50');
    assert.dom('[role="slider"]').hasAttribute('aria-valuenow', '50');
  });

  test('@disabled disables the slider', async function (assert) {
    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{50}}
          @disabled={{true}}
        />
      </template>,
    );

    assert
      .dom('.cds--slider-container')
      .hasClass('cds--slider-container--disabled');
    assert.dom('input.cds--slider-text-input').isDisabled();
  });

  test('@readOnly marks the slider container as readonly', async function (assert) {
    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{50}}
          @readOnly={{true}}
        />
      </template>,
    );

    assert
      .dom('.cds--slider-container')
      .hasClass('cds--slider-container--readonly');
  });

  test('a disabled slider is not read-only, as in Carbon React', async function (assert) {
    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{50}}
          @disabled={{true}}
          @readOnly={{true}}
        />
      </template>,
    );

    assert
      .dom('.cds--slider-container')
      .doesNotHaveClass('cds--slider-container--readonly');
    assert.dom('.cds--slider').doesNotHaveClass('cds--slider--readonly');
    assert.dom('input.cds--slider-text-input').doesNotHaveAttribute('readonly');
  });

  test('renders a second thumb when @unstable_valueUpper is provided', async function (assert) {
    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{10}}
          @unstable_valueUpper={{90}}
        />
      </template>,
    );

    assert
      .dom('.cds--slider-container')
      .hasClass('cds--slider-container--two-handles');
    assert.dom('[role="slider"]').exists({ count: 2 });
  });

  test('@inputType sets the inputs type, and @hideTextInput still hides them', async function (assert) {
    const hide = tracked(false);

    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{10}}
          @unstable_valueUpper={{90}}
          @inputType="text"
          @hideTextInput={{hide.value}}
        />
      </template>,
    );

    assert
      .dom('input.cds--slider-text-input')
      .hasAttribute('type', 'text')
      .exists({ count: 2 });

    hide.value = true;
    await rerender();

    assert.dom('input.cds--slider-text-input').hasAttribute('type', 'hidden');
  });

  test('the inputs are numbers unless @inputType says otherwise', async function (assert) {
    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{10}}
        />
      </template>,
    );

    assert.dom('input.cds--slider-text-input').hasAttribute('type', 'number');
  });

  test('@onInputKeyUp is called with the keyup of either input', async function (assert) {
    const targets: Array<string | undefined> = [];

    const onInputKeyUp = (event: KeyboardEvent) => {
      targets.push((event.target as HTMLElement).dataset['handlePosition']);
    };

    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{10}}
          @unstable_valueUpper={{90}}
          @onInputKeyUp={{onInputKeyUp}}
        />
      </template>,
    );
    const [lower, upper] = findAll('input.cds--slider-text-input');

    await triggerKeyEvent(lower!, 'keyup', 'A');
    await triggerKeyEvent(upper!, 'keyup', 'B');
    await triggerKeyEvent('.cds--slider__thumb--lower', 'keyup', 'C');

    assert.deepEqual(targets, ['lower', 'upper']);
  });

  test('typing a valid value in the input calls @onChange with the parsed value', async function (assert) {
    const value = tracked(50);

    const onChange = (data: { value: number }) => {
      value.value = data.value;
    };

    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{value.value}}
          @onChange={{onChange}}
        />
      </template>,
    );

    await fillIn('input.cds--slider-text-input', '75');

    assert.strictEqual(value.value, 75);
  });

  test('blurring the input clamps out-of-range values', async function (assert) {
    const value = tracked(50);

    const onChange = (data: { value: number }) => {
      value.value = data.value;
    };

    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{value.value}}
          @onChange={{onChange}}
        />
      </template>,
    );

    await fillIn('input.cds--slider-text-input', '500');
    await blur('input.cds--slider-text-input');

    assert.strictEqual(value.value, 100);
    assert.dom('input.cds--slider-text-input').hasValue('100');
  });

  test('says when it corrects a typed value, as Carbon React does', async function (assert) {
    const value = tracked(50);

    const onChange = (data: { value: number }) => {
      value.value = data.value;
    };

    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{value.value}}
          @onChange={{onChange}}
        />
      </template>,
    );
    const input = 'input.cds--slider-text-input';

    await fillIn(input, '500');
    assert.dom('.cds--slider__status-msg').doesNotExist();

    await blur(input);
    assert
      .dom('.cds--slider__status-msg')
      .hasAttribute('role', 'alert')
      .hasText(
        'The inputted value "500" was corrected to the nearest allowed digit.',
      );
    // With one handle, Carbon React marks no input.
    assert.dom(input).doesNotHaveClass('cds--slider-text-input--warn');

    await fillIn(input, '40');
    assert.dom('.cds--slider__status-msg').doesNotExist();
    assert.strictEqual(value.value, 40);

    // Enter commits a typed value too.
    await fillIn(input, '-5');
    await triggerKeyEvent(input, 'keydown', 'Enter');
    assert.strictEqual(value.value, 0);
    assert
      .dom('.cds--slider__status-msg')
      .hasText(
        'The inputted value "-5" was corrected to the nearest allowed digit.',
      );
  });

  test('marks the two-handle input it corrected, and @translateWithId gives the message', async function (assert) {
    const translate = (_id: string, args?: { correctedValue?: string }) =>
      `corrected ${args?.correctedValue}`;
    const values = { value: tracked(20), valueUpper: tracked(80) };

    const onChange = (data: { value: number; valueUpper?: number }) => {
      values.value.value = data.value;
      values.valueUpper.value = data.valueUpper ?? 80;
    };

    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{values.value.value}}
          @unstable_valueUpper={{values.valueUpper.value}}
          @onChange={{onChange}}
          @translateWithId={{translate}}
        />
      </template>,
    );
    const lower = 'input.cds--slider-text-input--lower';
    const upper = 'input.cds--slider-text-input--upper';

    await fillIn(lower, '90');
    await blur(lower);

    assert.strictEqual(values.value.value, 80);
    assert.dom('.cds--slider__status-msg').hasText('corrected 90');
    assert.dom(lower).hasClass('cds--slider-text-input--warn');
    assert.dom(upper).doesNotHaveClass('cds--slider-text-input--warn');

    await triggerKeyEvent(
      '.cds--slider__thumb--upper',
      'keydown',
      'ArrowRight',
    );
    assert.dom('.cds--slider__status-msg').doesNotExist();
    assert.dom(lower).doesNotHaveClass('cds--slider-text-input--warn');

    await fillIn(upper, '5');
    await blur(upper);
    assert.strictEqual(values.valueUpper.value, values.value.value);
    assert.dom('.cds--slider__status-msg').hasText('corrected 5');
    assert.dom(upper).hasClass('cds--slider-text-input--warn');
    assert.dom(lower).doesNotHaveClass('cds--slider-text-input--warn');
  });

  test('@invalid shows the invalid text', async function (assert) {
    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{50}}
          @invalid={{true}}
          @invalidText="Invalid message goes here"
        />
      </template>,
    );

    assert
      .dom('.cds--slider__validation-msg--invalid')
      .hasText('Invalid message goes here');
  });

  test('@warn shows the warning text', async function (assert) {
    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{50}}
          @warn={{true}}
          @warnText="Warning message goes here"
        />
      </template>,
    );

    assert
      .dom('.cds--slider__validation-msg')
      .hasText('Warning message goes here');
  });

  test('text that is not a number stays, and is invalid once it leaves the input', async function (assert) {
    const value = tracked(50);
    const changes: number[] = [];

    const onChange = (data: { value: number }) => {
      changes.push(data.value);
      value.value = data.value;
    };

    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{value.value}}
          @invalidText="Not a number"
          @inputType="text"
          @onChange={{onChange}}
        />
      </template>,
    );
    const input = 'input.cds--slider-text-input';

    await fillIn(input, '');
    assert.dom(input).hasValue('');
    assert.dom('[role="slider"]').hasAttribute('aria-valuenow', '50');
    assert
      .dom('.cds--slider__validation-msg--invalid')
      .doesNotExist('not while typing');

    await fillIn(input, 'abc');
    await blur(input);
    assert.dom(input).hasValue('abc');
    assert.dom(input).hasClass('cds--text-input--invalid');
    assert.dom('.cds--slider').hasAttribute('data-invalid', 'true');
    assert.dom('.cds--slider__validation-msg--invalid').hasText('Not a number');
    assert.deepEqual(changes, []);

    await fillIn(input, '60');
    assert.deepEqual(changes, [60]);
    assert.dom(input).doesNotHaveClass('cds--text-input--invalid');
    assert.dom('.cds--slider__validation-msg--invalid').doesNotExist();
  });

  test('a change of its value or range drops what was typed', async function (assert) {
    const value = tracked(50);
    const max = tracked(100);

    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{max.value}}
          @value={{value.value}}
          @invalidText="Not a number"
        />
      </template>,
    );
    const input = 'input.cds--slider-text-input';

    await fillIn(input, '');
    await blur(input);
    assert.dom('.cds--slider__validation-msg--invalid').exists();

    value.value = 30;
    await rerender();
    assert.dom(input).hasValue('30');
    assert.dom('.cds--slider__validation-msg--invalid').doesNotExist();

    value.value = 50;
    await rerender();
    assert.dom(input).hasValue('50', 'nor does it come back with the value');
    assert.dom('.cds--slider__validation-msg--invalid').doesNotExist();

    await fillIn(input, '500');
    max.value = 200;
    await rerender();
    assert.dom(input).hasValue('50');

    max.value = 100;
    await rerender();
    assert.dom(input).hasValue('50', 'nor with the range');
  });

  test('the arrow keys drop what was typed, though the value stays', async function (assert) {
    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{100}}
        />
      </template>,
    );
    const input = 'input.cds--slider-text-input';

    await fillIn(input, '');
    await blur(input);
    await triggerKeyEvent('[role="slider"]', 'keydown', 'ArrowUp');

    assert.dom(input).hasValue('100');
    assert.dom(input).doesNotHaveClass('cds--text-input--invalid');
  });

  test('a drag drops what was typed', async function (assert) {
    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{50}}
        />
      </template>,
    );
    const input = 'input.cds--slider-text-input';

    await fillIn(input, '');
    await blur(input);

    const track = find('.cds--slider')!.getBoundingClientRect();

    await triggerEvent('.cds--slider', 'mousedown', {
      clientX: track.left + track.width / 2,
    });
    await triggerEvent(document, 'mouseup');

    assert.dom(input).hasValue('50');
    assert.dom(input).doesNotHaveClass('cds--text-input--invalid');
  });

  test("with two handles, the keys and a drag drop only the moving handle's text", async function (assert) {
    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{20}}
          @unstable_valueUpper={{100}}
        />
      </template>,
    );
    const lower = 'input.cds--slider-text-input--lower';
    const upper = 'input.cds--slider-text-input--upper';
    const thumb = '.cds--slider__thumb--upper';

    await fillIn(lower, '');
    await fillIn(upper, '');
    await focus(thumb);
    await triggerKeyEvent(thumb, 'keydown', 'ArrowUp');
    assert.dom(upper).hasValue('100');
    assert.dom(lower).hasValue('');

    await fillIn(upper, '');

    const rect = find(thumb)!.getBoundingClientRect();

    await triggerEvent(thumb, 'mousedown', {
      clientX: rect.left + rect.width / 2,
    });
    await triggerEvent(document, 'mouseup');
    assert.dom(upper).hasValue('100');
    assert.dom(lower).hasValue('');
  });

  test('Enter leaves text that is not a number invalid, unless read-only', async function (assert) {
    const readOnly = tracked(false);

    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{50}}
          @readOnly={{readOnly.value}}
          @invalidText="Not a number"
        />
      </template>,
    );
    const input = 'input.cds--slider-text-input';

    await fillIn(input, '');
    readOnly.value = true;
    await rerender();
    await triggerKeyEvent(input, 'keydown', 'Enter');
    readOnly.value = false;
    await rerender();
    assert
      .dom('.cds--slider__validation-msg--invalid')
      .doesNotExist('not while read-only');

    await triggerKeyEvent(input, 'keydown', 'Enter');
    assert.dom(input).hasValue('');
    assert.dom('.cds--slider__validation-msg--invalid').hasText('Not a number');
  });

  test('with two handles, text that is not a number makes only its own invalid', async function (assert) {
    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{20}}
          @unstable_valueUpper={{80}}
          @warn={{true}}
          @invalidText="Not a number"
          @warnText="Careful"
        />
      </template>,
    );
    const lower = 'input.cds--slider-text-input--lower';
    const upper = 'input.cds--slider-text-input--upper';

    await fillIn(upper, '');
    await blur(upper);

    assert.dom(upper).hasClass('cds--text-input--invalid');
    assert.dom(upper).doesNotHaveClass('cds--slider-text-input--warn');
    assert.dom(lower).doesNotHaveClass('cds--text-input--invalid');
    assert.dom(lower).hasClass('cds--slider-text-input--warn');
    assert.dom('.cds--slider').hasAttribute('data-invalid', 'true');
    assert.dom('.cds--slider__validation-msg--invalid').hasText('Not a number');
    assert
      .dom(
        '.cds--slider__validation-msg:not(.cds--slider__validation-msg--invalid)',
      )
      .hasText('Careful', 'the other handle still warns, as in Carbon React');
  });

  test('@invalid wins over text left in the input, and while set, nothing else counts', async function (assert) {
    const invalid = tracked<boolean | undefined>(false);

    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{50}}
          @invalid={{invalid.value}}
          @invalidText="Not a number"
        />
      </template>,
    );
    const input = 'input.cds--slider-text-input';
    const message = '.cds--slider__validation-msg--invalid';

    await fillIn(input, '');
    await blur(input);
    assert.dom(message).doesNotExist();

    invalid.value = undefined;
    await rerender();
    assert
      .dom(message)
      .doesNotExist('as Carbon React, which records nothing while it is set');

    await fillIn(input, '');
    await blur(input);
    assert.dom(message).exists();

    invalid.value = false;
    await rerender();
    assert.dom(message).doesNotExist();
  });

  test('a lower value past an upper value of zero waits as text', async function (assert) {
    const changes: unknown[] = [];
    const onChange = (data: unknown) => changes.push(data);

    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{0}}
          @unstable_valueUpper={{0}}
          @onChange={{onChange}}
        />
      </template>,
    );
    const lower = 'input.cds--slider-text-input--lower';

    await fillIn(lower, '1');

    assert.dom(lower).hasValue('1');
    assert.dom('.cds--slider__thumb--lower').hasAttribute('aria-valuenow', '0');
    assert.deepEqual(changes, []);
  });

  test('disabled or read-only, it is neither invalid nor warning, as in Carbon React', async function (assert) {
    const state = {
      disabled: tracked(true),
      readOnly: tracked(false),
      invalid: tracked(true),
    };

    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{50}}
          @disabled={{state.disabled.value}}
          @readOnly={{state.readOnly.value}}
          @invalid={{state.invalid.value}}
          @invalidText="Invalid"
          @warn={{true}}
          @warnText="Warning"
        />
      </template>,
    );
    const messages = '.cds--slider__validation-msg';

    assert.dom(messages).doesNotExist();
    assert.dom('.cds--slider').doesNotHaveAttribute('data-invalid');
    assert
      .dom('input.cds--slider-text-input')
      .doesNotHaveClass('cds--text-input--invalid');

    state.invalid.value = false;
    await rerender();
    assert.dom(messages).doesNotExist('no warning while disabled');
    assert
      .dom('input.cds--slider-text-input')
      .doesNotHaveClass('cds--slider-text-input--warn');

    state.disabled.value = false;
    state.readOnly.value = true;
    await rerender();
    assert.dom(messages).doesNotExist('no warning while read-only');

    state.invalid.value = true;
    await rerender();
    assert.dom(messages).doesNotExist('nor invalid');

    state.readOnly.value = false;
    await rerender();
    assert.dom(messages).hasText('Invalid');

    state.invalid.value = false;
    await rerender();
    assert.dom(messages).hasText('Warning');
  });

  test('a value between steps stays when its input is only visited', async function (assert) {
    const upper = tracked<number | undefined>(undefined);
    const readOnly = tracked(false);
    const change = () => assert.step('change');

    await render(
      <template>
        <Slider
          @labelText="Volume"
          @min={{0}}
          @max={{100}}
          @value={{7.5}}
          @unstable_valueUpper={{upper.value}}
          @readOnly={{readOnly.value}}
          @onChange={{change}}
        />
      </template>,
    );

    for (const state of [
      { upper: undefined, readOnly: false },
      { upper: undefined, readOnly: true },
      { upper: 33.3, readOnly: false },
      { upper: 33.3, readOnly: true },
    ]) {
      upper.value = state.upper;
      readOnly.value = state.readOnly;
      await rerender();

      for (const input of findAll('input')) {
        await focus(input);
        await blur(input);
      }
    }

    assert.verifySteps([]);
  });

  test('one handle takes a value between steps from its input, and two go to a step, as Carbon React', async function (assert) {
    const value = tracked(5);
    const upper = tracked<number | undefined>(undefined);
    const change = (data: { value: number }) => (value.value = data.value);

    await render(
      <template>
        <Slider
          @labelText="Volume"
          @min={{0}}
          @max={{100}}
          @value={{value.value}}
          @unstable_valueUpper={{upper.value}}
          @onChange={{change}}
        />
      </template>,
    );

    await fillIn('input', '7.5');
    await blur('input');
    assert.strictEqual(value.value, 7.5);
    assert.dom('input').hasValue('7.5');

    upper.value = 50;
    await rerender();
    await fillIn('input', '9.6');
    assert.strictEqual(value.value, 10);
  });

  test('arrow keys take a value between steps to one, as Carbon React', async function (assert) {
    const value = tracked(7);
    const change = (data: { value: number }) => (value.value = data.value);

    await render(
      <template>
        <Slider
          @labelText="Volume"
          @min={{0}}
          @max={{100}}
          @step={{5}}
          @value={{value.value}}
          @onChange={{change}}
        />
      </template>,
    );

    await triggerKeyEvent('[role="slider"]', 'keydown', 'ArrowRight');
    assert.strictEqual(value.value, 10);

    value.value = 7;
    await rerender();
    await triggerKeyEvent('[role="slider"]', 'keydown', 'ArrowLeft');
    assert.strictEqual(value.value, 0);
  });

  test('fractional steps are all reached, by the keys and by dragging', async function (assert) {
    const value = tracked(0);
    const change = (data: { value: number }) => (value.value = data.value);

    await render(
      <template>
        <Slider
          @labelText="Ratio"
          @min={{0}}
          @max={{0.7}}
          @step={{0.1}}
          @value={{value.value}}
          @onChange={{change}}
        />
      </template>,
    );

    const steps = [0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7];
    const reached: number[] = [];

    while (reached.length < steps.length) {
      await triggerKeyEvent('[role="slider"]', 'keydown', 'ArrowRight');
      reached.push(value.value);
    }

    assert.deepEqual(reached, steps);

    const track = find('.cds--slider')!.getBoundingClientRect();

    await triggerEvent('.cds--slider', 'mousedown', {
      clientX: track.left + track.width * (0.6 / 0.7),
    });
    await triggerEvent(document, 'mouseup');
    assert.strictEqual(value.value, 0.6);
  });

  for (const [min, max, step, up, down] of [
    [0, 10, 3, [3, 6, 9, 10], [6, 3, 0]],
    [-5, 25, 10, [5, 15, 25], [15, 5, -5]],
    [0.5, 3.2, 1, [1.5, 2.5, 3.2], [2.5, 1.5, 0.5]],
    [0, 3.2, 1, [1, 2, 3, 3.2], [2, 1, 0]],
  ] as const) {
    test(`steps count from @min and end at @max: ${min} to ${max} by ${step}`, async function (assert) {
      const value = tracked<number>(min);
      const change = (data: { value: number }) => (value.value = data.value);

      await render(
        <template>
          <Slider
            @labelText="Volume"
            @min={{min}}
            @max={{max}}
            @step={{step}}
            @value={{value.value}}
            @onChange={{change}}
          />
        </template>,
      );

      const { left, width } = find('.cds--slider')!.getBoundingClientRect();

      const press = async (key: string, times: number) => {
        const reached: number[] = [];

        while (reached.length < times) {
          await triggerKeyEvent('[role="slider"]', 'keydown', key);
          reached.push(value.value);
        }

        return reached;
      };

      assert.deepEqual(await press('ArrowRight', up.length), [...up]);
      await triggerKeyEvent('[role="slider"]', 'keydown', 'ArrowRight');
      assert.strictEqual(value.value, max, 'it goes no further');
      assert.deepEqual(await press('ArrowLeft', down.length), [...down]);

      for (const target of up) {
        await triggerEvent('.cds--slider', 'mousedown', {
          clientX: left + (width * (target - min)) / (max - min),
        });
        await triggerEvent(document, 'mouseup');
        assert.strictEqual(value.value, target, 'dragged');
      }
    });
  }

  // Chrome sends `change` after the Enter that commits a typed value.
  test('the message about a value Enter commits stays after the change event', async function (assert) {
    await render(
      <template>
        <Slider @labelText="Volume" @min={{0}} @max={{100}} @value={{50}} />
      </template>,
    );

    await fillIn('input', '200');
    await triggerKeyEvent('input', 'keydown', 'Enter');
    await triggerEvent('input', 'change');
    assert.dom('input').hasValue('100');
    assert.dom('.cds--slider__status-msg').exists();

    await fillIn('input', '');
    await triggerKeyEvent('input', 'keydown', 'Enter');
    await triggerEvent('input', 'change');
    assert.dom('input').hasAria('invalid', 'true');
  });

  test('@hideTextInput hides the number input', async function (assert) {
    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{50}}
          @hideTextInput={{true}}
        />
      </template>,
    );

    assert.dom('input.cds--slider-text-input').hasAttribute('type', 'hidden');
  });

  test('@hideTextInput shows the value in a tooltip on each handle, which keeps its name', async function (assert) {
    const upper = tracked<number | undefined>(undefined);
    const format = (value: number) => `${value}%`;

    await render(
      <template>
        <Slider
          @id="volume"
          @labelText="Volume"
          @min={{0}}
          @max={{100}}
          @value={{40}}
          @unstable_valueUpper={{upper.value}}
          @ariaLabelInput="From"
          @unstable_ariaLabelInputUpper="To"
          @hideTextInput={{true}}
          @formatLabel={{format}}
        />
      </template>,
    );

    assert
      .dom('[role="slider"]')
      .hasAttribute('aria-labelledby', 'volume-label');
    await focus('[role="slider"]');
    assert.dom('.cds--popover--open [role="tooltip"]').hasText('40%');
    await triggerKeyEvent('[role="slider"]', 'keydown', 'ArrowRight');
    assert.dom('.cds--popover--open [role="tooltip"]').hasText('41%');

    upper.value = 75;
    await rerender();

    for (const [index, name, value] of [
      [0, 'From', '40%'],
      [1, 'To', '75%'],
    ] as const) {
      const handle = findAll('[role="slider"]')[index]!;
      const tooltip = findAll('[role="tooltip"]')[index]!;

      assert.dom(handle).hasAria('label', name);
      assert.dom(handle).doesNotHaveAria('labelledby');
      assert.dom(handle).hasAria('describedby', tooltip.id);
      assert.dom(tooltip).hasText(value);
    }
  });

  test('@hideTextInput keeps the handle, and its focus, when @formatLabel has nothing for a value', async function (assert) {
    const format = (value: number) => (value > 1 ? `${value}%` : '');

    await render(
      <template>
        <Slider
          @labelText="Volume"
          @min={{0}}
          @max={{100}}
          @value={{2}}
          @hideTextInput={{true}}
          @formatLabel={{format}}
        />
      </template>,
    );

    await focus('[role="slider"]');
    await triggerKeyEvent('[role="slider"]', 'keydown', 'ArrowLeft');
    assert.dom('[role="slider"]').isFocused().hasAria('valuenow', '1');
  });

  test('@formatLabel formats the min/max range labels', async function (assert) {
    const formatLabel = (val: number) => `custom-${val}`;

    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{50}}
          @formatLabel={{formatLabel}}
        />
      </template>,
    );

    assert.dom('.cds--slider__range-label').exists({ count: 2 });
    assert.dom('.cds--slider__range-label').hasText('custom-0');
  });

  test('keyboard ArrowUp increases the value by @step', async function (assert) {
    const value = tracked(50);

    const onChange = (data: { value: number }) => {
      value.value = data.value;
    };

    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @step={{5}}
          @value={{value.value}}
          @onChange={{onChange}}
        />
      </template>,
    );

    await triggerKeyEvent('[role="slider"]', 'keydown', 'ArrowUp');

    assert.strictEqual(value.value, 55);
  });

  test('keyboard ArrowDown decreases the value by @step', async function (assert) {
    const value = tracked(50);

    const onChange = (data: { value: number }) => {
      value.value = data.value;
    };

    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @step={{5}}
          @value={{value.value}}
          @onChange={{onChange}}
        />
      </template>,
    );

    await triggerKeyEvent('[role="slider"]', 'keydown', 'ArrowDown');

    assert.strictEqual(value.value, 45);
  });

  test('without @onChange, @value only seeds it, so it still moves, as Carbon React does', async function (assert) {
    const value = tracked(50);
    const released: unknown[] = [];
    const onRelease = (data: unknown) => released.push(data);

    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{value.value}}
          @onRelease={{onRelease}}
        />
      </template>,
    );
    const thumb = '[role="slider"]';
    const input = 'input.cds--slider-text-input';

    await triggerKeyEvent(thumb, 'keydown', 'ArrowUp');
    assert.dom(thumb).hasAttribute('aria-valuenow', '51');
    assert.dom(input).hasValue('51');

    await fillIn(input, '70');
    assert.dom(thumb).hasAttribute('aria-valuenow', '70');

    const track = find('.cds--slider')!.getBoundingClientRect();

    await triggerEvent('.cds--slider', 'mousedown', { clientX: track.left });
    await triggerEvent(document, 'mouseup');
    assert.dom(thumb).hasAttribute('aria-valuenow', '0');
    assert.deepEqual(released, [{ value: 0, valueUpper: undefined }]);

    value.value = 30;
    await rerender();
    assert.dom(thumb).hasAttribute('aria-valuenow', '30', 'a new @value wins');

    await triggerKeyEvent(thumb, 'keydown', 'ArrowUp');
    assert.dom(thumb).hasAttribute('aria-valuenow', '31');
  });

  test('without @onChange, each handle of two still moves, up to the other', async function (assert) {
    const released: unknown[] = [];
    const onRelease = (data: unknown) => released.push(data);

    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{20}}
          @unstable_valueUpper={{80}}
          @onRelease={{onRelease}}
        />
      </template>,
    );
    const lower = 'input.cds--slider-text-input--lower';
    const upper = 'input.cds--slider-text-input--upper';
    const upperThumb = '.cds--slider__thumb--upper';

    await fillIn(upper, '60');
    assert.dom(upperThumb).hasAttribute('aria-valuenow', '60');

    await fillIn(lower, '70');
    await blur(lower);
    assert.dom(lower).hasValue('60');
    assert
      .dom('.cds--slider__thumb--lower')
      .hasAttribute('aria-valuenow', '60')
      .hasAttribute('aria-valuemax', '60');

    await focus(upperThumb);
    await triggerKeyEvent(upperThumb, 'keydown', 'ArrowUp');
    assert.dom(upperThumb).hasAttribute('aria-valuenow', '61');

    const track = find('.cds--slider')!.getBoundingClientRect();

    await triggerEvent(upperThumb, 'mousedown', { clientX: track.right });
    await triggerEvent(document, 'mouseup');
    assert.dom(upper).hasValue('100');
    assert.deepEqual(released, [{ value: 60, valueUpper: 100 }]);
  });

  test('@onChange coming or going starts over from @value', async function (assert) {
    const onChange = tracked<((data: { value: number }) => void) | undefined>(
      undefined,
    );

    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{50}}
          @onChange={{onChange.value}}
        />
      </template>,
    );
    const thumb = '[role="slider"]';

    await triggerKeyEvent(thumb, 'keydown', 'ArrowUp');
    assert.dom(thumb).hasAttribute('aria-valuenow', '51');

    onChange.value = () => {};

    await rerender();
    assert.dom(thumb).hasAttribute('aria-valuenow', '50');

    onChange.value = undefined;
    await rerender();
    assert.dom(thumb).hasAttribute('aria-valuenow', '50');
  });

  test('with @onChange, @value stays in charge', async function (assert) {
    const changes: number[] = [];
    const onChange = ({ value }: { value: number }) => changes.push(value);

    await render(
      <template>
        <Slider
          @labelText="Slider label"
          @min={{0}}
          @max={{100}}
          @value={{50}}
          @onChange={{onChange}}
        />
      </template>,
    );

    await triggerKeyEvent('[role="slider"]', 'keydown', 'ArrowUp');
    assert.deepEqual(changes, [51]);
    assert.dom('[role="slider"]').hasAttribute('aria-valuenow', '50');
  });

  test('class and attributes go on the .cds--slider track, @className on the wrapper', async function (assert) {
    await render(
      <template>
        <Slider
          @labelText="Volume"
          @min={{0}}
          @max={{100}}
          @value={{50}}
          @className="my-field"
          class="my-track"
          data-test-slider
        />
      </template>,
    );

    assert.dom('.cds--form-item.my-field .cds--slider').exists();
    assert
      .dom('.cds--slider')
      .hasClass('my-track')
      .hasAttribute('data-test-slider');
  });

  module('right to left', () => {
    test('it fills the track from its right end, as Carbon React does', async function (assert) {
      await render(
        <template>
          <div dir="rtl">
            <Slider
              @labelText="Slider label"
              @min={{0}}
              @max={{100}}
              @value={{25}}
            />
          </div>
        </template>,
      );

      const track = find('.cds--slider')!.getBoundingClientRect();
      const filled = find(
        '.cds--slider__filled-track',
      )!.getBoundingClientRect();

      assert
        .dom('.cds--slider-container')
        .hasClass('cds--slider-container--rtl');
      assert.strictEqual(Math.round(filled.right), Math.round(track.right));
      assert.strictEqual(Math.round(filled.width), Math.round(track.width / 4));
    });

    test('a press or a drag on the track counts from its right end', async function (assert) {
      await render(
        <template>
          <div dir="rtl">
            <Slider
              @labelText="Slider label"
              @min={{0}}
              @max={{100}}
              @value={{50}}
            />
          </div>
        </template>,
      );

      const input = 'input.cds--slider-text-input';
      const track = find('.cds--slider')!.getBoundingClientRect();

      await triggerEvent('.cds--slider', 'mousedown', { clientX: track.left });
      assert.dom(input).hasValue('100', 'its left end is the maximum');

      await triggerEvent(document, 'mousemove', { clientX: track.right + 10 });
      await triggerEvent(document, 'mouseup');
      assert.dom(input).hasValue('0', 'past its right end is the minimum');
    });

    test("the page's direction counts, as in Carbon React", async function (assert) {
      document.documentElement.dir = 'rtl';

      try {
        await render(
          <template>
            <Slider
              @labelText="Slider label"
              @min={{0}}
              @max={{100}}
              @value={{50}}
            />
          </template>,
        );

        assert
          .dom('.cds--slider-container')
          .hasClass('cds--slider-container--rtl');
      } finally {
        document.documentElement.removeAttribute('dir');
      }
    });

    test('a dir on the Slider counts, as it goes on the track', async function (assert) {
      await render(
        <template>
          <Slider
            @labelText="Slider label"
            @min={{0}}
            @max={{100}}
            @value={{25}}
            dir="rtl"
          />
        </template>,
      );

      const track = find('.cds--slider')!.getBoundingClientRect();
      const filled = find(
        '.cds--slider__filled-track',
      )!.getBoundingClientRect();

      assert
        .dom('.cds--slider-container')
        .hasClass('cds--slider-container--rtl');
      assert.strictEqual(Math.round(filled.right), Math.round(track.right));
      assert.true(
        findAll('.cds--slider__range-label')[0]!.getBoundingClientRect().left >=
          track.right,
        'its minimum label is beside its right end',
      );

      await triggerEvent('.cds--slider', 'mousedown', { clientX: track.left });
      await triggerEvent(document, 'mouseup');
      assert
        .dom('input.cds--slider-text-input')
        .hasValue('100', 'its left end is the maximum');

      await render(
        <template>
          <div dir="rtl">
            <Slider
              @labelText="Slider label"
              @min={{0}}
              @max={{100}}
              @value={{25}}
              dir="ltr"
            />
          </div>
        </template>,
      );

      assert
        .dom('.cds--slider-container')
        .doesNotHaveClass(
          'cds--slider-container--rtl',
          'left to right inside a right-to-left element',
        );
      assert.true(
        findAll('.cds--slider__range-label')[0]!.getBoundingClientRect()
          .right <= find('.cds--slider')!.getBoundingClientRect().left,
        'its minimum label is beside its left end',
      );
    });

    test('two handles fill between them and swap their icons, as Carbon React does', async function (assert) {
      await render(
        <template>
          <div dir="rtl">
            <Slider
              @labelText="Slider label"
              @min={{0}}
              @max={{100}}
              @value={{20}}
              @unstable_valueUpper={{60}}
              @ariaLabelInput="Lower bound"
              @unstable_ariaLabelInputUpper="Upper bound"
            />
          </div>
        </template>,
      );

      const track = find('.cds--slider')!.getBoundingClientRect();
      const filled = find(
        '.cds--slider__filled-track',
      )!.getBoundingClientRect();

      assert.strictEqual(
        Math.round(filled.left - track.left),
        Math.round(track.width * 0.4),
      );
      assert.strictEqual(
        Math.round(filled.right - track.left),
        Math.round(track.width * 0.8),
      );
      assert
        .dom('.cds--slider__thumb--lower .cds--slider__thumb-icon--lower')
        .doesNotExist();
      assert
        .dom('.cds--slider__thumb--lower .cds--slider__thumb-icon--upper')
        .hasAttribute('aria-label', 'Upper bound');
      assert
        .dom('.cds--slider__thumb--upper .cds--slider__thumb-icon--upper')
        .doesNotExist();
      assert
        .dom('.cds--slider__thumb--upper .cds--slider__thumb-icon--lower')
        .hasAttribute('aria-label', 'Lower bound');
    });
  });
});

module('Integration | Component | SliderSkeleton', (hooks) => {
  setupRenderingTest(hooks);

  test('should render a skeleton slider', async function (assert) {
    await render(<template><SliderSkeleton /></template>);

    assert.dom('.cds--slider-container.cds--skeleton').exists();
    assert.dom('.cds--slider__thumb').exists({ count: 1 });
  });

  test('@twoHandles renders a second thumb', async function (assert) {
    await render(<template><SliderSkeleton @twoHandles={{true}} /></template>);

    assert.dom('.cds--slider__thumb').exists({ count: 2 });
  });

  test('@twoHandles renders the handle icons, labelled', async function (assert) {
    await render(<template><SliderSkeleton @twoHandles={{true}} /></template>);

    assert
      .dom('.cds--slider__thumb--lower svg.cds--slider__thumb-icon--lower')
      .hasAttribute('aria-label', 'slider handle');
    assert
      .dom('.cds--slider__thumb--upper svg.cds--slider__thumb-icon--upper')
      .hasAttribute('aria-label', 'upper slider handle');
  });

  test('@ariaLabel and @unstable_ariaLabelHandleUpper label the icons', async function (assert) {
    await render(
      <template>
        <SliderSkeleton
          @twoHandles={{true}}
          @ariaLabel="Min"
          @unstable_ariaLabelHandleUpper="Max"
        />
      </template>,
    );

    assert
      .dom('.cds--slider__thumb-icon--lower')
      .hasAttribute('aria-label', 'Min');
    assert
      .dom('.cds--slider__thumb-icon--upper')
      .hasAttribute('aria-label', 'Max');
  });

  test('right to left, two handles swap their icons, as Carbon React does', async function (assert) {
    await render(
      <template>
        <div dir="rtl"><SliderSkeleton @twoHandles={{true}} /></div>
      </template>,
    );

    assert.dom('.cds--slider-container').hasClass('cds--slider-container--rtl');
    assert
      .dom('.cds--slider__thumb--lower .cds--slider__thumb-icon--upper')
      .hasAttribute('aria-label', 'upper slider handle');
    assert
      .dom('.cds--slider__thumb--upper .cds--slider__thumb-icon--lower')
      .hasAttribute('aria-label', 'slider handle');
  });

  test('a single handle has no icon', async function (assert) {
    await render(<template><SliderSkeleton /></template>);

    assert.dom('.cds--slider__thumb svg').doesNotExist();
  });

  test('@hideLabel hides the label', async function (assert) {
    await render(<template><SliderSkeleton @hideLabel={{true}} /></template>);

    assert.dom('.cds--label').doesNotExist();
  });
});
