import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, fillIn, render } from '@ember/test-helpers';
import FluidSearch from '#src/components/fluid-search.gts';
import FluidSearchSkeleton from '#src/components/fluid-search-skeleton.gts';

module('Integration | Component | FluidSearch', (hooks) => {
  setupRenderingTest(hooks);

  test('renders a search in the fluid style, as Carbon React does', async function (assert) {
    await render(
      <template>
        <FluidSearch
          @labelText="Search"
          @className="my-search"
          @placeholder="Prompt text"
          role="searchbox"
        />
      </template>,
    );

    assert
      .dom('[role="search"]')
      .hasClass('cds--search')
      .hasClass('cds--search--fluid')
      .hasClass('my-search');
    assert.dom('label.cds--label').hasText('Search');
    assert
      .dom('input.cds--search-input')
      .hasAttribute('placeholder', 'Prompt text')
      .hasAttribute('role', 'searchbox')
      .hasAttribute('type', 'search');
  });

  test('reports the term and clears it', async function (assert) {
    const changes: string[] = [];
    let cleared = 0;
    const onChange = (event: Event & { target: HTMLInputElement }) => {
      changes.push(event.target.value);
    };
    const onClear = () => cleared++;
    await render(
      <template>
        <FluidSearch
          @labelText="Search"
          @closeButtonLabelText="Clear"
          @onChange={{onChange}}
          @onClear={{onClear}}
        />
      </template>,
    );

    await fillIn('input', 'carbon');
    await click('button[aria-label="Clear"]');

    assert.deepEqual(changes, ['carbon', '']);
    assert.strictEqual(cleared, 1);
    assert.dom('input').hasValue('').isFocused();
  });

  test('takes a default value, or a disabled state', async function (assert) {
    await render(
      <template>
        <FluidSearch @labelText="Search" @defaultValue="carbon" />
        <FluidSearch @labelText="Disabled" @disabled={{true}} />
      </template>,
    );

    assert.dom('#ember-testing input').hasValue('carbon');
    assert
      .dom('.cds--search--disabled input')
      .isDisabled()
      .hasAttribute('autocomplete', 'off');
  });

  test('the skeleton renders a fluid field placeholder', async function (assert) {
    await render(<template><FluidSearchSkeleton class="extra" /></template>);

    assert
      .dom('.cds--form-item')
      .hasClass('cds--text-input--fluid__skeleton')
      .hasClass('extra');
    assert.dom('.cds--label.cds--skeleton').exists();
    assert.dom('.cds--skeleton.cds--text-input').exists();
  });
});
