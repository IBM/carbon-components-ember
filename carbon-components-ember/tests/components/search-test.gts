import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  fillIn,
  click,
  settled,
  triggerEvent,
  triggerKeyEvent,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import Search from '#src/components/search.gts';

import type { TOC } from '@ember/component/template-only';

module('Integration | Component | Search', (hooks) => {
  setupRenderingTest(hooks);

  test('should render a labelled search input', async function (assert) {
    await render(<template><Search @labelText="Search" /></template>);

    assert.dom('[role="search"].cds--search').exists();
    assert.dom('input.cds--search-input').exists();
    assert.dom('.cds--label').hasText('Search');
  });

  test('defaults to a type="search" input with a "Search" placeholder', async function (assert) {
    await render(<template><Search @labelText="Search" /></template>);

    assert
      .dom('input.cds--search-input')
      .hasAttribute('type', 'search')
      .hasAttribute('placeholder', 'Search')
      .hasAttribute('autocomplete', 'off');
  });

  test('takes placeholder, type and autocomplete attributes over its defaults', async function (assert) {
    await render(
      <template>
        <Search
          @labelText="Search"
          placeholder="Find something"
          type="text"
          autocomplete="on"
        />
      </template>,
    );

    assert
      .dom('input.cds--search-input')
      .hasAttribute('placeholder', 'Find something')
      .hasAttribute('type', 'text')
      .hasAttribute('autocomplete', 'on');
  });

  test('respects the value argument', async function (assert) {
    await render(
      <template><Search @labelText="Search" @value="my search" /></template>,
    );

    assert.dom('input.cds--search-input').hasValue('my search');
  });

  test('respects the disabled argument', async function (assert) {
    await render(
      <template><Search @labelText="Search" @disabled={{true}} /></template>,
    );

    assert.dom('input.cds--search-input').isDisabled();
    assert.dom('.cds--search').hasClass('cds--search--disabled');
  });

  test('applies the size class', async function (assert) {
    await render(
      <template><Search @labelText="Search" @size="sm" /></template>,
    );

    assert.dom('.cds--search').hasClass('cds--search--sm');
  });

  test("keeps Carbon's border, with the table toolbar's classes only when @expandable is set", async function (assert) {
    const expandable = tracked<boolean | undefined>(undefined);

    await render(
      <template>
        <Search @labelText="Search" @expandable={{expandable.value}} />
      </template>,
    );

    assert
      .dom('.cds--search')
      .doesNotHaveClass('cds--toolbar-search-container-persistent')
      .doesNotHaveClass('cds--toolbar-search-container-expandable');
    assert
      .dom('.cds--search-input')
      .hasStyle({ borderBottomWidth: '1px', borderBottomStyle: 'solid' });

    expandable.value = false;
    await settled();
    assert
      .dom('.cds--search')
      .hasClass('cds--toolbar-search-container-persistent');

    expandable.value = true;
    await settled();
    assert
      .dom('.cds--search')
      .hasClass('cds--toolbar-search-container-expandable');
  });

  test("renders Carbon React's markup: a tabindex on the magnifier, no marker attribute", async function (assert) {
    await render(<template><Search @labelText="Search" /></template>);

    assert.dom('.cds--search').doesNotHaveAttribute('data-search');
    assert.dom('.cds--search-magnifier').hasAttribute('tabindex', '-1');
  });

  test('always renders the clear button, hidden while there is nothing to clear', async function (assert) {
    const value = tracked('');

    await render(
      <template>
        <Search @labelText="Search" @value={{value.value}} />
      </template>,
    );

    assert.dom('.cds--search-close').hasClass('cds--search-close--hidden');

    value.value = 'a';
    await settled();
    assert
      .dom('.cds--search-close')
      .doesNotHaveClass('cds--search-close--hidden');
  });

  test('@isExpanded is true by default and hides the clear button when false', async function (assert) {
    const expanded = tracked<boolean | undefined>(undefined);

    await render(
      <template>
        <Search
          @labelText="Search"
          @value="abc"
          @isExpanded={{expanded.value}}
        />
      </template>,
    );

    assert
      .dom('.cds--search-close')
      .doesNotHaveClass('cds--search-close--hidden');

    expanded.value = false;
    await settled();
    assert.dom('.cds--search-close').hasClass('cds--search-close--hidden');

    expanded.value = true;
    await settled();
    assert
      .dom('.cds--search-close')
      .doesNotHaveClass('cds--search-close--hidden');
  });

  test('@renderIcon replaces the magnifier icon and gets its class', async function (assert) {
    const Custom: TOC<{ Args: { svgClass?: string } }> = <template>
      <svg data-test-custom class={{@svgClass}}></svg>
    </template>;

    await render(
      <template>
        <Search @labelText="Search" @renderIcon={{Custom}} />
      </template>,
    );

    assert
      .dom('.cds--search-magnifier [data-test-custom]')
      .hasClass('cds--search-magnifier-icon');
    assert.dom('.cds--search-magnifier svg').exists({ count: 1 });
  });

  test('an input handler hears the input event', async function (assert) {
    let received: Event | undefined;

    const onInput = (event: Event) => {
      received = event;
    };

    await render(
      <template>
        <Search @labelText="Search" {{on "input" onInput}} />
      </template>,
    );
    await fillIn('input.cds--search-input', 'carbon');

    assert.strictEqual(received?.type, 'input');
    assert.strictEqual((received?.target as HTMLInputElement).value, 'carbon');
  });

  test('a new @value replaces what was typed, even one it had before', async function (assert) {
    const value = tracked('');

    await render(
      <template>
        <Search @labelText="Search" @value={{value.value}} />
      </template>,
    );

    await fillIn('input.cds--search-input', 'a');
    value.value = 'a';
    await settled();
    assert.dom('input.cds--search-input').hasValue('a');

    value.value = '';
    await settled();
    assert.dom('input.cds--search-input').hasValue('');
    assert.dom('.cds--search-close').hasClass('cds--search-close--hidden');
  });

  test('what was typed shows until @value catches up', async function (assert) {
    await render(<template><Search @labelText="Search" @value="" /></template>);

    await fillIn('input.cds--search-input', 'a');

    assert.dom('input.cds--search-input').hasValue('a');
    assert.dom('.cds--search-close').exists();
  });

  test('@defaultValue fills an uncontrolled field', async function (assert) {
    await render(
      <template>
        <Search @labelText="Search" @defaultValue="carbon" />
      </template>,
    );

    assert.dom('input.cds--search-input').hasValue('carbon');
    assert.dom('.cds--search-close').exists();
  });

  test('shows a clear button once there is input and clears it on click', async function (assert) {
    await render(
      <template><Search @labelText="Search" @value="abc" /></template>,
    );

    assert.dom('.cds--search-close').exists();
    await click('.cds--search-close');

    assert.dom('input.cds--search-input').hasValue('');
    assert.dom('.cds--search-close').hasClass('cds--search-close--hidden');
  });

  test('calls onClear when the clear button is clicked', async function (assert) {
    let cleared = false;

    const onClear = () => {
      cleared = true;
    };

    await render(
      <template>
        <Search @labelText="Search" @value="abc" @onClear={{onClear}} />
      </template>,
    );
    await click('.cds--search-close');

    assert.true(cleared);
  });

  test('clicking the clear button fires an input event with the empty value, then calls onClear, and keeps focus in the field', async function (assert) {
    const calls: string[] = [];

    const onInput = (event: Event) => {
      calls.push(`input:${(event.target as HTMLInputElement).value}`);
    };

    const onClear = () => {
      calls.push('clear');
    };

    await render(
      <template>
        <Search
          @labelText="Search"
          @value="abc"
          @onClear={{onClear}}
          {{on "input" onInput}}
        />
      </template>,
    );
    await click('.cds--search-close');

    assert.deepEqual(calls, ['input:', 'clear']);
    assert.dom('input.cds--search-input').isFocused();
  });

  test('a controlled value follows an input handler, including the clear', async function (assert) {
    const value = tracked('');

    const onInput = (event: Event) => {
      value.value = (event.target as HTMLInputElement).value;
    };

    await render(
      <template>
        <Search
          @labelText="Search"
          @value={{value.value}}
          {{on "input" onInput}}
        />
      </template>,
    );
    await fillIn('input.cds--search-input', 'carbon');
    assert.strictEqual(value.value, 'carbon');
    assert.dom('input.cds--search-input').hasValue('carbon');

    await click('.cds--search-close');
    assert.strictEqual(value.value, '');
    assert.dom('input.cds--search-input').hasValue('');
  });

  test('Escape clears the field, and goes no further', async function (assert) {
    let cleared = false;
    const onClear = () => (cleared = true);
    let escapes = 0;

    const countEscape = (event: KeyboardEvent) => {
      if (event.key === 'Escape') {
        escapes++;
      }
    };

    document.addEventListener('keydown', countEscape);

    try {
      await render(
        <template>
          <Search
            @labelText="Search"
            @defaultValue="abc"
            @onClear={{onClear}}
          />
        </template>,
      );
      await triggerKeyEvent('input.cds--search-input', 'keydown', 'Escape');
    } finally {
      document.removeEventListener('keydown', countEscape);
    }

    assert.dom('input.cds--search-input').hasValue('');
    assert.true(cleared);
    assert.strictEqual(escapes, 0, 'the event stops at the field');
  });

  test('uses the closeButtonLabelText argument for the clear button', async function (assert) {
    await render(
      <template>
        <Search
          @labelText="Search"
          @value="abc"
          @closeButtonLabelText="Reset search"
        />
      </template>,
    );

    assert.dom('.cds--search-close').hasAttribute('aria-label', 'Reset search');
  });

  test('a press in the input activates it, and a press outside an empty search deactivates it', async function (assert) {
    await render(
      <template>
        <div id="outside">outside</div>
        <Search @expandable={{true}} @labelText="Search" />
      </template>,
    );

    await triggerEvent('.cds--search-input', 'mousedown');
    assert
      .dom('.cds--search')
      .hasClass(
        'cds--toolbar-search-container-active',
        'stays active after the press that activated it',
      );

    await triggerEvent('#outside', 'mousedown');
    assert
      .dom('.cds--search')
      .doesNotHaveClass('cds--toolbar-search-container-active');
  });

  test('stops listening on the document once it is torn down', async function (assert) {
    let listening = 0;
    // Only ever called with .apply(document, …).
    // eslint-disable-next-line @typescript-eslint/unbound-method
    const { addEventListener, removeEventListener } = document;

    document.addEventListener = (
      ...args: Parameters<typeof addEventListener>
    ) => {
      if (args[0] === 'mousedown') {
        listening++;
      }

      addEventListener.apply(document, args);
    };

    document.removeEventListener = (
      ...args: Parameters<typeof removeEventListener>
    ) => {
      if (args[0] === 'mousedown') {
        listening--;
      }

      removeEventListener.apply(document, args);
    };

    const show = tracked(true);

    try {
      await render(
        <template>
          {{#if show.value}}
            <Search @expandable={{true}} @labelText="Search" />
          {{/if}}
        </template>,
      );
      await triggerEvent('.cds--search-input', 'mousedown');
      assert.strictEqual(listening, 1);

      show.value = false;
      await settled();
      assert.strictEqual(listening, 0);
    } finally {
      document.addEventListener = addEventListener;
      document.removeEventListener = removeEventListener;
    }
  });

  test('attributes and {{on "click"}} go on the <input>, @className on the wrapper', async function (assert) {
    let clicks = 0;
    const onClick = () => clicks++;

    await render(
      <template>
        <Search
          @labelText="Search"
          @className="my-field"
          class="my-input"
          name="q"
          {{on "click" onClick}}
        />
      </template>,
    );

    assert.dom('.cds--search').hasClass('my-field');
    assert
      .dom('input.cds--search-input')
      .hasClass('my-input')
      .hasAttribute('name', 'q');
    await click('input.cds--search-input');
    assert.strictEqual(clicks, 1);
  });

  test('passes placeholder and disabled attributes to the input', async function (assert) {
    await render(
      <template>
        <Search @labelText="Search" placeholder="Find a domain" disabled />
      </template>,
    );

    assert
      .dom('input.cds--search-input')
      .hasAttribute('placeholder', 'Find a domain')
      .isDisabled();
  });
});
