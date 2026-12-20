import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  rerender,
  fillIn,
  blur,
  triggerKeyEvent,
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

  test('a single handle has no icon', async function (assert) {
    await render(<template><SliderSkeleton /></template>);

    assert.dom('.cds--slider__thumb svg').doesNotExist();
  });

  test('@hideLabel hides the label', async function (assert) {
    await render(<template><SliderSkeleton @hideLabel={{true}} /></template>);

    assert.dom('.cds--label').doesNotExist();
  });
});
