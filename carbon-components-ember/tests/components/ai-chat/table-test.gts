import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  click,
  fillIn,
  find,
  findAll,
  focus,
  select,
  settled,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import AiChatTable from '#src/components/ai-chat/table.gts';
import { nonce } from '../../helpers';

import type { TOC } from '@ember/component/template-only';
import type {
  AiChatTableRow,
  AiChatTableCell,
} from '#src/components/ai-chat/table.gts';

const headers: AiChatTableCell[] = [{ text: 'Name' }, { text: 'Status' }];

function rowsOf(count: number): AiChatTableRow[] {
  return Array.from({ length: count }, (_, i) => ({
    cells: [
      { text: `Row ${i + 1}` },
      { text: i % 2 === 0 ? 'Active' : 'Inactive' },
    ],
  }));
}

module('Integration | Component | ai-chat/AiChatTable', (hooks) => {
  setupRenderingTest(hooks);

  test('it renders the headers and rows', async function (assert) {
    const rows = rowsOf(3);

    await render(
      <template>
        <AiChatTable
          @tableTitle="My table"
          @headers={{headers}}
          @rows={{rows}}
        />
      </template>,
    );

    assert.dom('.cds--data-table-header__title').hasText('My table');
    assert.dom('thead th').exists({ count: 2 });
    assert.dom('tbody tr').exists({ count: 3 });
    assert.dom('tbody tr:first-child td:first-child').hasText('Row 1');
  });

  test('it renders a loading skeleton and no table when @loading is true', async function (assert) {
    const rows = rowsOf(3);

    await render(
      <template>
        <AiChatTable
          @headers={{headers}}
          @rows={{rows}}
          @loading={{true}}
          @defaultPageSize={{5}}
        />
      </template>,
    );

    assert.dom('[data-loading]').exists();
    assert.dom('tbody tr').exists({ count: 5 });
    assert.dom('.cds--search').doesNotExist();
  });

  test('a page has 10 rows where the table is wider than 400px, else 5', async function (assert) {
    const rows = rowsOf(12);

    await render(
      <template>
        {{! The table measures itself before a modifier here could size it. }}
        <style nonce={{nonce}}>
          .test-wide {
            width: 401px;
          }
          .test-narrow {
            width: 400px;
          }
        </style>
        <div class="test-wide">
          <AiChatTable class="wide" @headers={{headers}} @rows={{rows}} />
          <AiChatTable
            class="mine"
            @headers={{headers}}
            @rows={{rows}}
            @defaultPageSize={{3}}
          />
        </div>
        <div class="test-narrow">
          <AiChatTable class="narrow" @headers={{headers}} @rows={{rows}} />
        </div>
      </template>,
    );

    assert.dom('.wide tbody tr').exists({ count: 10 });
    assert.dom('.narrow tbody tr').exists({ count: 5 });
    assert.dom('.mine tbody tr').exists({ count: 3 });
  });

  test('a table that starts out hidden gets its page size once it shows and its rows change', async function (assert) {
    const rows = tracked(rowsOf(12));
    const isHidden = tracked(true);

    await render(
      <template>
        <div hidden={{isHidden.value}}>
          <AiChatTable @headers={{headers}} @rows={{rows.value}} />
        </div>
      </template>,
    );
    assert.dom('tbody tr').exists({ count: 5 });

    isHidden.value = false;
    rows.value = rowsOf(13);
    await settled();
    assert.dom('tbody tr').exists({ count: 10 });
  });

  test("new rows leave the user's page size alone", async function (assert) {
    const rows = tracked(rowsOf(12));

    await render(
      <template>
        <AiChatTable @headers={{headers}} @rows={{rows.value}} />
      </template>,
    );
    await select('.cds--pagination__left select', '5');
    assert.dom('tbody tr').exists({ count: 5 });

    rows.value = rowsOf(13);
    await settled();
    assert.dom('tbody tr').exists({ count: 5 });
  });

  test('its pagination texts can be formatted', async function (assert) {
    const rows = rowsOf(8);
    const supplementalText = ({ count }: { count: number }) => `/ ${count}`;
    const statusText = (info: { start: number; end: number; count: number }) =>
      `${info.start}..${info.end} (${info.count})`;

    await render(
      <template>
        <AiChatTable
          @headers={{headers}}
          @rows={{rows}}
          @defaultPageSize={{5}}
          @getPaginationSupplementalText={{supplementalText}}
          @getPaginationStatusText={{statusText}}
        />
      </template>,
    );

    assert.dom('.cds--pagination').includesText('1..5 (8)');
    assert.dom('.cds--pagination').includesText('/ 2');

    await click('.cds--pagination__button--forward');
    assert.dom('.cds--pagination').includesText('6..8 (8)');
  });

  test("a cell's component gets the cell", async function (assert) {
    const Bold: TOC<{ Args: { cell: AiChatTableCell } }> = <template>
      <strong>{{@cell.text}}</strong>
    </template>;
    const richHeaders = [{ text: 'Name', component: Bold }];
    const rows = [{ cells: [{ text: 'Ann', component: Bold }] }];

    await render(
      <template>
        <AiChatTable @headers={{richHeaders}} @rows={{rows}} />
      </template>,
    );

    assert.dom('th strong').hasText('Name');
    assert.dom('td strong').hasText('Ann');
  });

  test("its search field's label and placeholder are @filterPlaceholderText, or 'Filter table...'", async function (assert) {
    const rows = rowsOf(1);

    await render(
      <template>
        <AiChatTable @headers={{headers}} @rows={{rows}} />
        <AiChatTable
          @headers={{headers}}
          @rows={{rows}}
          @filterPlaceholderText="Filter rows"
        />
      </template>,
    );

    const [byDefault, mine] = findAll('.cds--search');

    assert.dom('label', byDefault).hasText('Filter table...');
    assert
      .dom('input', byDefault)
      .hasAttribute('placeholder', 'Filter table...');
    assert.dom('label', mine).hasText('Filter rows');
    assert.dom('input', mine).hasAttribute('placeholder', 'Filter rows');
  });

  test("its download button is named by @downloadLabelText, or 'Download table data'", async function (assert) {
    const rows = rowsOf(1);

    await render(
      <template>
        <AiChatTable @headers={{headers}} @rows={{rows}} />
        <AiChatTable
          @headers={{headers}}
          @rows={{rows}}
          @downloadLabelText="Download as CSV"
        />
      </template>,
    );

    const names = findAll('.cds--toolbar-content .cds--btn--icon-only').map(
      (button) =>
        document.getElementById(button.getAttribute('aria-labelledby') ?? '')
          ?.textContent,
    );

    assert.deepEqual(names, ['Download table data', 'Download as CSV']);
  });

  test('its download tooltip opens toward the start, as upstream aligns it', async function (assert) {
    const rows = rowsOf(1);

    await render(
      <template>
        <AiChatTable @headers={{headers}} @rows={{rows}} />
        <div dir="rtl">
          <AiChatTable @headers={{headers}} @rows={{rows}} />
        </div>
      </template>,
    );

    const [ltr, rtl] = findAll('.cds--toolbar-content .cds--icon-tooltip');

    assert.dom(ltr).hasClass('cds--popover--left-start');
    assert.dom(rtl).hasClass('cds--popover--right-start');
  });

  test('it filters rows by any cell text', async function (assert) {
    const rows = rowsOf(3);

    await render(
      <template><AiChatTable @headers={{headers}} @rows={{rows}} /></template>,
    );

    await fillIn('input.cds--search-input', 'Row 2');

    assert.dom('tbody tr').exists({ count: 1 });
    assert.dom('tbody tr:first-child td:first-child').hasText('Row 2');
  });

  test('it clears the filter when the search field is cleared via its close button', async function (assert) {
    const rows = rowsOf(3);

    await render(
      <template><AiChatTable @headers={{headers}} @rows={{rows}} /></template>,
    );

    await fillIn('input.cds--search-input', 'Row 2');
    assert.dom('tbody tr').exists({ count: 1 });

    await click('.cds--search-close');

    assert.dom('input.cds--search-input').hasValue('');
    assert.dom('tbody tr').exists({ count: 3 });
  });

  test("it sorts in @locale, else the app's locale, else English", async function (assert) {
    const appLocale = tracked<string | undefined>('sv-SE');
    const locale = tracked<string | undefined>(undefined);
    const headers = [{ text: 'Name' }];
    const rows = ['zebra', 'äpple'].map((text) => ({ cells: [{ text }] }));

    this.owner
      .lookup('service:carbon.i18n')
      .configure({ locale: () => appLocale.value });
    await render(
      <template>
        <AiChatTable
          @headers={{headers}}
          @rows={{rows}}
          @locale={{locale.value}}
        />
      </template>,
    );
    await click('.cds--table-sort');
    const names = () =>
      findAll('tbody td').map((cell) => cell.textContent.trim());

    assert.deepEqual(names(), ['zebra', 'äpple'], 'Swedish sorts ä last');

    locale.value = 'de';
    await settled();
    assert.deepEqual(names(), ['äpple', 'zebra'], '@locale wins');

    locale.value = undefined;
    appLocale.value = undefined;
    await settled();
    assert.deepEqual(names(), ['äpple', 'zebra']);
  });

  test('it sorts rows when a column header is clicked', async function (assert) {
    const rows: AiChatTableRow[] = [
      { cells: [{ text: 'Charlie' }, { text: 'Active' }] },
      { cells: [{ text: 'Alice' }, { text: 'Active' }] },
      { cells: [{ text: 'Bob' }, { text: 'Active' }] },
    ];

    await render(
      <template><AiChatTable @headers={{headers}} @rows={{rows}} /></template>,
    );

    await click('thead th:first-child button');

    assert.dom('tbody tr:nth-child(1) td:first-child').hasText('Alice');
    assert.dom('tbody tr:nth-child(2) td:first-child').hasText('Bob');
    assert.dom('tbody tr:nth-child(3) td:first-child').hasText('Charlie');

    await click('thead th:first-child button');

    assert.dom('tbody tr:nth-child(1) td:first-child').hasText('Charlie');
  });

  test("a third click on a header brings the rows' own order back", async function (assert) {
    const rows: AiChatTableRow[] = [
      { cells: [{ text: 'Bob' }, { text: 'Active' }] },
      { cells: [{ text: 'Charlie' }, { text: 'Active' }] },
      { cells: [{ text: 'Alice' }, { text: 'Active' }] },
    ];
    const names = () =>
      findAll('td:first-child').map((cell) => cell.textContent.trim());

    await render(
      <template><AiChatTable @headers={{headers}} @rows={{rows}} /></template>,
    );

    const button = find('th:first-child button')!;

    assert.dom(button).doesNotHaveClass('cds--table-sort--active');
    assert.dom('.cds--table-sort__icon-unsorted', button).exists();

    await click(button);
    assert.dom('th:first-child').hasAria('sort', 'ascending');
    assert.dom(button).hasClass('cds--table-sort--active');

    await click(button);
    assert.dom('th:first-child').hasAria('sort', 'descending');
    assert.dom(button).hasClass('cds--table-sort--descending');

    await click(button);
    assert.dom('th:first-child').hasAria('sort', 'none');
    assert.dom(button).doesNotHaveClass('cds--table-sort--active');
    assert.deepEqual(names(), ['Bob', 'Charlie', 'Alice']);
  });

  test('sorting goes back to the first page', async function (assert) {
    const rows = rowsOf(12);

    await render(
      <template>
        <AiChatTable
          @headers={{headers}}
          @rows={{rows}}
          @defaultPageSize={{5}}
        />
      </template>,
    );

    await click('.cds--pagination__button--forward');
    assert.dom('td:first-child').hasText('Row 6');

    await click('th:first-child button');
    assert.dom('td:first-child').hasText('Row 1');
    assert.dom('.cds--pagination__button--backward').isDisabled();
  });

  test("a link in a header is beside its sort button, and doesn't sort", async function (assert) {
    const stay = (event: Event) => event.preventDefault();
    const Linked: TOC<{ Args: { cell: AiChatTableCell } }> = <template>
      <a href="https://ibm.com" {{on "click" stay}}>{{@cell.text}}</a>
    </template>;
    const linked = [{ text: 'Name', component: Linked }, { text: 'Status' }];
    const rows = rowsOf(2);

    await render(
      <template><AiChatTable @headers={{linked}} @rows={{rows}} /></template>,
    );

    assert.dom('th button a').doesNotExist();
    assert.dom('th:first-child button').hasAria('label', 'Name');
    assert
      .dom('th:last-child button')
      .doesNotHaveAria('label')
      .hasText('Status');

    await click('th a');
    assert.dom('th:first-child').hasAria('sort', 'none');

    // The button is what's under the label's text, outside the link.
    const label = find('.cds-aichat-table__header-label')!;
    const { right, top, height } = label.getBoundingClientRect();

    assert.strictEqual(
      document.elementFromPoint(right - 4, top + height / 2)?.closest('button'),
      find('th:first-child button'),
    );

    await click('th:first-child button');
    assert.dom('th:first-child').hasAria('sort', 'ascending');
  });

  test('it hides pagination when there are no more rows than the page size', async function (assert) {
    const rows = rowsOf(3);

    await render(
      <template>
        <AiChatTable
          @headers={{headers}}
          @rows={{rows}}
          @defaultPageSize={{5}}
        />
      </template>,
    );

    assert.dom('.cds--pagination').doesNotExist();
  });

  test('it shows pagination and paginates when there are more rows than the page size', async function (assert) {
    const rows = rowsOf(8);

    await render(
      <template>
        <AiChatTable
          @headers={{headers}}
          @rows={{rows}}
          @defaultPageSize={{5}}
        />
      </template>,
    );

    assert.dom('.cds--pagination').exists();
    assert.dom('tbody tr').exists({ count: 5 });
  });

  test('its page buttons are named "Previous page" and "Next page" by default', async function (assert) {
    const rows = rowsOf(8);

    await render(
      <template>
        <AiChatTable
          @headers={{headers}}
          @rows={{rows}}
          @defaultPageSize={{5}}
        />
      </template>,
    );

    assert
      .dom('.cds--pagination__button--backward')
      .hasAttribute('aria-label', 'Previous page');
    assert
      .dom('.cds--pagination__button--forward')
      .hasAttribute('aria-label', 'Next page');
  });

  test('it keeps the default page size after pagination unmounts and remounts due to filtering', async function (assert) {
    const rows = rowsOf(8);

    await render(
      <template>
        <AiChatTable
          @headers={{headers}}
          @rows={{rows}}
          @defaultPageSize={{5}}
        />
      </template>,
    );

    assert
      .dom('.cds--pagination')
      .exists('pagination shown for 8 rows at page size 5');
    assert.dom('tbody tr').exists({ count: 5 });

    // Narrow the filter to 2 matches, dropping Pagination from the DOM.
    await fillIn('input.cds--search-input', 'Row 2');
    assert.dom('.cds--pagination').doesNotExist();

    // Clearing brings back a brand-new Pagination instance, which must not
    // discard @defaultPageSize in favor of Pagination's own hardcoded
    // initial itemsPerPage of 10.
    await fillIn('input.cds--search-input', '');

    assert.dom('.cds--pagination').exists();
    assert.dom('tbody tr').exists({ count: 5 });
  });

  test('it triggers a CSV download of the full, unfiltered table when the download button is clicked', async function (assert) {
    const rows: AiChatTableRow[] = [
      { cells: [{ text: 'Ann, Bob' }, { text: 'Active' }] },
    ];
    let capturedHref: string | undefined;
    // eslint-disable-next-line @typescript-eslint/unbound-method -- saved only to restore after stubbing
    const originalClick = HTMLAnchorElement.prototype.click;

    HTMLAnchorElement.prototype.click = function (this: HTMLAnchorElement) {
      capturedHref = this.getAttribute('href') ?? undefined;
    };

    try {
      await render(
        <template>
          <AiChatTable
            @headers={{headers}}
            @rows={{rows}}
            @downloadLabelText="Download"
          />
        </template>,
      );

      await click('.cds-aichat-table-container .cds--btn');

      assert.ok(capturedHref, 'a download link was clicked');
      const csv = decodeURIComponent(
        capturedHref!.split(',').slice(1).join(','),
      );

      // Leading `sep=,` line forces Excel to parse with a comma delimiter
      // regardless of the OS/Excel locale's own list separator - see
      // `download()`'s comment for why this isn't part of `stringifyCSV`
      // itself.
      assert.strictEqual(csv, 'sep=,\nName,Status\n"Ann, Bob",Active\n');
    } finally {
      HTMLAnchorElement.prototype.click = originalClick;
    }
  });

  test('the search field keeps its term through a loading cycle', async function (assert) {
    const loading = tracked(false);
    const rows = rowsOf(4);

    await render(
      <template>
        <AiChatTable
          @headers={{headers}}
          @rows={{rows}}
          @loading={{loading.value}}
        />
      </template>,
    );
    await fillIn('.cds--search-input', 'Row 2');

    loading.value = true;
    await settled();
    loading.value = false;
    await settled();

    assert.dom('.cds--search-input').hasValue('Row 2');
    assert.dom('tbody tr').exists({ count: 1 });
  });

  test('rows that shrink while on a later page show the last page there is', async function (assert) {
    const rows = tracked(rowsOf(12));

    await render(
      <template>
        <AiChatTable
          @headers={{headers}}
          @rows={{rows.value}}
          @defaultPageSize={{5}}
        />
      </template>,
    );
    await click('.cds--pagination__button--forward');
    await click('.cds--pagination__button--forward');

    rows.value = rowsOf(8);
    await settled();
    assert.dom('tbody tr').exists({ count: 3 });
    assert.dom('.cds--pagination__items-count').hasText('6–8 of 8 items');

    rows.value = rowsOf(4);
    await settled();
    assert.dom('tbody tr').exists({ count: 4 });
  });

  test('a @defaultPageSize that is not one of the usual sizes matches the pagination', async function (assert) {
    const rows = rowsOf(20);

    await render(
      <template>
        <AiChatTable
          @headers={{headers}}
          @rows={{rows}}
          @defaultPageSize={{7}}
        />
      </template>,
    );
    assert.dom('.cds--pagination__items-count').hasText('1–7 of 20 items');

    await click('.cds--pagination__button--forward');
    assert.dom('tbody td').hasText('Row 8');
  });

  test('new rows keep a page size that was all of the rows', async function (assert) {
    const rows = tracked(rowsOf(12));

    await render(
      <template>
        <AiChatTable
          @headers={{headers}}
          @rows={{rows.value}}
          @defaultPageSize={{5}}
        />
      </template>,
    );
    await select('.cds--pagination__left select', '12');

    rows.value = rowsOf(13);
    await settled();
    assert.dom('tbody tr').exists({ count: 12 });
  });

  test('a header sort button keeps focus when the headers and rows are new objects', async function (assert) {
    const count = tracked(0);
    const newHeaders = (n: number) => [{ text: 'Name' }, { text: `${n}` }];
    const newRows = (n: number) => [
      { cells: [{ text: 'a' }, { text: `${n}` }] },
    ];

    await render(
      <template>
        <AiChatTable
          @headers={{newHeaders count.value}}
          @rows={{newRows count.value}}
        />
      </template>,
    );
    await focus('thead th button');
    const button = find('thead th button');

    count.value = 1;
    await settled();
    assert.strictEqual(document.activeElement, button);
  });

  test("sorting moves a cell's component with its row", async function (assert) {
    const Named: TOC<{ Args: { cell: AiChatTableCell } }> = <template>
      <span>{{@cell.text}}</span>
    </template>;
    const rows = ['b', 'a'].map((text) => ({
      cells: [{ text, component: Named }],
    }));

    await render(
      <template><AiChatTable @headers={{headers}} @rows={{rows}} /></template>,
    );
    const b = find('tbody span');

    await click('thead th button');
    assert.strictEqual(findAll('tbody span')[1], b);
  });
});
