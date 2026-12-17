import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  blur,
  click,
  fillIn,
  findAll,
  render,
  settled,
  waitUntil,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { IntlMessageFormat } from 'intl-messageformat';
import ComboBox from '#src/components/combo-box.gts';
import ComboButton from '#src/components/combo-button.gts';
import DataTable from '#src/components/data-table.gts';
import DatePicker from '#src/components/date-picker.gts';
import Dropdown from '#src/components/dropdown.gts';
import FilterableMultiSelect from '#src/components/filterable-multi-select.gts';
import MultiSelect from '#src/components/multi-select.gts';
import NumberInput from '#src/components/number-input.gts';
import PaginationNav from '#src/components/pagination-nav.gts';
import Slider from '#src/components/slider.gts';
import TableBody from '#src/components/table/table-body.gts';
import TableHead from '#src/components/table/table-head.gts';
import TableRow from '#src/components/table/table-row.gts';
import TableCell from '#src/components/table/table-cell.gts';
import TableBatchActions from '#src/components/table/table-batch-actions.gts';
import TextArea from '#src/components/text-area.gts';
import TextInput from '#src/components/text-input.gts';
import catalog from '../../translations/en.json';

import type { MessageValues } from '#src/services/i18n.ts';

type Catalog = Record<string, { defaultMessage: string; description: string }>;

const HEADERS = [
  { key: 'name', header: 'Name' },
  { key: 'port', header: 'Port' },
];

const ROWS = [
  { id: 'a', name: 'Load balancer 3', port: 3000 },
  { id: 'b', name: 'Load balancer 1', port: 443 },
];

const ITEMS = ['Apple', 'Banana', 'Cherry'];
const APPLE = ['Apple'];

const noop = () => {};

module('Integration | i18n', function (hooks) {
  setupRenderingTest(hooks);

  test("the components send the catalog's ids, and its English matches theirs", async function (assert) {
    const calls: {
      id: string;
      values?: MessageValues;
      defaultMessage: string;
    }[] = [];
    const i18n = this.owner.lookup('service:carbon.i18n');
    i18n.configure({
      translate: (id, values, defaultMessage) => {
        calls.push({ id, values, defaultMessage });
        return undefined;
      },
    });

    const text = tracked('abc');
    const words = tracked('one two');
    await render(
      <template>
        <NumberInput @label="Count" />
        <TextArea
          @labelText="Characters"
          @enableCounter={{true}}
          @maxCount={{5}}
          @value={{text.value}}
        />
        <TextArea
          @labelText="Words"
          @enableCounter={{true}}
          @counterMode="word"
          @maxCount={{4}}
          @value={{words.value}}
        />
        <TextInput
          @labelText="Characters"
          @enableCounter={{true}}
          @maxCount={{5}}
          @value={{text.value}}
        />
        <Slider @labelText="Slider" @min={{0}} @max={{100}} @value={{50}} />
        <TableBatchActions
          @shouldShowBatchActions={{true}}
          @totalSelected={{1}}
          @onSelectAll={{noop}}
          @onCancel={{noop}}
        />
        <PaginationNav @totalItems={{10}} />
        <ComboButton @label="Save" as |MenuItem|>
          <MenuItem @label="Save as" />
        </ComboButton>
        <Dropdown @titleText="Dropdown" @label="Pick" @items={{ITEMS}} />
        <ComboBox
          @titleText="ComboBox"
          @items={{ITEMS}}
          @initialSelectedItem="Apple"
        />
        <MultiSelect
          @titleText="MultiSelect"
          @label="Pick"
          @items={{ITEMS}}
          @initialSelectedItems={{ITEMS}}
        />
        <FilterableMultiSelect
          @titleText="FilterableMultiSelect"
          @items={{ITEMS}}
          @initialSelectedItems={{APPLE}}
        />
        <DataTable
          @rows={{ROWS}}
          @headers={{HEADERS}}
          @isSortable={{true}}
          as |table|
        >
          <table.TableToolbar as |Content|>
            <table.TableBatchActions @onSelectAll={{noop}} />
            <Content as |Search|>
              <Search @persistent={{true}} />
            </Content>
          </table.TableToolbar>
          <table.Table>
            <TableHead>
              <TableRow>
                <table.TableExpandHeader @enableToggle={{true}} />
                <table.TableSelectAll />
                {{#each table.headers as |header|}}
                  <table.TableHeader
                    @header={{header}}
                  >{{header.header}}</table.TableHeader>
                {{/each}}
              </TableRow>
            </TableHead>
            <TableBody>
              {{#each table.rows as |row|}}
                <table.TableExpandRow @row={{row}}>
                  <table.TableSelectRow @row={{row}} />
                  {{#each row.cells as |cell|}}
                    <table.TableCell
                      @cell={{cell}}
                    >{{cell.value}}</table.TableCell>
                  {{/each}}
                </table.TableExpandRow>
              {{/each}}
            </TableBody>
          </table.Table>
        </DataTable>
      </template>,
    );

    // Each message's other states, and each plural's other branch.
    for (const [characters, wordList] of [
      ['abcd', 'one two three'],
      ['abcde', 'one two three four'],
    ] as const) {
      text.value = characters;
      words.value = wordList;
      await settled();
    }
    await fillIn('.cds--slider-text-input', '500');
    await blur('.cds--slider-text-input');
    await click('.cds--dropdown .cds--list-box__field');
    await click('.cds--combo-box .cds--list-box__menu-icon');
    await click('tbody tr:first-child input[type="checkbox"]');
    await click('thead input[type="checkbox"]');
    await click('thead .cds--table-expand__button');
    for (let i = 0; i < 3; i++) await click('.cds--table-sort');

    const messages = catalog as Catalog;
    for (const { id, values, defaultMessage } of calls) {
      const message = messages[id];
      if (!message) {
        assert.ok(false, `${id} is in the catalog`);
        continue;
      }
      assert.strictEqual(
        new IntlMessageFormat(message.defaultMessage, 'en').format(values),
        defaultMessage,
        `${id} with ${JSON.stringify(values)}`,
      );
    }
    const sent = new Set(calls.map(({ id }) => id));
    assert.deepEqual(
      Object.keys(messages).filter((id) => !sent.has(id)),
      [],
      'every message is sent',
    );
  });

  test("@translateWithId wins over the app's translation, which wins over the English", async function (assert) {
    const language = tracked('de');
    const i18n = this.owner.lookup('service:carbon.i18n');
    i18n.configure({
      translate: (id) =>
        id === 'carbon.number-input.increment.number' && language.value === 'de'
          ? 'Erhöhen'
          : undefined,
    });
    const translate = (id: string) =>
      id === 'decrement.number' ? 'Verringern' : undefined;

    await render(
      <template>
        <NumberInput @label="App" data-test-app />
        <NumberInput
          @label="Own"
          @translateWithId={{translate}}
          data-test-own
        />
      </template>,
    );

    const label = (input: string, button: string) =>
      document
        .querySelector(`[data-test-${input}]`)
        ?.closest('.cds--number')
        ?.querySelector(`.cds--number__control-btn.${button}`)
        ?.getAttribute('aria-label');
    assert.strictEqual(label('app', 'up-icon'), 'Erhöhen');
    assert.strictEqual(label('app', 'down-icon'), 'Decrement number');
    assert.strictEqual(
      label('own', 'up-icon'),
      'Erhöhen',
      'undefined falls through',
    );
    assert.strictEqual(label('own', 'down-icon'), 'Verringern');

    language.value = 'en';
    await settled();
    assert.strictEqual(
      label('app', 'up-icon'),
      'Increment number',
      'a change translate reads re-renders',
    );

    i18n.configure({ translate: () => 'Neu' });
    await settled();
    assert.strictEqual(label('app', 'up-icon'), 'Neu', 'and so does configure');
    assert.strictEqual(label('own', 'down-icon'), 'Verringern');
  });

  test("DatePicker, MultiSelect and DataTable default their locale to the app's", async function (assert) {
    const locale = tracked<string | undefined>('sv-SE');
    this.owner
      .lookup('service:carbon.i18n')
      .configure({ locale: () => locale.value });
    const date = new Date(2024, 0, 10);
    const items = ['zebra', 'äpple'];
    const rows = [
      { id: 'a', name: 'äpple' },
      { id: 'b', name: 'zebra' },
    ];
    const headers = [{ key: 'name', header: 'Name' }];

    await render(
      <template>
        <DatePicker @datePickerType="single" @value={{date}} as |Input|>
          <Input @labelText="Date" />
        </DatePicker>
        <MultiSelect @titleText="Fruit" @label="Pick" @items={{items}} />
        <DataTable @rows={{rows}} @headers={{headers}} as |table|>
          <table.Table>
            <TableHead>
              <TableRow>
                {{#each table.headers as |header|}}
                  <table.TableHeader
                    @header={{header}}
                    @isSortable={{true}}
                  >{{header.header}}</table.TableHeader>
                {{/each}}
              </TableRow>
            </TableHead>
            <TableBody>
              {{#each table.rows as |row|}}
                <table.TableRow @row={{row}}>
                  {{#each row.cells as |cell|}}
                    <TableCell>{{cell.value}}</TableCell>
                  {{/each}}
                </table.TableRow>
              {{/each}}
            </TableBody>
          </table.Table>
        </DataTable>
      </template>,
    );

    const month = async () => {
      await click('input.cds--date-picker__input');
      await waitUntil(() => document.querySelector('.flatpickr-calendar.open'));
      return document.querySelector('.flatpickr-calendar .cur-month')
        ?.textContent;
    };
    const options = async () => {
      await click('.cds--multi-select .cds--list-box__field');
      const text = findAll('.cds--list-box__menu-item__option').map((item) =>
        item.textContent.trim(),
      );
      await click('.cds--multi-select .cds--list-box__field');
      return text;
    };
    const cells = () => findAll('tbody td').map((cell) => cell.textContent);
    const firstDay = () =>
      document.querySelector('.flatpickr-weekday')?.textContent?.trim();

    await click('.cds--table-sort');
    assert.strictEqual(await month(), 'januari');
    assert.deepEqual(
      await options(),
      ['zebra', 'äpple'],
      'Swedish sorts ä last',
    );
    assert.deepEqual(cells(), ['zebra', 'äpple']);

    locale.value = 'de-AT';
    await settled();
    assert.strictEqual(
      await month(),
      'Jänner',
      "flatpickr's code for a region",
    );
    assert.deepEqual(await options(), ['äpple', 'zebra']);
    assert.deepEqual(cells(), ['äpple', 'zebra']);

    locale.value = 'zh-Hant';
    await settled();
    await month();
    assert.true(firstDay()?.startsWith('週'), 'and for a script');

    locale.value = 'zh-Hans-TW';
    await settled();
    await month();
    assert.true(firstDay()?.startsWith('周'), 'the script before the region');

    locale.value = 'el';
    await settled();
    assert.strictEqual(await month(), 'Ιανουάριος', 'and for a language');

    locale.value = 'en_US';
    await settled();
    assert.strictEqual(await month(), 'January', 'English for an invalid tag');
    assert.deepEqual(await options(), ['äpple', 'zebra']);
    await click('.cds--table-sort');
    assert.deepEqual(cells(), ['zebra', 'äpple'], 'which sorts in English');

    locale.value = undefined;
    await settled();
    assert.strictEqual(await month(), 'January', 'and without one');
  });

  test("a DatePicker keeps its date and what's typed when the app's locale changes", async function (assert) {
    const locale = tracked<string | undefined>('en-US');
    const date = new Date(2024, 0, 10);
    this.owner
      .lookup('service:carbon.i18n')
      .configure({ locale: () => locale.value });

    await render(
      <template>
        <DatePicker
          @datePickerType="single"
          @dateFormat="F j, Y"
          @value="January 10, 2024"
          as |Input|
        >
          <Input @id="single" @labelText="Date" />
        </DatePicker>
        <DatePicker @value="01/10/2024" as |Input|>
          <Input @id="simple" @labelText="Date" />
        </DatePicker>
        <DatePicker @dateFormat="F j, Y" @value={{date}} as |Input|>
          <Input @id="untouched" @labelText="Date" />
        </DatePicker>
      </template>,
    );
    await fillIn('#simple', '02/20/2024');

    locale.value = 'fr-FR';
    await settled();
    await click('#single');
    await waitUntil(() => document.querySelector('.flatpickr-calendar.open'));

    assert
      .dom('.flatpickr-calendar .flatpickr-day.selected')
      .hasText('10', 'the date, which the English string no longer parses as');
    assert.dom('#single').hasValue('janvier 10, 2024');
    assert.dom('#simple').hasValue('02/20/2024', "what's typed");
    assert
      .dom('#untouched')
      .hasValue('janvier 10, 2024', 'but reformats what it wrote');
  });

  test("a DatePicker locale object extends the app's locale", async function (assert) {
    this.owner
      .lookup('service:carbon.i18n')
      .configure({ locale: () => 'de-DE' });
    const date = new Date(2024, 0, 10);
    // An unset `locale` too, as a wrapper forwarding its own optional one.
    const sundayFirst = { locale: undefined, firstDayOfWeek: 0 };

    await render(
      <template>
        <DatePicker
          @datePickerType="single"
          @locale={{sundayFirst}}
          @value={{date}}
          as |Input|
        >
          <Input @labelText="Date" />
        </DatePicker>
      </template>,
    );
    await click('input.cds--date-picker__input');
    await waitUntil(() => document.querySelector('.flatpickr-calendar.open'));

    assert
      .dom('.flatpickr-calendar .cur-month')
      .hasText('Januar', "the app's language");
    assert.dom('.flatpickr-weekday').hasText('So', "the object's first day");
  });
});
