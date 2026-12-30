import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  click,
  focus,
  triggerEvent,
  triggerKeyEvent,
  find,
  findAll,
  settled,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { rawTimeout } from 'ember-concurrency';
import Dropdown from '#src/components/dropdown.gts';
import FeatureFlags from '#src/components/feature-flags.gts';
import { FloatingLayout, nonce, waitForAnimationFrame } from '../helpers';

module('Integration | Component | Dropdown', (hooks) => {
  setupRenderingTest(hooks);

  const items = ['Option 1', 'Option 2', 'Option 3'];

  test('renders closed by default with @label as placeholder text', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
        />
      </template>,
    );

    assert.dom('.cds--label').hasText('Choose an option');
    assert.dom('.cds--list-box__label').hasText('Select an option');
    assert.dom('.cds--dropdown').doesNotHaveClass('cds--dropdown--open');
    assert.dom('.cds--dropdown').doesNotHaveClass('cds--list-box--expanded');
    assert.dom('[role="listbox"]').exists();
    assert.dom('.cds--list-box__field').hasAttribute('aria-expanded', 'false');
  });

  test('without a title it renders no label, as in Carbon React', async function (assert) {
    await render(
      <template>
        <Dropdown @label="Select an option" @items={{items}} />
      </template>,
    );

    assert.dom('label').doesNotExist();
    assert.dom('[role="combobox"]').doesNotHaveAria('labelledby');
    assert.dom('[role="listbox"]').doesNotHaveAria('labelledby');
  });

  test('clicking the trigger opens the menu and lists items', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
        />
      </template>,
    );

    await click('.cds--list-box__field');

    assert.dom('.cds--dropdown').hasClass('cds--dropdown--open');
    assert.dom('.cds--list-box__field').hasAttribute('aria-expanded', 'true');
    assert.dom('[role="option"]').exists({ count: 3 });
    assert.dom('[role="option"]:nth-child(1)').hasText('Option 1');
  });

  test('clicking an item selects it, calls @onChange, and closes the menu', async function (assert) {
    let received: { selectedItem: string | null } | undefined;

    const onChange = (data: { selectedItem: string | null }) => {
      received = data;
    };

    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @onChange={{onChange}}
        />
      </template>,
    );

    await click('.cds--list-box__field');
    await click('[role="option"]:nth-child(2)');

    assert.dom('.cds--list-box__label').hasText('Option 2');
    assert.strictEqual(received?.selectedItem, 'Option 2');
    assert.dom('.cds--dropdown').doesNotHaveClass('cds--dropdown--open');
  });

  test('choosing the selected item again closes the menu without calling @onChange, as in Carbon React', async function (assert) {
    const changes: unknown[] = [];

    const onChange = (data: { selectedItem: string | null }) => {
      changes.push(data);
    };

    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @initialSelectedItem="Option 2"
          @onChange={{onChange}}
        />
      </template>,
    );

    await click('.cds--list-box__field');
    await click('[role="option"]:nth-child(2)');

    assert.dom('.cds--dropdown').doesNotHaveClass('cds--dropdown--open');

    await click('.cds--list-box__field');
    await triggerKeyEvent('.cds--list-box__field', 'keydown', 'Enter');

    assert.dom('.cds--dropdown').doesNotHaveClass('cds--dropdown--open');
    assert.deepEqual(changes, []);
  });

  test('@selectedItem (controlled) always wins over internal state', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @selectedItem="Option 1"
        />
      </template>,
    );

    assert.dom('.cds--list-box__label').hasText('Option 1');

    await click('.cds--list-box__field');
    await click('[role="option"]:nth-child(2)');

    assert
      .dom('.cds--list-box__label')
      .hasText('Option 1', 'selection is frozen until @selectedItem changes');
  });

  test('@initialSelectedItem seeds the uncontrolled case', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @initialSelectedItem="Option 3"
        />
      </template>,
    );

    assert.dom('.cds--list-box__label').hasText('Option 3');

    await click('.cds--list-box__field');
    await click('[role="option"]:nth-child(1)');

    assert
      .dom('.cds--list-box__label')
      .hasText('Option 1', 'uncontrolled state updates freely after the seed');
  });

  test('ArrowDown opens the menu and moves the highlight, Enter selects', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
        />
      </template>,
    );

    const button = find('.cds--list-box__field')!;

    await triggerKeyEvent(button, 'keydown', 'ArrowDown');

    assert.dom('.cds--dropdown').hasClass('cds--dropdown--open');
    assert
      .dom('[role="option"]:nth-child(1)')
      .hasClass('cds--list-box__menu-item--highlighted');

    await triggerKeyEvent(button, 'keydown', 'ArrowDown');
    assert
      .dom('[role="option"]:nth-child(2)')
      .hasClass('cds--list-box__menu-item--highlighted');

    await triggerKeyEvent(button, 'keydown', 'Enter');

    assert.dom('.cds--list-box__label').hasText('Option 2');
    assert.dom('.cds--dropdown').doesNotHaveClass('cds--dropdown--open');
  });

  test("ArrowUp doesn't open the closed menu, as in Carbon React", async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
        />
      </template>,
    );

    const button = find('.cds--list-box__field')!;

    await triggerKeyEvent(button, 'keydown', 'ArrowUp');

    assert.dom('.cds--dropdown').doesNotHaveClass('cds--dropdown--open');
  });

  test('exposes the keyboard-highlighted item via aria-activedescendant and role=combobox', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
        />
      </template>,
    );

    const button = find('.cds--list-box__field')!;

    assert.dom(button).hasAttribute('role', 'combobox');
    assert
      .dom(button)
      .doesNotHaveAttribute(
        'aria-activedescendant',
        'closed dropdown has no active descendant',
      );

    await triggerKeyEvent(button, 'keydown', 'ArrowDown');

    const firstOption = find('[role="option"]:nth-child(1)')!;

    assert.dom(button).hasAttribute('aria-activedescendant', firstOption.id);
    assert.true(!!firstOption.id, 'the highlighted item has an id');

    await triggerKeyEvent(button, 'keydown', 'ArrowDown');

    const secondOption = find('[role="option"]:nth-child(2)')!;

    assert.dom(button).hasAttribute('aria-activedescendant', secondOption.id);

    await triggerKeyEvent(button, 'keydown', 'Escape');

    assert
      .dom(button)
      .doesNotHaveAttribute(
        'aria-activedescendant',
        'closing the menu clears the active descendant',
      );
  });

  test('typing in the open menu highlights the next match, and the same character again looks for both, as in Carbon React', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
        />
      </template>,
    );

    const button = find('.cds--list-box__field')!;

    await click(button);

    assert
      .dom('.cds--list-box__menu-item--highlighted')
      .doesNotExist(
        'opening with nothing selected highlights nothing, as in Carbon React',
      );

    await triggerKeyEvent(button, 'keydown', 'O');

    assert
      .dom('[role="option"]:nth-child(1)')
      .hasClass(
        'cds--list-box__menu-item--highlighted',
        'all options start with "o", so typeahead highlights the first',
      );

    await triggerKeyEvent(button, 'keydown', 'O');

    assert
      .dom('[role="option"]:nth-child(1)')
      .hasClass(
        'cds--list-box__menu-item--highlighted',
        'nothing starts with "oo"',
      );

    await rawTimeout(600);
    await triggerKeyEvent(button, 'keydown', 'O');

    assert
      .dom('[role="option"]:nth-child(2)')
      .hasClass(
        'cds--list-box__menu-item--highlighted',
        'after a pause, "o" again finds the next match',
      );
  });

  test('typing on the closed field opens the menu on the match without choosing it, as in Carbon React', async function (assert) {
    const changes: unknown[] = [];

    const onChange = (data: { selectedItem: string | null }) => {
      changes.push(data);
    };

    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @onChange={{onChange}}
        />
      </template>,
    );

    const button = find('.cds--list-box__field')!;

    await triggerKeyEvent(button, 'keydown', 'O');

    assert.dom('.cds--dropdown').hasClass('cds--dropdown--open');
    assert
      .dom('[role="option"]:nth-child(1)')
      .hasClass('cds--list-box__menu-item--highlighted');
    assert.dom('.cds--list-box__label').hasText('Select an option');
    assert.deepEqual(changes, []);
  });

  test('typing on the closed field searches from the selected item', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @initialSelectedItem="Option 2"
        />
      </template>,
    );

    const button = find('.cds--list-box__field')!;

    await triggerKeyEvent(button, 'keydown', 'O');

    assert
      .dom('[role="option"]:nth-child(3)')
      .hasClass('cds--list-box__menu-item--highlighted');

    await triggerKeyEvent(button, 'keydown', 'Escape');
    await rawTimeout(600);
    await triggerKeyEvent(button, 'keydown', 'X');

    assert.dom('.cds--dropdown').hasClass('cds--dropdown--open');
    assert
      .dom('[role="option"]:nth-child(2)')
      .hasClass(
        'cds--list-box__menu-item--highlighted',
        'without a match, it opens on the selected item',
      );
  });

  test('typing just after closing the menu goes on with the same search, as in Carbon React', async function (assert) {
    const furniture = ['Chair', 'Dog', 'Cherry'];

    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{furniture}}
        />
      </template>,
    );

    const button = find('.cds--list-box__field')!;

    await triggerKeyEvent(button, 'keydown', 'C');
    await triggerKeyEvent(button, 'keydown', 'Escape');
    await triggerKeyEvent(button, 'keydown', 'H');

    assert.dom('.cds--dropdown').hasClass('cds--dropdown--open');
    assert
      .dom('.cds--list-box__menu-item--highlighted')
      .hasText('Chair', '"ch" is searched from the first item');
  });

  test('@disabled prevents opening', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @disabled={{true}}
        />
      </template>,
    );

    assert.dom('.cds--list-box__field').isDisabled();
    assert.dom('.cds--dropdown').hasClass('cds--dropdown--disabled');
    // A native `disabled` button can't receive a real click at all (and
    // `click()` throws if you try), which is itself the assertion that
    // matters here - the browser refuses interaction, so there's nothing
    // left for the component to guard against.
    assert.dom('.cds--dropdown').doesNotHaveClass('cds--dropdown--open');
  });

  test('@invalid and @invalidText render the invalid state', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @invalid={{true}}
          @invalidText="This field is required"
        />
      </template>,
    );

    assert.dom('.cds--dropdown').hasClass('cds--dropdown--invalid');
    assert.dom('.cds--dropdown').hasClass('cds--list-box--invalid');
    assert.dom('.cds--dropdown').hasAttribute('data-invalid', 'true');
    assert.dom('.cds--list-box__invalid-icon').exists();
    assert.dom('.cds--form-requirement').hasText('This field is required');
  });

  test('@invalid combined with a decorator block adds both state and decorator classes', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @invalid={{true}}
          @invalidText="This field is required"
        >
          <:decorator as |AILabel|><AILabel /></:decorator>
        </Dropdown>
      </template>,
    );

    assert.dom('.cds--dropdown').hasClass('cds--dropdown--invalid');
    assert.dom('.cds--dropdown').hasClass('cds--list-box--invalid');
    assert
      .dom('.cds--dropdown__wrapper')
      .hasClass('cds--list-box__wrapper--decorator');
    assert
      .dom(
        '.cds--list-box__inner-wrapper--decorator .cds--ai-label__button--mini',
      )
      .exists('the yielded AI label is mini, as in Carbon React');
  });

  test('@warn and @warnText render the warning state when not invalid', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @warn={{true}}
          @warnText="Careful with this"
        />
      </template>,
    );

    assert.dom('.cds--dropdown').hasClass('cds--dropdown--warning');
    assert.dom('.cds--dropdown').hasClass('cds--list-box--warning');
    assert.dom('.cds--form-requirement').hasText('Careful with this');
  });

  test("@direction='top' adds cds--list-box--up", async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @direction="top"
        />
      </template>,
    );

    assert.dom('.cds--dropdown').hasClass('cds--list-box--up');
  });

  test('@autoAlign positions the open menu as wide as the field, and no taller than the room', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @autoAlign={{true}}
        />
      </template>,
    );
    assert.dom('.cds--dropdown').hasClass('cds--autoalign');

    await click('.cds--list-box__field');

    const menu = find('.cds--list-box__menu') as HTMLElement;
    const field = find('.cds--dropdown') as HTMLElement;

    assert.strictEqual(menu.style.position, 'fixed');
    assert.strictEqual(menu.style.width, `${field.clientWidth}px`);
    assert.ok(parseFloat(menu.style.maxHeight) > 0, 'caps its height');
    // So `cds--list-box--up`'s bottom doesn't stretch a flipped menu.
    assert.strictEqual(menu.style.insetBlockEnd, 'auto');

    await click('.cds--list-box__field');
    assert.strictEqual(menu.style.position, '');
    assert.strictEqual(menu.style.width, '');
    assert.strictEqual(menu.style.maxHeight, '');
    assert.strictEqual(menu.style.insetBlockEnd, '');
  });

  test("@autoAlign with @direction='top' keeps the menu to its items' height", async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @direction="top"
          @autoAlign={{true}}
        />
      </template>,
    );
    await click('.cds--list-box__field');

    const menu = find('.cds--list-box__menu') as HTMLElement;
    const itemsHeight = [...menu.children].reduce(
      (sum, item) => sum + item.getBoundingClientRect().height,
      0,
    );
    const { height } = menu.getBoundingClientRect();

    assert.ok(height <= itemsHeight + 1, `${height}px for ${itemsHeight}px`);
  });

  module('the floating flags', () => {
    test('enable-v12-dynamic-floating-styles floats the menu without auto-aligning it', async function (assert) {
      await render(
        <template>
          <FeatureFlags @enableV12DynamicFloatingStyles={{true}}>
            <FloatingLayout @layout="clipped">
              <Dropdown
                @titleText="Choose an option"
                @label="Select an option"
                @items={{items}}
              />
            </FloatingLayout>
          </FeatureFlags>
        </template>,
      );
      // Only auto-aligning sets it, as in Carbon React.
      assert.dom('.cds--dropdown').doesNotHaveClass('cds--autoalign');

      await click('.cds--list-box__field');

      const menu = find('.cds--list-box__menu') as HTMLElement;
      const field = find('.cds--dropdown') as HTMLElement;

      assert.strictEqual(menu.style.position, 'fixed');
      assert.strictEqual(menu.style.width, `${field.clientWidth}px`);
      assert.notStrictEqual(menu.style.visibility, 'hidden', 'never hides');
    });

    test('enable-v12-autoalign auto-aligns it unless @autoAlign is false', async function (assert) {
      const autoAlign = tracked<boolean | undefined>(undefined);

      await render(
        <template>
          <FeatureFlags @enableV12Autoalign={{true}}>
            <FloatingLayout @layout="clipped">
              <Dropdown
                @titleText="Choose an option"
                @label="Select an option"
                @items={{items}}
                @autoAlign={{autoAlign.value}}
              />
            </FloatingLayout>
          </FeatureFlags>
        </template>,
      );
      assert.dom('.cds--dropdown').hasClass('cds--autoalign');

      await click('.cds--list-box__field');

      const menu = find('.cds--list-box__menu') as HTMLElement;

      assert.strictEqual(menu.style.position, 'fixed');
      assert.strictEqual(
        menu.style.visibility,
        'hidden',
        'hides with its field',
      );

      autoAlign.value = false;
      await settled();

      assert.dom('.cds--dropdown').doesNotHaveClass('cds--autoalign');
      assert.strictEqual(
        menu.style.cssText,
        '',
        'takes off every style it set',
      );
    });

    test('with both flags, it flips the menu to the side with room unless @autoAlign is false', async function (assert) {
      const autoAlign = tracked<boolean | undefined>(undefined);

      await render(
        <template>
          <FeatureFlags
            @enableV12DynamicFloatingStyles={{true}}
            @enableV12Autoalign={{true}}
          >
            <FloatingLayout @layout="bottom">
              <Dropdown
                @titleText="Choose an option"
                @label="Select an option"
                @items={{items}}
                @autoAlign={{autoAlign.value}}
              />
            </FloatingLayout>
          </FeatureFlags>
        </template>,
      );
      await click('.cds--list-box__field');

      const menu = find('.cds--list-box__menu') as HTMLElement;
      const listBox = menu.parentElement!;

      assert.ok(
        menu.getBoundingClientRect().bottom <=
          listBox.getBoundingClientRect().top + 1,
        'flips above',
      );

      autoAlign.value = false;
      await settled();

      assert.dom('.cds--dropdown').doesNotHaveClass('cds--autoalign');
      // A teardown that ran after this run would have taken it off.
      assert.strictEqual(menu.style.insetBlockEnd, 'auto');
      assert.strictEqual(menu.style.position, 'fixed');
      assert.ok(
        menu.getBoundingClientRect().top >=
          listBox.getBoundingClientRect().bottom - 1,
        'stays below',
      );
      // Carbon's styles transition the menu's max-height.
      await waitForAnimationFrame();
      assert.ok(
        menu.getBoundingClientRect().bottom <=
          document
            .querySelector('#ember-testing-container')!
            .getBoundingClientRect().bottom +
            1,
        'no taller than the room below',
      );
    });
  });

  test('supports a custom item block for menu item rendering', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          as |item|
        >
          <strong data-test-item>{{item}}!</strong>
        </Dropdown>
      </template>,
    );

    await click('.cds--list-box__field');

    assert.dom('[data-test-item]').exists({ count: 3 });
    assert
      .dom('[role="option"]:nth-child(1) [data-test-item]')
      .hasText('Option 1!');
  });

  test('passes through html attributes', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          data-test-dropdown
          class="custom-class"
        />
      </template>,
    );

    assert.dom('[data-test-dropdown]').exists();
    assert.dom('[data-test-dropdown]').hasClass('custom-class');
  });

  test('@readOnly keeps the field focusable but prevents opening', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @readOnly={{true}}
        />
      </template>,
    );

    assert.dom('.cds--list-box__field').isNotDisabled();
    assert.dom('.cds--dropdown').hasClass('cds--dropdown--readonly');
    assert.dom('.cds--label').hasClass('cds--label--readonly');

    await click('.cds--list-box__field');

    assert.dom('.cds--dropdown').doesNotHaveClass('cds--dropdown--open');
  });

  test('@disabled wins over @readOnly, as in Carbon React', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @disabled={{true}}
          @readOnly={{true}}
        />
      </template>,
    );

    assert.dom('.cds--list-box__field').isDisabled();
    assert.dom('.cds--dropdown').doesNotHaveClass('cds--dropdown--readonly');
    assert
      .dom('.cds--label')
      .hasClass('cds--label--disabled')
      .doesNotHaveClass('cds--label--readonly');
  });

  test('reactively updates selection with a tracked value', async function (assert) {
    class State {
      @tracked selected: string | null = null;
    }
    const state = new State();

    const onChange = (data: { selectedItem: string | null }) => {
      state.selected = data.selectedItem;
    };

    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @selectedItem={{state.selected}}
          @onChange={{onChange}}
        />
      </template>,
    );

    assert.dom('.cds--list-box__label').hasText('Select an option');

    await click('.cds--list-box__field');
    await click('[role="option"]:nth-child(3)');

    assert.dom('.cds--list-box__label').hasText('Option 3');
  });

  test("default itemToString reads an object item's string `label`", async function (assert) {
    const objectItems = [{ label: 'Option 1' }, { label: 'Option 2' }];

    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{objectItems}}
        />
      </template>,
    );

    await click('.cds--list-box__field');

    assert.dom('[role="option"]:nth-child(1)').hasText('Option 1');

    await click('[role="option"]:nth-child(2)');

    assert.dom('.cds--list-box__label').hasText('Option 2');
  });

  test('default itemToString falls back to an empty string when there is no string `label`', async function (assert) {
    const objectItems = [{ id: 1 }, { label: 42 }];

    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{objectItems}}
        />
      </template>,
    );

    await click('.cds--list-box__field');

    assert
      .dom('[role="option"]:nth-child(1)')
      .hasText(
        '',
        'an object with no `label` renders as empty text, not "[object Object]"',
      );
    assert
      .dom('[role="option"]:nth-child(2)')
      .hasText('', 'a non-string `label` also falls back to empty text');
  });

  test('a custom @itemToString overrides the default rendering', async function (assert) {
    const objectItems = [
      { id: 1, name: 'First' },
      { id: 2, name: 'Second' },
    ];
    const itemToString = (item: { id: number; name: string }) =>
      `#${item.id} ${item.name}`;

    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{objectItems}}
          @itemToString={{itemToString}}
        />
      </template>,
    );

    await click('.cds--list-box__field');

    assert.dom('[role="option"]:nth-child(1)').hasText('#1 First');

    await click('[role="option"]:nth-child(2)');

    assert.dom('.cds--list-box__label').hasText('#2 Second');
  });

  test('typing two different characters within the reset window accumulates into one search query', async function (assert) {
    const typeaheadItems = ['Orange', 'Olive', 'Option'];

    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{typeaheadItems}}
        />
      </template>,
    );

    const button = find('.cds--list-box__field')!;

    await click(button);

    assert
      .dom('.cds--list-box__menu-item--highlighted')
      .doesNotExist('opens highlighting nothing');

    // Fire both keydowns back-to-back with no awaited settle in between, so
    // neither one lets the 500ms search-buffer-reset window elapse first.
    button.dispatchEvent(
      new KeyboardEvent('keydown', {
        key: 'o',
        bubbles: true,
        cancelable: true,
      }),
    );
    button.dispatchEvent(
      new KeyboardEvent('keydown', {
        key: 'p',
        bubbles: true,
        cancelable: true,
      }),
    );
    await settled();

    assert
      .dom('[role="option"]:nth-child(3)')
      .hasClass(
        'cds--list-box__menu-item--highlighted',
        'accumulated query "op" matches "Option", not just "o" or "p" alone',
      );
  });

  test('a pause longer than the reset window starts a new search query instead of accumulating', async function (assert) {
    const typeaheadItems = ['Orange', 'Olive', 'Option'];

    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{typeaheadItems}}
        />
      </template>,
    );

    const button = find('.cds--list-box__field')!;

    await click(button);
    await triggerKeyEvent(button, 'keydown', 'O');

    assert
      .dom('[role="option"]:nth-child(1)')
      .hasClass(
        'cds--list-box__menu-item--highlighted',
        '"o" alone matches "Orange"',
      );

    await rawTimeout(600);
    await triggerKeyEvent(button, 'keydown', 'P');

    assert
      .dom('[role="option"]:nth-child(1)')
      .hasClass(
        'cds--list-box__menu-item--highlighted',
        'no item starts with "p" alone, so the highlight is unchanged - it never sees the accumulated "op"',
      );
  });

  test('Tab closes the open menu', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
        />
      </template>,
    );

    const button = find('.cds--list-box__field')!;

    await click(button);

    assert.dom('.cds--dropdown').hasClass('cds--dropdown--open');

    await triggerKeyEvent(button, 'keydown', 'Tab');

    assert.dom('.cds--dropdown').doesNotHaveClass('cds--dropdown--open');
  });

  test('blurring the field closes the open menu', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
        />
      </template>,
    );

    const button = find('.cds--list-box__field')!;

    await click(button);

    assert.dom('.cds--dropdown').hasClass('cds--dropdown--open');

    await triggerEvent(button, 'blur');

    assert.dom('.cds--dropdown').doesNotHaveClass('cds--dropdown--open');
    assert.dom('.cds--dropdown').doesNotHaveClass('cds--dropdown--focus');
  });

  test('Enter or Space with nothing highlighted closes the menu without choosing, as in Carbon React', async function (assert) {
    const changes: unknown[] = [];

    const onChange = (data: unknown) => {
      changes.push(data);
    };

    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @onChange={{onChange}}
        />
      </template>,
    );

    const button = find('.cds--list-box__field')!;

    for (const key of ['Enter', ' ']) {
      await click(button);
      assert.dom('.cds--dropdown').hasClass('cds--dropdown--open');

      await triggerKeyEvent(button, 'keydown', key);
      assert
        .dom('.cds--dropdown')
        .doesNotHaveClass('cds--dropdown--open', `"${key}" closes it`);
    }

    assert.deepEqual(changes, []);
    assert.dom('.cds--list-box__label').hasText('Select an option');
  });

  test('Alt+ArrowDown opens the menu on nothing, as in Carbon React', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
        />
      </template>,
    );

    await triggerKeyEvent('.cds--list-box__field', 'keydown', 'ArrowDown', {
      altKey: true,
    });

    assert.dom('.cds--dropdown').hasClass('cds--dropdown--open');
    assert.dom('.cds--list-box__menu-item--highlighted').doesNotExist();
  });

  test('Home and End jump the highlight to the first and last item', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
        />
      </template>,
    );

    const button = find('.cds--list-box__field')!;

    await click(button);
    await triggerKeyEvent(button, 'keydown', 'ArrowDown');

    assert
      .dom('[role="option"]:nth-child(1)')
      .hasClass(
        'cds--list-box__menu-item--highlighted',
        'ArrowDown from no highlight goes to the first item',
      );

    await triggerKeyEvent(button, 'keydown', 'End');

    assert
      .dom('[role="option"]:nth-child(3)')
      .hasClass(
        'cds--list-box__menu-item--highlighted',
        'End jumps to the last item',
      );

    await triggerKeyEvent(button, 'keydown', 'Home');

    assert
      .dom('[role="option"]:nth-child(1)')
      .hasClass(
        'cds--list-box__menu-item--highlighted',
        'Home jumps to the first item',
      );
  });

  test('Home and End open an empty menu on nothing, as in Carbon React', async function (assert) {
    const none: string[] = [];

    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{none}}
        />
      </template>,
    );

    const button = find('.cds--list-box__field')!;

    await triggerKeyEvent(button, 'keydown', 'Home');

    assert.dom('.cds--dropdown').hasClass('cds--dropdown--open');
    assert.dom(button).doesNotHaveAttribute('aria-activedescendant');

    await triggerKeyEvent(button, 'keydown', 'Escape');
    await triggerKeyEvent(button, 'keydown', 'End');

    assert.dom('.cds--dropdown').hasClass('cds--dropdown--open');
    assert.dom(button).doesNotHaveAttribute('aria-activedescendant');
  });

  test('PageDown and PageUp move the highlight 10 items in the open menu, as in Carbon React', async function (assert) {
    const many = Array.from({ length: 15 }, (_, index) => `Item ${index + 1}`);

    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{many}}
        />
      </template>,
    );

    const button = find('.cds--list-box__field')!;
    const pageDown = new KeyboardEvent('keydown', {
      key: 'PageDown',
      bubbles: true,
      cancelable: true,
    });

    button.dispatchEvent(pageDown);
    await settled();

    assert.false(
      pageDown.defaultPrevented,
      'the closed field lets the page scroll',
    );
    assert.dom('.cds--dropdown').doesNotHaveClass('cds--dropdown--open');

    await triggerKeyEvent(button, 'keydown', 'ArrowDown');
    await triggerKeyEvent(button, 'keydown', 'PageDown');
    assert.dom('.cds--list-box__menu-item--highlighted').hasText('Item 11');

    await triggerKeyEvent(button, 'keydown', 'PageDown');
    assert
      .dom('.cds--list-box__menu-item--highlighted')
      .hasText('Item 15', 'stops at the last item');

    await triggerKeyEvent(button, 'keydown', 'PageUp');
    assert.dom('.cds--list-box__menu-item--highlighted').hasText('Item 5');

    await triggerKeyEvent(button, 'keydown', 'PageUp');
    assert
      .dom('.cds--list-box__menu-item--highlighted')
      .hasText('Item 1', 'stops at the first item');
  });

  test('Alt+ArrowUp in the open menu chooses the highlighted item, or only closes it, as in Carbon React', async function (assert) {
    const changes: unknown[] = [];

    const onChange = (data: { selectedItem: string | null }) => {
      changes.push(data);
    };

    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @onChange={{onChange}}
        />
      </template>,
    );

    const button = find('.cds--list-box__field')!;

    await triggerKeyEvent(button, 'keydown', 'ArrowDown', { altKey: true });
    await triggerKeyEvent(button, 'keydown', 'ArrowUp', { altKey: true });

    assert.dom('.cds--dropdown').doesNotHaveClass('cds--dropdown--open');
    assert.deepEqual(changes, [], 'with nothing highlighted, it only closes');

    await triggerKeyEvent(button, 'keydown', 'ArrowDown');
    await triggerKeyEvent(button, 'keydown', 'ArrowDown');
    await triggerKeyEvent(button, 'keydown', 'ArrowUp', { altKey: true });

    assert.dom('.cds--dropdown').doesNotHaveClass('cds--dropdown--open');
    assert.dom('.cds--list-box__label').hasText('Option 2');
    assert.deepEqual(changes, [{ selectedItem: 'Option 2' }]);
  });

  test("hovering an item doesn't move the highlight, and leaving the menu takes it away, as in Carbon React", async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
        />
      </template>,
    );

    await triggerKeyEvent('.cds--list-box__field', 'keydown', 'ArrowDown');
    await triggerEvent('[role="option"]:nth-child(3)', 'mouseenter');
    await triggerEvent('[role="option"]:nth-child(3)', 'mousemove');

    assert
      .dom('[role="option"]:nth-child(1)')
      .hasClass('cds--list-box__menu-item--highlighted');

    await triggerEvent('.cds--list-box__menu', 'mouseleave');

    assert.dom('.cds--list-box__menu-item--highlighted').doesNotExist();
    assert
      .dom('.cds--list-box__field')
      .doesNotHaveAttribute('aria-activedescendant');
  });

  module('disabled items', () => {
    interface Fruit {
      text: string;
      disabled?: boolean;
    }

    const fruits: Fruit[] = [
      { text: 'Apple', disabled: true },
      { text: 'Banana' },
      { text: 'Blueberry', disabled: true },
      { text: 'Cherry' },
      { text: 'Date', disabled: true },
    ];
    const fruitText = (fruit: Fruit) => fruit.text;
    const highlighted = '.cds--list-box__menu-item--highlighted';

    test("are marked disabled, and clicking or hovering one doesn't choose or highlight it", async function (assert) {
      const changes: unknown[] = [];

      const onChange = (data: { selectedItem: Fruit | null }) => {
        changes.push(data);
      };

      await render(
        <template>
          <Dropdown
            @titleText="Choose a fruit"
            @label="Select a fruit"
            @items={{fruits}}
            @itemToString={{fruitText}}
            @onChange={{onChange}}
          />
        </template>,
      );

      await click('.cds--list-box__field');

      assert
        .dom('[role="option"]:nth-child(1)')
        .hasAttribute('aria-disabled', 'true')
        .hasAttribute('disabled');
      assert
        .dom('[role="option"]:nth-child(2)')
        .hasAttribute('aria-disabled', 'false')
        .doesNotHaveAttribute('disabled');

      await triggerEvent('[role="option"]:nth-child(3)', 'mousemove');

      assert
        .dom('[role="option"]:nth-child(3)')
        .doesNotHaveClass('cds--list-box__menu-item--highlighted');

      await click('[role="option"]:nth-child(1)');

      assert.dom('.cds--list-box__label').hasText('Select a fruit');
      assert.dom('.cds--dropdown').hasClass('cds--dropdown--open');
      assert.deepEqual(changes, []);
    });

    test('ArrowDown opens the menu on nothing when the first item is disabled, as in Carbon React', async function (assert) {
      await render(
        <template>
          <Dropdown
            @titleText="Choose a fruit"
            @label="Select a fruit"
            @items={{fruits}}
            @itemToString={{fruitText}}
          />
        </template>,
      );

      const button = find('.cds--list-box__field')!;

      await triggerKeyEvent(button, 'keydown', 'ArrowDown');
      assert.dom('.cds--dropdown').hasClass('cds--dropdown--open');
      assert.dom(highlighted).doesNotExist();

      await triggerKeyEvent(button, 'keydown', 'ArrowDown');
      assert.dom(highlighted).hasText('Banana');
    });

    test('the arrow keys, Home and End skip them', async function (assert) {
      const banana = fruits[1];

      await render(
        <template>
          <Dropdown
            @titleText="Choose a fruit"
            @label="Select a fruit"
            @items={{fruits}}
            @itemToString={{fruitText}}
            @initialSelectedItem={{banana}}
          />
        </template>,
      );

      const button = find('.cds--list-box__field')!;

      await triggerKeyEvent(button, 'keydown', 'ArrowDown');
      assert.dom(`[role="option"]:nth-child(2)${highlighted}`).exists();

      await triggerKeyEvent(button, 'keydown', 'ArrowDown');
      assert.dom(`[role="option"]:nth-child(4)${highlighted}`).exists();

      await triggerKeyEvent(button, 'keydown', 'ArrowDown');
      assert
        .dom(`[role="option"]:nth-child(4)${highlighted}`)
        .exists('stays on the last enabled item');

      await triggerKeyEvent(button, 'keydown', 'Home');
      assert.dom(`[role="option"]:nth-child(2)${highlighted}`).exists();

      await triggerKeyEvent(button, 'keydown', 'ArrowUp');
      assert
        .dom(`[role="option"]:nth-child(2)${highlighted}`)
        .exists('stays on the first enabled item');

      await triggerKeyEvent(button, 'keydown', 'End');
      assert.dom(`[role="option"]:nth-child(4)${highlighted}`).exists();

      await triggerKeyEvent(button, 'keydown', 'Enter');
      assert.dom('.cds--list-box__label').hasText('Cherry');
    });

    test('Home and End open the closed menu on the first or last enabled item, as in Carbon React', async function (assert) {
      await render(
        <template>
          <Dropdown
            @titleText="Choose a fruit"
            @label="Select a fruit"
            @items={{fruits}}
            @itemToString={{fruitText}}
          />
        </template>,
      );

      const button = find('.cds--list-box__field')!;

      await triggerKeyEvent(button, 'keydown', 'End');
      assert.dom('.cds--dropdown').hasClass('cds--dropdown--open');
      assert.dom(highlighted).hasText('Cherry');

      await triggerKeyEvent(button, 'keydown', 'Escape');
      await triggerKeyEvent(button, 'keydown', 'Home');
      assert.dom('.cds--dropdown').hasClass('cds--dropdown--open');
      assert.dom(highlighted).hasText('Banana');
    });

    test('typing skips them', async function (assert) {
      await render(
        <template>
          <Dropdown
            @titleText="Choose a fruit"
            @label="Select a fruit"
            @items={{fruits}}
            @itemToString={{fruitText}}
          />
        </template>,
      );

      const button = find('.cds--list-box__field')!;

      await triggerKeyEvent(button, 'keydown', 'B');
      assert.dom(highlighted).hasText('Banana');

      await rawTimeout(600);
      await triggerKeyEvent(button, 'keydown', 'B');
      assert
        .dom(highlighted)
        .hasText('Banana', 'Blueberry is disabled, so it stays');

      await rawTimeout(600);
      await triggerKeyEvent(button, 'keydown', 'D');
      assert.dom(highlighted).hasText('Banana', 'so is Date');
    });

    test('Enter on a disabled selected item closes the menu without choosing it', async function (assert) {
      const date = fruits[4];
      const changes: unknown[] = [];

      const onChange = (data: { selectedItem: Fruit | null }) => {
        changes.push(data);
      };

      await render(
        <template>
          <Dropdown
            @titleText="Choose a fruit"
            @label="Select a fruit"
            @items={{fruits}}
            @itemToString={{fruitText}}
            @initialSelectedItem={{date}}
            @onChange={{onChange}}
          />
        </template>,
      );

      const button = find('.cds--list-box__field')!;

      await click(button);
      assert.dom(`[role="option"]:nth-child(5)${highlighted}`).exists();

      await triggerKeyEvent(button, 'keydown', 'Enter');
      assert.dom('.cds--dropdown').doesNotHaveClass('cds--dropdown--open');
      assert.dom('.cds--list-box__label').hasText('Date');
      assert.deepEqual(changes, []);
    });
  });

  test('aria-describedby points at the helper text element', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @helperText="Some helpful text"
        />
      </template>,
    );

    const button = find('.cds--list-box__field')!;
    const describedBy = button.getAttribute('aria-describedby');

    assert.true(
      !!describedBy,
      'aria-describedby is set when helper text is shown',
    );
    assert.dom(`#${describedBy}`).hasText('Some helpful text');
  });

  test('@size renders the corresponding size classes', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @size="sm"
        />
      </template>,
    );

    assert.dom('.cds--dropdown').hasClass('cds--dropdown--sm');
    assert.dom('.cds--dropdown').hasClass('cds--list-box--sm');
    assert.dom('.cds--dropdown').hasClass('cds--layout--size-sm');
  });

  test("@size takes the list boxes' xs, as Carbon React's does", async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @size="xs"
        />
      </template>,
    );

    assert.dom('.cds--dropdown').hasClass('cds--dropdown--xs');
    assert.dom('.cds--dropdown').hasClass('cds--list-box--xs');
    assert.dom('.cds--dropdown').hasClass('cds--layout--size-xs');
  });

  test('without @size, renders no size classes, following an enclosing Layout', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
        />
      </template>,
    );

    assert.dom('.cds--dropdown').doesNotHaveClass('cds--dropdown--md');
    assert.dom('.cds--dropdown').doesNotHaveClass('cds--layout--size-md');
  });

  test("@type='inline' adds the inline layout classes and suppresses helper text", async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @type="inline"
          @helperText="Some helpful text"
        />
      </template>,
    );

    assert
      .dom('.cds--dropdown__wrapper')
      .hasClass('cds--dropdown__wrapper--inline');
    assert
      .dom('.cds--dropdown__wrapper')
      .hasClass('cds--list-box__wrapper--inline');
    assert
      .dom('.cds--dropdown')
      .hasClass('cds--dropdown--inline')
      .doesNotHaveClass('cds--list-box--inline', 'which would pad it less');
    assert
      .dom('.cds--label')
      .exists('the label row is still rendered when inline');
    assert
      .dom('.cds--form__helper-text')
      .doesNotExist('inline suppresses helper text');
  });

  test('@hideLabel visually hides the label without removing it', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @hideLabel={{true}}
        />
      </template>,
    );

    assert.dom('.cds--label').hasClass('cds--visually-hidden');
    assert.dom('.cds--label').hasText('Choose an option');
  });

  test('renders the items only while open, with a checkmark on the selected one', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @initialSelectedItem="Option 2"
        />
      </template>,
    );
    assert.dom('[role="option"]').doesNotExist('closed');

    await click('.cds--list-box__field');
    assert.dom('[role="option"]').exists({ count: 3 });
    assert.dom('.cds--list-box__menu-item__selected-icon').exists({ count: 1 });
    assert
      .dom(
        '.cds--list-box__menu-item--active .cds--list-box__menu-item__selected-icon',
      )
      .exists();
  });

  test('@id goes on the list box, and the label is for the button, as in Carbon React', async function (assert) {
    await render(
      <template>
        <Dropdown
          @id="dd"
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @disabled={{true}}
        />
      </template>,
    );

    assert
      .dom('#dd')
      .hasClass('cds--list-box')
      .hasClass('cds--dropdown--disabled')
      .hasClass('cds--list-box--disabled', 'so an inline one has no hover');
    const button = find('#dd button')!;

    assert.dom('label').hasAttribute('for', button.id);
    assert.dom(button).hasAttribute('aria-labelledby', find('label')!.id);
  });

  test('clicking the label opens the menu, unless read-only, as in Carbon React', async function (assert) {
    const readOnly = tracked(false);

    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @readOnly={{readOnly.value}}
        />
      </template>,
    );

    await click('label');
    assert.dom('.cds--list-box__field').hasAttribute('aria-expanded', 'true');
    assert.dom('.cds--list-box__field').isFocused();
    await click('.cds--list-box__field');

    readOnly.value = true;
    await settled();
    await click('label');
    assert.dom('.cds--list-box__field').hasAttribute('aria-expanded', 'false');
  });

  test('a disabled or read-only Dropdown is neither invalid nor warning, as in Carbon React', async function (assert) {
    await render(
      <template>
        <Dropdown
          class="disabled"
          @titleText="Disabled"
          @label="Select an option"
          @items={{items}}
          @disabled={{true}}
          @invalid={{true}}
          @invalidText="Required"
        />
        <Dropdown
          class="read-only"
          @titleText="Read-only"
          @label="Select an option"
          @items={{items}}
          @readOnly={{true}}
          @warn={{true}}
          @warnText="Careful"
        />
      </template>,
    );

    assert.dom('.disabled .cds--list-box').doesNotHaveAttribute('data-invalid');
    assert.dom('.disabled .cds--dropdown--invalid').doesNotExist();
    assert.dom('.read-only .cds--dropdown--warning').doesNotExist();
    assert.dom('.cds--form-requirement').doesNotExist();
    assert.dom('.cds--list-box__invalid-icon').doesNotExist();
  });

  test('describes the field with its invalid, warning or helper text', async function (assert) {
    const state = tracked<'invalid' | 'warn' | 'helper'>('invalid');

    await render(
      <template>
        <Dropdown
          @id="dd"
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @invalid={{eq state.value "invalid"}}
          @invalidText="Required"
          @warn={{eq state.value "warn"}}
          @warnText="Careful"
          @helperText="Pick one"
        />
      </template>,
    );
    assert.dom('#dd button').hasAttribute('aria-describedby', 'dd-error-msg');
    assert.dom('#dd-error-msg').hasText('Required');
    assert.dom('#dd-helper-text').doesNotExist('the error replaces the helper');

    state.value = 'warn';
    await settled();
    assert.dom('#dd button').hasAttribute('aria-describedby', 'dd-warn-msg');
    assert.dom('#dd-warn-msg').hasText('Careful');
    assert
      .dom('#dd-helper-text')
      .doesNotExist('the warning replaces the helper');

    state.value = 'helper';
    await settled();
    assert.dom('#dd button').hasAttribute('aria-describedby', 'dd-helper-text');
    assert.dom('#dd-helper-text').hasText('Pick one');
  });

  test('gives an item a title only when its text is cut off', async function (assert) {
    const longItems = [
      'Short',
      'A very long option label that cannot possibly fit in a narrow menu',
    ];

    await render(
      <template>
        <style nonce={{nonce}}>
          .dropdown-test__narrow {
            width: 8rem;
          }
        </style>
        <Dropdown
          class="dropdown-test__narrow"
          @titleText="Choose an option"
          @label="Select an option"
          @items={{longItems}}
        />
      </template>,
    );
    await click('.cds--list-box__field');

    const [short, long] = Array.from(
      document.querySelectorAll('[role="option"]'),
    );

    assert.dom(short).doesNotHaveAttribute('title');
    assert.dom(long).hasAttribute('title', longItems[1]!);
  });

  test('an inline invalid field gets the inline invalid wrapper classes', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @type="inline"
          @invalid={{true}}
          @invalidText="Required"
        />
      </template>,
    );

    assert
      .dom('.cds--list-box__wrapper')
      .hasClass('cds--dropdown__wrapper--inline--invalid')
      .hasClass('cds--list-box__wrapper--inline--invalid');
  });

  test('the focus class applies only while nothing is selected', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
        />
      </template>,
    );
    await focus('.cds--list-box__field');
    assert.dom('.cds--dropdown').hasClass('cds--dropdown--focus');

    await triggerKeyEvent('.cds--list-box__field', 'keydown', 'ArrowDown');
    assert
      .dom('.cds--dropdown')
      .doesNotHaveClass('cds--dropdown--focus', 'ArrowDown, as in React');

    await triggerKeyEvent('.cds--list-box__field', 'keydown', 'Escape');
    await triggerKeyEvent('.cds--list-box__field', 'keydown', 'Enter');
    assert.dom('.cds--dropdown').hasClass('cds--dropdown--focus', 'Enter');

    await click('[role="option"]');
    await focus('.cds--list-box__field');
    assert.dom('.cds--dropdown').doesNotHaveClass('cds--dropdown--focus');
  });

  test('the menu icon is labelled by what clicking does', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
        />
      </template>,
    );
    assert.dom('.cds--list-box__menu-icon title').hasText('Open menu');
    assert
      .dom('.cds--list-box__menu-icon svg')
      .hasAttribute('aria-label', 'Open menu')
      .hasAttribute('role', 'img');

    await click('.cds--list-box__field');
    assert.dom('.cds--list-box__menu-icon title').hasText('Close menu');
    assert
      .dom('.cds--list-box__menu-icon svg')
      .hasAttribute('aria-label', 'Close menu');
  });

  test('keeps the highlighted item in view', async function (assert) {
    const many = Array.from({ length: 30 }, (_, index) => `Option ${index}`);

    const isInView = () => {
      const menu = find('[role="listbox"]')!.getBoundingClientRect();
      const item = find(
        '.cds--list-box__menu-item--highlighted',
      )!.getBoundingClientRect();

      return item.top >= menu.top - 1 && item.bottom <= menu.bottom + 1;
    };

    await render(
      <template>
        <Dropdown
          @titleText="Pick"
          @label="Pick one"
          @items={{many}}
          @initialSelectedItem="Option 25"
        />
      </template>,
    );
    await click('.cds--list-box__field');
    assert.true(isInView(), 'the selected item, as the menu opens');

    await triggerKeyEvent('.cds--list-box__field', 'keydown', 'Home');
    assert.true(isInView(), 'the first item');

    await triggerKeyEvent('.cds--list-box__field', 'keydown', 'End');
    assert.true(isInView(), 'the last item');
  });

  test('aria-activedescendant names no item once @items has fewer', async function (assert) {
    const items = tracked(['Apple', 'Banana', 'Cherry']);

    await render(
      <template>
        <Dropdown @titleText="Pick" @label="Pick one" @items={{items.value}} />
      </template>,
    );
    await focus('.cds--list-box__field');
    await triggerKeyEvent('.cds--list-box__field', 'keydown', 'ArrowDown');
    await triggerKeyEvent('.cds--list-box__field', 'keydown', 'End');
    assert
      .dom('.cds--list-box__field')
      .hasAria('activedescendant', findAll('[role="option"]')[2]!.id);

    items.value = ['Apple', 'Banana'];
    await settled();
    assert
      .dom('.cds--list-box__field')
      .doesNotHaveAttribute('aria-activedescendant');
  });

  test("a read-only field's keys don't scroll the page", async function (assert) {
    const prevented: boolean[] = [];
    const record = (event: Event) => prevented.push(event.defaultPrevented);

    await render(
      <template>
        {{! eslint-disable-next-line ember/template-no-invalid-interactive }}
        <div {{on "keydown" record}}>
          <Dropdown
            @titleText="Pick"
            @label="Pick one"
            @items={{array "Apple"}}
            @readOnly={{true}}
          />
        </div>
      </template>,
    );

    for (const key of ['ArrowDown', 'ArrowUp', ' ', 'Enter', 'Tab']) {
      await triggerKeyEvent('.cds--list-box__field', 'keydown', key);
    }

    assert.deepEqual(prevented, [true, true, true, true, false]);
  });

  test("Escape closing the menu doesn't reach the page", async function (assert) {
    let escapes = 0;

    const onKeydown = (event: KeyboardEvent) => {
      if (event.key === 'Escape') {
        escapes++;
      }
    };

    await render(
      <template>
        {{! eslint-disable-next-line ember/template-no-invalid-interactive -- a probe for keydowns that escape the Dropdown }}
        <div {{on "keydown" onKeydown}}>
          <Dropdown
            @titleText="Choose an option"
            @label="Select an option"
            @items={{items}}
          />
        </div>
      </template>,
    );
    await click('.cds--list-box__field');
    await triggerKeyEvent('.cds--list-box__field', 'keydown', 'Escape');

    assert.dom('.cds--dropdown').doesNotHaveClass('cds--dropdown--open');
    assert.strictEqual(escapes, 0);
  });

  test('a space mid-typeahead is part of what is typed', async function (assert) {
    const spaced = ['Option 1', 'Option 2', 'Optional'];

    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{spaced}}
        />
      </template>,
    );
    const button = find('.cds--list-box__field')!;

    await click(button);

    // Back to back, so the typeahead buffer doesn't reset in between.
    for (const key of ['o', 'p', 't', 'i', 'o', 'n', ' ', '2']) {
      button.dispatchEvent(
        new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true }),
      );
    }

    await settled();

    assert.dom('.cds--dropdown').hasClass('cds--dropdown--open');
    assert
      .dom('[role="option"]:nth-child(2)')
      .hasClass('cds--list-box__menu-item--highlighted');
  });

  test('clicking the field still reaches page-level listeners', async function (assert) {
    let clicks = 0;
    const onDocumentClick = () => clicks++;

    document.addEventListener('click', onDocumentClick);

    try {
      await render(
        <template>
          <Dropdown
            @titleText="Choose an option"
            @label="Select an option"
            @items={{items}}
          />
        </template>,
      );
      await click('.cds--list-box__field');
    } finally {
      document.removeEventListener('click', onDocumentClick);
    }

    assert.strictEqual(clicks, 1, 'an open Popover elsewhere can still close');
  });

  test('puts no whitespace in its closed menu or around an option', async function (assert) {
    const items = ['Option 1', 'Option 2'];

    await render(
      <template>
        <Dropdown @titleText="Choose" @label="Select" @items={{items}} />
      </template>,
    );

    assert.true(find('.cds--list-box__menu')!.matches(':empty'));
    await click('.cds--list-box__field');
    assert.strictEqual(
      find('.cds--list-box__menu-item__option')!.textContent,
      'Option 1',
    );
  });
  test('@translateWithId labels the menu icon', async function (assert) {
    const translate = (id: string) => `t:${id}`;

    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @translateWithId={{translate}}
        />
      </template>,
    );
    assert
      .dom('.cds--list-box__menu-icon svg')
      .hasAttribute('aria-label', 't:open.menu');

    await click('.cds--list-box__field');
    assert
      .dom('.cds--list-box__menu-icon svg')
      .hasAttribute('aria-label', 't:close.menu');
  });

  test('a selectedItem block renders the selection in the closed field', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @initialSelectedItem="Option 2"
        >
          <:selectedItem as |item|><em>Picked {{item}}</em></:selectedItem>
        </Dropdown>
      </template>,
    );

    assert.dom('.cds--list-box__label em').hasText('Picked Option 2');
    assert
      .dom('.cds--list-box__field')
      .hasAttribute('title', 'Option 2', 'the title still uses itemToString');

    await click('.cds--list-box__field');
    assert
      .dom('[role="option"]:nth-child(1)')
      .hasText('Option 1', 'the menu items are untouched');
  });

  test('the label shows without a selection, and the block follows a selection', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
        >
          <:selectedItem as |item|><em>Picked {{item}}</em></:selectedItem>
        </Dropdown>
      </template>,
    );

    assert.dom('.cds--list-box__label').hasText('Select an option');
    assert.dom('.cds--list-box__label em').doesNotExist();

    await click('.cds--list-box__field');
    await click('[role="option"]:nth-child(3)');
    assert.dom('.cds--list-box__label em').hasText('Picked Option 3');
  });

  test('a selectedItem block renders beside a decorator', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @initialSelectedItem="Option 2"
        >
          <:selectedItem as |item|><em>Picked {{item}}</em></:selectedItem>
          <:decorator as |AILabel|><AILabel /></:decorator>
        </Dropdown>
      </template>,
    );

    assert.dom('.cds--list-box__label em').hasText('Picked Option 2');
    assert
      .dom(
        '.cds--list-box__inner-wrapper--decorator .cds--ai-label__button--mini',
      )
      .exists();
  });

  test('a selectedItem block and a default block are independent', async function (assert) {
    await render(
      <template>
        <Dropdown
          @titleText="Choose an option"
          @label="Select an option"
          @items={{items}}
          @initialSelectedItem="Option 1"
        >
          <:default as |item|><b>{{item}}</b></:default>
        </Dropdown>
      </template>,
    );

    assert.dom('.cds--list-box__label').hasText('Option 1');
    assert.dom('.cds--list-box__label b').doesNotExist();

    await click('.cds--list-box__field');
    assert.dom('[role="option"] b').exists({ count: 3 });
  });
});
