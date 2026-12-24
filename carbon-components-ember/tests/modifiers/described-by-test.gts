import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { find, render, settled } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import CheckboxGroup from '#src/components/checkbox-group.gts';
import ComboBox from '#src/components/combo-box.gts';
import DatePicker from '#src/components/date-picker.gts';
import NumberInput from '#src/components/number-input.gts';
import PasswordInput from '#src/components/password-input.gts';
import PreviewDatePicker from '#src/components/preview-date-picker.gts';
import RadioButtonGroup from '#src/components/radio-button/radio-button-group.gts';
import Select from '#src/components/select.gts';
import TextArea from '#src/components/text-area.gts';
import TextInput from '#src/components/text-input.gts';
import TimePicker from '#src/components/time-picker.gts';

module('Integration | Modifier | described-by', (hooks) => {
  setupRenderingTest(hooks);

  // What the field with `data-test-field` points at, in order.
  const describedBy = () =>
    (find('[data-test-field]')?.getAttribute('aria-describedby') ?? '')
      .split(' ')
      .filter((id) => id !== '')
      .map((id) =>
        ['hint', 'note'].includes(id)
          ? id
          : document.getElementById(id)?.textContent.trim(),
      );

  test("a caller's aria-describedby joins the field's own as both change", async function (assert) {
    class State {
      @tracked invalid = true;
      @tracked helperText?: string = 'Helper';
      @tracked describedBy?: string;
    }

    const state = new State();

    await render(
      <template>
        <TextInput
          data-test-field
          @labelText="Label"
          @helperText={{state.helperText}}
          @invalid={{state.invalid}}
          @invalidText="Error"
          aria-describedby={{state.describedBy}}
        />
      </template>,
    );

    assert.deepEqual(describedBy(), ['Error']);

    state.describedBy = 'hint';
    await settled();

    assert.deepEqual(describedBy(), ['Error', 'hint']);

    state.invalid = false;
    await settled();

    assert.deepEqual(describedBy(), ['Helper', 'hint']);

    state.helperText = undefined;
    await settled();

    assert.deepEqual(describedBy(), ['hint']);

    state.invalid = true;
    await settled();

    assert.deepEqual(describedBy(), ['Error', 'hint']);

    state.describedBy = 'note';
    await settled();

    assert.deepEqual(describedBy(), ['Error', 'note']);

    state.describedBy = 'hint';
    state.invalid = false;
    state.helperText = 'Helper';
    await settled();

    assert.deepEqual(describedBy(), ['Helper', 'hint'], 'both at once');

    state.helperText = undefined;
    state.invalid = true;
    state.describedBy = undefined;
    await settled();

    assert.deepEqual(describedBy(), ['Error']);

    state.invalid = false;
    await settled();

    assert.dom('[data-test-field]').hasNoAttribute('aria-describedby');
  });

  test('every field joins them', async function (assert) {
    const items = [{ id: 'a', text: 'A' }];

    await render(
      <template>
        <CheckboxGroup
          data-test-field
          @legendText="Label"
          @helperText="Own"
          aria-describedby="hint"
        />
      </template>,
    );
    assert.deepEqual(describedBy(), ['Own', 'hint'], 'CheckboxGroup');

    await render(
      <template>
        <ComboBox
          data-test-field
          @items={{items}}
          @titleText="Label"
          @invalid={{true}}
          @invalidText="Own"
          aria-describedby="hint"
        />
      </template>,
    );
    assert.deepEqual(describedBy(), ['Own', 'hint'], 'ComboBox');

    await render(
      <template>
        <DatePicker as |DatePickerInput|>
          <DatePickerInput
            data-test-field
            @labelText="Label"
            @invalid={{true}}
            @invalidText="Own"
            aria-describedby="hint"
          />
        </DatePicker>
      </template>,
    );
    assert.deepEqual(describedBy(), ['Own', 'hint'], 'DatePickerInput');

    await render(
      <template>
        <NumberInput
          data-test-field
          @label="Label"
          @invalid={{true}}
          @invalidText="Own"
          aria-describedby="hint"
        />
      </template>,
    );
    assert.deepEqual(describedBy(), ['Own', 'hint'], 'NumberInput');

    await render(
      <template>
        <PasswordInput
          data-test-field
          @labelText="Label"
          @invalid={{true}}
          @invalidText="Own"
          aria-describedby="hint"
        />
      </template>,
    );
    assert.deepEqual(describedBy(), ['Own', 'hint'], 'PasswordInput');

    await render(
      <template>
        <PreviewDatePicker @datePickerType="single" as |PreviewDatePickerInput|>
          <PreviewDatePickerInput
            data-test-field
            @labelText="Label"
            @invalid={{true}}
            @invalidText="Own"
            aria-describedby="hint"
          />
        </PreviewDatePicker>
      </template>,
    );
    assert.deepEqual(describedBy(), ['Own', 'hint'], 'PreviewDatePickerInput');

    await render(
      <template>
        <RadioButtonGroup
          data-test-field
          @legendText="Label"
          @helperText="Own"
          @name="group"
          aria-describedby="hint"
        />
      </template>,
    );
    assert.deepEqual(describedBy(), ['Own', 'hint'], 'RadioButtonGroup');

    await render(
      <template>
        <Select
          data-test-field
          @labelText="Label"
          @invalid={{true}}
          @invalidText="Own"
          aria-describedby="hint"
        />
      </template>,
    );
    assert.deepEqual(describedBy(), ['Own', 'hint'], 'Select');

    await render(
      <template>
        <TextArea
          data-test-field
          @labelText="Label"
          @warn={{true}}
          @warnText="Own"
          aria-describedby="hint"
        />
      </template>,
    );
    assert.deepEqual(describedBy(), ['Own', 'hint'], 'TextArea');

    await render(
      <template>
        <TimePicker
          data-test-field
          @labelText="Label"
          @invalid={{true}}
          @invalidText="Own"
          aria-describedby="hint"
        />
      </template>,
    );
    assert.deepEqual(describedBy(), ['Own', 'hint'], 'TimePicker');
  });
});
