import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, render } from '@ember/test-helpers';
import Dropdown from '#src/components/dropdown.gts';
import FluidDropdown from '#src/components/fluid-dropdown.gts';
import FluidDropdownSkeleton from '#src/components/fluid-dropdown-skeleton.gts';

module('Integration | Component | FluidDropdown', (hooks) => {
  setupRenderingTest(hooks);

  const items = ['Option 1', 'Option 2', 'Option 3'];

  test('renders a dropdown in the fluid style, with a divider under the field', async function (assert) {
    await render(
      <template>
        <FluidDropdown
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
          class="my-dropdown"
        />
      </template>,
    );

    assert
      .dom('.cds--dropdown__wrapper')
      .hasClass('cds--list-box__wrapper--fluid')
      .hasClass('my-dropdown')
      .doesNotHaveClass('cds--list-box__wrapper--fluid--condensed')
      .doesNotHaveClass('cds--list-box__wrapper--fluid--invalid');
    assert.dom('hr.cds--list-box__divider').exists({ count: 1 });
    assert
      .dom('.cds--list-box + hr.cds--list-box__divider')
      .exists('the divider follows the list box');
  });

  test('a Dropdown that is not fluid has no divider', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
        />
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
        <FluidDropdown
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
          @isCondensed={{true}}
        />
      </template>,
    );

    assert
      .dom('.cds--dropdown__wrapper')
      .hasClass('cds--list-box__wrapper--fluid')
      .hasClass('cds--list-box__wrapper--fluid--condensed');
  });

  test('the invalid text goes after the divider, and the wrapper is marked', async function (assert) {
    await render(
      <template>
        <FluidDropdown
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
          @invalid={{true}}
          @invalidText="Invalid value"
        />
      </template>,
    );

    assert
      .dom('.cds--dropdown__wrapper')
      .hasClass('cds--list-box__wrapper--fluid--invalid');
    assert
      .dom('hr.cds--list-box__divider + .cds--form-requirement')
      .hasText('Invalid value');
    assert.dom('.cds--list-box__field').hasAttribute('aria-describedby', /.+/);
  });

  test('the warning text goes after the divider', async function (assert) {
    await render(
      <template>
        <FluidDropdown
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
          @warn={{true}}
          @warnText="Warning message"
        />
      </template>,
    );

    assert
      .dom('.cds--dropdown__wrapper')
      .doesNotHaveClass('cds--list-box__wrapper--fluid--invalid');
    assert
      .dom('hr.cds--list-box__divider + .cds--form-requirement')
      .hasText('Warning message');
  });

  test('leaves out the helper text, as Carbon React does', async function (assert) {
    await render(
      <template>
        <FluidDropdown
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
          @helperText="Helper"
        />
      </template>,
    );

    assert.dom('.cds--form__helper-text').doesNotExist();
    assert
      .dom('.cds--list-box__field')
      .doesNotHaveAttribute('aria-describedby');
  });

  test('passes its arguments to the Dropdown', async function (assert) {
    const changes: Array<string | null> = [];

    const onChange = (data: { selectedItem: string | null }) => {
      changes.push(data.selectedItem);
    };

    await render(
      <template>
        <FluidDropdown
          @id="field"
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
          @initialSelectedItem="Option 2"
          @onChange={{onChange}}
        />
      </template>,
    );

    assert.dom('#field button').hasAttribute('title', 'Option 2');
    await click('#field button');
    assert.dom('[role="option"]').exists({ count: 3 });
    await click('[role="option"]:nth-child(3)');
    assert.deepEqual(changes, ['Option 3']);
    assert.dom('#field button').hasAttribute('title', 'Option 3');
  });

  test('@disabled and @readOnly reach the field', async function (assert) {
    await render(
      <template>
        <FluidDropdown
          @id="off"
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
          @disabled={{true}}
        />
        <FluidDropdown
          @id="locked"
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
          @readOnly={{true}}
        />
      </template>,
    );

    assert.dom('#off button').isDisabled();
    assert.dom('#locked button').hasAttribute('aria-disabled', 'true');
  });

  test('yields each item to the block, and the AI label to :decorator', async function (assert) {
    await render(
      <template>
        <FluidDropdown
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
          @selectedItem="Option 1"
        >
          <:default as |item|>Item {{item}}</:default>
          <:decorator as |AILabel|><AILabel /></:decorator>
        </FluidDropdown>
        <FluidDropdown
          @id="plain"
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
        >
          <:default as |item|>Custom {{item}}</:default>
        </FluidDropdown>
      </template>,
    );

    assert
      .dom('.cds--list-box__wrapper--decorator')
      .exists({ count: 1 }, 'only the first has a decorator');
    assert
      .dom(
        '.cds--list-box__inner-wrapper--decorator .cds--ai-label__button--mini',
      )
      .exists();

    await click('#plain button');
    assert
      .dom('#plain [role="listbox"] [role="option"]:nth-child(1)')
      .hasText('Custom Option 1');
  });

  test('yields the AI label to :decorator without a default block', async function (assert) {
    await render(
      <template>
        <FluidDropdown
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
        >
          <:decorator as |AILabel|><AILabel /></:decorator>
        </FluidDropdown>
      </template>,
    );

    assert
      .dom('.cds--list-box__wrapper')
      .hasClass('cds--list-box__wrapper--fluid')
      .hasClass('cds--list-box__wrapper--decorator');
    await click('.cds--list-box__field');
    assert.dom('[role="option"]:nth-child(1)').hasText('Option 1');
  });

  test('passes the selectedItem block on alone', async function (assert) {
    await render(
      <template>
        <FluidDropdown
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
          @initialSelectedItem="Option 2"
        >
          <:selectedItem as |item|><em>Picked {{item}}</em></:selectedItem>
        </FluidDropdown>
      </template>,
    );

    assert.dom('.cds--list-box__label em').hasText('Picked Option 2');
    await click('.cds--list-box__field');
    assert.dom('[role="option"] em').doesNotExist();
    assert.dom('[role="option"]:nth-child(1)').hasText('Option 1');
  });

  test('passes the default block on alone', async function (assert) {
    await render(
      <template>
        <FluidDropdown
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
          @initialSelectedItem="Option 2"
        >
          <:default as |item|><b>{{item}}</b></:default>
        </FluidDropdown>
      </template>,
    );

    assert.dom('.cds--list-box__label').hasText('Option 2');
    assert.dom('.cds--list-box__label b').doesNotExist();
    await click('.cds--list-box__field');
    assert.dom('[role="option"] b').exists({ count: 3 });
  });

  test('passes all three blocks on together', async function (assert) {
    await render(
      <template>
        <FluidDropdown
          @titleText="Label"
          @label="Choose an option"
          @items={{items}}
          @initialSelectedItem="Option 2"
        >
          <:selectedItem as |item|><em>Picked {{item}}</em></:selectedItem>
          <:default as |item|><b>{{item}}</b></:default>
          <:decorator as |AILabel|><AILabel /></:decorator>
        </FluidDropdown>
      </template>,
    );

    assert.dom('.cds--list-box__label em').hasText('Picked Option 2');
    assert
      .dom(
        '.cds--list-box__inner-wrapper--decorator .cds--ai-label__button--mini',
      )
      .exists();
    await click('.cds--list-box__field');
    assert.dom('[role="option"] b').exists({ count: 3 });
  });

  module('FluidDropdownSkeleton', function () {
    test('renders a skeleton in a fluid wrapper', async function (assert) {
      await render(
        <template><FluidDropdownSkeleton class="my-skeleton" /></template>,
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
