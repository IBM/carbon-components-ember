import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { blur, click, fillIn, find, focus, render } from '@ember/test-helpers';
import FluidNumberInput from '#src/components/fluid-number-input.gts';
import FluidNumberInputSkeleton from '#src/components/fluid-number-input-skeleton.gts';

import type { NumberInputChange } from '#src/components/number-input.gts';

module('Integration | Component | FluidNumberInput', (hooks) => {
  setupRenderingTest(hooks);

  test('renders a number input in the fluid style, as Carbon React does', async function (assert) {
    await render(
      <template>
        <FluidNumberInput
          @id="count"
          @label="Count"
          @className="my-count"
          @invalid={{true}}
          @invalidText="Too many"
          @disabled={{false}}
        />
      </template>,
    );

    assert
      .dom('.cds--form-item')
      .hasClass('cds--number-input--fluid')
      .hasClass('my-count')
      .hasClass('cds--number-input--fluid--invalid')
      .doesNotHaveClass('cds--number-input--fluid--disabled');
    assert
      .dom('#count-error-msg')
      .hasText('Too many')
      .matchesSelector('hr.cds--number-input__divider + *');
  });

  test('marks itself disabled', async function (assert) {
    await render(
      <template>
        <FluidNumberInput @label="Count" @disabled={{true}} />
      </template>,
    );

    assert
      .dom('.cds--form-item')
      .hasClass('cds--number-input--fluid--disabled');
    assert.dom('input').isDisabled();
  });

  test('marks the field focused while its input is, not its steppers', async function (assert) {
    await render(<template><FluidNumberInput @label="Count" /></template>);

    await focus('input');
    assert.dom('.cds--form-item').hasClass('cds--number-input--fluid--focus');
    await focus('button.up-icon');
    assert
      .dom('.cds--form-item')
      .doesNotHaveClass('cds--number-input--fluid--focus');
    await blur('button.up-icon');
    assert
      .dom('.cds--form-item')
      .doesNotHaveClass('cds--number-input--fluid--focus');
  });

  test('reports a stepper change with its value', async function (assert) {
    const changes: NumberInputChange[] = [];
    const onChange = (_event: Event, state: NumberInputChange) =>
      void changes.push(state);

    await render(
      <template>
        <FluidNumberInput
          @label="Count"
          @defaultValue={{1}}
          @onChange={{onChange}}
        />
      </template>,
    );

    await click('button.up-icon');
    assert.deepEqual(changes, [{ value: 2, direction: 'up' }]);
  });

  test('the skeleton renders a fluid field placeholder', async function (assert) {
    await render(
      <template><FluidNumberInputSkeleton class="extra" /></template>,
    );

    assert
      .dom('.cds--form-item')
      .hasClass('cds--text-input--fluid__skeleton')
      .hasClass('extra');
    assert.dom('.cds--skeleton.cds--text-input').exists();
  });

  test('passes @disableWheel on, and renders pattern and inputmode', async function (assert) {
    await render(
      <template>
        <FluidNumberInput @label="Count" @disableWheel={{true}} />
      </template>,
    );

    assert
      .dom('input')
      .hasAttribute('pattern', '[0-9]*')
      .hasAttribute('inputmode', 'decimal');

    await focus('input');

    const event = new WheelEvent('wheel', { cancelable: true, bubbles: true });

    find('input')!.dispatchEvent(event);

    assert.true(event.defaultPrevented);
  });

  test('passes @type="text", @locale, @formatOptions and @validate on', async function (assert) {
    const formatOptions = { style: 'percent' } as const;
    const validate = (value: string) => value !== '13%' && undefined;
    const changes: NumberInputChange[] = [];
    const onChange = (_event: Event, state: NumberInputChange) =>
      changes.push(state);

    await render(
      <template>
        <FluidNumberInput
          @label="Share"
          @type="text"
          @locale="de-DE"
          @defaultValue={{0.15}}
          @step={{0.05}}
          @formatOptions={{formatOptions}}
          @validate={{validate}}
          @invalidText="Not valid"
          @onChange={{onChange}}
        />
      </template>,
    );

    assert.dom('input').hasAttribute('type', 'text').hasValue('15\u00a0%');

    await click('.up-icon');
    assert.dom('input').hasValue('20\u00a0%');
    assert.deepEqual(changes, [{ value: 0.2, direction: 'up' }]);

    await fillIn('input', '13%');
    assert.dom('input').hasAttribute('data-invalid', 'true');
    assert.dom('.cds--form-item').hasClass('cds--number-input--fluid--invalid');
  });
});
