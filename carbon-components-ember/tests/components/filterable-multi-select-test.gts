import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  blur,
  click,
  fillIn,
  find,
  findAll,
  focus,
  render,
  settled,
  triggerEvent,
  triggerKeyEvent,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import FeatureFlags from '#src/components/feature-flags.gts';
import FilterableMultiSelect from '#src/components/filterable-multi-select.gts';

import type { FilterableMultiSelectChange } from '#src/components/filterable-multi-select.gts';

interface Item {
  id: string;
  text: string;
  disabled?: boolean;
  isSelectAll?: boolean;
}

const items: Item[] = [
  { id: 'cherry', text: 'Cherry' },
  { id: 'apple', text: 'Apple' },
  { id: 'banana', text: 'Banana', disabled: true },
  { id: 'apricot', text: 'Apricot' },
];
const [cherry, apple, banana, apricot] = items as [Item, Item, Item, Item];
const itemToString = (item: Item) => item.text;

const INPUT = 'input[role="combobox"]';
const OPTION = '[role="option"]';

function spy<T>() {
  const calls: T[] = [];

  return { calls, call: (value: T) => void calls.push(value) };
}

const listed = () =>
  findAll(OPTION).map((element) => element.getAttribute('aria-label'));

const highlighted = () =>
  find('.cds--list-box__menu-item--highlighted')?.getAttribute('aria-label');

function option(text: string) {
  return find(`${OPTION}[aria-label="${text}"]`)!;
}

module('Integration | Component | FilterableMultiSelect', function (hooks) {
  setupRenderingTest(hooks);

  test('the label names the input, and a click opens the sorted menu', async function (assert) {
    const onMenuChange = spy<boolean>();

    await render(
      <template>
        <FilterableMultiSelect
          @id="fruit"
          @titleText="Fruit"
          @placeholder="Filter fruit"
          @items={{items}}
          @itemToString={{itemToString}}
          @onMenuChange={{onMenuChange.call}}
        />
      </template>,
    );

    assert
      .dom('#fruit')
      .hasClass('cds--multi-select')
      .hasClass('cds--combo-box')
      .hasClass('cds--multi-select--filterable');
    assert
      .dom(INPUT)
      .hasAttribute('id', 'fruit-input')
      .hasAttribute('placeholder', 'Filter fruit')
      .hasAttribute('aria-expanded', 'false')
      .doesNotHaveAttribute('aria-controls');
    assert.dom('label.cds--label').hasAttribute('for', 'fruit-input');
    assert
      .dom('label.cds--label .cds--visually-hidden')
      .hasText('Total items selected: 0.');

    await click(INPUT);

    assert.dom(INPUT).hasAttribute('aria-controls', 'fruit__menu');
    assert.dom('.cds--multi-select').hasClass('cds--multi-select--open');
    assert.deepEqual(listed(), ['Apple', 'Apricot', 'Banana', 'Cherry']);
    assert.deepEqual(onMenuChange.calls, [true]);
  });

  test("@inputProps puts attributes on the input, and its aria-controls replaces the menu's", async function (assert) {
    const inputProps = {
      maxlength: '5',
      'aria-label': 'Filter',
      class: 'my-input',
      'aria-controls': 'elsewhere',
    };

    await render(
      <template>
        <FilterableMultiSelect
          @id="fruit"
          @titleText="Fruit"
          @items={{items}}
          @itemToString={{itemToString}}
          @inputProps={{inputProps}}
        />
      </template>,
    );

    assert
      .dom(INPUT)
      .hasAttribute('maxlength', '5')
      .hasAttribute('aria-label', 'Filter')
      .hasClass('my-input')
      .hasClass('cds--text-input')
      .hasAttribute('aria-controls', 'elsewhere');

    await click(INPUT);

    assert.dom(INPUT).hasAttribute('aria-controls', 'elsewhere');
  });

  test("@inputProps' aria-controls of the menu's own id stays while the menu is closed, as in Carbon React", async function (assert) {
    const inputProps = { 'aria-controls': 'fruit__menu', maxlength: '5' };

    await render(
      <template>
        <FilterableMultiSelect
          @id="fruit"
          @titleText="Fruit"
          @items={{items}}
          @itemToString={{itemToString}}
          @inputProps={{inputProps}}
        />
      </template>,
    );

    assert.dom(INPUT).hasAttribute('maxlength', '5');
    assert.dom(INPUT).hasAttribute('aria-controls', 'fruit__menu');

    await click(INPUT);

    assert.dom(INPUT).hasAttribute('aria-controls', 'fruit__menu');
  });

  test("@inputProps keep winning as the input's own attributes change, as in Carbon React", async function (assert) {
    const invalid = tracked(false);
    const placeholder = tracked('Pick');
    const inputProps = { 'aria-describedby': 'hint', placeholder: 'Type' };

    await render(
      <template>
        <FilterableMultiSelect
          @id="fruit"
          @titleText="Fruit"
          @items={{items}}
          @itemToString={{itemToString}}
          @invalid={{invalid.value}}
          @invalidText="Required"
          @placeholder={{placeholder.value}}
          @inputProps={{inputProps}}
        />
      </template>,
    );

    assert
      .dom(INPUT)
      .hasAttribute('aria-describedby', 'hint')
      .hasAttribute('placeholder', 'Type');

    invalid.value = true;
    placeholder.value = 'Choose';
    await settled();

    assert
      .dom(INPUT)
      .hasAttribute('aria-describedby', 'hint')
      .hasAttribute('placeholder', 'Type');

    await click(INPUT);

    assert.dom(INPUT).hasAttribute('aria-expanded', 'true');
  });

  test("@inputProps' disabled and readonly count whatever their value, as in HTML", async function (assert) {
    const readOnly = tracked(true);
    const inputProps = { disabled: '', readonly: '' };

    await render(
      <template>
        <FilterableMultiSelect
          @id="fruit"
          @titleText="Fruit"
          @items={{items}}
          @itemToString={{itemToString}}
          @readOnly={{readOnly.value}}
          @inputProps={{inputProps}}
        />
      </template>,
    );

    assert.dom(INPUT).isDisabled().hasAttribute('readonly');

    readOnly.value = false;
    await settled();

    assert.dom(INPUT).isDisabled().hasAttribute('readonly');
  });

  test("changing @inputProps takes the old ones off and puts the input's own back", async function (assert) {
    const inputProps = tracked<Record<string, string>>({
      maxlength: '5',
      'aria-describedby': 'hint',
    });

    await render(
      <template>
        <FilterableMultiSelect
          @id="fruit"
          @titleText="Fruit"
          @items={{items}}
          @itemToString={{itemToString}}
          @invalid={{true}}
          @invalidText="Required"
          @inputProps={{inputProps.value}}
        />
      </template>,
    );

    assert
      .dom(INPUT)
      .hasAttribute('maxlength', '5')
      .hasAttribute('aria-describedby', 'hint');

    inputProps.value = { maxlength: '8' };
    await settled();

    assert
      .dom(INPUT)
      .hasAttribute('maxlength', '8')
      .hasAttribute('aria-describedby', 'fruit-error-msg');

    inputProps.value = {};
    await settled();

    assert.dom(INPUT).doesNotHaveAttribute('maxlength');
  });

  test("@inputProps' id replaces the input's, and the label follows it as @id changes", async function (assert) {
    const id = tracked('fruit');
    const inputProps = { id: 'custom-input' };

    await render(
      <template>
        <FilterableMultiSelect
          @id={{id.value}}
          @titleText="Fruit"
          @items={{items}}
          @itemToString={{itemToString}}
          @inputProps={{inputProps}}
        />
      </template>,
    );

    assert.dom(INPUT).hasAttribute('id', 'custom-input');
    assert.dom('label.cds--label').hasAttribute('for', 'custom-input');

    id.value = 'veg';
    await settled();

    assert.dom(INPUT).hasAttribute('id', 'custom-input');
    assert.dom('label.cds--label').hasAttribute('for', 'custom-input');
  });

  test("@inputProps' value replaces what was typed, as in Carbon React", async function (assert) {
    // Not `tracked({})`: an empty object is read as the decorator's options.
    const inputProps = tracked<Record<string, string> | undefined>(undefined);

    await render(
      <template>
        <FilterableMultiSelect
          @id="fruit"
          @titleText="Fruit"
          @items={{items}}
          @itemToString={{itemToString}}
          @inputProps={{inputProps.value}}
        />
      </template>,
    );

    await fillIn(INPUT, 'ap');

    assert.dom(INPUT).hasValue('ap');

    inputProps.value = { value: 'replacement' };
    await settled();

    assert.dom(INPUT).hasValue('replacement');
  });

  test('typing lists the matching items, and checking one keeps the text and the menu', async function (assert) {
    const onChange = spy<FilterableMultiSelectChange<Item>>();
    const onInputValueChange = spy<{ inputValue: string }>();

    await render(
      <template>
        <FilterableMultiSelect
          @items={{items}}
          @itemToString={{itemToString}}
          @onChange={{onChange.call}}
          @onInputValueChange={{onInputValueChange.call}}
        />
      </template>,
    );

    await fillIn(INPUT, 'ap');

    assert.deepEqual(listed(), ['Apple', 'Apricot']);
    assert.deepEqual(onInputValueChange.calls, [{ inputValue: 'ap' }]);
    assert.strictEqual(highlighted(), 'Apple');

    await click(option('Apricot'));

    assert.deepEqual(onChange.calls, [{ selectedItems: [apricot] }]);
    assert.dom(INPUT).hasValue('ap').isFocused();
    assert.dom(INPUT).hasAttribute('aria-expanded', 'true');
    assert.dom('.cds--tag__label').hasText('1');
  });

  test('items stay in place while the menu is open, and the selection comes first when it opens again', async function (assert) {
    await render(
      <template>
        <FilterableMultiSelect
          @items={{items}}
          @itemToString={{itemToString}}
        />
      </template>,
    );

    await click(INPUT);
    await click(option('Cherry'));
    assert.deepEqual(listed(), ['Apple', 'Apricot', 'Banana', 'Cherry']);

    await click(INPUT);
    await click(INPUT);
    assert.deepEqual(listed(), ['Cherry', 'Apple', 'Apricot', 'Banana']);
  });

  test('Enter opens the field, and checks the highlighted item in the open menu', async function (assert) {
    const onChange = spy<FilterableMultiSelectChange<Item>>();

    await render(
      <template>
        <FilterableMultiSelect
          @items={{items}}
          @itemToString={{itemToString}}
          @onChange={{onChange.call}}
        />
      </template>,
    );

    await focus(INPUT);
    await triggerKeyEvent(INPUT, 'keydown', 'Enter');
    assert.dom(INPUT).hasAttribute('aria-expanded', 'true');

    await triggerKeyEvent(INPUT, 'keydown', 'ArrowDown');
    assert.strictEqual(highlighted(), 'Apple');
    await triggerKeyEvent(INPUT, 'keydown', 'Enter');

    assert.deepEqual(onChange.calls, [{ selectedItems: [apple] }]);
    assert.dom(INPUT).hasAttribute('aria-expanded', 'true');
    assert.strictEqual(highlighted(), 'Apple');
  });

  test('ArrowDown opens the field, and the arrow keys wrap around, skipping disabled items', async function (assert) {
    await render(
      <template>
        <FilterableMultiSelect
          @items={{items}}
          @itemToString={{itemToString}}
        />
      </template>,
    );

    await focus(INPUT);
    await triggerKeyEvent(INPUT, 'keydown', 'ArrowUp');
    assert
      .dom(INPUT)
      .hasAttribute('aria-expanded', 'false', "ArrowUp doesn't open it");

    await triggerKeyEvent(INPUT, 'keydown', 'ArrowDown');
    assert.strictEqual(highlighted(), 'Apple');

    await triggerKeyEvent(INPUT, 'keydown', 'ArrowDown');
    await triggerKeyEvent(INPUT, 'keydown', 'ArrowDown');
    assert.strictEqual(highlighted(), 'Cherry', 'Banana is skipped');

    await triggerKeyEvent(INPUT, 'keydown', 'ArrowDown');
    assert.strictEqual(highlighted(), 'Apple', 'wraps around');

    await triggerKeyEvent(INPUT, 'keydown', 'ArrowUp');
    assert.strictEqual(highlighted(), 'Cherry');
  });

  test('Escape on the open field clears the text and closes it', async function (assert) {
    const onChange = spy<FilterableMultiSelectChange<Item>>();

    await render(
      <template>
        <FilterableMultiSelect
          @items={{items}}
          @itemToString={{itemToString}}
          @initialSelectedItems={{array cherry}}
          @onChange={{onChange.call}}
        />
      </template>,
    );

    await fillIn(INPUT, 'ap');
    await triggerKeyEvent(INPUT, 'keydown', 'Escape');

    assert.dom(INPUT).hasValue('').hasAttribute('aria-expanded', 'false');
    assert.deepEqual(onChange.calls, [], 'the selection stays');
  });

  test('Escape, Delete, or Backspace in the empty input clears the closed field', async function (assert) {
    for (const key of ['Escape', 'Delete', 'Backspace']) {
      const onChange = spy<FilterableMultiSelectChange<Item>>();

      await render(
        <template>
          <FilterableMultiSelect
            @items={{items}}
            @itemToString={{itemToString}}
            @initialSelectedItems={{array cherry apple}}
            @onChange={{onChange.call}}
          />
        </template>,
      );

      await focus(INPUT);
      await triggerKeyEvent(INPUT, 'keydown', key);

      assert.deepEqual(onChange.calls, [{ selectedItems: [] }], key);
    }
  });

  test('Delete on the open field leaves the selection', async function (assert) {
    const onChange = spy<FilterableMultiSelectChange<Item>>();

    await render(
      <template>
        <FilterableMultiSelect
          @items={{items}}
          @itemToString={{itemToString}}
          @initialSelectedItems={{array cherry}}
          @onChange={{onChange.call}}
        />
      </template>,
    );

    await fillIn(INPUT, 'test');
    await triggerKeyEvent(INPUT, 'keydown', 'Delete');

    assert.deepEqual(onChange.calls, []);
    assert.dom(INPUT).hasValue('test');
  });

  test('the clear button empties the input, and the tag clears the selection', async function (assert) {
    const onChange = spy<FilterableMultiSelectChange<Item>>();
    const onInputValueChange = spy<{ inputValue: string }>();

    await render(
      <template>
        <FilterableMultiSelect
          @items={{items}}
          @itemToString={{itemToString}}
          @initialSelectedItems={{array cherry apple}}
          @onChange={{onChange.call}}
          @onInputValueChange={{onInputValueChange.call}}
        />
      </template>,
    );

    await fillIn(INPUT, 'ch');
    await click('.cds--list-box__selection');
    assert.dom(INPUT).hasValue('').isFocused();
    assert.deepEqual(onInputValueChange.calls.at(-1), { inputValue: '' });

    assert
      .dom('.cds--tag__close-icon')
      .hasAttribute('aria-label', 'Clear selected items');
    await click('.cds--tag__close-icon');
    assert.deepEqual(onChange.calls, [{ selectedItems: [] }]);
    assert.dom('.cds--tag').doesNotExist();
  });

  test('leaving the field closes it and clears the text, reporting both', async function (assert) {
    const onMenuChange = spy<boolean>();
    const onInputValueChange = spy<{ inputValue: string }>();

    await render(
      <template>
        <FilterableMultiSelect
          @items={{items}}
          @itemToString={{itemToString}}
          @onMenuChange={{onMenuChange.call}}
          @onInputValueChange={{onInputValueChange.call}}
        />
      </template>,
    );

    await fillIn(INPUT, 'ap');
    await blur(INPUT);

    assert.dom(INPUT).hasValue('').hasAttribute('aria-expanded', 'false');
    assert.deepEqual(onMenuChange.calls, [true, false]);
    assert.deepEqual(
      onInputValueChange.calls,
      [{ inputValue: 'ap' }, { inputValue: '' }],
      'so a search done elsewhere resets too',
    );
  });

  test('Backspace with a modifier key leaves the selection, as in downshift', async function (assert) {
    const onChange = spy<FilterableMultiSelectChange<Item>>();

    await render(
      <template>
        <FilterableMultiSelect
          @items={{items}}
          @itemToString={{itemToString}}
          @initialSelectedItems={{array cherry}}
          @onChange={{onChange.call}}
        />
      </template>,
    );

    await focus(INPUT);
    await triggerKeyEvent(INPUT, 'keydown', 'Backspace', { altKey: true });
    await triggerKeyEvent(INPUT, 'keydown', 'Backspace', { metaKey: true });

    assert.deepEqual(onChange.calls, []);
  });

  test('a disabled item draws its checkbox disabled', async function (assert) {
    await render(
      <template>
        <FilterableMultiSelect
          @items={{items}}
          @itemToString={{itemToString}}
          @initialSelectedItems={{array banana}}
        />
      </template>,
    );

    await click(INPUT);

    assert
      .dom(`${OPTION}[aria-label="Banana"] .cds--checkbox-label`)
      .hasAttribute('data-contained-checkbox-state', 'true')
      .hasAttribute('data-contained-checkbox-disabled', 'true');
    assert
      .dom(`${OPTION}[aria-label="Apple"] .cds--checkbox-label`)
      .hasAttribute('data-contained-checkbox-disabled', 'false');
  });

  test('the menu button opens and closes the menu', async function (assert) {
    await render(
      <template>
        <FilterableMultiSelect
          @items={{items}}
          @itemToString={{itemToString}}
        />
      </template>,
    );

    await click('.cds--list-box__menu-icon');
    assert.dom(INPUT).hasAttribute('aria-expanded', 'true').isFocused();

    await click('.cds--list-box__menu-icon');
    assert.dom(INPUT).hasAttribute('aria-expanded', 'false');
  });

  test('@open opens the menu at first, reported once, and follows changes', async function (assert) {
    const open = tracked(true);
    const onMenuChange = spy<boolean>();

    await render(
      <template>
        <FilterableMultiSelect
          @items={{items}}
          @itemToString={{itemToString}}
          @open={{open.value}}
          @onMenuChange={{onMenuChange.call}}
        />
      </template>,
    );
    assert.dom(INPUT).hasAttribute('aria-expanded', 'true').isFocused();
    assert.deepEqual(onMenuChange.calls, [true]);

    open.value = false;
    await settled();
    assert.dom(INPUT).hasAttribute('aria-expanded', 'false');
    assert.deepEqual(onMenuChange.calls, [true, false]);
  });

  test('a press elsewhere closes a menu @open opened, which has no focus to lose', async function (assert) {
    const open = tracked(false);
    const onMenuChange = spy<boolean>();

    await render(
      <template>
        <FilterableMultiSelect
          @titleText="Fruit"
          @items={{items}}
          @itemToString={{itemToString}}
          @open={{open.value}}
          @onMenuChange={{onMenuChange.call}}
        />
        <button type="button" data-test-elsewhere>Elsewhere</button>
      </template>,
    );
    open.value = true;
    await settled();
    assert.dom(INPUT).isNotFocused();

    await triggerEvent('[role="listbox"]', 'mousedown');
    assert.dom(INPUT).hasAria('expanded', 'true');

    await click('[data-test-elsewhere]');
    assert.dom(INPUT).hasAria('expanded', 'false');
    assert.deepEqual(onMenuChange.calls, [true, false]);
  });

  test('removing it while open reports nothing', async function (assert) {
    const isRendered = tracked(true);
    const onMenuChange = spy<boolean>();
    const onInputValueChange = spy<unknown>();

    await render(
      <template>
        {{#if isRendered.value}}
          <FilterableMultiSelect
            @titleText="Fruit"
            @items={{items}}
            @itemToString={{itemToString}}
            @onMenuChange={{onMenuChange.call}}
            @onInputValueChange={{onInputValueChange.call}}
          />
        {{/if}}
      </template>,
    );
    await focus(INPUT);
    await fillIn(INPUT, 'a');
    isRendered.value = false;
    await settled();

    assert.dom(INPUT).doesNotExist();
    assert.deepEqual(onMenuChange.calls, [true]);
    assert.deepEqual(onInputValueChange.calls, [{ inputValue: 'a' }]);
  });

  test('aria-activedescendant names no item once there are fewer', async function (assert) {
    const loaded = tracked(items);

    await render(
      <template>
        <FilterableMultiSelect
          @titleText="Fruit"
          @items={{loaded.value}}
          @itemToString={{itemToString}}
        />
      </template>,
    );
    await click(INPUT);
    await triggerKeyEvent(INPUT, 'keydown', 'ArrowUp');
    assert.dom(INPUT).hasAttribute('aria-activedescendant');

    loaded.value = items.slice(0, 1);
    await settled();
    assert.dom(INPUT).doesNotHaveAttribute('aria-activedescendant');
  });

  test('a disabled item is aria-disabled', async function (assert) {
    await render(
      <template>
        <FilterableMultiSelect
          @titleText="Fruit"
          @items={{items}}
          @itemToString={{itemToString}}
        />
      </template>,
    );
    await click(INPUT);

    assert.dom(option('Banana')).hasAria('disabled', 'true');
    assert.dom(option('Apple')).doesNotHaveAttribute('aria-disabled');
  });

  module('a select-all item', function () {
    const roles: Item[] = [
      { id: 'editor', text: 'Editor' },
      { id: 'owner', text: 'Owner' },
      { id: 'reader', text: 'Reader', disabled: true },
      { id: 'all', text: 'All roles', isSelectAll: true },
    ];
    const [editor, owner] = roles as [Item, Item];

    test('enable-v12-release separates it from the other items', async function (assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-release');
      await render(
        <template>
          <FilterableMultiSelect
            @items={{roles}}
            @itemToString={{itemToString}}
          />
        </template>,
      );

      await click(INPUT);
      assert.deepEqual(listed(), ['All roles', 'Editor', 'Owner', 'Reader']);
      assert
        .dom(`${OPTION}[aria-label="All roles"] + .cds--list-box__menu-divider`)
        .exists()
        .hasAttribute('aria-hidden', 'true');
    });

    test('stays first, and checks or clears every enabled item listed', async function (assert) {
      const onChange = spy<FilterableMultiSelectChange<Item>>();

      await render(
        <template>
          <FilterableMultiSelect
            @items={{roles}}
            @itemToString={{itemToString}}
            @onChange={{onChange.call}}
          />
        </template>,
      );

      await click(INPUT);
      assert.deepEqual(listed(), ['All roles', 'Editor', 'Owner', 'Reader']);

      await click(option('All roles'));
      assert.deepEqual(onChange.calls.at(-1), {
        selectedItems: [editor, owner],
      });
      assert.dom(option('All roles')).hasAttribute('aria-checked', 'true');

      await click(option('Owner'));
      assert.dom(option('All roles')).hasAttribute('aria-checked', 'mixed');

      await click(option('All roles'));
      assert.deepEqual(onChange.calls.at(-1), { selectedItems: [] });
    });

    test('works on the items the text typed lists, keeping the rest of the selection', async function (assert) {
      const onChange = spy<FilterableMultiSelectChange<Item>>();

      await render(
        <template>
          <FilterableMultiSelect
            @items={{roles}}
            @itemToString={{itemToString}}
            @initialSelectedItems={{array editor}}
            @onChange={{onChange.call}}
          />
        </template>,
      );

      await fillIn(INPUT, 'own');
      assert.deepEqual(listed(), ['All roles', 'Owner']);
      assert.dom(option('All roles')).hasAttribute('aria-checked', 'false');

      await click(option('All roles'));
      assert.deepEqual(onChange.calls.at(-1), {
        selectedItems: [editor, owner],
      });

      await click(option('All roles'));
      assert.deepEqual(onChange.calls.at(-1), { selectedItems: [editor] });
    });

    test("isn't listed when nothing it could check is", async function (assert) {
      await render(
        <template>
          <FilterableMultiSelect
            @items={{roles}}
            @itemToString={{itemToString}}
          />
        </template>,
      );

      await fillIn(INPUT, 'read');

      assert.deepEqual(listed(), ['Reader']);
    });
  });

  test('@filterItems decides what is listed, for a search done elsewhere', async function (assert) {
    const results = tracked(items);
    const asGiven = (list: readonly Item[]) => [...list];

    const search = ({ inputValue }: { inputValue: string }) => {
      results.value = items.filter((item) =>
        item.id.startsWith(inputValue.toLowerCase()),
      );
    };

    await render(
      <template>
        <FilterableMultiSelect
          @items={{results.value}}
          @itemToString={{itemToString}}
          @filterItems={{asGiven}}
          @onInputValueChange={{search}}
        />
      </template>,
    );

    await fillIn(INPUT, 'ch');

    assert.deepEqual(listed(), ['Cherry']);
  });

  test('@selectedItems wins over internal state', async function (assert) {
    const selected = tracked<Item[]>([apple]);

    const handleChange = (data: FilterableMultiSelectChange<Item>) => {
      selected.value = data.selectedItems;
    };

    await render(
      <template>
        <FilterableMultiSelect
          @items={{items}}
          @itemToString={{itemToString}}
          @selectedItems={{selected.value}}
          @onChange={{handleChange}}
        />
      </template>,
    );
    assert.dom('.cds--tag__label').hasText('1');

    await click(INPUT);
    await click(option('Cherry'));
    assert.deepEqual(selected.value, [apple, cherry]);

    selected.value = [];
    await settled();
    assert.dom('.cds--tag').doesNotExist();
    assert.dom(option('Apple')).hasAttribute('aria-selected', 'false');
  });

  test('a read-only field can be focused, but not opened or cleared', async function (assert) {
    const onChange = spy<FilterableMultiSelectChange<Item>>();

    await render(
      <template>
        <FilterableMultiSelect
          @titleText="Fruit"
          @items={{items}}
          @itemToString={{itemToString}}
          @initialSelectedItems={{array apple}}
          @readOnly={{true}}
          @onChange={{onChange.call}}
        />
      </template>,
    );
    assert.dom('.cds--label').hasClass('cds--label--readonly');

    await click(INPUT);
    await triggerKeyEvent(INPUT, 'keydown', 'ArrowDown');
    await triggerKeyEvent(INPUT, 'keydown', 'Escape');
    await click('.cds--list-box__menu-icon');

    assert
      .dom(INPUT)
      .hasAttribute('readonly')
      .hasAttribute('aria-expanded', 'false');
    assert.dom('.cds--multi-select').hasClass('cds--multi-select--readonly');
    assert.dom('.cds--tag__close-icon').isDisabled();
    assert.deepEqual(onChange.calls, []);
  });

  test('disabled wins over read-only, as in Carbon React', async function (assert) {
    await render(
      <template>
        <FilterableMultiSelect
          @titleText="Fruit"
          @items={{items}}
          @itemToString={{itemToString}}
          @disabled={{true}}
          @readOnly={{true}}
        />
      </template>,
    );

    assert.dom(INPUT).isDisabled().doesNotHaveAttribute('readonly');
    assert
      .dom('.cds--multi-select')
      .doesNotHaveClass('cds--multi-select--readonly');
    assert
      .dom('.cds--label')
      .hasClass('cds--label--disabled')
      .doesNotHaveClass('cds--label--readonly');
  });

  test('a disabled field is disabled throughout', async function (assert) {
    await render(
      <template>
        <FilterableMultiSelect
          @titleText="Fruit"
          @items={{items}}
          @itemToString={{itemToString}}
          @initialSelectedItems={{array apple}}
          @disabled={{true}}
        />
      </template>,
    );

    assert.dom(INPUT).isDisabled();
    assert.dom('.cds--list-box__menu-icon').isDisabled();
    assert.dom('.cds--tag__close-icon').isDisabled();
    assert.dom('.cds--label').hasClass('cds--label--disabled');
  });

  test('the invalid and warning states show, unless the field is disabled or read-only', async function (assert) {
    const state = tracked<'invalid' | 'warn'>('invalid');
    const disabled = tracked(false);

    await render(
      <template>
        <FilterableMultiSelect
          @items={{items}}
          @itemToString={{itemToString}}
          @helperText="Pick some"
          @invalid={{eq state.value "invalid"}}
          @invalidText="Required"
          @warn={{eq state.value "warn"}}
          @warnText="Check this"
          @disabled={{disabled.value}}
        />
      </template>,
    );
    const describedText = () =>
      document.getElementById(find(INPUT)!.getAttribute('aria-describedby')!)
        ?.textContent;

    assert.dom('.cds--multi-select').hasClass('cds--multi-select--invalid');
    assert.dom('.cds--form__helper-text').doesNotExist();
    assert.strictEqual(describedText(), 'Required');

    state.value = 'warn';
    await settled();
    assert.dom('.cds--form-requirement').hasText('Check this');
    assert.strictEqual(describedText(), 'Check this');

    disabled.value = true;
    await settled();
    assert.dom('.cds--form-requirement').doesNotExist();
    assert.dom('.cds--form__helper-text').hasText('Pick some');
  });

  test('@type, @direction, @hideLabel and @autoAlign set the classes', async function (assert) {
    await render(
      <template>
        <FilterableMultiSelect
          @titleText="Fruit"
          @items={{items}}
          @itemToString={{itemToString}}
          @type="inline"
          @direction="top"
          @hideLabel={{true}}
          @autoAlign={{true}}
        />
      </template>,
    );

    assert
      .dom('.cds--multi-select__wrapper')
      .hasClass('cds--multi-select--filterable__wrapper')
      .hasClass('cds--multi-select__wrapper--inline')
      .hasClass('cds--list-box--up')
      .hasClass('cds--autoalign');
    assert.dom('.cds--multi-select').hasClass('cds--multi-select--inline');
    assert.dom('label.cds--label').hasClass('cds--visually-hidden');

    await click(INPUT);
    const menu = find('.cds--list-box__menu') as HTMLElement;

    assert.strictEqual(menu.style.position, 'fixed');
    assert.strictEqual(
      menu.style.width,
      `${find('.cds--multi-select')!.clientWidth}px`,
    );
    assert.ok(parseFloat(menu.style.maxHeight) > 0, 'caps its height');
  });

  test('the enable-v12-autoalign flag auto-aligns it, and enable-v12-dynamic-floating-styles alone does not float it', async function (assert) {
    const autoAlignFlag = tracked(true);

    await render(
      <template>
        <FeatureFlags
          @enableV12Autoalign={{autoAlignFlag.value}}
          @enableV12DynamicFloatingStyles={{true}}
        >
          <FilterableMultiSelect
            @titleText="Fruit"
            @items={{items}}
            @itemToString={{itemToString}}
          />
        </FeatureFlags>
      </template>,
    );
    assert.dom('.cds--multi-select__wrapper').hasClass('cds--autoalign');

    await click(INPUT);
    const menu = find('.cds--list-box__menu') as HTMLElement;

    assert.strictEqual(menu.style.position, 'fixed');

    // As in Carbon React, which floats it only when it auto-aligns.
    autoAlignFlag.value = false;
    await settled();

    assert
      .dom('.cds--multi-select__wrapper')
      .doesNotHaveClass('cds--autoalign');
    assert.strictEqual(menu.style.position, '');
  });

  test('Enter confirming an IME composition checks nothing', async function (assert) {
    const onChange = spy<FilterableMultiSelectChange<Item>>();

    await render(
      <template>
        <FilterableMultiSelect
          @items={{items}}
          @itemToString={{itemToString}}
          @onChange={{onChange.call}}
        />
      </template>,
    );

    await fillIn(INPUT, 'ap');
    find(INPUT)!.dispatchEvent(
      new KeyboardEvent('keydown', {
        key: 'Enter',
        isComposing: true,
        bubbles: true,
      }),
    );
    await settled();

    assert.deepEqual(onChange.calls, []);
  });

  test('a block renders each item, and @useTitleInItem titles it', async function (assert) {
    await render(
      <template>
        <FilterableMultiSelect
          @items={{items}}
          @itemToString={{itemToString}}
          @useTitleInItem={{true}}
          as |item|
        >
          <strong>{{item.id}}</strong>
        </FilterableMultiSelect>
      </template>,
    );

    await click(INPUT);

    assert
      .dom(`${OPTION} .cds--checkbox-label-text strong`)
      .exists({ count: 4 });
    assert
      .dom(`${OPTION}[aria-label="Apple"] .cds--checkbox-label`)
      .hasAttribute('title', 'Apple');
  });

  test('@translateWithId labels the trigger and the clear buttons', async function (assert) {
    const translate = (id: string) => `t:${id}`;

    await render(
      <template>
        <FilterableMultiSelect
          @items={{items}}
          @itemToString={{itemToString}}
          @initialSelectedItems={{array cherry}}
          @translateWithId={{translate}}
        />
      </template>,
    );
    await fillIn(INPUT, 'ch');
    assert
      .dom('.cds--tag__close-icon')
      .hasAttribute('aria-label', 't:clear.selection');
    assert
      .dom('.cds--list-box__selection')
      .hasAttribute('aria-label', 't:clear.selection');
    assert
      .dom('button.cds--list-box__menu-icon')
      .hasAttribute('aria-label', 't:close.menu');
  });
});
