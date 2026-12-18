import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, fillIn, render, waitUntil, findAll } from '@ember/test-helpers';
import List from '#src/components/list.gts';

module('Integration | Component | List', (hooks) => {
  setupRenderingTest(hooks);

  test('@loading renders the skeleton', async function (assert) {
    await render(<template><List @loading={{true}} /></template>);

    assert.dom('.cds--skeleton').exists();
  });

  test('renders all items once the initial page slice is applied after insert', async function (assert) {
    await render(
      <template>
        <List @items={{array "a" "b" "c"}} as |list|>
          <list.BodyRows as |row|>
            <row.Row>
              <list.Column>{{row.item}}</list.Column>
            </row.Row>
          </list.BodyRows>
        </List>
      </template>,
    );

    await waitUntil(() => findAll('.cds--structured-list-row').length === 3, {
      timeout: 2000,
    });

    assert.dom('.cds--structured-list-row').exists({ count: 3 });
  });

  test('the SearchInput filters the items as it is typed into', async function (assert) {
    await render(
      <template>
        <List
          @items={{array
            (hash name="apple")
            (hash name="banana")
            (hash name="cherry")
          }}
          as |list|
        >
          <list.SearchInput @labelText="Filter" />
          <list.BodyRows as |row|>
            <row.Row>
              <list.Column>{{row.item.name}}</list.Column>
            </row.Row>
          </list.BodyRows>
        </List>
      </template>,
    );

    await fillIn('.cds--search-input', 'an');

    assert.dom('.cds--structured-list-row').exists({ count: 1 });
    assert.dom('.cds--structured-list-row').hasText('banana');
    assert.dom('.cds--search-input').hasValue('an');

    await click('.cds--search-close');

    assert.dom('.cds--structured-list-row').exists({ count: 3 });
    assert.dom('.cds--search-input').hasValue('');
  });

  test('the SearchInput filters by its @defaultValue from the start', async function (assert) {
    await render(
      <template>
        <List
          @items={{array
            (hash name="apple")
            (hash name="banana")
            (hash name="cherry")
          }}
          as |list|
        >
          <list.SearchInput @defaultValue="an" />
          <list.BodyRows as |row|>
            <row.Row>
              <list.Column>{{row.item.name}}</list.Column>
            </row.Row>
          </list.BodyRows>
        </List>
      </template>,
    );

    assert.dom('.cds--structured-list-row').exists({ count: 1 });
    assert.dom('.cds--structured-list-row').hasText('banana');
    assert.dom('.cds--search-input').hasValue('an');
  });

  test("the SearchInput takes Search's arguments", async function (assert) {
    let cleared = 0;
    const onClear = () => cleared++;

    await render(
      <template>
        <List @items={{array (hash name="apple")}} as |list|>
          <list.SearchInput @light={{false}} @size="lg" @onClear={{onClear}} />
        </List>
      </template>,
    );

    assert
      .dom('.cds--search')
      .hasClass('cds--search--lg')
      .doesNotHaveClass('cds--search--light');

    await fillIn('.cds--search-input', 'ap');
    await click('.cds--search-close');

    assert.strictEqual(cleared, 1);
  });

  test('yields a SearchInput and Pagination that render inside the structured list section', async function (assert) {
    await render(
      <template>
        <List @items={{array "a" "b" "c"}} as |list|>
          <list.SearchInput />
          <list.Pagination />
          <list.BodyRows as |row|>
            <row.Row>
              <list.Column>{{row.item}}</list.Column>
            </row.Row>
          </list.BodyRows>
        </List>
      </template>,
    );

    assert
      .dom('.cds--structured-list .cds--search')
      .exists('SearchInput renders inside the structured list section');
    assert
      .dom('.cds--structured-list .cds--pagination')
      .exists('Pagination renders inside the structured list section');

    const search = document.querySelector('.cds--search') as HTMLElement;
    const pagination = document.querySelector(
      '.cds--pagination',
    ) as HTMLElement;

    assert.strictEqual(
      getComputedStyle(search).display,
      'table-caption',
      '.cds--ember-list sets its .cds--search to display: table-caption',
    );
    assert.strictEqual(
      getComputedStyle(pagination).position,
      'absolute',
      '.cds--ember-list sets its .cds--pagination to position: absolute',
    );
  });

  const many = Array.from({ length: 25 }, (_, i) => `Item ${i + 1}`);
  const none: string[] = [];

  test('list.Pagination reports the first slice once it renders, and pages', async function (assert) {
    await render(
      <template>
        <List @items={{many}} as |list|>
          <list.Pagination />
          <list.BodyRows as |row|>
            <row.Row>
              <list.Column>{{row.item}}</list.Column>
            </row.Row>
          </list.BodyRows>
        </List>
      </template>,
    );

    assert.dom('.cds--structured-list-row').exists({ count: 10 });
    assert.dom('.cds--pagination__items-count').hasText('1–10 of 25 items');
    await click('.cds--pagination__button--forward');
    assert.dom('.cds--structured-list-row').hasText('Item 11');
  });

  test('list.Pagination with no items shows an empty range', async function (assert) {
    await render(
      <template>
        <List @items={{none}} as |list|>
          <list.Pagination />
          <list.BodyRows as |row|>
            <row.Row>
              <list.Column>{{row.item}}</list.Column>
            </row.Row>
          </list.BodyRows>
        </List>
      </template>,
    );

    assert.dom('.cds--structured-list-row').doesNotExist();
    assert.dom('.cds--pagination__items-count').hasText('0–0 of 0 items');
  });
});
