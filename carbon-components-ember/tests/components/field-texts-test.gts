import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { find, render } from '@ember/test-helpers';
import {
  Checkbox,
  CheckboxGroup,
  ComboBox,
  DatePickerInput,
  Dropdown,
  FilterableMultiSelect,
  MultiSelect,
  NumberInput,
  PasswordInput,
  PreviewDatePicker,
  RadioButton,
  RadioButtonGroup,
  Select,
  Slider,
  TextArea,
  TextInput,
  TimePicker,
} from '#src/components.ts';

import type { TOC } from '@ember/component/template-only';

type Field = TOC<{ Args: { invalid?: boolean; warn?: boolean } }>;

const items = ['One', 'Two'];

// Each field with its texts as arguments, then as blocks.
const fields: [name: string, withArgs: Field, withBlocks: Field][] = [
  [
    'TextInput',
    <template>
      <TextInput
        @labelText="Field"
        @invalid={{@invalid}}
        @warn={{@warn}}
        @helperText="Helper"
        @invalidText="Invalid"
        @warnText="Warning"
      />
    </template>,
    <template>
      <TextInput
        @labelText="Field"
        @invalid={{@invalid}}
        @warn={{@warn}}
      ><:helperText>Helper</:helperText><:invalidText
        >Invalid</:invalidText><:warnText>Warning</:warnText></TextInput>
    </template>,
  ],
  [
    'TextInputInline',
    <template>
      <TextInput
        @labelText="Field"
        @inline={{true}}
        @invalid={{@invalid}}
        @warn={{@warn}}
        @helperText="Helper"
        @invalidText="Invalid"
        @warnText="Warning"
      />
    </template>,
    <template>
      <TextInput
        @labelText="Field"
        @inline={{true}}
        @invalid={{@invalid}}
        @warn={{@warn}}
      ><:helperText>Helper</:helperText><:invalidText
        >Invalid</:invalidText><:warnText>Warning</:warnText></TextInput>
    </template>,
  ],
  [
    'PasswordInput',
    <template>
      <PasswordInput
        @labelText="Field"
        @invalid={{@invalid}}
        @warn={{@warn}}
        @helperText="Helper"
        @invalidText="Invalid"
        @warnText="Warning"
      />
    </template>,
    <template>
      <PasswordInput
        @labelText="Field"
        @invalid={{@invalid}}
        @warn={{@warn}}
      ><:helperText>Helper</:helperText><:invalidText
        >Invalid</:invalidText><:warnText>Warning</:warnText></PasswordInput>
    </template>,
  ],
  [
    'PasswordInputInline',
    <template>
      <PasswordInput
        @labelText="Field"
        @inline={{true}}
        @invalid={{@invalid}}
        @warn={{@warn}}
        @helperText="Helper"
        @invalidText="Invalid"
        @warnText="Warning"
      />
    </template>,
    <template>
      <PasswordInput
        @labelText="Field"
        @inline={{true}}
        @invalid={{@invalid}}
        @warn={{@warn}}
      ><:helperText>Helper</:helperText><:invalidText
        >Invalid</:invalidText><:warnText>Warning</:warnText></PasswordInput>
    </template>,
  ],
  [
    'TextArea',
    <template>
      <TextArea
        @labelText="Field"
        @invalid={{@invalid}}
        @warn={{@warn}}
        @helperText="Helper"
        @invalidText="Invalid"
        @warnText="Warning"
      />
    </template>,
    <template>
      <TextArea
        @labelText="Field"
        @invalid={{@invalid}}
        @warn={{@warn}}
      ><:helperText>Helper</:helperText><:invalidText
        >Invalid</:invalidText><:warnText>Warning</:warnText></TextArea>
    </template>,
  ],
  [
    'NumberInput',
    <template>
      <NumberInput
        @label="Field"
        @invalid={{@invalid}}
        @warn={{@warn}}
        @helperText="Helper"
        @invalidText="Invalid"
        @warnText="Warning"
      />
    </template>,
    <template>
      <NumberInput
        @label="Field"
        @invalid={{@invalid}}
        @warn={{@warn}}
      ><:helperText>Helper</:helperText><:invalidText
        >Invalid</:invalidText><:warnText>Warning</:warnText></NumberInput>
    </template>,
  ],
  [
    'Select',
    <template>
      <Select
        @labelText="Field"
        @invalid={{@invalid}}
        @warn={{@warn}}
        @helperText="Helper"
        @invalidText="Invalid"
        @warnText="Warning"
      ><:default as |SelectItem|><SelectItem
            @text="One"
            @value="1"
          /></:default></Select>
    </template>,
    <template>
      <Select @labelText="Field" @invalid={{@invalid}} @warn={{@warn}}><:default
          as |SelectItem|
        ><SelectItem @text="One" @value="1" /></:default><:helperText
        >Helper</:helperText><:invalidText>Invalid</:invalidText><:warnText
        >Warning</:warnText></Select>
    </template>,
  ],
  [
    'SelectInline',
    <template>
      <Select
        @labelText="Field"
        @inline={{true}}
        @invalid={{@invalid}}
        @warn={{@warn}}
        @helperText="Helper"
        @invalidText="Invalid"
        @warnText="Warning"
      ><:default as |SelectItem|><SelectItem
            @text="One"
            @value="1"
          /></:default></Select>
    </template>,
    <template>
      <Select
        @labelText="Field"
        @inline={{true}}
        @invalid={{@invalid}}
        @warn={{@warn}}
      ><:default as |SelectItem|><SelectItem
            @text="One"
            @value="1"
          /></:default><:helperText>Helper</:helperText><:invalidText
        >Invalid</:invalidText><:warnText>Warning</:warnText></Select>
    </template>,
  ],
  [
    'Checkbox',
    <template>
      <Checkbox
        @labelText="Field"
        @invalid={{@invalid}}
        @warn={{@warn}}
        @helperText="Helper"
        @invalidText="Invalid"
        @warnText="Warning"
      />
    </template>,
    <template>
      <Checkbox
        @labelText="Field"
        @invalid={{@invalid}}
        @warn={{@warn}}
      ><:helperText>Helper</:helperText><:invalidText
        >Invalid</:invalidText><:warnText>Warning</:warnText></Checkbox>
    </template>,
  ],
  [
    'CheckboxGroup',
    <template>
      <CheckboxGroup
        @legendText="Field"
        @invalid={{@invalid}}
        @warn={{@warn}}
        @helperText="Helper"
        @invalidText="Invalid"
        @warnText="Warning"
      ><:default as |Item|><Item @labelText="One" /></:default></CheckboxGroup>
    </template>,
    <template>
      <CheckboxGroup
        @legendText="Field"
        @invalid={{@invalid}}
        @warn={{@warn}}
      ><:default as |Item|><Item @labelText="One" /></:default><:helperText
        >Helper</:helperText><:invalidText>Invalid</:invalidText><:warnText
        >Warning</:warnText></CheckboxGroup>
    </template>,
  ],
  [
    'RadioButtonGroup',
    <template>
      <RadioButtonGroup
        @legendText="Field"
        @invalid={{@invalid}}
        @warn={{@warn}}
        @helperText="Helper"
        @invalidText="Invalid"
        @warnText="Warning"
      ><:default as |Item|><Item
            @labelText="One"
            @value="1"
          /></:default></RadioButtonGroup>
    </template>,
    <template>
      <RadioButtonGroup
        @legendText="Field"
        @invalid={{@invalid}}
        @warn={{@warn}}
      ><:default as |Item|><Item
            @labelText="One"
            @value="1"
          /></:default><:helperText>Helper</:helperText><:invalidText
        >Invalid</:invalidText><:warnText>Warning</:warnText></RadioButtonGroup>
    </template>,
  ],
  [
    'DatePickerInput',
    <template>
      <DatePickerInput
        @labelText="Field"
        @invalid={{@invalid}}
        @warn={{@warn}}
        @helperText="Helper"
        @invalidText="Invalid"
        @warnText="Warning"
      />
    </template>,
    <template>
      <DatePickerInput
        @labelText="Field"
        @invalid={{@invalid}}
        @warn={{@warn}}
      ><:helperText>Helper</:helperText><:invalidText
        >Invalid</:invalidText><:warnText>Warning</:warnText></DatePickerInput>
    </template>,
  ],
  [
    'Dropdown',
    <template>
      <Dropdown
        @items={{items}}
        @label="Choose"
        @titleText="Field"
        @invalid={{@invalid}}
        @warn={{@warn}}
        @helperText="Helper"
        @invalidText="Invalid"
        @warnText="Warning"
      />
    </template>,
    <template>
      <Dropdown
        @items={{items}}
        @label="Choose"
        @titleText="Field"
        @invalid={{@invalid}}
        @warn={{@warn}}
      ><:helperText>Helper</:helperText><:invalidText
        >Invalid</:invalidText><:warnText>Warning</:warnText></Dropdown>
    </template>,
  ],
  [
    'ComboBox',
    <template>
      <ComboBox
        @items={{items}}
        @titleText="Field"
        @invalid={{@invalid}}
        @warn={{@warn}}
        @helperText="Helper"
        @invalidText="Invalid"
        @warnText="Warning"
      />
    </template>,
    <template>
      <ComboBox
        @items={{items}}
        @titleText="Field"
        @invalid={{@invalid}}
        @warn={{@warn}}
      ><:helperText>Helper</:helperText><:invalidText
        >Invalid</:invalidText><:warnText>Warning</:warnText></ComboBox>
    </template>,
  ],
  [
    'MultiSelect',
    <template>
      <MultiSelect
        @items={{items}}
        @label="Choose"
        @titleText="Field"
        @invalid={{@invalid}}
        @warn={{@warn}}
        @helperText="Helper"
        @invalidText="Invalid"
        @warnText="Warning"
      />
    </template>,
    <template>
      <MultiSelect
        @items={{items}}
        @label="Choose"
        @titleText="Field"
        @invalid={{@invalid}}
        @warn={{@warn}}
      ><:helperText>Helper</:helperText><:invalidText
        >Invalid</:invalidText><:warnText>Warning</:warnText></MultiSelect>
    </template>,
  ],
  [
    'FilterableMultiSelect',
    <template>
      <FilterableMultiSelect
        @items={{items}}
        @titleText="Field"
        @invalid={{@invalid}}
        @warn={{@warn}}
        @helperText="Helper"
        @invalidText="Invalid"
        @warnText="Warning"
      />
    </template>,
    <template>
      <FilterableMultiSelect
        @items={{items}}
        @titleText="Field"
        @invalid={{@invalid}}
        @warn={{@warn}}
      ><:helperText>Helper</:helperText><:invalidText
        >Invalid</:invalidText><:warnText
        >Warning</:warnText></FilterableMultiSelect>
    </template>,
  ],
  [
    'RadioButton',
    <template>
      <RadioButton
        @labelText="Field"
        @value="1"
        @invalid={{@invalid}}
        @warn={{@warn}}
        @invalidText="Invalid"
        @warnText="Warning"
      />
    </template>,
    <template>
      <RadioButton
        @labelText="Field"
        @value="1"
        @invalid={{@invalid}}
        @warn={{@warn}}
      ><:invalidText>Invalid</:invalidText><:warnText
        >Warning</:warnText></RadioButton>
    </template>,
  ],
  [
    'Slider',
    <template>
      <Slider
        @labelText="Field"
        @min={{0}}
        @max={{10}}
        @value={{5}}
        @invalid={{@invalid}}
        @warn={{@warn}}
        @invalidText="Invalid"
        @warnText="Warning"
      />
    </template>,
    <template>
      <Slider
        @labelText="Field"
        @min={{0}}
        @max={{10}}
        @value={{5}}
        @invalid={{@invalid}}
        @warn={{@warn}}
      ><:invalidText>Invalid</:invalidText><:warnText
        >Warning</:warnText></Slider>
    </template>,
  ],
  [
    'TimePicker',
    <template>
      <TimePicker
        @labelText="Field"
        @invalid={{@invalid}}
        @warning={{@warn}}
        @invalidText="Invalid"
        @warningText="Warning"
      />
    </template>,
    <template>
      <TimePicker
        @labelText="Field"
        @invalid={{@invalid}}
        @warning={{@warn}}
      ><:invalidText>Invalid</:invalidText><:warningText
        >Warning</:warningText></TimePicker>
    </template>,
  ],
  [
    'PreviewDatePickerInput',
    <template>
      <PreviewDatePicker @datePickerType="single" as |Input|><Input
          @labelText="Field"
          @invalid={{@invalid}}
          @warn={{@warn}}
          @helperText="Helper"
          @invalidText="Invalid"
          @warnText="Warning"
        /></PreviewDatePicker>
    </template>,
    <template>
      <PreviewDatePicker @datePickerType="single" as |Input|><Input
          @labelText="Field"
          @invalid={{@invalid}}
          @warn={{@warn}}
        ><:helperText>Helper</:helperText><:invalidText
          >Invalid</:invalidText><:warnText
          >Warning</:warnText></Input></PreviewDatePicker>
    </template>,
  ],
];

// The ids its descriptions and error messages point at.
const messageIds = (element: Element) =>
  ['aria-describedby', 'aria-errormessage'].flatMap((name) =>
    [...element.querySelectorAll(`[${name}]`)].flatMap((field) =>
      field.getAttribute(name)!.split(' '),
    ),
  );

// Its markup, with the generated ids made the same.
const markup = (element: Element) =>
  element.innerHTML
    .replace(/ember\d+/g, 'ember')
    .replace(/<!--.*?-->/g, '')
    .replace(/\s+/g, ' ');

module('Integration | Component | field texts', (hooks) => {
  setupRenderingTest(hooks);

  for (const [name, WithArgs, WithBlocks] of fields) {
    test(`${name}: its texts can be blocks`, async function (assert) {
      for (const state of [{}, { invalid: true }, { warn: true }]) {
        await render(
          <template>
            <div id="args"><WithArgs
                @invalid={{state.invalid}}
                @warn={{state.warn}}
              /></div>
            <div id="blocks"><WithBlocks
                @invalid={{state.invalid}}
                @warn={{state.warn}}
              /></div>
          </template>,
        );

        assert.strictEqual(
          markup(find('#blocks')!),
          markup(find('#args')!),
          `the same markup, ${JSON.stringify(state)}`,
        );

        for (const id of messageIds(find('#blocks')!)) {
          assert.dom(`#${id}`).exists(JSON.stringify(state));
        }
      }
    });
  }

  test('a block takes markup, and the place of the argument', async function (assert) {
    await render(
      <template>
        <TextInput @helperText="From the argument" @labelText="Token">
          <:helperText>Used to sign the request.
            <a href="https://example.com">Learn more</a></:helperText>
        </TextInput>
      </template>,
    );

    const id = find('input')!.getAttribute('aria-describedby');

    assert.dom(`#${id}`).hasText('Used to sign the request. Learn more');
    assert.dom(`#${id} a`).hasAttribute('href', 'https://example.com');
  });
});
