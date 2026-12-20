import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, findAll, render, waitUntil } from '@ember/test-helpers';
import DatePicker from '#src/components/date-picker.gts';
import FluidDatePicker from '#src/components/fluid-date-picker.gts';
import FluidDatePickerInput from '#src/components/fluid-date-picker-input.gts';
import FluidDatePickerSkeleton from '#src/components/fluid-date-picker-skeleton.gts';
import { setupCarbon } from '#src/test-support.ts';

import type { RenderingTestContext } from '@ember/test-helpers';

module('Integration | Component | FluidDatePicker', (hooks) => {
  setupRenderingTest(hooks);
  setupCarbon(hooks);

  test('renders a picker in the fluid style, with fixed dates', async function (assert) {
    const value = new Date(2026, 0, 15);

    await render(
      <template>
        <FluidDatePicker
          @datePickerType="single"
          @value={{value}}
          @dateFormat="m/d/Y"
          class="my-picker"
          data-test-picker
          as |Input|
        >
          <Input @labelText="Date" placeholder="mm/dd/yyyy" />
        </FluidDatePicker>
      </template>,
    );

    assert
      .dom('[data-test-picker]')
      .hasClass('cds--form-item')
      .hasClass('cds--date-picker--fluid')
      .hasClass('my-picker')
      .doesNotHaveClass('cds--date-picker--fluid--invalid')
      .doesNotHaveClass('cds--date-picker--fluid--readonly')
      .doesNotHaveClass('cds--date-picker--fluid--warn');
    assert.dom('.cds--date-picker').hasClass('cds--date-picker--single');
    assert.dom('input').hasValue('01/15/2026');
    assert.dom('label').hasText('Date');
  });

  test('@locale reaches the calendar', async function (assert) {
    const value = new Date(2026, 0, 15);

    await render(
      <template>
        <FluidDatePicker
          @datePickerType="single"
          @locale="fr"
          @value={{value}}
          as |Input|
        >
          <Input @labelText="Date" />
        </FluidDatePicker>
      </template>,
    );
    await click('input');
    await waitUntil(() => document.querySelector('.flatpickr-calendar.open'));

    assert.dom('.flatpickr-current-month .cur-month').hasText('janvier');
  });

  test('a simple picker shows the calendar icon, as Carbon React does fluid', async function (assert) {
    await render(
      <template>
        <FluidDatePicker @datePickerType="simple" as |Input|>
          <Input @labelText="Date" />
        </FluidDatePicker>
        <DatePicker @datePickerType="simple" as |Input|>
          <Input @labelText="Plain" />
        </DatePicker>
      </template>,
    );

    assert.dom('.cds--date-picker--fluid svg.cds--date-picker__icon').exists();
    assert
      .dom('.cds--form-item:not(.cds--date-picker--fluid) svg')
      .doesNotExist();
  });

  test('defaults to a simple picker', async function (assert) {
    await render(
      <template>
        <FluidDatePicker as |Input|>
          <Input @labelText="Date" />
        </FluidDatePicker>
      </template>,
    );

    assert.dom('.cds--date-picker').hasClass('cds--date-picker--simple');
    assert.dom('.flatpickr-calendar').doesNotExist();
  });

  test('invalid puts the text inside the field, below the label and input', async function (assert) {
    await render(
      <template>
        <FluidDatePicker
          @datePickerType="single"
          @invalid={{true}}
          @invalidText="Pick a date"
          data-test-picker
          as |Input|
        >
          <Input @labelText="Date" />
        </FluidDatePicker>
      </template>,
    );

    assert
      .dom('[data-test-picker]')
      .hasClass('cds--date-picker--fluid--invalid');
    assert
      .dom('.cds--date-picker-container')
      .hasClass('cds--date-picker--fluid--invalid');
    assert.dom('input').hasAttribute('aria-invalid', 'true');
    assert
      .dom('.cds--date-picker-container > .cds--form-requirement')
      .hasText('Pick a date');
    assert
      .dom('svg.cds--date-picker__icon--invalid')
      .exists('the invalid icon replaces the calendar');
    assert.dom('hr').doesNotExist('no divider without the v12 flag');
  });

  test('warn puts the text inside the field', async function (assert) {
    await render(
      <template>
        <FluidDatePicker
          @datePickerType="single"
          @warn={{true}}
          @warnText="Check the date"
          data-test-picker
          as |Input|
        >
          <Input @labelText="Date" />
        </FluidDatePicker>
      </template>,
    );

    assert.dom('[data-test-picker]').hasClass('cds--date-picker--fluid--warn');
    assert
      .dom('.cds--date-picker-container')
      .hasClass('cds--date-picker--fluid--warn');
    assert
      .dom('.cds--date-picker-container > .cds--form-requirement')
      .hasText('Check the date');
    assert.dom('svg.cds--date-picker__icon--warn').exists();
  });

  test('a divider sits above the text with the v12 flag', async function (this: RenderingTestContext, assert) {
    this.owner
      .lookup('service:carbon.feature-flags')
      .enable('enable-v12-release');
    await render(
      <template>
        <FluidDatePicker
          @datePickerType="single"
          @invalid={{true}}
          @invalidText="Pick a date"
          as |Input|
        >
          <Input @labelText="Date" />
        </FluidDatePicker>
        <FluidDatePicker @datePickerType="single" as |Input|>
          <Input @labelText="Valid" />
        </FluidDatePicker>
      </template>,
    );

    assert
      .dom('.cds--date-picker-container > hr.cds--date-picker__divider')
      .exists({ count: 1 });
    assert
      .dom('hr.cds--date-picker__divider + .cds--form-requirement')
      .hasText('Pick a date');
  });

  test('read-only adds the fluid read-only class and passes down', async function (assert) {
    await render(
      <template>
        <FluidDatePicker
          @datePickerType="single"
          @readOnly={{true}}
          data-test-picker
          as |Input|
        >
          <Input @labelText="Date" />
        </FluidDatePicker>
      </template>,
    );

    assert
      .dom('[data-test-picker]')
      .hasClass('cds--date-picker--fluid--readonly');
    assert.dom('input').hasAttribute('readonly');
    assert.dom('label').hasClass('cds--label--readonly');
  });

  test("the picker's invalid, warn and read-only win over the input's, as Carbon React's", async function (assert) {
    await render(
      <template>
        <FluidDatePicker
          @datePickerType="single"
          @invalid={{true}}
          @invalidText="Invalid date"
          as |Input|
        >
          <Input @id="date" @labelText="Date" @invalid={{false}} />
        </FluidDatePicker>
      </template>,
    );

    assert.dom('#date').hasAttribute('aria-invalid', 'true');
    assert.dom('.cds--form-requirement').hasText('Invalid date');

    await render(
      <template>
        <FluidDatePicker @datePickerType="single" @warn={{true}} as |Input|>
          <Input
            @id="date"
            @labelText="Date"
            @invalid={{true}}
            @invalidText="Invalid date"
            @warnText="Check the date"
          />
        </FluidDatePicker>
      </template>,
    );

    assert
      .dom('#date')
      .hasAttribute(
        'aria-invalid',
        'true',
        "the input's invalid wins over warn",
      );
    assert.dom('.cds--form-requirement').hasText('Invalid date');
  });

  test('read-only or disabled clears invalid and warn, as Carbon React does', async function (assert) {
    await render(
      <template>
        <FluidDatePicker
          @datePickerType="single"
          @readOnly={{true}}
          @invalid={{true}}
          @invalidText="Invalid date"
          as |Input|
        >
          <Input @id="read-only" @labelText="Date" />
        </FluidDatePicker>
        <DatePicker @datePickerType="single" as |Input|>
          <Input
            @id="disabled"
            @labelText="Date"
            @disabled={{true}}
            @warn={{true}}
            @warnText="Check the date"
          />
        </DatePicker>
      </template>,
    );

    assert.dom('#read-only').doesNotHaveAttribute('aria-invalid');
    assert.dom('#disabled').doesNotHaveClass('cds--date-picker__input--warn');
    assert.dom('.cds--form-requirement').doesNotExist();
    assert
      .dom('.cds--date-picker--fluid--invalid')
      .exists(
        { count: 1 },
        "the picker keeps its own class, as Carbon React's does",
      );
  });

  test('a range picker yields two fluid inputs', async function (assert) {
    const value = [new Date(2026, 0, 5), new Date(2026, 0, 9)];

    await render(
      <template>
        <FluidDatePicker @datePickerType="range" @value={{value}} as |Input|>
          <Input @labelText="Start" />
          <Input @labelText="End" />
        </FluidDatePicker>
      </template>,
    );

    assert.dom('.cds--date-picker--range').exists();
    const [start, end] = findAll('input.cds--date-picker__input');

    assert.dom(start).hasValue('01/05/2026');
    assert.dom(end).hasValue('01/09/2026');
    assert.dom('input.cds--date-picker__input').exists({ count: 2 });
    assert.dom('svg.cds--date-picker__icon').exists({ count: 2 });
  });

  test('the calendar takes the fluid class', async function (assert) {
    await render(
      <template>
        <FluidDatePicker @datePickerType="single" as |Input|>
          <Input @labelText="Date" />
        </FluidDatePicker>
      </template>,
    );
    await click('input');
    await waitUntil(() =>
      document.querySelector('.flatpickr-calendar')?.classList.contains('open'),
    );

    assert
      .dom('.flatpickr-calendar')
      .hasClass('cds--date-picker__calendar')
      .hasClass('cds--date-picker__calendar--fluid');
  });

  test('a plain picker keeps the calendar and fields as they were', async function (assert) {
    await render(
      <template>
        <DatePicker @datePickerType="single" as |Input|>
          <Input @labelText="Date" @invalid={{true}} @invalidText="No" />
        </DatePicker>
      </template>,
    );
    await click('input');
    await waitUntil(() =>
      document.querySelector('.flatpickr-calendar')?.classList.contains('open'),
    );

    assert
      .dom('.flatpickr-calendar')
      .doesNotHaveClass('cds--date-picker__calendar--fluid');
    assert
      .dom('.cds--date-picker-container')
      .doesNotHaveClass('cds--date-picker--fluid--invalid');
    assert.dom('hr').doesNotExist();
  });
});

module('Integration | Component | FluidDatePickerInput', (hooks) => {
  setupRenderingTest(hooks);

  test('takes the DatePickerInput args and a decorator block', async function (assert) {
    const log: string[] = [];
    const onChange = (event: Event) =>
      log.push((event.target as HTMLInputElement).value);

    await render(
      <template>
        <FluidDatePickerInput
          @id="start"
          @labelText="Start"
          placeholder="mm/dd/yyyy"
          @helperText="Helper"
          @size="lg"
          @disabled={{true}}
          {{on "change" onChange}}
          data-test-input
        >
          <:decorator as |AILabel|><AILabel @aiText="AI" /></:decorator>
        </FluidDatePickerInput>
      </template>,
    );

    assert
      .dom('[data-test-input]')
      .hasAttribute('id', 'start')
      .hasAttribute('placeholder', 'mm/dd/yyyy')
      .hasClass('cds--date-picker__input--lg')
      .isDisabled();
    assert.dom('label').hasText('Start').hasAttribute('for', 'start');
    assert.dom('.cds--form__helper-text').hasText('Helper');
    assert.dom('.cds--date-picker-input__wrapper--decorator').exists();
    assert.deepEqual(log, []);
  });

  test('shows the calendar icon and the fluid classes on its own', async function (assert) {
    await render(
      <template>
        <FluidDatePickerInput
          @labelText="Date"
          @invalid={{true}}
          @invalidText="Nope"
        />
      </template>,
    );

    assert
      .dom('.cds--date-picker-container')
      .hasClass('cds--date-picker--fluid--invalid');
    assert.dom('.cds--form-requirement').hasText('Nope');
  });
});

module('Integration | Component | FluidDatePickerSkeleton', (hooks) => {
  setupRenderingTest(hooks);

  test('is a single picker by default, with the calendar icon', async function (assert) {
    await render(
      <template><FluidDatePickerSkeleton class="extra" /></template>,
    );

    assert
      .dom('.cds--form-item')
      .hasClass('cds--date-picker--fluid__skeleton')
      .hasClass('extra')
      .doesNotHaveClass('cds--date-picker--fluid__skeleton--range');
    assert
      .dom('.cds--date-picker--fluid__skeleton--container')
      .exists({ count: 1 });
    assert.dom('svg.cds--date-picker__icon').exists({ count: 1 });
  });

  test('a simple one has no icon, a range one has two fields', async function (assert) {
    await render(
      <template>
        <FluidDatePickerSkeleton @datePickerType="simple" />
        <FluidDatePickerSkeleton @datePickerType="range" />
      </template>,
    );

    assert
      .dom(
        '.cds--date-picker--fluid__skeleton:not(.cds--date-picker--fluid__skeleton--range) svg',
      )
      .doesNotExist();
    assert
      .dom(
        '.cds--date-picker--fluid__skeleton--range .cds--date-picker--fluid__skeleton--container',
      )
      .exists({ count: 2 });
    assert
      .dom('.cds--date-picker--fluid__skeleton--range svg')
      .exists({ count: 2 });
  });
});
