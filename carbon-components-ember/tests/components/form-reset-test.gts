import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  click,
  fillIn,
  find,
  findAll,
  render,
  select,
  settled,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import ChatHistoryPanelItemInput from '#src/components/ai-chat/chat-history-panel-item-input.gts';
import Checkbox from '#src/components/checkbox.gts';
import ComboBox from '#src/components/combo-box.gts';
import FilterableMultiSelect from '#src/components/filterable-multi-select.gts';
import InlineCheckbox from '#src/components/inline-checkbox.gts';
import NumberInput from '#src/components/number-input.gts';
import PasswordInput from '#src/components/password-input.gts';
import RadioButton from '#src/components/radio-button.gts';
import RadioButtonGroup from '#src/components/radio-button/radio-button-group.gts';
import RadioTile from '#src/components/radio-tile.gts';
import Select from '#src/components/select.gts';
import Slider from '#src/components/slider.gts';
import StructuredListBody from '#src/components/structured-list/structured-list-body.gts';
import StructuredListWrapper from '#src/components/structured-list/structured-list-wrapper.gts';
import TextArea from '#src/components/text-area.gts';
import TextInput from '#src/components/text-input.gts';
import TileGroup from '#src/components/tile/tile-group.gts';
import TimePicker from '#src/components/time-picker.gts';
import TimePickerSelect from '#src/components/time-picker/time-picker-select.gts';
import { waitForAnimationFrame } from '../helpers/index.ts';

const ignore = () => {};

const cancel = (event: Event) => event.preventDefault();
const element = <T extends HTMLElement>(selector: string) =>
  find(selector) as T;
const values = (...ids: string[]) =>
  ids.map((id) => element<HTMLInputElement>(`#${id}`).value);
const checked = (...ids: string[]) =>
  ids.map((id) => element<HTMLInputElement>(`#${id}`).checked);

const pressReset = () => click('[type="reset"]');

const resetFromScript = () => {
  element<HTMLFormElement>('form').reset();

  return settled();
};

module('Integration | Form reset', (hooks) => {
  setupRenderingTest(hooks);

  for (const [how, reset] of [
    ['a reset button', pressReset],
    ['form.reset()', resetFromScript],
  ] as const) {
    test(`${how} puts text fields back to their default or @value`, async function (assert) {
      await render(
        <template>
          <form aria-label="Text fields">
            <TextInput @id="text" @labelText="A" @defaultValue="abc" />
            <TextInput @id="empty" @labelText="B" />
            <TextInput
              @id="value"
              @labelText="C"
              @value="abc"
              @defaultValue="no"
            />
            <PasswordInput @id="password" @labelText="D" @defaultValue="abc" />
            <TextArea @id="area" @labelText="E" @defaultValue="abc" />
            <TextArea @id="area-empty" @labelText="F" />
            <TextArea @id="area-value" @labelText="G" @value="abc" />
            <TimePicker @id="time" @labelText="H" @defaultValue="10:30" />
            <NumberInput @id="number" @label="I" @defaultValue={{5}} />
            <NumberInput @id="number-empty" @label="J" />
            <NumberInput @id="number-value" @label="K" @value={{7}} />
            <NumberInput
              @id="number-text"
              @label="L"
              @type="text"
              @defaultValue={{1234}}
            />
            <button type="reset">Reset</button>
          </form>
        </template>,
      );

      const ids = findAll('input, textarea').map(({ id }) => id);
      const initial = [
        ...['abc', '', 'abc', 'abc', 'abc', '', 'abc', '10:30'],
        ...['5', '0', '7', '1,234'],
      ];

      assert.deepEqual(values(...ids), initial);

      for (const id of ids) {
        await fillIn(`#${id}`, '42');
      }

      await reset();
      assert.deepEqual(values(...ids), initial);

      // And again, now that they have the defaults.
      await fillIn('#text', '42');
      await reset();
      assert.deepEqual(values(...ids), initial);
    });

    test(`${how} puts checkboxes, radio buttons and selects back`, async function (assert) {
      await render(
        <template>
          <form aria-label="Choices">
            <Checkbox @id="on" @labelText="A" @defaultChecked={{true}} />
            <Checkbox @id="off" @labelText="B" />
            <Checkbox @id="checked" @labelText="C" @checked={{true}} />
            <InlineCheckbox
              @id="inline"
              @name="inline"
              @ariaLabel="D"
              @checked={{true}}
            />
            <RadioButton
              @id="radio"
              @name="alone"
              @labelText="E"
              @defaultChecked={{true}}
            />
            <RadioButton @id="radio-other" @name="alone" @labelText="F" />
            <RadioButtonGroup @legendText="G" @defaultSelected="b" as |Radio|>
              <Radio @id="group-a" @labelText="A" @value="a" />
              <Radio @id="group-b" @labelText="B" @value="b" />
            </RadioButtonGroup>
            <RadioButtonGroup
              @legendText="H"
              @valueSelected="b"
              @onChange={{ignore}}
              as |Radio|
            >
              <Radio @id="value-a" @labelText="A" @value="a" />
              <Radio @id="value-b" @labelText="B" @value="b" />
            </RadioButtonGroup>
            <TileGroup @name="tiles" @defaultSelected="b" as |Tile|>
              <Tile @id="tile-a" @value="a">A</Tile>
              <Tile @id="tile-b" @value="b">B</Tile>
            </TileGroup>
            <RadioTile @id="tile" @name="tile" @value="a" @checked={{true}}>
              A
            </RadioTile>
            <StructuredListWrapper
              @selection={{true}}
              @selectedInitialRow="b"
              as |Row|
            >
              <StructuredListBody>
                <Row @id="a" @selection={{true}} as |StructuredListInput|>
                  <StructuredListInput id="row-a" aria-label="A" />
                </Row>
                <Row @id="b" @selection={{true}} as |StructuredListInput|>
                  <StructuredListInput id="row-b" aria-label="B" />
                </Row>
              </StructuredListBody>
            </StructuredListWrapper>
            <Select @id="select" @defaultValue="b" as |SelectItem|>
              <SelectItem @value="a" @text="A" />
              <SelectItem @value="b" @text="B" />
            </Select>
            <Select @id="select-value" @value="b" as |SelectItem|>
              <SelectItem @value="a" @text="A" />
              <SelectItem @value="b" @text="B" />
            </Select>
            <TimePickerSelect @id="time" @defaultValue="b">
              <option value="a">A</option>
              <option value="b">B</option>
            </TimePickerSelect>
            <button type="reset">Reset</button>
          </form>
        </template>,
      );

      const ids = findAll('input').map(({ id }) => id);
      const initial = checked(...ids);
      const selects = ['select', 'select-value', 'time'];

      for (const id of ['on', 'off', 'checked', 'inline', 'radio-other']) {
        await click(`#${id}`);
      }

      for (const id of ['group-a', 'value-a', 'tile-a', 'row-a']) {
        await click(`#${id}`);
      }

      for (const id of selects) {
        await select(`#${id}`, 'a');
      }

      await reset();
      assert.deepEqual(checked(...ids), initial);
      assert.deepEqual(values(...selects), ['b', 'b', 'b']);
      assert.dom('#select').hasAttribute('title', 'B');
      assert.dom('#select-value').hasAttribute('title', 'B');

      // Its own state too, not just the radio button.
      assert
        .dom('label[for="tile-b"]')
        .hasClass('cds--tile--is-selected', 'the tile looks selected');
      assert
        .dom('.cds--structured-list-row--selected #row-b')
        .exists('the row looks selected');
    });

    test(`${how} leaves the text of a value it doesn't change`, async function (assert) {
      await render(
        <template>
          <form aria-label="Kept">
            <Slider @labelText="A" @min={{0}} @max={{100}} @value={{40}} />
            <ComboBox
              @id="combo"
              @titleText="B"
              @items={{array "Red" "Green"}}
              @initialSelectedItem="Green"
            />
            <button type="reset">Reset</button>
          </form>
        </template>,
      );
      await fillIn('.cds--slider-text-input', '60');
      await reset();

      assert.dom('.cds--slider-text-input').hasValue('60');
      assert.dom('[role="slider"]').hasAria('valuenow', '60');
      assert.dom('#combo').hasValue('Green');
    });
  }

  test('what follows the text follows a reset', async function (assert) {
    await render(
      <template>
        <form aria-label="Counters">
          <TextInput
            @id="text"
            @labelText="A"
            @defaultValue="abc"
            @enableCounter={{true}}
            @maxCount={{9}}
          />
          <TextArea
            @id="area"
            @labelText="B"
            @defaultValue="abc"
            @enableCounter={{true}}
            @maxCount={{8}}
          />
          <NumberInput @id="number" @label="C" @defaultValue={{5}} />
        </form>
      </template>,
    );
    await fillIn('#text', 'typed');
    await fillIn('#area', 'typed');
    await fillIn('#number', '9');
    await resetFromScript();

    assert.dom('form').includesText('3/9').includesText('3/8');
    await click('.up-icon');
    assert.dom('#number').hasValue('6', 'the stepper starts from the default');
  });

  test('a reset the app cancels changes nothing', async function (assert) {
    await render(
      <template>
        <form aria-label="Cancelled" {{on "reset" cancel}}>
          <TextInput
            @id="text"
            @labelText="A"
            @enableCounter={{true}}
            @maxCount={{9}}
          />
        </form>
      </template>,
    );
    await fillIn('#text', 'typed');
    await resetFromScript();

    assert.dom('#text').hasValue('typed');
    assert.dom('.cds--form-item').includesText('5/9');
  });

  test("another form's reset changes nothing, and the field's own does wherever it is", async function (assert) {
    await render(
      <template>
        <form id="other" aria-label="Other">
          <TextInput
            @id="text"
            @labelText="A"
            @enableCounter={{true}}
            @maxCount={{9}}
            form="own"
          />
        </form>
        <form id="own" aria-label="Own"></form>
      </template>,
    );
    await fillIn('#text', 'typed');
    element<HTMLFormElement>('#other').reset();
    await settled();
    assert.dom('.cds--form-item').includesText('5/9');

    element<HTMLFormElement>('#own').reset();
    await settled();
    assert.dom('#text').hasValue('');
    assert.dom('.cds--form-item').includesText('0/9');
  });

  test('defaultValue and defaultChecked say what a field showed at first', async function (assert) {
    await render(
      <template>
        <TextInput @id="text" @labelText="A" @defaultValue="abc" />
        <TextInput @id="empty" @labelText="B" />
        <TextArea @id="area" @labelText="C" @defaultValue="abc" />
        <Checkbox @id="on" @labelText="D" @defaultChecked={{true}} />
      </template>,
    );
    await fillIn('#text', 'typed');
    await fillIn('#area', 'typed');
    await click('#on');

    assert.strictEqual(element<HTMLInputElement>('#text').defaultValue, 'abc');
    assert.dom('#empty').doesNotHaveAttribute('value');
    assert.strictEqual(
      element<HTMLTextAreaElement>('#area').defaultValue,
      'abc',
    );
    assert.true(element<HTMLInputElement>('#on').defaultChecked);
  });

  test('a reset goes back to what @value and @checked are by then', async function (assert) {
    const later = tracked(false);
    const value = tracked('a');
    const amount = tracked(1);
    const checked = tracked(false);

    await render(
      <template>
        <form aria-label="Changed">
          <TextInput @id="text" @labelText="A" @value={{value.value}} />
          <TextArea @id="area" @labelText="B" @value={{value.value}} />
          <NumberInput @id="number" @label="C" @value={{amount.value}} />
          <NumberInput
            @id="number-text"
            @label="D"
            @type="text"
            @value={{amount.value}}
          />
          <Checkbox @id="on" @labelText="E" @checked={{checked.value}} />
          <Select @id="select" @value={{value.value}} as |SelectItem|>
            <SelectItem @value="a" @text="A" />
            {{#if later.value}}
              <SelectItem @value="b" @text="B" />
            {{/if}}
          </Select>
          {{#if later.value}}
            <TextInput @id="later" @labelText="F" @defaultValue="later" />
          {{/if}}
        </form>
      </template>,
    );

    later.value = true;
    value.value = 'b';
    amount.value = 2000;
    checked.value = true;
    await settled();
    await fillIn('#number-text', '42');
    await fillIn('#later', 'typed');
    await resetFromScript();

    assert.deepEqual(
      values('text', 'area', 'number', 'number-text', 'select', 'later'),
      ['b', 'b', '2000', '2,000', 'b', 'later'],
    );
    assert.dom('#on').isChecked();
  });

  test('a form in a shadow root resets its fields', async function (assert) {
    await render(
      <template>
        <div id="host"></div>
      </template>,
    );
    const root = element('#host').attachShadow({ mode: 'open' });

    await render(
      <template>
        {{#in-element root}}
          <form aria-label="Shadow">
            <TextInput
              @labelText="A"
              @defaultValue="abc"
              @enableCounter={{true}}
              @maxCount={{9}}
            />
          </form>
        {{/in-element}}
      </template>,
    );
    const input = root.querySelector('input')!;

    await fillIn(input, 'typed');
    root.querySelector('form')!.reset();
    await settled();

    assert.strictEqual(input.value, 'abc');
    assert.true(root.textContent.includes('3/9'));
  });

  test('a reset leaves the text a filter or a rename holds', async function (assert) {
    await render(
      <template>
        <form aria-label="Typed">
          <FilterableMultiSelect
            @id="filter"
            @titleText="A"
            @items={{array "Red" "Green"}}
          />
          <ChatHistoryPanelItemInput @value="Chat" />
        </form>
      </template>,
    );
    // The name focuses itself in the next frame, and a filter left is cleared.
    await waitForAnimationFrame();
    await fillIn('[role="combobox"]', 'gr');
    await resetFromScript();

    assert.dom('[role="combobox"]').hasValue('gr');
    assert.dom('.cds-aichat-history-panel-item-input input').hasValue('Chat');
  });
});
