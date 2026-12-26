import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  blur,
  click,
  fillIn,
  find,
  findAll,
  focus,
  render,
  settled,
  triggerEvent,
  triggerKeyEvent,
  typeIn,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { trackedObject } from '@ember/reactive/collections';
import NumberInput, {
  parseNumberWithLocale,
  validateNumberSeparators,
} from '#src/components/number-input.gts';

import type { NumberInputChange } from '#src/components/number-input.gts';

/** Sends the input a wheel event, and says whether it was prevented. */
function wheelPrevented() {
  const event = new WheelEvent('wheel', { cancelable: true, bubbles: true });

  find('input')!.dispatchEvent(event);

  return event.defaultPrevented;
}

// As a keystroke does, unlike `fillIn`: a minus sign alone isn't a value.
function insertText(text: string) {
  document.execCommand('insertText', false, text);

  return settled();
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

  test('steps an empty field as Carbon React does, where a @min or @max of 0 counts as unset', async function (assert) {
    await render(
      <template>
        <NumberInput
          @label="A"
          @allowEmpty={{true}}
          @defaultValue=""
          @min={{0}}
        />
        <NumberInput
          @label="B"
          @allowEmpty={{true}}
          @defaultValue=""
          @min={{-5}}
          @max={{0}}
        />
      </template>,
    );

    await click(findAll('button.up-icon')[0]!);
    await click(findAll('button.up-icon')[1]!);

    assert.deepEqual(
      findAll('input').map((input) => input.value),
      ['1', '-5'],
    );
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

  test('keeps a decimal while it is typed, controlled or not', async function (assert) {
    class State {
      @tracked amount: number | '' = '';
    }

    const state = new State();

    const update = (_event: Event, { value }: { value: number | '' }) => {
      state.amount = value;
    };

    await render(
      <template>
        <NumberInput @id="own" @allowEmpty={{true}} @defaultValue="" />
        <NumberInput
          @id="controlled"
          @allowEmpty={{true}}
          @value={{state.amount}}
          @onChange={{update}}
        />
      </template>,
    );

    for (const id of ['#own', '#controlled']) {
      for (const text of ['1', '1.0', '1.05', '-0', '-0.0', '-0.05']) {
        await fillIn(id, text);
        assert.dom(id).hasValue(text);
      }
    }

    assert.strictEqual(state.amount, -0.05);

    await fillIn('#controlled', '7.0');
    state.amount = 8;
    await settled();
    state.amount = 7;
    await settled();
    assert.dom('#controlled').hasValue('7', 'not what was typed before');

    // Rendered again at the same number.
    await fillIn('#controlled', '7.0');
    state.amount = 7;
    await settled();
    assert.dom('#controlled').hasValue('7.0');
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

  test('text that is not a number yet stays while typing, and gives way on blur', async function (assert) {
    const amount = tracked<number | string>(5);

    const change = (_event: Event, { value }: NumberInputChange) => {
      assert.step(`${value}`);
      amount.value = value;
    };

    await render(
      <template>
        <NumberInput @id="own" @label="A" />
        <NumberInput
          @id="value"
          @label="B"
          @value={{amount.value}}
          @onChange={{change}}
        />
        <NumberInput @id="empty" @label="C" @allowEmpty={{true}} />
        <NumberInput @id="locked" @label="D" @value={{5}} />
      </template>,
    );

    for (const id of ['own', 'value', 'empty']) {
      const input = find(`#${id}`) as HTMLInputElement;

      await focus(input);
      input.select();
      await insertText('-');
      assert.true(input.validity.badInput, 'the minus sign is there');
      await insertText('5');
      assert.dom(input).hasValue('-5');

      input.select();
      await insertText('-');
      await blur(input);
      assert.false(input.validity.badInput, 'the minus sign is gone');
      assert.dom(input).hasValue('-5');
    }

    assert.verifySteps(['-5']);

    // Nothing takes this one's changes, so only text that isn't a number stays.
    await focus('#locked');
    (find('#locked') as HTMLInputElement).select();
    await insertText('-');
    await insertText('6');
    assert.dom('#locked').hasValue('5');
    await insertText('-');
    await blur('#locked');
    assert.dom('#locked').hasValue('5');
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

  module('type="text"', () => {
    test('renders a text input with inputmode, formatted with the locale', async function (assert) {
      await render(
        <template>
          <NumberInput
            @label="Amount"
            @type="text"
            @locale="de-DE"
            @defaultValue={{1234.5}}
          />
        </template>,
      );

      assert
        .dom('input')
        .hasAttribute('type', 'text')
        .doesNotHaveAttribute('pattern', "its own format wouldn't match it")
        .hasAttribute('inputmode', 'decimal')
        .hasValue('1.234,5');
    });

    test('starts empty without a default, and formats en-US by default', async function (assert) {
      await render(
        <template>
          <NumberInput @label="A" @type="text" />
          <NumberInput @label="B" @type="text" @defaultValue={{1234.5}} />
        </template>,
      );

      assert.dom('input').hasValue('');
      assert.dom(findAll('input')[1]).hasValue('1,234.5');
    });

    test("the locale defaults to the app's, and @locale wins", async function (assert) {
      this.owner
        .lookup('service:carbon.i18n')
        .configure({ locale: () => 'de-DE' });

      await render(
        <template>
          <NumberInput @label="A" @type="text" @defaultValue={{1234.5}} />
          <NumberInput
            @label="B"
            @type="text"
            @locale="en-US"
            @defaultValue={{1234.5}}
          />
        </template>,
      );

      assert.dom(findAll('input')[0]).hasValue('1.234,5');
      assert.dom(findAll('input')[1]).hasValue('1,234.5');
    });

    test('parses what is typed and formats it on blur, calling @onChange then and not before', async function (assert) {
      const changes: NumberInputChange[] = [];
      const onChange = (_event: Event, state: NumberInputChange) =>
        changes.push(state);

      await render(
        <template>
          <NumberInput
            @label="A"
            @type="text"
            @locale="de-DE"
            @defaultValue={{15.01}}
            @onChange={{onChange}}
          />
        </template>,
      );

      await fillIn('input', '1234,5');
      assert.dom('input').hasValue('1234,5');
      assert.deepEqual(changes, []);

      await blur('input');
      assert.dom('input').hasValue('1.234,5');
      assert.deepEqual(changes, [{ value: 1234.5, direction: 'up' }]);
    });

    test('formats its number again when @locale or @formatOptions change', async function (assert) {
      const locale = tracked('en-US');
      const currency = tracked<string | undefined>(undefined);
      const amount = tracked<number | string>(1234.5);
      const options = () =>
        currency.value
          ? { style: 'currency' as const, currency: currency.value }
          : undefined;

      const change = (_event: Event, { value }: NumberInputChange) => {
        assert.step(`${value}`);
        amount.value = value;
      };

      await render(
        <template>
          <NumberInput
            @id="value"
            @label="A"
            @type="text"
            @locale={{locale.value}}
            @formatOptions={{(options)}}
            @value={{amount.value}}
            @onChange={{change}}
          />
          <NumberInput
            @id="own"
            @label="B"
            @type="text"
            @locale={{locale.value}}
            @formatOptions={{(options)}}
            @defaultValue={{1234.5}}
          />
        </template>,
      );

      const visit = async () => {
        for (const id of ['value', 'own']) {
          await focus(`#${id}`);
          await blur(`#${id}`);
        }
      };

      await visit();
      assert.dom('#value').hasValue('1,234.5');

      locale.value = 'de-DE';
      await settled();
      assert.dom('#value').hasValue('1.234,5');
      assert.dom('#own').hasValue('1.234,5');
      await visit();

      locale.value = 'en-US';
      currency.value = 'EUR';
      await settled();
      assert.dom('#value').hasValue('€1,234.50');
      assert.dom('#own').hasValue('€1,234.50');
      await visit();
      assert.dom('#value').hasValue('€1,234.50');

      // Every blur calls it, always with the same number.
      assert.verifySteps(['1234.5', '1234.5', '1234.5']);
    });

    test('text that holds no number stays when the format changes', async function (assert) {
      const locale = tracked('en-US');

      await render(
        <template>
          <NumberInput @label="A" @type="text" @locale={{locale.value}} />
        </template>,
      );
      await fillIn('input', 'abc');
      locale.value = 'de-DE';
      await settled();

      assert.dom('input').hasValue('abc');
    });

    test('the text it formats is valid in a form', async function (assert) {
      await render(
        <template>
          <form>
            <NumberInput @label="A" @type="text" @defaultValue={{1000}} />
          </form>
        </template>,
      );

      assert.dom('input').hasValue('1,000');
      assert.true((find('form') as HTMLFormElement).checkValidity());
    });

    test('formatOptions round what the field holds, and @onChange and @onBlur get the rounded number', async function (assert) {
      const calls: unknown[] = [];
      const onChange = (_event: Event, state: NumberInputChange) =>
        calls.push(['change', state]);
      const onBlur = (_event: FocusEvent, value?: number | string) =>
        calls.push(['blur', value]);
      const formatOptions = { maximumFractionDigits: 0 };

      await render(
        <template>
          <NumberInput
            @label="A"
            @type="text"
            @defaultValue={{2}}
            @formatOptions={{formatOptions}}
            @onChange={{onChange}}
            @onBlur={{onBlur}}
          />
        </template>,
      );

      await fillIn('input', '2.7');
      await blur('input');

      assert.dom('input').hasValue('3');
      assert.deepEqual(calls, [
        ['change', { value: 3, direction: 'up' }],
        ['blur', 3],
      ]);
    });

    test('formatOptions format and step a percentage', async function (assert) {
      const formatOptions = { style: 'percent' } as const;

      await render(
        <template>
          <NumberInput
            @label="A"
            @type="text"
            @defaultValue={{0.15}}
            @step={{0.05}}
            @formatOptions={{formatOptions}}
          />
        </template>,
      );

      assert.dom('input').hasValue('15%');
      await click('.up-icon');
      assert.dom('input').hasValue('20%');
    });

    test('@onBlur gets the parsed number, NaN when empty, and the number when type="number"', async function (assert) {
      const values: unknown[] = [];
      const onBlur = (_event: FocusEvent, value?: number | string) =>
        values.push(value);

      await render(
        <template>
          <NumberInput
            @label="Text"
            @type="text"
            @allowEmpty={{true}}
            @onBlur={{onBlur}}
          />
          <NumberInput @label="Number" @defaultValue={{7}} @onBlur={{onBlur}} />
        </template>,
      );

      await focus(findAll('input')[0]!);
      await blur(findAll('input')[0]);
      await fillIn(findAll('input')[0]!, '75');
      await blur(findAll('input')[0]);
      await focus(findAll('input')[1]!);
      await blur(findAll('input')[1]);

      assert.deepEqual(values, [NaN, 75, 7]);
    });

    test("ArrowUp and ArrowDown step, a caller's keydown still runs, and read-only or disabled do not step", async function (assert) {
      const changes: NumberInputChange[] = [];
      const onChange = (_event: Event, state: NumberInputChange) =>
        changes.push(state);
      let keydowns = 0;
      const onKeyDown = () => keydowns++;

      await render(
        <template>
          <NumberInput
            @label="A"
            @type="text"
            @defaultValue={{10}}
            @onChange={{onChange}}
            {{on "keydown" onKeyDown}}
          />
          <NumberInput
            @label="B"
            @type="text"
            @defaultValue={{10}}
            @readOnly={{true}}
          />
        </template>,
      );

      await triggerKeyEvent(findAll('input')[0]!, 'keydown', 'ArrowUp');
      assert.dom(findAll('input')[0]).hasValue('11');
      await triggerKeyEvent(findAll('input')[0]!, 'keydown', 'ArrowDown');
      assert.dom(findAll('input')[0]).hasValue('10');
      assert.deepEqual(changes, [
        { value: 11, direction: 'up' },
        { value: 10, direction: 'down' },
      ]);
      assert.strictEqual(keydowns, 2);

      await triggerKeyEvent(findAll('input')[1]!, 'keydown', 'ArrowUp');
      assert.dom(findAll('input')[1]).hasValue('10');
    });

    test('the steppers step the formatted number by @step, and call @onChange with the unrounded one', async function (assert) {
      const changes: NumberInputChange[] = [];
      const onChange = (_event: Event, state: NumberInputChange) =>
        changes.push(state);

      await render(
        <template>
          <NumberInput
            @label="A"
            @type="text"
            @locale="de-DE"
            @defaultValue={{1000}}
            @step={{1000}}
            @max={{10000}}
            @onChange={{onChange}}
          />
        </template>,
      );

      assert.dom('input').hasValue('1.000');
      await click('.up-icon');
      assert.dom('input').hasValue('2.000');
      await click('.down-icon');
      await click('.down-icon');
      assert.dom('input').hasValue('0');
      assert.deepEqual(changes, [
        { value: 2000, direction: 'up' },
        { value: 1000, direction: 'down' },
        { value: 0, direction: 'down' },
      ]);
    });

    test('a step avoids floating-point errors and stays within @min and @max', async function (assert) {
      await render(
        <template>
          <NumberInput
            @label="A"
            @type="text"
            @defaultValue={{0.1}}
            @step={{0.2}}
            @max={{0.5}}
          />
        </template>,
      );

      await click('.up-icon');
      assert.dom('input').hasValue('0.3');
      await click('.up-icon');
      await click('.up-icon');
      assert.dom('input').hasValue('0.5');
    });

    test('steps an empty field from 1 (clamped to @min), @min, or @stepStartValue, as Carbon React does', async function (assert) {
      await render(
        <template>
          <NumberInput @label="A" @type="text" />
          <NumberInput @label="B" @type="text" @min={{5}} @max={{9}} />
          <NumberInput @label="C" @type="text" @min={{5}} />
          <NumberInput @label="D" @type="text" @stepStartValue={{20}} />
        </template>,
      );

      const inputs = findAll('input');

      for (const input of inputs) {
        await focus(input);
      }

      await click(findAll('button.up-icon')[0]!);
      await click(findAll('button.up-icon')[1]!);
      await click(findAll('button.up-icon')[2]!);
      await click(findAll('button.up-icon')[3]!);

      assert.deepEqual(
        inputs.map((input) => input.value),
        ['1', '5', '5', '20'],
      );
    });

    test('a step is the same in an uncontrolled and a controlled field', async function (assert) {
      const state = trackedObject<{ value: number | string }>({ value: NaN });

      const onChange = (_event: Event, change: NumberInputChange) => {
        state.value = change.value;
      };

      await render(
        <template>
          <NumberInput
            @label="A"
            @type="text"
            @min={{10}}
            @max={{100}}
            @value={{state.value}}
            @onChange={{onChange}}
          />
        </template>,
      );

      await click('.up-icon');
      assert.dom('input').hasValue('10');
      await click('.up-icon');
      assert.dom('input').hasValue('11');
      assert.strictEqual(state.value, 11);
    });

    test('a controlled @value that changes formats the field again, and NaN or an empty string empties it', async function (assert) {
      const state = trackedObject<{ value: number | string }>({ value: NaN });

      await render(
        <template>
          <NumberInput
            @label="A"
            @type="text"
            @locale="de-DE"
            @value={{state.value}}
          />
        </template>,
      );

      assert.dom('input').hasValue('');

      state.value = 1234.5;
      await settled();
      assert.dom('input').hasValue('1.234,5');

      await fillIn('input', '9');
      assert.dom('input').hasValue('9');

      state.value = '2.000,25';
      await settled();
      assert.dom('input').hasValue('2.000,25');

      state.value = '';
      await settled();
      assert.dom('input').hasValue('');
    });

    test('a controlled field takes what the consumer sets on @onChange, and a consumer that ignores it keeps its @value', async function (assert) {
      const state = trackedObject<{ value: number }>({ value: 5 });
      const seen: number[] = [];

      const onChange = (_event: Event, change: NumberInputChange) => {
        seen.push(change.value as number);
      };

      await render(
        <template>
          <NumberInput
            @label="A"
            @type="text"
            @value={{state.value}}
            @onChange={{onChange}}
          />
        </template>,
      );

      await fillIn('input', '1234.5678');
      await blur('input');

      assert.deepEqual(seen, [1234.568]);
      assert.dom('input').hasValue('1,234.568');
      assert.strictEqual(state.value, 5);
    });

    test('a controlled field formats @value again when it comes back to the number a step or typing started from', async function (assert) {
      const state = trackedObject<{ value: number }>({ value: 50 });

      const onChange = (_event: Event, change: NumberInputChange) => {
        state.value = change.value as number;
      };

      await render(
        <template>
          <NumberInput
            @label="A"
            @type="text"
            @value={{state.value}}
            @onChange={{onChange}}
          />
        </template>,
      );

      await click('.up-icon');
      assert.dom('input').hasValue('51');

      state.value = 50;
      await settled();
      assert.dom('input').hasValue('50');

      await fillIn('input', '9');
      state.value = 7;
      await settled();
      assert.dom('input').hasValue('7');

      state.value = 50;
      await settled();
      assert.dom('input').hasValue('50');
    });

    test('a controlled field shows the number the consumer sets on blur, not the text it was given', async function (assert) {
      const state = trackedObject<{ value: number }>({ value: 5 });

      const onChange = (_event: Event, change: NumberInputChange) => {
        state.value = Math.min(change.value as number, 100);
      };

      await render(
        <template>
          <NumberInput
            @label="A"
            @type="text"
            @value={{state.value}}
            @onChange={{onChange}}
          />
        </template>,
      );

      await fillIn('input', '500');
      await blur('input');

      assert.strictEqual(state.value, 100);
      assert.dom('input').hasValue('100');
    });

    test('@onBlur gets the parsed number in a controlled field', async function (assert) {
      const values: unknown[] = [];
      const onBlur = (_event: FocusEvent, value?: number | string) =>
        values.push(value);

      await render(
        <template>
          <NumberInput
            @label="A"
            @type="text"
            @value={{20.4}}
            @onBlur={{onBlur}}
          />
        </template>,
      );

      await focus('input');
      await blur('input');

      assert.dom('input').hasValue('20.4');
      assert.deepEqual(values, [20.4]);
    });

    test('a value outside @min and @max is invalid, and an empty one is not without @validate', async function (assert) {
      await render(
        <template>
          <NumberInput
            @label="A"
            @type="text"
            @defaultValue={{5}}
            @min={{10}}
            @invalidText="Not valid"
          />
          <NumberInput
            @label="B"
            @type="text"
            @min={{10}}
            @invalidText="Not valid"
          />
        </template>,
      );

      assert.dom(findAll('input')[0]).hasAttribute('data-invalid', 'true');
      assert.dom(findAll('input')[1]).doesNotHaveAttribute('data-invalid');

      await fillIn(findAll('input')[0]!, '12');
      assert.dom(findAll('input')[0]).doesNotHaveAttribute('data-invalid');
    });

    test('@validate checks the text with the locale, and false is invalid whatever the number is', async function (assert) {
      const calls: unknown[][] = [];

      const validate = (value: string, locale: string) => {
        calls.push([value, locale]);

        return value === '13' ? false : undefined;
      };

      await render(
        <template>
          <NumberInput
            @label="A"
            @type="text"
            @locale="de-DE"
            @allowEmpty={{true}}
            @validate={{validate}}
            @invalidText="Not valid"
          />
        </template>,
      );

      assert.dom('input').doesNotHaveAttribute('data-invalid');

      await fillIn('input', '12');
      assert.dom('input').doesNotHaveAttribute('data-invalid');

      await fillIn('input', '13');
      assert.dom('input').hasAttribute('data-invalid', 'true');
      assert.dom('.cds--form-requirement').hasText('Not valid');
      assert.deepEqual(calls.at(-1), ['13', 'de-DE']);
    });

    test('with @validate an empty field is invalid unless @allowEmpty, as Carbon React', async function (assert) {
      const validate = () => true;

      await render(
        <template>
          <NumberInput @label="A" @type="text" @validate={{validate}} />
          <NumberInput
            @label="B"
            @type="text"
            @allowEmpty={{true}}
            @validate={{validate}}
          />
        </template>,
      );

      assert.dom(findAll('input')[0]).hasAttribute('data-invalid', 'true');
      assert.dom(findAll('input')[1]).doesNotHaveAttribute('data-invalid');
    });

    test('validateNumberSeparators flags a group separator in the wrong place, and the text stays as typed on blur', async function (assert) {
      const changes: NumberInputChange[] = [];
      const onChange = (_event: Event, state: NumberInputChange) =>
        changes.push(state);

      await render(
        <template>
          <NumberInput
            @label="A"
            @type="text"
            @locale="de-DE"
            @allowEmpty={{true}}
            @validate={{validateNumberSeparators}}
            @invalidText="Not valid"
            @onChange={{onChange}}
          />
        </template>,
      );

      await fillIn('input', '1.1');
      await blur('input');

      assert.dom('input').hasValue('1.1').hasAttribute('data-invalid', 'true');
      assert.dom('.cds--form-requirement').hasText('Not valid');
      assert.deepEqual(changes, []);

      await fillIn('input', '1.234,5');
      await blur('input');

      assert
        .dom('input')
        .hasValue('1.234,5')
        .doesNotHaveAttribute('data-invalid');
      assert.deepEqual(changes, [{ value: 1234.5, direction: 'up' }]);
    });

    test("validateNumberSeparators takes the Arabic decimal separator, which Carbon React's rejects", function (assert) {
      assert.true(validateNumberSeparators('١٢٣٫٤', 'ar-EG-u-nu-arab'));
      assert.true(validateNumberSeparators('١٬٢٣٤٫٥', 'ar-EG-u-nu-arab'));
      assert.false(validateNumberSeparators('١٢٬٣٤٫٥', 'ar-EG-u-nu-arab'));
    });

    test("validateNumberSeparators and parseNumberWithLocale take what Intl formats, where Carbon React's reject some of it", function (assert) {
      const locales = [
        'fa-IR', // Persian digits
        'hi', // Indian grouping without an IN region
        'ur-IN', // an IN region without Indian grouping
        'en-u-nu-mymr', // Myanmar digits
        'en-u-nu-tibt', // Tibetan digits
        'en-u-nu-adlm', // Adlam digits, outside the BMP
      ];

      for (const locale of locales) {
        for (const number of [1234.5, -1234567.89]) {
          const text = new Intl.NumberFormat(locale).format(number);

          assert.true(
            validateNumberSeparators(text, locale),
            `${locale}: ${text} is valid`,
          );
          assert.strictEqual(
            parseNumberWithLocale(text, locale),
            number,
            `${locale}: ${text} parses`,
          );
        }
      }

      assert.strictEqual(parseNumberWithLocale('۱٬۲۳۴٫۵', 'fa-IR'), 1234.5);
      assert.false(validateNumberSeparators('۱۲٬۳۴٫۵', 'fa-IR'));
      assert.true(validateNumberSeparators('12,34,567', 'hi'));
      assert.false(validateNumberSeparators('1,234,567', 'hi'));
    });

    test('validateNumberSeparators and parseNumberWithLocale, as Carbon React', function (assert) {
      assert.true(validateNumberSeparators('', 'en-US'));
      assert.true(validateNumberSeparators('1,234.56', 'en-US'));
      assert.true(validateNumberSeparators('-1.5e3', 'en-US'));
      assert.false(validateNumberSeparators('1,23', 'en-US'));
      assert.true(validateNumberSeparators('1.234,5', 'de-DE'));
      assert.false(validateNumberSeparators('1.23', 'de-DE'));
      assert.false(validateNumberSeparators('12.34,5', 'de-DE'));
      assert.true(validateNumberSeparators('12,34,567', 'en-IN'));
      assert.false(validateNumberSeparators('12,34,567', 'en-US'));
      assert.true(validateNumberSeparators('١٢٣', 'ar-EG'));

      assert.true(Number.isNaN(parseNumberWithLocale('', 'en-US')));
      assert.strictEqual(parseNumberWithLocale('1.234,5', 'de-DE'), 1234.5);
      assert.strictEqual(parseNumberWithLocale('١٢٣', 'en-US'), 123);
    });
  });
});
