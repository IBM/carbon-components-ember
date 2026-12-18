import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click } from '@ember/test-helpers';
import RadioButton from '#src/components/radio-button.gts';
import RadioButtonGroup from '#src/components/radio-button/radio-button-group.gts';
import { tracked } from '@glimmer/tracking';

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

  test('RadioButtonGroup should disable all radio buttons when disabled', async function (assert) {
    await render(
      <template>
        <RadioButtonGroup @disabled={{true}} as |Radio|>
          <Radio @value="a" @labelText="A" />
          <Radio @value="b" @labelText="B" />
        </RadioButtonGroup>
      </template>,
    );

    const inputs = document.querySelectorAll('.cds--radio-button-group input');

    assert.dom(inputs[0]).isDisabled();
    assert.dom(inputs[1]).isDisabled();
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
