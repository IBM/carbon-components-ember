import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, render, rerender, select } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { trackedObject } from '@ember/reactive/collections';
import PaginationNav from '#src/components/pagination-nav.gts';
import { setupMatchMedia } from '../helpers';

import type { PaginationNavTranslationId } from '#src/components/pagination-nav.gts';

const pages = (selector = '.cds--pagination-nav__page') =>
  Array.from(document.querySelectorAll(selector));

// The pages shown, as "1 …(2-10) 11 12*": the current one starred, and each
// select with the pages it holds.
const shown = () =>
  Array.from(document.querySelectorAll('.cds--pagination-nav__list-item'))
    .map((item) => {
      const options = item.querySelectorAll<HTMLElement>('option[data-page]');

      if (options.length > 0) {
        return `…(${options[0]!.dataset['page']}-${options[options.length - 1]!.dataset['page']})`;
      }

      const page = item.querySelector<HTMLElement>('button[data-page]');

      if (!page) {
        return null;
      }

      return `${page.dataset['page']}${page.hasAttribute('aria-current') ? '*' : ''}`;
    })
    .filter(Boolean)
    .join(' ');

module('Integration | Component | PaginationNav', function (hooks) {
  setupRenderingTest(hooks);
  const mediaQueryList = setupMatchMedia(hooks);

  test('attributes and the size go on the nav', async function (assert) {
    await render(
      <template>
        <PaginationNav
          @totalItems={{10}}
          @size="sm"
          class="custom"
          data-test-nav
          aria-label="pagination"
        />
      </template>,
    );

    assert
      .dom('nav')
      .hasClass('cds--pagination-nav')
      .hasClass('cds--layout--size-sm')
      .hasClass('custom')
      .hasAttribute('data-test-nav')
      .hasAttribute('aria-label', 'pagination');
  });

  test('@totalItems and @itemsShown set how many pages show', async function (assert) {
    await render(<template><PaginationNav @totalItems={{5}} /></template>);
    assert.strictEqual(pages().length, 5);

    await render(
      <template>
        <PaginationNav @totalItems={{10}} @itemsShown={{4}} />
      </template>,
    );
    assert.strictEqual(pages().length, 4);
  });

  test('a small screen shows as many pages as its size does', async function (assert) {
    await render(<template><PaginationNav @totalItems={{25}} /></template>);
    assert.strictEqual(mediaQueryList().media, '(max-width: 20rem)');
    assert.strictEqual(pages().length, 10);

    mediaQueryList().change(true);
    await rerender();
    assert.strictEqual(pages().length, 4, 'lg shows 4');
    assert.dom('[aria-current="page"]').hasAttribute('data-page', '1');

    await render(
      <template><PaginationNav @totalItems={{25}} @size="md" /></template>,
    );
    assert.strictEqual(pages().length, 5, 'md shows 5');
  });

  test('@page marks the current page', async function (assert) {
    await render(
      <template><PaginationNav @totalItems={{10}} @page={{3}} /></template>,
    );
    assert
      .dom('[aria-current="page"]')
      .hasAttribute('data-page', '4')
      .hasText('Active, Page4');
    assert.strictEqual(
      document.querySelector('[aria-current] span')?.textContent,
      'Active, Page',
    );
    assert.dom('[aria-live]').hasText('Page 4 of 10');
  });

  test('previous and next buttons move, and are disabled at the ends', async function (assert) {
    const changes: number[] = [];
    const onChange = (page: number) => changes.push(page);

    await render(
      <template>
        <PaginationNav @totalItems={{4}} @onChange={{onChange}} />
      </template>,
    );

    assert.dom('button[aria-labelledby]:disabled').exists({ count: 1 });
    const [previous, next] = Array.from(
      document.querySelectorAll<HTMLButtonElement>(
        '.cds--pagination-nav__list-item > .cds--icon-tooltip button',
      ),
    );

    assert.true(previous?.disabled, 'previous is disabled on the first page');
    assert.false(next?.disabled);

    await click(next!);
    assert.dom('[aria-current="page"]').hasAttribute('data-page', '2');
    await click('[data-page="4"]');
    assert.true(next?.disabled, 'next is disabled on the last page');
    assert.false(previous?.disabled);
    await click(previous!);
    assert.dom('[aria-current="page"]').hasAttribute('data-page', '3');
    assert.deepEqual(changes, [1, 3, 2]);
  });

  test('@loop goes around', async function (assert) {
    await render(
      <template><PaginationNav @totalItems={{4}} @loop={{true}} /></template>,
    );
    const [previous, next] = Array.from(
      document.querySelectorAll<HTMLButtonElement>(
        '.cds--pagination-nav__list-item > .cds--icon-tooltip button',
      ),
    );

    assert.false(previous?.disabled);

    await click(previous!);
    assert.dom('[aria-current="page"]').hasAttribute('data-page', '4');
    await click(next!);
    assert.dom('[aria-current="page"]').hasAttribute('data-page', '1');
  });

  test('a new @page takes over from the user', async function (assert) {
    const page = tracked<number | undefined>(2);

    await render(
      <template>
        <PaginationNav @totalItems={{10}} @page={{page.value}} />
      </template>,
    );
    await click('[data-page="6"]');
    assert.dom('[aria-current="page"]').hasAttribute('data-page', '6');

    page.value = 7;
    await rerender();
    assert.dom('[aria-current="page"]').hasAttribute('data-page', '8');

    page.value = 2;
    await rerender();
    assert
      .dom('[aria-current="page"]')
      .hasAttribute('data-page', '3', 'an earlier @page again');

    await click('[data-page="5"]');
    page.value = undefined;
    await rerender();
    assert
      .dom('[aria-current="page"]')
      .hasAttribute('data-page', '1', 'no @page is page 1');

    await click('[data-page="5"]');
    page.value = 0;
    await rerender();
    assert
      .dom('[aria-current="page"]')
      .hasAttribute('data-page', '5', 'an @page of 0 is no change');
  });

  test('the pages shown stay put until the current one would be hidden', async function (assert) {
    await render(<template><PaginationNav @totalItems={{25}} /></template>);
    assert.strictEqual(shown(), '1* 2 3 4 5 6 7 8 …(9-24) 25');

    await click('[data-page="5"]');
    assert.strictEqual(shown(), '1 2 3 4 5* 6 7 8 …(9-24) 25');
    await click('[data-page="8"]');

    const next = '.cds--pagination-nav__list-item:last-child button';

    await click(next);
    assert.strictEqual(shown(), '1 …(2-3) 4 5 6 7 8 9* …(10-24) 25');

    await select(
      '.cds--pagination-nav__list-item:nth-last-child(3) select',
      '15',
    );
    assert.strictEqual(shown(), '1 …(2-10) 11 12 13 14 15 16* …(17-24) 25');

    await click('[data-page="12"]');
    const previous = '.cds--pagination-nav__list-item:first-child button';

    await click(previous);
    assert.strictEqual(shown(), '1 …(2-10) 11* 12 13 14 15 16 …(17-24) 25');
    await click(previous);
    assert.strictEqual(shown(), '1 …(2-9) 10* 11 12 13 14 15 …(16-24) 25');
  });

  test('what is shown is worked out again around the current page when its arguments change', async function (assert) {
    const state = trackedObject<{
      totalItems: number;
      page: number;
      itemsShown?: number;
    }>({ totalItems: 40, page: 32 });

    await render(
      <template>
        <PaginationNav
          @totalItems={{state.totalItems}}
          @page={{state.page}}
          @itemsShown={{state.itemsShown}}
        />
      </template>,
    );
    state.page = 10;
    await rerender();
    state.page = 23;
    await rerender();
    const before = shown();

    assert.strictEqual(before, '1 …(2-18) 19 20 21 22 23 24* …(25-39) 40');

    state.itemsShown = 10;
    await rerender();
    assert.strictEqual(shown(), before, 'the default @itemsShown is no change');

    state.page = 12;
    await rerender();
    state.totalItems = 25;
    await rerender();
    assert.strictEqual(shown(), '1 …(2-10) 11 12 13* 14 15 16 …(17-24) 25');
  });

  test('a new @totalItems and @page together move from the page shown', async function (assert) {
    const state = trackedObject({ totalItems: 5, page: 0 });

    await render(
      <template>
        <PaginationNav
          @totalItems={{state.totalItems}}
          @page={{state.page}}
          @itemsShown={{6}}
          @size="md"
        />
      </template>,
    );
    assert.strictEqual(shown(), '1* 2 3 4 5');

    state.totalItems = 12;
    state.page = 11;
    await rerender();
    assert.strictEqual(shown(), '1 2 3 4 …(5-11) 12*');
  });

  test('a page picked as @onChange changes @totalItems is worked out around it', async function (assert) {
    const state = trackedObject({ totalItems: 25, page: 3 });

    const onChange = (page: number) => {
      state.page = page;
      state.totalItems = 26;
    };

    await render(
      <template>
        <PaginationNav
          @totalItems={{state.totalItems}}
          @page={{state.page}}
          @onChange={{onChange}}
        />
      </template>,
    );
    assert.strictEqual(shown(), '1 2 3 4* 5 6 7 8 …(9-24) 25');

    await click('[data-page="8"]');
    assert.strictEqual(shown(), '1 …(2-5) 6 7 8* 9 10 11 …(12-25) 26');
  });

  test('the overflow select jumps to a page', async function (assert) {
    const changes: number[] = [];
    const onChange = (page: number) => changes.push(page);

    await render(
      <template>
        <PaginationNav
          @totalItems={{10}}
          @itemsShown={{4}}
          @onChange={{onChange}}
        />
      </template>,
    );

    assert.dom('select[aria-label="Select Page number"]').exists({ count: 1 });
    await select('select', '5');
    assert.deepEqual(changes, [5]);
    assert.dom('[aria-current="page"]').hasAttribute('data-page', '6');
    assert.dom('select').exists({ count: 2 }, 'a range hidden on each side');

    await select('select', '0');
    assert.dom('[aria-current="page"]').hasAttribute('data-page', '1');
    assert.dom('select').exists({ count: 1 });
  });

  test('@disableOverflow renders a disabled select without options', async function (assert) {
    await render(
      <template>
        <PaginationNav @totalItems={{25}} @disableOverflow={{true}} />
      </template>,
    );
    assert.dom('select').isDisabled();
    assert.dom('select option').doesNotExist();
  });

  test('@tooltipAlignment and @tooltipPosition place the buttons tooltips', async function (assert) {
    await render(
      <template>
        <PaginationNav
          @totalItems={{10}}
          @tooltipAlignment="end"
          @tooltipPosition="right"
        />
      </template>,
    );
    assert.dom('.cds--popover--right-end').exists();
  });

  test('@translateWithId translates the text', async function (assert) {
    const messages: Record<PaginationNavTranslationId, string> = {
      'carbon.pagination-nav.next': 'Suivant',
      'carbon.pagination-nav.previous': 'Précédent',
      'carbon.pagination-nav.item': 'Seite',
      'carbon.pagination-nav.active': 'Actif',
      'carbon.pagination-nav.of': 'sur',
    };
    const translate = (id: PaginationNavTranslationId) => messages[id];

    await render(
      <template>
        <PaginationNav @totalItems={{5}} @translateWithId={{translate}} />
      </template>,
    );
    assert.dom('[aria-live]').hasText('Seite 1 sur 5');
    assert.dom('[aria-current="page"] span').hasText('Actif, Seite');
    assert.true(
      Array.from(document.querySelectorAll('.cds--popover-content')).some(
        (tip) => tip.textContent === 'Suivant',
      ),
    );

    // Carbon React leaves the selects' labels in English, an upstream bug.
    await render(
      <template>
        <PaginationNav @totalItems={{25}} @translateWithId={{translate}} />
      </template>,
    );
    assert.dom('select').hasAttribute('aria-label', 'Select Seite number');
  });
});
