import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { find, getRootElement, render } from '@ember/test-helpers';
import ComboBox from '#src/components/combo-box.gts';
import Dropdown from '#src/components/dropdown.gts';
import FilterableMultiSelect from '#src/components/filterable-multi-select.gts';
import FluidComboBox from '#src/components/fluid-combo-box.gts';
import FluidDropdown from '#src/components/fluid-dropdown.gts';
import MultiSelect from '#src/components/multi-select.gts';
import { selectItem, setupCarbon } from '#src/test-support.ts';

module('Integration | test-support', (hooks) => {
  setupRenderingTest(hooks);
  setupCarbon(hooks);

  const items = ['Apple', 'Banana', 'Cherry'];

  test('setupCarbon renders layers in the test root', function (assert) {
    const layers = this.owner.lookup('service:carbon.layers');

    assert.strictEqual(layers.root, getRootElement());
  });

  test('selectItem picks a Dropdown item by a selector for it', async function (assert) {
    const picked: unknown[] = [];
    const onChange = ({ selectedItem }: { selectedItem: unknown }) =>
      picked.push(selectedItem);

    await render(
      <template>
        <Dropdown
          data-test-fruit
          @titleText="Fruit"
          @label="Choose fruit"
          @items={{items}}
          @onChange={{onChange}}
        />
      </template>,
    );
    await selectItem('[data-test-fruit]', 'Banana');

    assert.deepEqual(picked, ['Banana']);
    assert.dom('[role="combobox"]').hasAttribute('aria-expanded', 'false');
  });

  test('selectItem picks a ComboBox item by its element', async function (assert) {
    const picked: unknown[] = [];
    const onChange = ({ selectedItem }: { selectedItem: unknown }) =>
      picked.push(selectedItem);

    await render(
      <template>
        <ComboBox @titleText="Fruit" @items={{items}} @onChange={{onChange}} />
      </template>,
    );
    await selectItem(find('[role="combobox"]')!, 'Cherry');

    assert.deepEqual(picked, ['Cherry']);
  });

  test('selectItem picks several MultiSelect items, leaving the menu open between them', async function (assert) {
    let selected: unknown[] = [];
    const onChange = ({ selectedItems }: { selectedItems: unknown[] }) =>
      (selected = selectedItems);

    await render(
      <template>
        <MultiSelect
          data-test-fruit
          @titleText="Fruit"
          @label="Choose fruit"
          @items={{items}}
          @onChange={{onChange}}
        />
      </template>,
    );
    await selectItem('[data-test-fruit]', 'Apple');
    await selectItem('[data-test-fruit]', 'Cherry');

    assert.deepEqual(selected, ['Apple', 'Cherry']);
  });

  test('selectItem picks a FilterableMultiSelect item', async function (assert) {
    let selected: unknown[] = [];
    const onChange = ({ selectedItems }: { selectedItems: unknown[] }) =>
      (selected = selectedItems);

    await render(
      <template>
        <FilterableMultiSelect
          data-test-fruit
          @titleText="Fruit"
          @placeholder="Filter fruit"
          @items={{items}}
          @onChange={{onChange}}
        />
      </template>,
    );
    await selectItem('[data-test-fruit]', 'Banana');

    assert.deepEqual(selected, ['Banana']);
  });

  test('selectItem picks FluidDropdown and FluidComboBox items', async function (assert) {
    const picked: unknown[] = [];
    const onChange = ({ selectedItem }: { selectedItem: unknown }) =>
      picked.push(selectedItem);

    await render(
      <template>
        <FluidDropdown
          data-test-dropdown
          @titleText="Fruit"
          @label="Choose fruit"
          @items={{items}}
          @onChange={{onChange}}
        />
        <FluidComboBox
          data-test-combo-box
          @titleText="Fruit"
          @items={{items}}
          @onChange={{onChange}}
        />
      </template>,
    );
    await selectItem('[data-test-dropdown]', 'Apple');
    await selectItem('[data-test-combo-box]', 'Banana');

    assert.deepEqual(picked, ['Apple', 'Banana']);
  });

  test('selectItem names the items it has when the text matches none', async function (assert) {
    await render(
      <template>
        <Dropdown
          data-test-fruit
          @titleText="Fruit"
          @label="Choose fruit"
          @items={{items}}
        />
      </template>,
    );

    await assert.rejects(
      selectItem('[data-test-fruit]', 'Durian'),
      /no "Durian" in \[data-test-fruit\]'s items \(Apple, Banana, Cherry\)/,
    );
  });

  test('selectItem fails on a disabled item', async function (assert) {
    const fruit = [{ label: 'Apple' }, { label: 'Banana', disabled: true }];
    const picked: unknown[] = [];
    const onChange = ({ selectedItem }: { selectedItem: unknown }) =>
      picked.push(selectedItem);

    await render(
      <template>
        <ComboBox @titleText="Fruit" @items={{fruit}} @onChange={{onChange}} />
      </template>,
    );

    await assert.rejects(
      selectItem(find('[role="combobox"]')!, 'Banana'),
      /"Banana" is disabled in the element/,
    );
    assert.deepEqual(picked, []);
  });

  test("selectItem fails when the menu doesn't open", async function (assert) {
    await render(
      <template>
        <Dropdown
          data-test-fruit
          @titleText="Fruit"
          @label="Choose fruit"
          @items={{items}}
          @readOnly={{true}}
        />
      </template>,
    );

    await assert.rejects(
      selectItem('[data-test-fruit]', 'Apple'),
      /\[data-test-fruit\]'s menu didn't open/,
    );
  });

  test('selectItem fails when the target is no list box', async function (assert) {
    await render(
      <template>
        <div data-test-nothing></div>
      </template>,
    );

    await assert.rejects(
      selectItem('[data-test-nothing]', 'Apple'),
      /no Carbon list box at \[data-test-nothing\]/,
    );
  });
});
