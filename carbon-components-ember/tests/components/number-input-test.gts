import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  blur,
  click,
  fillIn,
  find,
  focus,
  render,
  settled,
  triggerEvent,
  typeIn,
} from '@ember/test-helpers';
import { trackedObject } from '@ember/reactive/collections';
import NumberInput from '#src/components/number-input.gts';

import type { NumberInputChange } from '#src/components/number-input.gts';

/** Sends the input a wheel event, and says whether it was prevented. */
function wheelPrevented() {
  const event = new WheelEvent('wheel', { cancelable: true, bubbles: true });

  find('input')!.dispatchEvent(event);

  return event.defaultPrevented;
}

module('Integration | Component | NumberInput', (hooks) => {
  setupRenderingTest(hooks);

  test('should render a labelled number input', async function (assert) {
    await render(<template><NumberInput @label="Quantity" /></template>);

    assert.dom('.cds--form-item').exists();
    assert.dom('.cds--number').exists();
    assert.dom('input[type="number"]').exists();
    assert.dom('label.cds--label').hasText('Quantity');
  });

  test('should default the value to 0', async function (assert) {
    await render(<template><NumberInput /></template>);

    assert.dom('input').hasValue('0');
  });

  test('should render the defaultValue', async function (assert) {
    await render(<template><NumberInput @defaultValue={{5}} /></template>);

    assert.dom('input').hasValue('5');
  });

  test('should hide the label visually when hideLabel is set', async function (assert) {
    await render(
      <template><NumberInput @label="Hidden" @hideLabel={{true}} /></template>,
    );

    assert.dom('label.cds--label').hasClass('cds--visually-hidden');
    assert.dom('.cds--number').hasClass('cds--number--nolabel');
  });

  test('should hide the steppers when hideSteppers is set', async function (assert) {
    await render(<template><NumberInput @hideSteppers={{true}} /></template>);

    assert.dom('.cds--number__controls').doesNotExist();
    assert.dom('.cds--number').hasClass('cds--number--nosteppers');
  });

  test('should apply the size class', async function (assert) {
    await render(<template><NumberInput @size="sm" /></template>);

    assert.dom('.cds--number').hasClass('cds--number--sm');
  });

  test('should respect the disabled and readOnly arguments', async function (assert) {
    await render(<template><NumberInput @disabled={{true}} /></template>);
    assert.dom('input').isDisabled();

    // Disabled wins, as in Carbon React.
    await render(
      <template>
        <NumberInput @label="Count" @disabled={{true}} @readOnly={{true}} />
      </template>,
    );

    assert.dom('input').isDisabled();
    assert.dom('input').doesNotHaveAttribute('readonly');
    assert.dom('input').doesNotHaveAttribute('aria-readonly');
    assert.dom('.cds--number').doesNotHaveClass('cds--number--readonly');
    assert
      .dom('.cds--label')
      .hasClass('cds--label--disabled')
      .doesNotHaveClass('cds--label--readonly');
    assert.dom('.cds--number__control-btn.up-icon').isDisabled();
    assert.dom('.cds--number__control-btn.down-icon').isDisabled();
  });

  test('should increment the value when the up stepper is clicked', async function (assert) {
    let received;
    const handleChange = (_event: Event, change: NumberInputChange) =>
      (received = change);

    await render(
      <template>
        <NumberInput @defaultValue={{1}} @onChange={{handleChange}} />
      </template>,
    );

    await click('.cds--number__control-btn.up-icon');

    assert.dom('input').hasValue('2');
    assert.deepEqual(received, { value: 2, direction: 'up' });
  });

  test('should decrement the value when the down stepper is clicked', async function (assert) {
    await render(<template><NumberInput @defaultValue={{1}} /></template>);

    await click('.cds--number__control-btn.down-icon');

    assert.dom('input').hasValue('0');
  });

  test('should step by the given step amount', async function (assert) {
    await render(
      <template><NumberInput @defaultValue={{2}} @step={{5}} /></template>,
    );

    await click('.cds--number__control-btn.up-icon');

    assert.dom('input').hasValue('7');
  });

  test('steps from 0, and from @stepStartValue only when empty', async function (assert) {
    await render(
      <template>
        <NumberInput
          @defaultValue={{0}}
          @stepStartValue={{10}}
          @allowEmpty={{true}}
        />
      </template>,
    );

    await click('.cds--number__control-btn.up-icon');
    assert.dom('input').hasValue('1');

    await fillIn('input', '');
    await click('.cds--number__control-btn.up-icon');
    assert.dom('input').hasValue('10');
  });

  test('should clamp stepped values to min and max', async function (assert) {
    await render(
      <template>
        <NumberInput @defaultValue={{10}} @max={{10}} @min={{0}} />
      </template>,
    );

    await click('.cds--number__control-btn.up-icon');

    assert.dom('input').hasValue('10');
  });

  test('should call onChange with the input event and the new value when typed into, as Carbon React does', async function (assert) {
    let received: [Event, { value: number | '' }] | undefined;
    const handleChange = (event: Event, change: { value: number | '' }) =>
      (received = [event, change]);

    await render(
      <template><NumberInput @onChange={{handleChange}} /></template>,
    );

    await fillIn('input', '42');

    assert.strictEqual(received?.[0].type, 'input');
    assert.strictEqual(received?.[1].value, 42);
  });

  test('should show an invalid state when the value is out of range', async function (assert) {
    await render(
      <template>
        <NumberInput
          @defaultValue={{20}}
          @max={{10}}
          @invalidText="Value must be 10 or less"
        />
      </template>,
    );
    assert.dom('.cds--number').hasAttribute('data-invalid', 'true');
    assert.dom('.cds--number__invalid').exists();
    assert.dom('.cds--form-requirement').hasText('Value must be 10 or less');
  });

  test('should show the warn state and message when not invalid', async function (assert) {
    await render(
      <template>
        <NumberInput @warn={{true}} @warnText="Careful with this" />
      </template>,
    );

    assert
      .dom('.cds--number__input-wrapper')
      .hasClass('cds--number__input-wrapper--warning');
    assert.dom('.cds--form-requirement').hasText('Careful with this');
  });

  test('should show the helper text when not invalid or warn', async function (assert) {
    await render(
      <template><NumberInput @helperText="Optional field" /></template>,
    );

    assert.dom('.cds--form__helper-text').hasText('Optional field');
  });

  test('should update a bound @value through @onChange when used as a controlled input, mirroring the docs demo', async function (assert) {
    const context = trackedObject<{ value?: number | '' }>({});

    const update = (_event: Event, { value }: { value: number | '' }) => {
      context.value = value;
    };

    await render(
      <template>
        <NumberInput @value={{context.value}} @onChange={{update}} />
        <span id="out">{{context.value}}</span>
      </template>,
    );

    assert.dom('input').hasValue('0');
    assert.dom('#out').hasText('');

    await click('.cds--number__control-btn.up-icon');
    assert.dom('input').hasValue('1');
    assert.dom('#out').hasText('1');

    await click('input');
    await fillIn('input', '');
    await typeIn('input', '42');
    assert.dom('input').hasValue('42');
    assert.dom('#out').hasText('42');

    await click('.cds--number__control-btn.up-icon');
    assert.dom('input').hasValue('43');
    assert.dom('#out').hasText('43');
  });

  test('renders an AI label in its decorator block with the decorator wrapper classes', async function (assert) {
    await render(
      <template>
        <NumberInput @label="Amount">
          <:decorator as |AILabel|><AILabel /></:decorator>
        </NumberInput>
      </template>,
    );

    assert
      .dom('.cds--number__input-wrapper')
      .hasClass('cds--number__input-wrapper--decorator');
    assert
      .dom(
        '.cds--number__input-inner-wrapper--decorator .cds--ai-label__button--mini',
      )
      .exists('the yielded AI label is mini, as in Carbon React');
  });

  test('attributes and {{on "click"}} go on the <input>, @className on the wrapper', async function (assert) {
    let clicks = 0;
    const onClick = () => clicks++;

    await render(
      <template>
        <NumberInput
          @label="Count"
          @className="my-field"
          class="my-input"
          data-test-count
          {{on "click" onClick}}
        />
      </template>,
    );

    assert.dom('.cds--form-item').hasClass('my-field');
    assert
      .dom('input[type="number"]')
      .hasClass('my-input')
      .hasAttribute('data-test-count');
    await click('input[type="number"]');
    assert.strictEqual(clicks, 1);
  });

  test('links its invalid, warning and helper texts by id', async function (assert) {
    await render(
      <template>
        <NumberInput @label="Count" @helperText="How many" />
      </template>,
    );
    assert
      .dom('input')
      .hasAttribute('aria-invalid', 'false')
      .hasAttribute('aria-describedby', find('.cds--form__helper-text')!.id);

    await render(
      <template>
        <NumberInput
          @label="Count"
          @max={{5}}
          @value={{9}}
          @invalidText="Too many"
        />
      </template>,
    );
    assert
      .dom('input')
      .hasAttribute('aria-invalid', 'true')
      .hasAttribute('aria-describedby', find('.cds--form-requirement')!.id);
  });

  test('passes disabled and readonly attributes to the input', async function (assert) {
    await render(
      <template><NumberInput @label="Quantity" disabled readonly /></template>,
    );

    assert.dom('input[type="number"]').hasAttribute('readonly').isDisabled();
  });
  test('labels the steppers with @translateWithId, and with @iconDescription only when it gives none', async function (assert) {
    const translate = (id: string) => `t:${id}`;
    const none = () => '';

    await render(
      <template>
        <div id="translated">
          <NumberInput @label="Quantity" @translateWithId={{translate}} />
        </div>
        <div id="described">
          <NumberInput
            @label="Quantity"
            @iconDescription="Step"
            @translateWithId={{none}}
          />
        </div>
      </template>,
    );

    assert
      .dom('#translated .up-icon')
      .hasAttribute('aria-label', 't:increment.number')
      .hasAttribute('title', 't:increment.number');
    assert
      .dom('#translated .down-icon')
      .hasAttribute('aria-label', 't:decrement.number');
    assert.dom('#described .up-icon').hasAttribute('aria-label', 'Step');
    assert.dom('#described .down-icon').hasAttribute('aria-label', 'Step');
  });

  test('labels the steppers as Carbon React does, whatever @iconDescription says', async function (assert) {
    await render(
      <template>
        <NumberInput @label="Quantity" @iconDescription="Step" />
      </template>,
    );

    assert
      .dom('.cds--number__control-btn.up-icon')
      .hasAttribute('aria-label', 'Increment number');
    assert
      .dom('.cds--number__control-btn.down-icon')
      .hasAttribute('aria-label', 'Decrement number');
  });

  test("renders pattern and inputmode as Carbon React does, and a caller's win", async function (assert) {
    await render(
      <template>
        <NumberInput @label="A" @id="a" />
        <NumberInput @label="B" @id="b" pattern="[0-9.]*" inputmode="numeric" />
      </template>,
    );

    assert
      .dom('#a')
      .hasAttribute('pattern', '[0-9]*')
      .hasAttribute('inputmode', 'decimal');
    assert
      .dom('#b')
      .hasAttribute('pattern', '[0-9.]*')
      .hasAttribute('inputmode', 'numeric');
  });

  test('@disableWheel stops the wheel while the input has focus', async function (assert) {
    await render(
      <template><NumberInput @label="A" @disableWheel={{true}} /></template>,
    );

    assert.false(wheelPrevented(), 'not before focus');

    await focus('input');

    assert.true(wheelPrevented(), 'prevented while focused');
    assert.dom('input').hasValue('0');

    await blur('input');

    assert.false(wheelPrevented(), 'not after blur');
  });

  test('@disableWheel takes effect at once when it changes during focus', async function (assert) {
    const state = trackedObject({ disableWheel: false });

    await render(
      <template>
        <NumberInput @label="A" @disableWheel={{state.disableWheel}} />
      </template>,
    );
    await focus('input');

    assert.false(wheelPrevented(), 'not before it is set');

    state.disableWheel = true;
    await settled();

    assert.true(wheelPrevented(), 'prevented once set, without refocusing');

    state.disableWheel = false;
    await settled();

    assert.false(wheelPrevented(), 'not once unset, still focused');
  });

  test('without @disableWheel the wheel is left alone', async function (assert) {
    await render(<template><NumberInput @label="A" /></template>);
    await focus('input');

    assert.false(wheelPrevented());
  });

  test('@onStepperBlur is called when either stepper loses focus', async function (assert) {
    const blurred: string[] = [];
    const onStepperBlur = (event: FocusEvent) =>
      blurred.push(
        (event.target as HTMLElement).classList.contains('up-icon')
          ? 'up'
          : 'down',
      );

    await render(
      <template>
        <NumberInput @label="A" @onStepperBlur={{onStepperBlur}} />
      </template>,
    );

    await focus('.up-icon');
    await blur('.up-icon');
    await focus('.down-icon');
    await blur('.down-icon');
    await triggerEvent('input', 'blur');

    assert.deepEqual(blurred, ['up', 'down']);
  });

  test("a stepper's @onClick gets the event, then the new value and direction", async function (assert) {
    const calls: unknown[][] = [];
    const onClick = (...args: unknown[]) => calls.push(args);

    await render(
      <template>
        <NumberInput @label="A" @defaultValue={{1}} @onClick={{onClick}} />
      </template>,
    );

    await click('.up-icon');
    await click('.down-icon');

    assert.deepEqual(
      calls.map(([event, state]) => [(event as Event).type, state]),
      [
        ['click', { value: 2, direction: 'up' }],
        ['click', { value: 1, direction: 'down' }],
      ],
    );
  });

  test("a stepper's @onClick gets the value clamped to @max, and the input's gets none", async function (assert) {
    const calls: unknown[][] = [];
    const onClick = (...args: unknown[]) => calls.push(args);

    await render(
      <template>
        <NumberInput
          @label="A"
          @defaultValue={{10}}
          @max={{10}}
          @onClick={{onClick}}
        />
      </template>,
    );

    await click('input');
    await click('.up-icon');

    assert.deepEqual(
      calls.map(([event, state]) => [(event as Event).type, state]),
      [
        ['click', undefined],
        ['click', { value: 10, direction: 'up' }],
      ],
    );
  });
});
