import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  fillIn,
  find,
  click,
  select,
  settled,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import TimePicker from '#src/components/time-picker.gts';
import TimePickerSelect from '#src/components/time-picker/time-picker-select.gts';

module('Integration | Component | TimePicker', (hooks) => {
  setupRenderingTest(hooks);

  test('should render a labelled input', async function (assert) {
    await render(
      <template><TimePicker @labelText="Select a time" /></template>,
    );

    assert.dom('.cds--form-item').exists();
    assert.dom('.cds--time-picker').exists();
    assert.dom('input.cds--time-picker__input-field').exists();
    assert.dom('label.cds--label').hasText('Select a time');
  });

  test('should default the placeholder to hh:mm', async function (assert) {
    await render(<template><TimePicker /></template>);

    assert
      .dom('input.cds--time-picker__input-field')
      .hasAttribute('placeholder', 'hh:mm')
      .hasAttribute('type', 'text')
      .hasAttribute('maxlength', '5')
      .hasAttribute('pattern', '(1[012]|[1-9]):[0-5][0-9](\\s)?');
  });

  test('takes type, pattern, maxlength and placeholder attributes over its defaults', async function (assert) {
    await render(
      <template>
        <TimePicker
          type="tel"
          pattern="[0-9:]+"
          maxlength="8"
          placeholder="HH:MM"
        />
      </template>,
    );

    assert
      .dom('input.cds--time-picker__input-field')
      .hasAttribute('type', 'tel')
      .hasAttribute('pattern', '[0-9:]+')
      .hasAttribute('maxlength', '8')
      .hasAttribute('placeholder', 'HH:MM');
  });

  test('should hide the label visually when hideLabel is set', async function (assert) {
    await render(
      <template>
        <TimePicker @labelText="Hidden" @hideLabel={{true}} />
      </template>,
    );

    assert.dom('label.cds--label').hasClass('cds--visually-hidden');
  });

  test('should render the defaultValue', async function (assert) {
    await render(<template><TimePicker @defaultValue="11:00" /></template>);

    assert.dom('input.cds--time-picker__input-field').hasValue('11:00');
  });

  test('should apply the size class, defaulting to md', async function (assert) {
    await render(<template><TimePicker /></template>);
    assert.dom('.cds--time-picker').hasClass('cds--time-picker--md');

    await render(<template><TimePicker @size="sm" /></template>);
    assert.dom('.cds--time-picker').hasClass('cds--time-picker--sm');
  });

  test('should respect the disabled and readOnly arguments', async function (assert) {
    await render(
      <template>
        <TimePicker @labelText="Time" @disabled={{true}} @readOnly={{true}} />
      </template>,
    );

    // Disabled wins, as in Carbon React.
    assert.dom('input.cds--time-picker__input-field').isDisabled();
    assert
      .dom('input.cds--time-picker__input-field')
      .doesNotHaveAttribute('readonly');
    assert
      .dom('.cds--time-picker')
      .doesNotHaveClass('cds--time-picker--readonly');
    assert
      .dom('.cds--label')
      .hasClass('cds--label--disabled')
      .doesNotHaveClass('cds--label--readonly');
  });

  test('an input handler hears the input event when typed into', async function (assert) {
    let received: Event | undefined;
    const handleInput = (event: Event) => (received = event);

    await render(
      <template><TimePicker {{on "input" handleInput}} /></template>,
    );

    await fillIn('input.cds--time-picker__input-field', '11:00');

    assert.strictEqual(received?.type, 'input');
    assert.strictEqual((received?.target as HTMLInputElement).value, '11:00');
  });

  test('a click handler goes on the input', async function (assert) {
    let called = false;
    const handleClick = () => (called = true);

    await render(
      <template><TimePicker {{on "click" handleClick}} /></template>,
    );

    await click('input.cds--time-picker__input-field');

    assert.true(called);
  });

  test('should show the invalid state and message', async function (assert) {
    await render(
      <template>
        <TimePicker @invalid={{true}} @invalidText="This field is required" />
      </template>,
    );

    assert.dom('.cds--time-picker').hasClass('cds--time-picker--invalid');
    assert.dom('.cds--time-picker__error__icon').exists();
    assert.dom('.cds--form-requirement').hasText('This field is required');
    assert
      .dom('input')
      .hasAttribute('aria-invalid', 'true')
      .hasAttribute('aria-describedby', find('.cds--form-requirement')!.id);
  });

  test('should show the warning state and message when not invalid', async function (assert) {
    await render(
      <template>
        <TimePicker @warning={{true}} @warningText="Careful with this" />
      </template>,
    );

    assert.dom('.cds--time-picker').hasClass('cds--time-picker--warning');
    assert.dom('.cds--form-requirement').hasText('Careful with this');
    assert
      .dom('input')
      .hasAttribute('aria-describedby', find('.cds--form-requirement')!.id);
  });

  test('is neither invalid nor warning while disabled or read-only', async function (assert) {
    const disabled = tracked(true);

    await render(
      <template>
        <TimePicker
          @disabled={{disabled.value}}
          @readOnly={{not disabled.value}}
          @invalid={{true}}
          @invalidText="Invalid"
        />
      </template>,
    );
    assert.dom('.cds--form-requirement').doesNotExist();
    assert.dom('input').doesNotHaveAttribute('aria-invalid');

    disabled.value = false;
    await settled();
    assert.dom('.cds--form-requirement').doesNotExist();
    assert.dom('input').doesNotHaveAttribute('aria-describedby');
  });

  test('should prioritize the invalid state over the warning state', async function (assert) {
    await render(
      <template>
        <TimePicker
          @invalid={{true}}
          @invalidText="Invalid"
          @warning={{true}}
          @warningText="Warn"
        />
      </template>,
    );

    assert.dom('.cds--form-requirement').hasText('Invalid');
  });

  test('should render TimePickerSelect children next to the input', async function (assert) {
    await render(
      <template>
        <TimePicker @labelText="Select a time">
          <TimePickerSelect @id="time-picker-select-1">
            <option value="AM">AM</option>
            <option value="PM">PM</option>
          </TimePickerSelect>
        </TimePicker>
      </template>,
    );

    assert.dom('.cds--time-picker__select').exists();
    assert.dom('select#time-picker-select-1').exists();
    assert.dom('select#time-picker-select-1 option').exists({ count: 2 });
  });

  test('the TimePickerSelect it yields takes its disabled state, unless given its own', async function (assert) {
    await render(
      <template>
        <TimePicker @labelText="Select a time" @disabled={{true}} as |Select|>
          <Select @id="inherits"><option value="AM">AM</option></Select>
          <Select @id="own" @disabled={{false}}>
            <option value="AM">AM</option>
          </Select>
          <Select @id="undefined" @disabled={{undefined}}>
            <option value="AM">AM</option>
          </Select>
        </TimePicker>
      </template>,
    );

    assert.dom('#inherits').isDisabled();
    assert.dom('#own').isNotDisabled();
    assert.dom('#undefined').isDisabled();
  });

  test('the TimePickerSelect it yields is read-only unless disabled, and keeps its value', async function (assert) {
    const changes: string[] = [];
    const onChange = (event: Event) =>
      void changes.push((event.target as HTMLSelectElement).value);

    await render(
      <template>
        <TimePicker @labelText="Select a time" @readOnly={{true}} as |Select|>
          <Select @id="read-only" {{on "change" onChange}}>
            <option value="AM">AM</option>
            <option value="PM">PM</option>
          </Select>
          <Select @id="disabled" @disabled={{true}}>
            <option value="AM">AM</option>
          </Select>
          <Select @id="opts-out" @readOnly={{false}}>
            <option value="AM">AM</option>
          </Select>
        </TimePicker>
      </template>,
    );

    assert.dom('#read-only').hasAria('readonly', 'true');
    assert.dom('#disabled').doesNotHaveAria('readonly');
    assert.dom('#opts-out').hasAria('readonly', 'true');

    const prevented = (event: Event) => {
      find('#read-only')!.dispatchEvent(event);

      return event.defaultPrevented;
    };

    const keyDown = (key: string) =>
      new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true });

    assert.true(prevented(keyDown('ArrowDown')));
    assert.true(prevented(keyDown('ArrowUp')));
    assert.true(prevented(keyDown(' ')));
    assert.false(prevented(keyDown('Tab')));
    assert.true(
      prevented(
        new MouseEvent('mousedown', { bubbles: true, cancelable: true }),
      ),
    );
    assert.dom('#read-only').isFocused();

    // Changed another way, such as type-ahead, it goes back.
    await select('#read-only', 'PM');
    assert.dom('#read-only').hasValue('AM');
    assert.deepEqual(changes, []);
  });

  test('a change handler hears the change event when a new TimePickerSelect option is selected', async function (assert) {
    let received: Event | undefined;
    const handleChange = (event: Event) => (received = event);

    await render(
      <template>
        <TimePickerSelect @id="tp-select" {{on "change" handleChange}}>
          <option value="AM">AM</option>
          <option value="PM">PM</option>
        </TimePickerSelect>
      </template>,
    );

    await select('#tp-select', 'PM');

    assert.strictEqual(received?.type, 'change');
    assert.strictEqual((received?.target as HTMLSelectElement).value, 'PM');
  });

  test('a TimePickerSelect @value follows a change handler', async function (assert) {
    const value = tracked('PM');
    const update = (event: Event) =>
      (value.value = (event.target as HTMLSelectElement).value);

    await render(
      <template>
        <TimePickerSelect
          @id="tp-select"
          @value={{value.value}}
          {{on "change" update}}
        >
          <option value="AM">AM</option>
          <option value="PM">PM</option>
        </TimePickerSelect>
      </template>,
    );

    await select('#tp-select', 'AM');
    assert.strictEqual(value.value, 'AM');
    assert.dom('#tp-select').hasValue('AM');
  });

  test('TimePickerSelect should respect the disabled argument', async function (assert) {
    await render(
      <template>
        <TimePickerSelect @id="tp-select-disabled" @disabled={{true}}>
          <option value="AM">AM</option>
        </TimePickerSelect>
      </template>,
    );

    assert.dom('#tp-select-disabled').isDisabled();
  });

  test('TimePickerSelect selects @defaultValue on the first render', async function (assert) {
    await render(
      <template>
        <TimePickerSelect @id="tp-select" @defaultValue="PM">
          <option value="AM">AM</option>
          <option value="PM">PM</option>
        </TimePickerSelect>
      </template>,
    );

    assert.dom('#tp-select').hasValue('PM');
  });

  test('TimePickerSelect follows @value', async function (assert) {
    const value = tracked('PM');

    await render(
      <template>
        <TimePickerSelect @id="tp-select" @value={{value.value}}>
          <option value="AM">AM</option>
          <option value="PM">PM</option>
        </TimePickerSelect>
      </template>,
    );

    assert.dom('#tp-select').hasValue('PM');
    value.value = 'AM';
    await settled();
    assert.dom('#tp-select').hasValue('AM');
  });

  test('TimePickerSelect selects its @value or @defaultValue once a SelectItem has it', async function (assert) {
    const zones = tracked(['cet']);

    await render(
      <template>
        <TimePickerSelect @id="tp-value" @value="utc" as |SelectItem|>
          {{#each zones.value key="@identity" as |zone|}}
            <SelectItem @value={{zone}} @text={{zone}} />
          {{/each}}
        </TimePickerSelect>
        <TimePickerSelect @id="tp-default" @defaultValue="utc" as |SelectItem|>
          {{#each zones.value key="@identity" as |zone|}}
            <SelectItem @value={{zone}} @text={{zone}} />
          {{/each}}
        </TimePickerSelect>
      </template>,
    );

    assert.dom('#tp-value').hasValue('cet');
    assert.dom('#tp-default').hasValue('cet');

    zones.value = ['cet', 'utc'];
    await settled();
    assert.dom('#tp-value').hasValue('utc');
    assert.dom('#tp-default').hasValue('utc');
  });

  test('TimePickerSelect goes back to @value after a change that is not passed back', async function (assert) {
    await render(
      <template>
        <TimePickerSelect @id="tp-select" @value="PM">
          <option value="AM">AM</option>
          <option value="PM">PM</option>
        </TimePickerSelect>
      </template>,
    );

    await select('#tp-select', 'AM');
    assert.dom('#tp-select').hasValue('PM');
  });

  test('TimePickerSelect is labelled "open list of options" unless given an aria-label', async function (assert) {
    await render(
      <template>
        <TimePickerSelect @id="tp-default">
          <option value="AM">AM</option>
        </TimePickerSelect>
        <TimePickerSelect @id="tp-named" aria-label="Period">
          <option value="AM">AM</option>
        </TimePickerSelect>
      </template>,
    );

    assert
      .dom('#tp-default')
      .hasAttribute('aria-label', 'open list of options');
    assert.dom('#tp-named').hasAttribute('aria-label', 'Period');
  });

  test('attributes and {{on "click"}} go on the <input>, @className on the wrapper', async function (assert) {
    let clicks = 0;
    const onClick = () => clicks++;

    await render(
      <template>
        <TimePicker
          @labelText="Time"
          @className="my-field"
          class="my-input"
          data-test-time
          {{on "click" onClick}}
        />
      </template>,
    );

    assert.dom('.cds--form-item').hasClass('my-field');
    assert
      .dom('input.cds--time-picker__input-field')
      .hasClass('my-input')
      .hasAttribute('data-test-time');
    await click('input.cds--time-picker__input-field');
    assert.strictEqual(clicks, 1);
  });

  test('TimePickerSelect takes @className for its wrapper', async function (assert) {
    await render(
      <template>
        <TimePickerSelect @className="my-select" data-test-select>
          <option value="AM">AM</option>
        </TimePickerSelect>
      </template>,
    );

    assert.dom('.cds--time-picker__select').hasClass('my-select');
    assert.dom('select.cds--select-input').hasAttribute('data-test-select');
  });

  test('passes placeholder, disabled and readonly attributes to the input', async function (assert) {
    await render(
      <template>
        <TimePicker
          @labelText="Select a time"
          placeholder="HH:MM"
          disabled
          readonly
        />
      </template>,
    );

    assert
      .dom('input.cds--time-picker__input-field')
      .hasAttribute('placeholder', 'HH:MM')
      .hasAttribute('readonly')
      .isDisabled();
  });
});
