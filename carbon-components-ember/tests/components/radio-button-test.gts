import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click, settled } from '@ember/test-helpers';
import RadioButton from '#src/components/radio-button.gts';
import RadioButtonGroup from '#src/components/radio-button/radio-button-group.gts';
import { tracked } from '@glimmer/tracking';

import type { Value } from '#src/components/radio-button.gts';

function setValue(target: { value: unknown }, value: unknown) {
  target.value = value;
}

module('Integration | Component | RadioButton', (hooks) => {
  setupRenderingTest(hooks);

  test('should render a labelled radio button', async function (assert) {
    await render(<template><RadioButton @labelText="Option" /></template>);

    assert.dom('.cds--radio-button-wrapper').exists();
    assert.dom('input.cds--radio-button').exists();
    assert.dom('.cds--radio-button__label-text').hasText('Option');
  });

  test('should render label from block content', async function (assert) {
    await render(
      <template>
        <RadioButton @labelText="ignored">Block label</RadioButton>
      </template>,
    );

    assert.dom('.cds--radio-button__label-text').hasText('Block label');
  });

  test('renders no label text without @labelText or a block, as in Carbon React', async function (assert) {
    await render(<template><RadioButton aria-label="Pick" /></template>);

    assert.dom('.cds--radio-button__label-text').doesNotExist();
    assert.dom('.cds--radio-button__appearance').exists();
  });

  test('should respect the checked argument', async function (assert) {
    await render(<template><RadioButton @checked={{true}} /></template>);

    assert.dom('input.cds--radio-button').isChecked();
  });

  test('should respect the disabled argument', async function (assert) {
    await render(<template><RadioButton @disabled={{true}} /></template>);

    assert.dom('input.cds--radio-button').isDisabled();
  });

  test('a read-only radio button is readonly, unless it is disabled', async function (assert) {
    await render(<template><RadioButton @readOnly={{true}} /></template>);
    assert.dom('input.cds--radio-button').hasAttribute('readonly');

    await render(
      <template>
        <RadioButton @disabled={{true}} @readOnly={{true}} />
      </template>,
    );
    assert
      .dom('input.cds--radio-button')
      .isDisabled()
      .doesNotHaveAttribute('readonly');
  });

  test('should hide the label visually when hideLabel is set', async function (assert) {
    await render(
      <template>
        <RadioButton @labelText="Hidden" @hideLabel={{true}} />
      </template>,
    );

    assert
      .dom('.cds--radio-button__label-text')
      .hasClass('cds--visually-hidden');
  });

  test('should add the label-left wrapper class when labelPosition is left', async function (assert) {
    await render(<template><RadioButton @labelPosition="left" /></template>);

    assert.dom('.cds--radio-button-wrapper--label-left').exists();
  });

  test('should call onChange with the value, name, and event when clicked', async function (assert) {
    let receivedValue;
    let receivedName;

    const handleChange = (value: unknown, name: string | undefined) => {
      receivedValue = value;
      receivedName = name;
    };

    await render(
      <template>
        <RadioButton
          @value="my-value"
          @name="my-name"
          @onChange={{handleChange}}
        />
      </template>,
    );

    await click('input.cds--radio-button');

    assert.strictEqual(receivedValue, 'my-value');
    assert.strictEqual(receivedName, 'my-name');
  });

  test('RadioButtonGroup should render a legend and only allow one selection', async function (assert) {
    await render(
      <template>
        <RadioButtonGroup @legendText="Choose one" as |Radio|>
          <Radio @value="a" @labelText="A" />
          <Radio @value="b" @labelText="B" />
        </RadioButtonGroup>
      </template>,
    );

    assert.dom('legend.cds--label').hasText('Choose one');

    const inputs = document.querySelectorAll('.cds--radio-button-group input');

    assert.strictEqual(inputs.length, 2);

    await click(inputs[0] as Element);
    assert.dom(inputs[0]).isChecked();
    assert.dom(inputs[1]).isNotChecked();

    await click(inputs[1] as Element);
    assert.dom(inputs[0]).isNotChecked();
    assert.dom(inputs[1]).isChecked();
  });

  test('RadioButtonGroup should respect defaultChecked on a child', async function (assert) {
    await render(
      <template>
        <RadioButtonGroup as |Radio|>
          <Radio @value="a" @labelText="A" @defaultChecked={{true}} />
          <Radio @value="b" @labelText="B" />
        </RadioButtonGroup>
      </template>,
    );

    const inputs = document.querySelectorAll('.cds--radio-button-group input');

    assert.dom(inputs[0]).isChecked();
    assert.dom(inputs[1]).isNotChecked();
  });

  test('RadioButtonGroup should call onChange with the selected value', async function (assert) {
    const selected = tracked<string | undefined>(undefined);

    await render(
      <template>
        <RadioButtonGroup @onChange={{fn setValue selected}} as |Radio|>
          <Radio @value="a" @labelText="A" />
          <Radio @value="b" @labelText="B" />
        </RadioButtonGroup>
      </template>,
    );

    const inputs = document.querySelectorAll('.cds--radio-button-group input');

    await click(inputs[1] as Element);

    assert.strictEqual(selected.value, 'b');
  });

  test("a radio button's own @onChange runs as well as the group's, once each", async function (assert) {
    const calls: string[] = [];
    const onGroupChange = (value: Value) => calls.push(`group ${value}`);
    const onRadioChange = (value: Value) => calls.push(`radio ${value}`);

    await render(
      <template>
        <RadioButtonGroup @onChange={{onGroupChange}} as |Radio|>
          <Radio @value="a" @labelText="A" />
          <Radio @value="b" @labelText="B" @onChange={{onRadioChange}} />
        </RadioButtonGroup>
      </template>,
    );

    await click('input[value="b"]');

    assert.deepEqual(calls, ['group b', 'radio b']);
    assert.dom('input[value="b"]').isChecked();
  });

  test('RadioButtonGroup should apply the vertical orientation class', async function (assert) {
    await render(
      <template>
        <RadioButtonGroup @orientation="vertical" as |Radio|>
          <Radio @value="a" @labelText="A" />
        </RadioButtonGroup>
      </template>,
    );

    assert.dom('.cds--radio-button-group--vertical').exists();
  });

  test('RadioButtonGroup disables its radio buttons through the fieldset', async function (assert) {
    await render(
      <template>
        <RadioButtonGroup @disabled={{true}} as |Radio|>
          <Radio @value="a" @labelText="A" />
          <Radio @value="b" @labelText="B" />
        </RadioButtonGroup>
      </template>,
    );

    assert.dom('fieldset').isDisabled();

    const inputs = document.querySelectorAll('.cds--radio-button-group input');

    assert.dom(inputs[0]).doesNotHaveAttribute('disabled');
    assert.dom(inputs[1]).doesNotHaveAttribute('disabled');
    assert.true(inputs[0]?.matches(':disabled'), 'the fieldset disables it');
  });

  test('a radio button defaults its value to an empty string', async function (assert) {
    let received: unknown;
    const onChange = (value: unknown) => (received = value);

    await render(<template><RadioButton @onChange={{onChange}} /></template>);

    assert.dom('input').hasAttribute('value', '');

    await click('input');

    assert.strictEqual(received, '');
  });

  test('a radio button without a value is the group selection when that is empty', async function (assert) {
    await render(
      <template>
        <RadioButtonGroup @valueSelected="" as |Radio|>
          <Radio @labelText="None" />
          <Radio @value="a" @labelText="A" />
        </RadioButtonGroup>
      </template>,
    );

    assert.dom('input[value=""]').isChecked();
    assert.dom('input[value="a"]').isNotChecked();
  });

  test('a radio button shows its invalid and warning texts', async function (assert) {
    await render(
      <template>
        <RadioButton
          @id="r1"
          @labelText="A"
          @invalid={{true}}
          @invalidText="Invalid"
          @warn={{true}}
          @warnText="Warn"
        />
      </template>,
    );

    assert
      .dom('.cds--radio-button-wrapper')
      .hasClass('cds--radio-button-wrapper--invalid')
      .doesNotHaveClass('cds--radio-button-wrapper--warning');
    assert
      .dom('.cds--radio-button-wrapper > .cds--form-requirement')
      .hasAttribute('id', 'r1-error-msg')
      .hasText('Invalid');

    await render(
      <template>
        <RadioButton @id="r1" @labelText="A" @warn={{true}} @warnText="Warn" />
      </template>,
    );

    assert
      .dom('.cds--radio-button-wrapper')
      .hasClass('cds--radio-button-wrapper--warning');
    assert
      .dom('.cds--form-requirement')
      .hasAttribute('id', 'r1-warn-msg')
      .hasText('Warn');
  });

  test('a read-only or disabled radio button shows no invalid text', async function (assert) {
    await render(
      <template>
        <RadioButton
          @labelText="A"
          @invalid={{true}}
          @invalidText="Invalid"
          @readOnly={{true}}
        />
      </template>,
    );

    assert.dom('.cds--form-requirement').doesNotExist();
    assert
      .dom('.cds--radio-button-wrapper')
      .doesNotHaveClass('cds--radio-button-wrapper--invalid');

    await render(
      <template>
        <RadioButton
          @labelText="A"
          @warn={{true}}
          @warnText="Warn"
          @disabled={{true}}
        />
      </template>,
    );

    assert.dom('.cds--form-requirement').doesNotExist();
  });

  test('a radio button does not take its label position from the group', async function (assert) {
    await render(
      <template>
        <RadioButtonGroup @labelPosition="left" as |Radio|>
          <Radio @value="a" @labelText="A" />
        </RadioButtonGroup>
      </template>,
    );

    assert.dom('.cds--radio-button-group--label-left').exists();
    assert.dom('.cds--radio-button-wrapper--label-left').doesNotExist();
  });

  test('RadioButtonGroup adds the orientation class only when vertical', async function (assert) {
    await render(
      <template>
        <RadioButtonGroup as |Radio|><Radio @value="a" /></RadioButtonGroup>
      </template>,
    );

    assert
      .dom('fieldset')
      .doesNotHaveClass('cds--radio-button-group--horizontal');
    assert
      .dom('fieldset')
      .doesNotHaveClass('cds--radio-button-group--vertical');
  });

  test('RadioButtonGroup renders its legend only with legend text', async function (assert) {
    await render(
      <template>
        <RadioButtonGroup as |Radio|><Radio @value="a" /></RadioButtonGroup>
      </template>,
    );

    assert.dom('legend').doesNotExist();
  });

  test('RadioButtonGroup wraps its fieldset in a form item with its className', async function (assert) {
    await render(
      <template>
        <RadioButtonGroup
          @className="mine"
          class="inner"
          data-test-group
          as |Radio|
        >
          <Radio @value="a" />
        </RadioButtonGroup>
      </template>,
    );

    assert.dom('.cds--form-item.mine > fieldset').hasClass('inner');
    assert.dom('fieldset').hasAttribute('data-test-group');
    assert.dom('.cds--form-item').doesNotHaveAttribute('data-test-group');
  });

  test('RadioButtonGroup shows helper text until it is invalid or warning', async function (assert) {
    await render(
      <template>
        <RadioButtonGroup @helperText="Help" as |Radio|>
          <Radio @value="a" />
        </RadioButtonGroup>
      </template>,
    );

    assert.dom('.cds--form__helper-text').hasText('Help');

    const id = document.querySelector('.cds--form__helper-text')?.id;

    assert.dom('fieldset').hasAttribute('aria-describedby', id as string);

    await render(
      <template>
        <RadioButtonGroup @helperText="Help" @warn={{true}} as |Radio|>
          <Radio @value="a" />
        </RadioButtonGroup>
      </template>,
    );

    assert.dom('.cds--form__helper-text').doesNotExist();
    assert.dom('fieldset').doesNotHaveAttribute('aria-describedby');
  });

  test('RadioButtonGroup shows its invalid and warning texts with an icon', async function (assert) {
    await render(
      <template>
        <RadioButtonGroup
          @invalid={{true}}
          @invalidText="Invalid"
          @warn={{true}}
          @warnText="Warn"
          as |Radio|
        >
          <Radio @value="a" />
        </RadioButtonGroup>
      </template>,
    );

    assert
      .dom('fieldset')
      .hasClass('cds--radio-button-group--invalid')
      .doesNotHaveClass('cds--radio-button-group--warning')
      .hasAttribute('data-invalid', 'true');
    assert
      .dom(
        '.cds--radio-button__validation-msg .cds--radio-button__invalid-icon',
      )
      .exists();
    assert
      .dom('.cds--radio-button__validation-msg .cds--form-requirement')
      .hasText('Invalid');

    await render(
      <template>
        <RadioButtonGroup @warn={{true}} @warnText="Warn" as |Radio|>
          <Radio @value="a" />
        </RadioButtonGroup>
      </template>,
    );

    assert.dom('fieldset').hasClass('cds--radio-button-group--warning');
    assert.dom('.cds--radio-button__invalid-icon--warning').exists();
    assert.dom('.cds--form-requirement').hasText('Warn');
  });

  test('a read-only group keeps its selection', async function (assert) {
    const calls: unknown[] = [];
    const onChange = (value: unknown) => calls.push(value);

    await render(
      <template>
        <RadioButtonGroup
          @readOnly={{true}}
          @defaultSelected="a"
          @onChange={{onChange}}
          as |Radio|
        >
          <Radio @value="a" @labelText="A" />
          <Radio @value="b" @labelText="B" />
        </RadioButtonGroup>
      </template>,
    );

    assert.dom('fieldset').hasClass('cds--radio-button-group--readonly');

    await click('input[value="b"]');

    assert.dom('input[value="a"]').isChecked();
    assert.dom('input[value="b"]').isNotChecked();
    assert.deepEqual(calls, []);
  });

  test("a read-only group keeps a radio button's own selection, and calls no @onChange", async function (assert) {
    const calls: string[] = [];
    const onGroupChange = (value: Value) => calls.push(`group ${value}`);
    const onRadioChange = (value: Value) => calls.push(`radio ${value}`);

    await render(
      <template>
        <RadioButtonGroup
          @readOnly={{true}}
          @onChange={{onGroupChange}}
          as |Radio|
        >
          <Radio @value="a" @labelText="A" @defaultChecked={{true}} />
          <Radio @value="b" @labelText="B" @onChange={{onRadioChange}} />
        </RadioButtonGroup>
      </template>,
    );

    await click('input[value="b"]');
    await click('input[value="b"] + label');

    assert.dom('input[value="a"]').isChecked();
    assert.dom('input[value="b"]').isNotChecked();
    assert.deepEqual(calls, []);
  });

  test('a group whose @valueSelected stays put still reports each change', async function (assert) {
    const calls: Value[] = [];
    const onChange = (value: Value) => calls.push(value);

    await render(
      <template>
        <RadioButtonGroup @valueSelected="a" @onChange={{onChange}} as |Radio|>
          <Radio @value="a" @labelText="A" />
          <Radio @value="b" @labelText="B" />
        </RadioButtonGroup>
      </template>,
    );

    await click('input[value="b"]');
    assert.dom('input[value="b"]').isChecked();

    await click('input[value="a"]');
    assert.dom('input[value="a"]').isChecked();
    assert.deepEqual(calls, ['b', 'a']);
  });

  test("a group's selection wins over a radio button's own @checked, as in Carbon React", async function (assert) {
    const selected = tracked<string | undefined>(undefined);

    await render(
      <template>
        <RadioButtonGroup @valueSelected={{selected.value}} as |Radio|>
          <Radio @value="a" @labelText="A" @checked={{true}} />
          <Radio @value="b" @labelText="B" />
        </RadioButtonGroup>
      </template>,
    );

    assert
      .dom('input[value="a"]')
      .isChecked('it counts while the group has no selection');

    await click('input[value="b"]');
    assert.dom('input[value="b"]').isChecked();

    selected.value = 'a';
    await settled();
    assert.dom('input[value="a"]').isChecked();
    assert.dom('input[value="b"]').isNotChecked();
  });

  test('renders an AI label after a radio button label and after the group legend', async function (assert) {
    await render(
      <template>
        <RadioButtonGroup @legendText="Group" @name="ai-label">
          <:decorator as |AILabel|><AILabel /></:decorator>
          <:default as |Radio|>
            <Radio @labelText="Option" @value="one">
              <:decorator as |AILabel|><AILabel /></:decorator>
            </Radio>
          </:default>
        </RadioButtonGroup>
      </template>,
    );

    assert
      .dom('.cds--radio-button-group')
      .hasClass('cds--radio-button-group--decorator');
    assert
      .dom('legend .cds--ai-label')
      .doesNotExist('the AI label is not inside the legend');
    assert
      .dom('.cds--radio-button-group-inner--decorator .cds--ai-label__button')
      .hasClass('cds--ai-label__button--mini')
      .hasClass('cds--ai-label__button--default');
    assert
      .dom('.cds--radio-button-wrapper')
      .hasClass('cds--radio-button-wrapper--decorator');
    assert
      .dom('.cds--radio-button__label .cds--ai-label')
      .doesNotExist('the AI label is not inside the label');
    assert
      .dom(
        '.cds--radio-button-wrapper-inner--decorator .cds--ai-label__button--mini',
      )
      .exists();
  });

  test('renders its AI label only with a label, as in Carbon React', async function (assert) {
    await render(
      <template>
        <RadioButton aria-label="Pick">
          <:decorator as |AILabel|><AILabel /></:decorator>
        </RadioButton>
      </template>,
    );

    assert
      .dom('.cds--radio-button-wrapper')
      .hasClass('cds--radio-button-wrapper--decorator');
    assert.dom('.cds--radio-button-wrapper-inner--decorator').doesNotExist();
  });

  test('attributes and {{on "click"}} go on the <input>, @className on the wrapper', async function (assert) {
    let clicks = 0;
    const onClick = () => clicks++;

    await render(
      <template>
        <RadioButton
          @labelText="A"
          @value="a"
          @className="my-field"
          class="my-input"
          data-test-choice
          {{on "click" onClick}}
        />
      </template>,
    );

    assert.dom('.cds--radio-button-wrapper').hasClass('my-field');
    assert
      .dom('input.cds--radio-button')
      .hasClass('my-input')
      .hasAttribute('data-test-choice');
    await click('input.cds--radio-button');
    assert.strictEqual(clicks, 1);
  });

  test('a name attribute does not take a radio button out of its group', async function (assert) {
    await render(
      <template>
        <RadioButtonGroup @name="size" as |Radio|>
          <Radio @value="s" @labelText="Small" name="other" />
          <Radio @value="m" @labelText="Medium" />
        </RadioButtonGroup>
      </template>,
    );

    assert.dom('input[value="s"]').hasAttribute('name', 'size');
  });

  test('passes a disabled attribute to the input', async function (assert) {
    await render(
      <template><RadioButton @labelText="Option" disabled /></template>,
    );

    assert.dom('input.cds--radio-button').isDisabled();
  });
});
