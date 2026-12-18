import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, render } from '@ember/test-helpers';
import ComboBox from '#src/components/combo-box.gts';
import FluidComboBox from '#src/components/fluid-combo-box.gts';
import FluidComboBoxSkeleton from '#src/components/fluid-combo-box-skeleton.gts';

module('Integration | Component | FluidComboBox', (hooks) => {
  setupRenderingTest(hooks);

  const items = ['Option 1', 'Option 2', 'Option 3'];

  test('renders a combo box in the fluid style, with a divider under the field', async function (assert) {
    await render(
      <template>
        <FluidComboBox
          @titleText="Label"
          @items={{items}}
          @className="my-combo-box"
        />
      </template>,
    );

    assert
      .dom('.cds--list-box__wrapper')
      .hasClass('cds--list-box__wrapper--fluid')
      .hasClass('my-combo-box')
      .doesNotHaveClass('cds--list-box__wrapper--fluid--condensed')
      .doesNotHaveClass('cds--list-box__wrapper--fluid--invalid');
    assert
      .dom('.cds--list-box + hr.cds--list-box__divider')
      .exists('the divider follows the list box');
  });

  test('a ComboBox that is not fluid has no divider', async function (assert) {
    await render(
      <template><ComboBox @titleText="Label" @items={{items}} /></template>,
    );

    assert.dom('.cds--list-box__divider').doesNotExist();
    assert
      .dom('.cds--list-box__wrapper')
      .doesNotHaveClass('cds--list-box__wrapper--fluid');
  });

  test('@isCondensed adds the condensed class', async function (assert) {
    await render(
      <template>
        <FluidComboBox
          @titleText="Label"
          @items={{items}}
          @isCondensed={{true}}
        />
      </template>,
    );

    assert
      .dom('.cds--list-box__wrapper')
      .hasClass('cds--list-box__wrapper--fluid')
      .hasClass('cds--list-box__wrapper--fluid--condensed');
  });

  test('the invalid text goes after the divider, and the wrapper is marked', async function (assert) {
    await render(
      <template>
        <FluidComboBox
          @titleText="Label"
          @items={{items}}
          @invalid={{true}}
          @invalidText="Invalid value"
        />
      </template>,
    );

    assert
      .dom('.cds--list-box__wrapper')
      .hasClass('cds--list-box__wrapper--fluid--invalid');
    assert
      .dom('hr.cds--list-box__divider + .cds--form-requirement')
      .hasText('Invalid value');
  });

  test('the warning text goes after the divider', async function (assert) {
    await render(
      <template>
        <FluidComboBox
          @titleText="Label"
          @items={{items}}
          @warn={{true}}
          @warnText="Warning message"
        />
      </template>,
    );

    assert
      .dom('.cds--list-box__wrapper')
      .doesNotHaveClass('cds--list-box__wrapper--fluid--invalid');
    assert
      .dom('hr.cds--list-box__divider + .cds--form-requirement')
      .hasText('Warning message');
  });

  test('leaves out the helper text, as Carbon React does', async function (assert) {
    await render(
      <template>
        <FluidComboBox
          @titleText="Label"
          @items={{items}}
          @helperText="Helper"
        />
      </template>,
    );

    assert.dom('.cds--form__helper-text').doesNotExist();
    assert.dom('input').doesNotHaveAttribute('aria-describedby');
  });

  test('passes its arguments and attributes to the ComboBox', async function (assert) {
    const changes: Array<string | null | undefined> = [];

    const onChange = (data: { selectedItem: string | null | undefined }) => {
      changes.push(data.selectedItem);
    };

    await render(
      <template>
        <FluidComboBox
          @id="field"
          @titleText="Label"
          @items={{items}}
          placeholder="Filter"
          @initialSelectedItem="Option 2"
          @onChange={{onChange}}
          data-test-field
        />
      </template>,
    );

    assert
      .dom('#field')
      .hasValue('Option 2')
      .hasAttribute('placeholder', 'Filter')
      .hasAttribute('data-test-field');
    await click('#field');
    await click('[role="option"]:nth-child(3)');
    assert.deepEqual(changes, ['Option 3']);
  });

  test('@disabled reaches the input', async function (assert) {
    await render(
      <template>
        <FluidComboBox
          @id="off"
          @titleText="Label"
          @items={{items}}
          @disabled={{true}}
        />
      </template>,
    );

    assert.dom('#off').isDisabled();
  });

  test('yields the AI label to :decorator', async function (assert) {
    await render(
      <template>
        <FluidComboBox @titleText="Label" @items={{items}}>
          <:decorator as |AILabel|><AILabel /></:decorator>
        </FluidComboBox>
      </template>,
    );

    assert
      .dom('.cds--list-box__wrapper')
      .hasClass('cds--list-box__wrapper--decorator');
    assert
      .dom(
        '.cds--list-box__inner-wrapper--decorator .cds--ai-label__button--mini',
      )
      .exists();
  });

  test('yields each item to the block, with or without :decorator', async function (assert) {
    await render(
      <template>
        <FluidComboBox @id="with-label" @titleText="Label" @items={{items}}>
          <:default as |item|>Item {{item}}</:default>
          <:decorator as |AILabel|><AILabel /></:decorator>
        </FluidComboBox>
        <FluidComboBox
          @id="plain"
          @titleText="Label"
          @items={{items}}
          as |item|
        >
          Custom
          {{item}}
        </FluidComboBox>
      </template>,
    );

    assert
      .dom('.cds--list-box__wrapper--decorator')
      .exists({ count: 1 }, 'only the first has a decorator');
    await click('#with-label');
    assert
      .dom('#with-label-menu [role="option"]:nth-child(1)')
      .hasText('Item Option 1');
    await click('#plain');
    assert
      .dom('#plain-menu [role="option"]:nth-child(1)')
      .hasText('Custom Option 1');
  });

  module('FluidComboBoxSkeleton', function () {
    test('renders a skeleton in a fluid wrapper', async function (assert) {
      await render(
        <template><FluidComboBoxSkeleton class="my-skeleton" /></template>,
      );

      assert.dom('.cds--list-box__wrapper--fluid').hasClass('my-skeleton');
      assert
        .dom(
          '.cds--list-box__wrapper--fluid > .cds--skeleton.cds--list-box > span.cds--list-box__label + .cds--list-box__field',
        )
        .exists();
    });
  });
});
