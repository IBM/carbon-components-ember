import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { tracked } from '@glimmer/tracking';
import { run } from '@ember/runloop';
import {
  click,
  fillIn,
  find,
  findAll,
  render,
  select,
  settled,
} from '@ember/test-helpers';
import Checkbox from '#src/components/checkbox.gts';
import InlineCheckbox from '#src/components/inline-checkbox.gts';
import NumberInput from '#src/components/number-input.gts';
import RadioButton from '#src/components/radio-button.gts';
import RadioTile from '#src/components/radio-tile.gts';
import Search from '#src/components/search.gts';
import Select from '#src/components/select.gts';
import TextInput from '#src/components/text-input.gts';
import TimePickerSelect from '#src/components/time-picker/time-picker-select.gts';
import { waitForAnimationFrame } from '../helpers/index.ts';

const input = () => find('input') as HTMLInputElement;
const checked = () => findAll('input').map((radio) => radio.checked);

// Renders what is pending, as the browser does between two listeners of an
// event the user caused, but not of one a test dispatches.
// eslint-disable-next-line ember/no-runloop
const flush = () => run(() => {});

// As the user types: the text and the caret change, then `input` fires.
function type(text: string, caret = text.length) {
  input().focus();
  input().value = text;
  input().setSelectionRange(caret, caret);
  input().dispatchEvent(new Event('input', { bubbles: true }));

  return settled();
}

module('Integration | Controlled fields', (hooks) => {
  setupRenderingTest(hooks);

  test('a form around a field hears the new value, and can set it', async function (assert) {
    const name = tracked('a');
    const accepted = tracked(false);
    const amount = tracked(1);
    const region = tracked('x');
    const period = tracked('am');

    const update = (event: Event) => {
      const field = event.target as HTMLInputElement;

      assert.step(`${field.id}: ${field.value} ${field.checked}`);

      if (field.id === 'name') {
        name.value = field.value;
      } else if (field.id === 'accepted') {
        accepted.value = field.checked;
      } else if (field.id === 'amount') {
        amount.value = Number(field.value);
      } else if (field.id === 'region') {
        region.value = field.value;
      } else {
        period.value = field.value;
      }
    };

    await render(
      <template>
        <form {{on "change" update}}>
          <div {{on "input" update}}>
            <div {{on "input" flush}}>
              <TextInput @id="name" @labelText="Name" @value={{name.value}} />
              <NumberInput
                @id="amount"
                @label="Amount"
                @value={{amount.value}}
              />
            </div>
          </div>
          <div {{on "change" flush}}>
            <Checkbox
              @id="accepted"
              @labelText="Accept"
              @checked={{accepted.value}}
            />
            <Select
              @id="region"
              @labelText="Region"
              @value={{region.value}}
              as |Item|
            >
              <Item @value="x" @text="X" />
              <Item @value="y" @text="Y" />
            </Select>
            <TimePickerSelect @id="period" @value={{period.value}}>
              <option value="am">AM</option>
              <option value="pm">PM</option>
            </TimePickerSelect>
          </div>
        </form>
      </template>,
    );

    await type('ab');
    await fillIn('#amount', '2');
    await click('#accepted');
    await select('#region', 'y');
    await select('#period', 'pm');

    assert.verifySteps([
      'name: ab false',
      'amount: 2 false',
      'amount: 2 false',
      'accepted: on true',
      'region: y undefined',
      'period: pm undefined',
    ]);
    assert.dom('#name').hasValue('ab');
    assert.dom('#amount').hasValue('2');
    assert.dom('#accepted').isChecked();
    assert.dom('#region').hasValue('y');
    assert.dom('#period').hasValue('pm');
  });

  test('a value without a handler locks the field', async function (assert) {
    await render(
      <template><TextInput @labelText="Name" @value="a" /></template>,
    );

    await type('ab');
    assert.dom('input').hasValue('a');
  });

  test('a field goes back when a listener stops the event', async function (assert) {
    const stop = (event: Event) => event.stopPropagation();

    await render(
      <template>
        <div {{on "input" stop}}>
          <TextInput @labelText="Name" @value="a" />
        </div>
      </template>,
    );

    await type('ab');
    await waitForAnimationFrame();
    assert.dom('input').hasValue('a');
  });

  test('a value the handler takes keeps the caret, and one it changes shows', async function (assert) {
    const name = tracked('ac');
    const isUpper = tracked(false);

    const update = (event: Event) => {
      const { value } = event.target as HTMLInputElement;

      name.value = isUpper.value ? value.toUpperCase() : value;
    };

    await render(
      <template>
        <TextInput
          @labelText="Name"
          @value={{name.value}}
          {{on "input" update}}
        />
      </template>,
    );

    await type('abc', 2);
    assert.dom('input').hasValue('abc');
    assert.strictEqual(input().selectionStart, 2);

    isUpper.value = true;
    await type('abcd');
    assert.dom('input').hasValue('ABCD');

    // The same value as before, so nothing renders.
    await type('abcd');
    assert.dom('input').hasValue('ABCD');
  });

  test('a cleared Search goes back too', async function (assert) {
    const onClear = () => assert.step('clear');

    await render(
      <template>
        <Search @labelText="Search" @value="carbon" @onClear={{onClear}} />
      </template>,
    );

    await click('.cds--search-close');
    assert.verifySteps(['clear']);
    assert.dom('input').hasValue('carbon');
    assert
      .dom('.cds--search-close')
      .doesNotHaveClass('cds--search-close--hidden');
  });

  test('NumberInput goes back to its number', async function (assert) {
    const amount = tracked<number | string>(1);
    const isFixed = tracked(false);

    const update = (_event: Event, { value }: { value: number | string }) => {
      if (!isFixed.value) {
        amount.value = value;
      }
    };

    await render(
      <template>
        <NumberInput
          @label="Amount"
          @value={{amount.value}}
          @onChange={{update}}
        />
      </template>,
    );

    await fillIn('input', '0');
    await fillIn('input', '');
    assert.dom('input').hasValue('0', 'empty is 0, unless @allowEmpty');

    isFixed.value = true;
    await fillIn('input', '12');
    assert.dom('input').hasValue('0');
  });

  test('a checkbox in a table goes back', async function (assert) {
    await render(
      <template>
        <InlineCheckbox
          @id="row"
          @name="row"
          @ariaLabel="Select row"
          @checked={{true}}
        />
      </template>,
    );

    await click('input');
    assert.dom('input').isChecked();
  });

  test('a radio button goes back with the others of its name', async function (assert) {
    await render(
      <template>
        <RadioButton @name="b" @labelText="1" @checked={{true}} />
        <RadioButton @name="b" @labelText="2" @checked={{false}} />
        <RadioTile @name="t" @value="1" @checked={{true}}>1</RadioTile>
        <RadioTile @name="t" @value="2" @checked={{false}}>2</RadioTile>
      </template>,
    );

    await click(findAll('input')[1]!);
    assert.deepEqual(checked(), [true, false, true, false]);

    await click(findAll('input')[3]!);
    assert.deepEqual(checked(), [true, false, true, false]);
  });

  test('a radio button goes back when one without @checked is picked', async function (assert) {
    await render(
      <template>
        <RadioButton @name="b" @labelText="1" @checked={{true}} />
        <RadioButton @name="b" @labelText="2" />
      </template>,
    );

    await click(findAll('input')[1]!);
    assert.deepEqual(checked(), [true, false]);
  });

  test('a radio button without @checked is left to the user', async function (assert) {
    await render(
      <template>
        <RadioButton @name="b" @labelText="1" @defaultChecked={{true}} />
        <RadioButton @name="b" @labelText="2" />
      </template>,
    );

    await click(findAll('input')[1]!);
    assert.deepEqual(checked(), [false, true]);
  });
});
