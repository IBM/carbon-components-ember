import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, render } from '@ember/test-helpers';
import MultiSelect from '#src/components/multi-select.gts';
import FluidMultiSelect from '#src/components/fluid-multi-select.gts';
import FluidMultiSelectSkeleton from '#src/components/fluid-multi-select-skeleton.gts';

module('Integration | Component | FluidMultiSelect', (hooks) => {
  setupRenderingTest(hooks);

  const items = ['Option 1', 'Option 2', 'Option 3'];

  test('renders a multi select in the fluid style, with a divider under the field', async function (assert) {
    await render(
      <template>
        <FluidMultiSelect
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
          class="my-multi-select"
        />
      </template>,
    );

    assert
      .dom('.cds--multi-select__wrapper')
      .hasClass('cds--list-box__wrapper--fluid')
      .hasClass('my-multi-select')
      .doesNotHaveClass('cds--multi-select--filterable__wrapper')
      .doesNotHaveClass('cds--list-box__wrapper--fluid--condensed')
      .doesNotHaveClass('cds--list-box__wrapper--fluid--invalid');
    assert
      .dom('.cds--list-box + hr.cds--list-box__divider')
      .exists('the divider follows the list box');
  });

  test('a MultiSelect that is not fluid has no divider', async function (assert) {
    await render(
      <template>
        <MultiSelect @titleText="Label" @label="Choose" @items={{items}} />
      </template>,
    );

    assert.dom('.cds--list-box__divider').doesNotExist();
    assert
      .dom('.cds--list-box__wrapper')
      .doesNotHaveClass('cds--list-box__wrapper--fluid');
  });

  test('@isCondensed adds the condensed class', async function (assert) {
    await render(
      <template>
        <FluidMultiSelect
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
          @isCondensed={{true}}
        />
      </template>,
    );

    assert
      .dom('.cds--multi-select__wrapper')
      .hasClass('cds--list-box__wrapper--fluid')
      .hasClass('cds--list-box__wrapper--fluid--condensed');
  });

  test('the invalid text goes after the divider, and the wrapper is marked', async function (assert) {
    await render(
      <template>
        <FluidMultiSelect
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
          @invalid={{true}}
          @invalidText="Invalid value"
        />
      </template>,
    );

    assert
      .dom('.cds--multi-select__wrapper')
      .hasClass('cds--list-box__wrapper--fluid--invalid');
    assert
      .dom('hr.cds--list-box__divider + .cds--form-requirement')
      .hasText('Invalid value');
  });

  test('the warning text goes after the divider', async function (assert) {
    await render(
      <template>
        <FluidMultiSelect
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
          @warn={{true}}
          @warnText="Warning message"
        />
      </template>,
    );

    assert
      .dom('.cds--multi-select__wrapper')
      .doesNotHaveClass('cds--list-box__wrapper--fluid--invalid');
    assert
      .dom('hr.cds--list-box__divider + .cds--form-requirement')
      .hasText('Warning message');
  });

  test('passes its arguments to the MultiSelect', async function (assert) {
    const changes: string[][] = [];

    const onChange = (data: { selectedItems: string[] }) => {
      changes.push(data.selectedItems);
    };

    await render(
      <template>
        <FluidMultiSelect
          @id="field"
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
          @initialSelectedItems={{array "Option 2"}}
          @onChange={{onChange}}
        />
      </template>,
    );

    assert.dom('.cds--tag__label').hasText('1');
    await click('.cds--list-box__field');
    await click('[role="option"]:nth-child(3)');
    assert.deepEqual(changes, [['Option 2', 'Option 3']]);
  });

  test('@isFilterable renders a FilterableMultiSelect, in the fluid style', async function (assert) {
    const changes: string[] = [];

    const onInputValueChange = (data: { inputValue: string }) => {
      changes.push(data.inputValue);
    };

    await render(
      <template>
        <FluidMultiSelect
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
          @isFilterable={{true}}
          @isCondensed={{true}}
          @invalid={{true}}
          @invalidText="Invalid value"
          @onInputValueChange={{onInputValueChange}}
        />
      </template>,
    );

    assert
      .dom('.cds--multi-select--filterable__wrapper')
      .hasClass('cds--list-box__wrapper--fluid')
      .hasClass('cds--list-box__wrapper--fluid--condensed')
      .hasClass('cds--list-box__wrapper--fluid--invalid');
    assert
      .dom('hr.cds--list-box__divider + .cds--form-requirement')
      .hasText('Invalid value');
    assert.dom('input[role="combobox"]').exists();
  });

  test('@isFilterable passes @inputProps on to the input', async function (assert) {
    const inputProps = { maxlength: '10' };

    await render(
      <template>
        <FluidMultiSelect
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
          @isFilterable={{true}}
          @inputProps={{inputProps}}
        />
      </template>,
    );

    assert.dom('input[role="combobox"]').hasAttribute('maxlength', '10');
  });

  test('yields the AI label to :decorator, and each item to the block', async function (assert) {
    await render(
      <template>
        <FluidMultiSelect
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
        >
          <:default as |item|>Item {{item}}</:default>
          <:decorator as |AILabel|><AILabel /></:decorator>
        </FluidMultiSelect>
      </template>,
    );

    assert
      .dom('.cds--multi-select__wrapper')
      .hasClass('cds--list-box__wrapper--decorator');
    assert
      .dom(
        '.cds--list-box__inner-wrapper--decorator .cds--ai-label__button--mini',
      )
      .exists();
    await click('.cds--list-box__field');
    assert.dom('[role="option"]:nth-child(1)').hasText('Item Option 1');
  });

  test('yields each item to the block without :decorator, and the AI label without a default block', async function (assert) {
    await render(
      <template>
        <FluidMultiSelect
          @id="plain"
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
          as |item|
        >Custom {{item}}</FluidMultiSelect>
        <FluidMultiSelect
          @id="with-label"
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
        >
          <:decorator as |AILabel|><AILabel /></:decorator>
        </FluidMultiSelect>
      </template>,
    );

    assert
      .dom('.cds--list-box__wrapper--decorator')
      .exists({ count: 1 }, 'only the second has a decorator');
    await click('.cds--list-box__field');
    assert.dom('[role="option"]:nth-child(1)').hasText('Custom Option 1');
  });

  test('@isFilterable takes the blocks, @placeholder and @initialSelectedItems', async function (assert) {
    const selected = ['Option 2'];

    await render(
      <template>
        <FluidMultiSelect
          @id="both"
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
          @isFilterable={{true}}
          @placeholder="Filter"
          @initialSelectedItems={{selected}}
        >
          <:default as |item|>Item {{item}}</:default>
          <:decorator as |AILabel|><AILabel /></:decorator>
        </FluidMultiSelect>
        <FluidMultiSelect
          @id="items-only"
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
          @isFilterable={{true}}
          as |item|
        >Custom {{item}}</FluidMultiSelect>
        <FluidMultiSelect
          @id="label-only"
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
          @isFilterable={{true}}
        >
          <:decorator as |AILabel|><AILabel /></:decorator>
        </FluidMultiSelect>
      </template>,
    );

    assert
      .dom(
        '.cds--multi-select--filterable__wrapper.cds--list-box__wrapper--fluid',
      )
      .exists({ count: 3 });
    assert
      .dom('.cds--list-box__wrapper--decorator')
      .exists({ count: 2 }, 'the first and last have a decorator');
    assert.dom('#both input').hasAttribute('placeholder', 'Filter');
    assert.dom('.cds--tag__label').hasText('1', 'one item is selected');
    await click('#both input');
    assert
      .dom('#both__menu [role="option"]:nth-child(1)')
      .includesText('Item Option');
    await click('#items-only input');
    assert
      .dom('#items-only__menu [role="option"]:nth-child(1)')
      .hasText('Custom Option 1');
  });

  module('FluidMultiSelectSkeleton', function () {
    test('renders a skeleton in a fluid wrapper', async function (assert) {
      await render(
        <template><FluidMultiSelectSkeleton class="my-skeleton" /></template>,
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
