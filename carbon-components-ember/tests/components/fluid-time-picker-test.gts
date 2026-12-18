import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { fillIn, render, rerender, select } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import FluidTimePicker from '#src/components/fluid-time-picker.gts';
import FluidTimePickerSelect from '#src/components/fluid-time-picker-select.gts';
import FluidTimePickerSkeleton from '#src/components/fluid-time-picker-skeleton.gts';

module('Integration | Component | FluidTimePicker', (hooks) => {
  setupRenderingTest(hooks);

  test('renders the time field and the selects it yields, as Carbon React does', async function (assert) {
    const twoSelects = tracked(true);

    await render(
      <template>
        <FluidTimePicker
          @id="time"
          @labelText="Time"
          placeholder="hh:mm"
          @className="my-picker"
          as |FluidTimePickerSelect|
        >
          <FluidTimePickerSelect @labelText="Clock" as |SelectItem|>
            <SelectItem @value="am" @text="AM" />
            <SelectItem @value="pm" @text="PM" />
          </FluidTimePickerSelect>
          {{#if twoSelects.value}}
            <FluidTimePickerSelect @labelText="Timezone" as |SelectItem|>
              <SelectItem @value="EST" @text="EST" />
            </FluidTimePickerSelect>
          {{/if}}
        </FluidTimePicker>
      </template>,
    );

    assert
      .dom('.cds--time-picker--fluid')
      .hasClass('my-picker')
      .doesNotHaveClass('cds--time-picker--equal-width');
    assert
      .dom('.cds--time-picker__input input#time')
      .hasClass('cds--text-input')
      .hasAttribute('placeholder', 'hh:mm');
    assert
      .dom('.cds--time-picker--fluid__wrapper .cds--select--fluid')
      .exists({ count: 2 });

    twoSelects.value = false;
    await rerender();
    assert
      .dom('.cds--time-picker--fluid')
      .hasClass(
        'cds--time-picker--equal-width',
        'with one select, the fields share the width',
      );
  });

  test('shows the invalid text once, under the fields', async function (assert) {
    await render(
      <template>
        <FluidTimePicker
          @labelText="Time"
          @invalid={{true}}
          @invalidText="Not a time"
          as |FluidTimePickerSelect|
        >
          <FluidTimePickerSelect @labelText="Clock" as |SelectItem|>
            <SelectItem @value="am" @text="AM" />
          </FluidTimePickerSelect>
        </FluidTimePicker>
      </template>,
    );

    assert
      .dom('.cds--time-picker--fluid')
      .hasClass('cds--time-picker--fluid--invalid');
    assert
      .dom('.cds--time-picker--fluid > .cds--form-requirement')
      .hasText('Not a time');
    assert.dom('.cds--time-picker__divider').exists();
    assert.dom('svg.cds--time-picker__icon--invalid').exists();
    assert
      .dom('input')
      .doesNotHaveAttribute(
        'data-invalid',
        "the field itself isn't marked; the picker is",
      );
  });

  test('disables its selects, or makes them read-only, with it', async function (assert) {
    await render(
      <template>
        <FluidTimePicker
          @id="disabled"
          @labelText="Disabled"
          @disabled={{true}}
          as |FluidTimePickerSelect|
        >
          <FluidTimePickerSelect
            @id="disabled-select"
            @labelText="Clock"
            as |SelectItem|
          >
            <SelectItem @value="am" @text="AM" />
          </FluidTimePickerSelect>
        </FluidTimePicker>
        <FluidTimePicker
          @id="read-only"
          @labelText="Read-only"
          @readOnly={{true}}
          as |FluidTimePickerSelect|
        >
          <FluidTimePickerSelect
            @id="read-only-select"
            @labelText="Clock"
            as |SelectItem|
          >
            <SelectItem @value="am" @text="AM" />
          </FluidTimePickerSelect>
        </FluidTimePicker>
      </template>,
    );

    assert.dom('#disabled').isDisabled();
    assert.dom('#disabled-select').isDisabled();
    assert.dom('#read-only').hasAttribute('readonly');
    assert.dom('#read-only-select').hasAria('readonly', 'true');
  });

  test('the field reports its input events', async function (assert) {
    const values: string[] = [];
    const onInput = (event: Event) =>
      void values.push((event.target as HTMLInputElement).value);

    await render(
      <template>
        <FluidTimePicker @id="time" @labelText="Time" {{on "input" onInput}} />
      </template>,
    );

    await fillIn('#time', '10:30');
    assert.deepEqual(values, ['10:30']);
  });

  test('a select reports its changes', async function (assert) {
    const values: string[] = [];
    const onChange = (event: Event) =>
      void values.push((event.target as HTMLSelectElement).value);

    await render(
      <template>
        <FluidTimePickerSelect
          @labelText="Clock"
          {{on "change" onChange}}
          as |SelectItem|
        >
          <SelectItem @value="am" @text="AM" />
          <SelectItem @value="pm" @text="PM" />
        </FluidTimePickerSelect>
      </template>,
    );

    await select('select', 'pm');
    assert.deepEqual(values, ['pm']);
  });

  test('takes the label as a block, beside the selects it yields', async function (assert) {
    await render(
      <template>
        <FluidTimePicker @id="time">
          <:labelText>Time <strong>(required)</strong></:labelText>
          <:default as |Select|>
            <Select @id="period" @labelText="Clock" as |SelectItem|>
              <SelectItem @value="am" @text="AM" />
            </Select>
          </:default>
        </FluidTimePicker>
      </template>,
    );

    assert.dom('label[for="time"]').hasText('Time (required)');
    assert.dom('label[for="time"] strong').hasText('(required)');
    assert.dom('select#period').exists();
  });

  test('the skeleton renders a field and one or two selects', async function (assert) {
    await render(
      <template>
        <FluidTimePickerSkeleton id="three" />
        <FluidTimePickerSkeleton id="two" @isOnlyTwo={{true}} />
      </template>,
    );

    assert
      .dom('#three')
      .hasClass('cds--time-picker--fluid--skeleton')
      .doesNotHaveClass('cds--time-picker--equal-width');
    assert.dom('#three .cds--list-box__wrapper--fluid').exists({ count: 2 });
    assert.dom('#two').hasClass('cds--time-picker--equal-width');
    assert.dom('#two .cds--list-box__wrapper--fluid').exists({ count: 1 });
  });
});
