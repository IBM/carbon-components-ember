import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  click,
  fillIn,
  find,
  focus,
  render,
  settled,
  triggerEvent,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import PreviewDatePicker from '#src/components/preview-date-picker.gts';
import Modal from '#src/components/modal.gts';
import { pressEscape } from '../helpers';

const input = () => find('input.cds--date-picker__input') as HTMLInputElement;
const inputs = () =>
  Array.from(
    document.querySelectorAll<HTMLInputElement>(
      'input.cds--date-picker__input',
    ),
  );
const grid = () => find('.cds--date-picker__calendar') as HTMLElement | null;
const exit = () => find('.cds--ember-preview-date-picker__exit') as HTMLElement;
const day = (label: string) =>
  find(`.cds--date-picker__day[aria-label="${label}"]`) as HTMLButtonElement;

// Presses a key on `target`, and settles. Returns the event, for whether
// the picker prevented or stopped it.
async function press(
  target: Element,
  key: string,
  options: KeyboardEventInit = {},
) {
  const event = new KeyboardEvent('keydown', {
    key,
    bubbles: true,
    cancelable: true,
    ...options,
  });

  target.dispatchEvent(event);
  await settled();

  return event;
}

// Opens the calendar and moves focus into its grid, as a Tab from the input.
async function focusGrid() {
  await click(input());
  await press(input(), 'Tab');
}

// The dates `onChange` was called with, as `yyyy-mm-dd`.
const iso = (dates: Date[]) =>
  dates.map((date) =>
    [
      date.getFullYear(),
      String(date.getMonth() + 1).padStart(2, '0'),
      String(date.getDate()).padStart(2, '0'),
    ].join('-'),
  );

module('Integration | Component | PreviewDatePicker', (hooks) => {
  setupRenderingTest(hooks);

  test('renders the input, its label, its placeholder and its calendar button', async function (assert) {
    await render(
      <template>
        <PreviewDatePicker data-test-picker as |Input|>
          <Input @labelText="Date" />
        </PreviewDatePicker>
      </template>,
    );

    assert
      .dom('[data-test-picker]')
      .hasClass('cds--date-picker')
      .hasClass('cds--date-picker--next')
      .hasClass('cds--date-picker--single')
      .doesNotHaveClass('cds--date-picker--open');
    assert
      .dom('.cds--date-picker-container')
      .hasClass('cds--date-picker-container--single');
    assert.dom('label.cds--label').hasText('Date');
    assert.dom('label.cds--label').hasAttribute('for', input().id);
    assert
      .dom(input())
      .hasAttribute('type', 'text')
      .hasAttribute('autocomplete', 'off')
      .hasAttribute('placeholder', 'mm/dd/yyyy')
      .hasValue('');
    assert
      .dom('button.cds--date-picker__icon')
      .hasAttribute('aria-label', 'Open calendar')
      .hasAttribute('tabindex', '-1');
    assert.dom('.cds--date-picker__calendar').doesNotExist();
    assert
      .dom('.cds--ember-preview-date-picker__exit')
      .hasAttribute('tabindex', '-1');
  });

  test('its attributes go on the picker and its input, and the wrapper takes @className', async function (assert) {
    await render(
      <template>
        <PreviewDatePicker class="mine" as |Input|>
          <Input
            @labelText="Date"
            @className="wrapper"
            placeholder="dd.mm.yyyy"
            name="when"
            data-test-input
          />
        </PreviewDatePicker>
      </template>,
    );

    assert.dom('.cds--date-picker').hasClass('mine');
    assert
      .dom('[data-test-input]')
      .hasAttribute('placeholder', 'dd.mm.yyyy')
      .hasAttribute('name', 'when');
    assert.dom('.cds--date-picker-input__wrapper').hasClass('wrapper');
  });

  test('its input takes its size, hides its label and calendar button, and names its button', async function (assert) {
    await render(
      <template>
        <PreviewDatePicker as |Input|>
          <Input @labelText="Small" @size="sm" />
          <Input
            @labelText="Large"
            @size="lg"
            @hideLabel={{true}}
            @required={{true}}
            @iconDescription="Pick"
          />
          <Input @labelText="Plain" @hideIcon={{true}} />
        </PreviewDatePicker>
      </template>,
    );

    const [small, large, plain] = inputs();

    assert.dom(small).hasClass('cds--date-picker__input--sm');
    assert.dom(large).hasClass('cds--date-picker__input--lg').isRequired();
    assert.dom(plain).doesNotHaveClass('cds--date-picker__input--sm');
    assert
      .dom('label[for="' + large!.id + '"]')
      .hasClass('cds--visually-hidden')
      .hasText('Large*');
    assert.dom('button.cds--date-picker__icon').exists({ count: 2 });
    assert
      .dom(`#${large!.id} ~ button.cds--date-picker__icon`)
      .hasAttribute('aria-label', 'Pick');
  });

  test('its input shows the invalid text, else the warning, else the helper text', async function (assert) {
    await render(
      <template>
        <PreviewDatePicker as |Input|>
          <Input
            @labelText="Invalid"
            @id="invalid"
            @invalid={{true}}
            @invalidText="Not a date"
            @warn={{true}}
            @warnText="Hmm"
            @helperText="Help"
          />
          <Input
            @labelText="Warn"
            @id="warn"
            @warn={{true}}
            @warnText="Hmm"
            @helperText="Help"
          />
          <Input @labelText="Helper" @id="helper" @helperText="Help" />
        </PreviewDatePicker>
      </template>,
    );

    assert
      .dom('#invalid')
      .hasClass('cds--date-picker__input--invalid')
      .doesNotHaveClass('cds--date-picker__input--warn')
      .hasAria('invalid', 'true')
      .hasAria('describedby', 'invalid-error');
    assert
      .dom('#invalid-error')
      .hasClass('cds--form-requirement')
      .hasText('Not a date');
    assert
      .dom('#warn')
      .hasClass('cds--date-picker__input--warn')
      .doesNotHaveAria('invalid')
      .hasAria('describedby', 'warn-warn');
    assert.dom('#warn-warn').hasText('Hmm');
    assert.dom('#helper').hasAria('describedby', 'helper-helper');
    assert.dom('#helper-helper').hasClass('cds--form__helper-text');
    assert.dom('#invalid-helper, #warn-helper').doesNotExist();
  });

  test('its input renders an AI label in its decorator block', async function (assert) {
    await render(
      <template>
        <PreviewDatePicker as |Input|>
          <Input @labelText="Date">
            <:decorator as |AILabel|><AILabel /></:decorator>
          </Input>
        </PreviewDatePicker>
      </template>,
    );

    assert
      .dom('.cds--date-picker-input__wrapper')
      .hasClass('cds--date-picker-input__wrapper--decorator');
    assert
      .dom(
        '.cds--date-picker-input-inner-wrapper--decorator .cds--ai-label__button--mini',
      )
      .exists();
  });

  module('single', function () {
    test('focusing the input opens a calendar of the month with the date, and onOpen is called once', async function (assert) {
      let opened = 0;
      const open = () => opened++;

      await render(
        <template>
          <PreviewDatePicker @value="2026-01-05" @onOpen={{open}} as |Input|>
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );

      assert.dom(input()).hasValue('01/05/2026');

      await click(input());

      assert.dom('.cds--date-picker').hasClass('cds--date-picker--open');
      assert
        .dom(
          '.cds--date-picker__calendar-container .cds--date-picker__calendar',
        )
        .hasAttribute('role', 'grid')
        .hasAria('label', 'Calendar')
        .hasAttribute('tabindex', '0');
      assert.dom('.cds--date-picker__current-month').hasText('January 2026');
      assert.dom('.cds--date-picker__weekday').exists({ count: 7 });
      assert.dom('.cds--date-picker__day').exists({ count: 42 });
      assert
        .dom('.cds--date-picker__weekday')
        .hasText('S', 'English weekdays are one letter');
      assert
        .dom(day('January 5, 2026'))
        .hasClass('selected')
        .hasClass('focused')
        .hasAria('pressed', 'true')
        .hasAttribute('tabindex', '0');
      assert.dom(day('January 6, 2026')).hasAttribute('tabindex', '-1');
      assert.strictEqual(opened, 1, 'onOpen is called once');

      // The month's days after the days of the month before.
      assert.dom(day('December 28, 2025')).hasClass('prevMonthDay');
      assert.dom(day('February 1, 2026')).hasClass('nextMonthDay');
    });

    test('it opens on the current month with no date, and marks today', async function (assert) {
      const today = new Date();
      const label = today.toLocaleDateString('en', {
        year: 'numeric',
        month: 'long',
        day: 'numeric',
      });

      await render(
        <template>
          <PreviewDatePicker as |Input|>
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );
      await click(input());

      assert
        .dom('.cds--date-picker__current-month')
        .hasText(
          today.toLocaleDateString('en', { month: 'long', year: 'numeric' }),
        );
      assert
        .dom(`.cds--date-picker__day.today`)
        .exists({ count: 1 })
        .hasAria('current', 'date')
        .hasAria('label', label);
      assert.dom('.cds--date-picker__day.selected').doesNotExist();
    });

    test('picking a day fills the input, calls onChange and onClose, closes it and returns focus to the input', async function (assert) {
      const changes: string[][] = [];
      let closed = 0;
      const change = (dates: Date[]) => changes.push(iso(dates));
      const close = () => closed++;

      await render(
        <template>
          <PreviewDatePicker
            @value="2026-01-05"
            @onChange={{change}}
            @onClose={{close}}
            as |Input|
          >
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );
      await click(input());
      await click(day('January 15, 2026'));

      assert.dom(input()).hasValue('01/15/2026').isFocused();
      assert.dom('.cds--date-picker__calendar').doesNotExist();
      assert
        .dom('.cds--date-picker')
        .doesNotHaveClass('cds--date-picker--open');
      assert.deepEqual(changes, [['2026-01-15']], 'onChange gets the Date');
      assert.strictEqual(closed, 1);
    });

    test("the days' buttons don't take focus from the input", async function (assert) {
      await render(
        <template>
          <PreviewDatePicker @value="2026-01-05" as |Input|>
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );
      await click(input());

      const event = new MouseEvent('mousedown', {
        bubbles: true,
        cancelable: true,
      });

      day('January 15, 2026').dispatchEvent(event);

      assert.true(event.defaultPrevented);
    });

    test('the month buttons page through the months', async function (assert) {
      await render(
        <template>
          <PreviewDatePicker @value="2026-01-05" as |Input|>
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );
      await click(input());
      await click('button[aria-label="Next month"]');

      assert.dom('.cds--date-picker__current-month').hasText('February 2026');
      assert.dom(day('February 14, 2026')).exists();
      assert.dom(day('January 5, 2026')).doesNotExist();

      await click('button[aria-label="Previous month"]');
      await click('button[aria-label="Previous month"]');

      assert.dom('.cds--date-picker__current-month').hasText('December 2025');
      assert.dom('.cds--date-picker').hasClass('cds--date-picker--open');
    });

    test('the calendar button opens and closes the calendar, after onIconClick', async function (assert) {
      const log: string[] = [];
      const iconClick = () => log.push(`icon ${grid() ? 'open' : 'closed'}`);
      const open = () => log.push('open');
      const close = () => log.push('close');

      await render(
        <template>
          <PreviewDatePicker @onOpen={{open}} @onClose={{close}} as |Input|>
            <Input @labelText="Date" @onIconClick={{iconClick}} />
          </PreviewDatePicker>
        </template>,
      );

      await click('button.cds--date-picker__icon');
      assert.dom('.cds--date-picker__calendar').exists();

      await click('button.cds--date-picker__icon');
      assert.dom('.cds--date-picker__calendar').doesNotExist();
      assert.deepEqual(log, ['icon closed', 'open', 'icon open', 'close']);
    });

    test('a click outside closes the calendar, and onClose is called', async function (assert) {
      let closed = 0;
      const close = () => closed++;

      await render(
        <template>
          <PreviewDatePicker @onClose={{close}} as |Input|>
            <Input @labelText="Date" @helperText="Help" />
          </PreviewDatePicker>
          <button type="button" id="outside">Outside</button>
        </template>,
      );
      await click(input());
      await click('.cds--form__helper-text');
      await click('.cds--label');
      assert.dom('.cds--date-picker__calendar').exists('inside is inside');

      await click('#outside');

      assert.dom('.cds--date-picker__calendar').doesNotExist();
      assert.strictEqual(closed, 1);
    });

    test('its input can be reopened by a click after a date was picked', async function (assert) {
      await render(
        <template>
          <PreviewDatePicker @value="2026-01-05" as |Input|>
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );
      await click(input());
      await click(day('January 15, 2026'));
      assert.dom('.cds--date-picker__calendar').doesNotExist();

      await click(input());

      assert.dom('.cds--date-picker__calendar').exists();
      assert.dom(day('January 15, 2026')).hasClass('selected');
    });

    test('minDate and maxDate disable the days outside them', async function (assert) {
      const changes: string[][] = [];
      const change = (dates: Date[]) => changes.push(iso(dates));

      await render(
        <template>
          <PreviewDatePicker
            @value="2026-01-15"
            @minDate="01/10/2026"
            @maxDate="2026-01-20"
            @onChange={{change}}
            as |Input|
          >
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );
      await click(input());

      assert.dom(day('January 9, 2026')).isDisabled().hasClass('disabled');
      assert.dom(day('January 10, 2026')).isNotDisabled();
      assert.dom(day('January 20, 2026')).isNotDisabled();
      assert.dom(day('January 21, 2026')).isDisabled().hasClass('disabled');

      assert.dom(input()).hasValue('01/15/2026');
      assert.deepEqual(changes, []);
    });

    test('dateFormat formats the date, and what is typed', async function (assert) {
      await render(
        <template>
          <PreviewDatePicker @value="2026-01-05" @dateFormat="Y-m-d" as |Input|>
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );

      assert.dom(input()).hasValue('2026-01-05');

      await fillIn(input(), '2026-02-03');
      await click(input());

      assert.dom(input()).hasValue('2026-02-03');
      assert.dom('.cds--date-picker__current-month').hasText('February 2026');
      assert.dom(day('February 3, 2026')).hasClass('selected');
    });

    test('locale names the months, the weekdays and the days', async function (assert) {
      await render(
        <template>
          <PreviewDatePicker @value="2026-01-05" @locale="de" as |Input|>
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );
      await click(input());

      assert.dom('.cds--date-picker__current-month').hasText('Januar 2026');
      assert.dom(day('5. Januar 2026')).exists();
      assert.dom('.cds--date-picker__weekday').hasText('So');
    });

    test("locale defaults to the app's", async function (assert) {
      this.owner
        .lookup('service:carbon.i18n')
        .configure({ locale: () => 'sv-SE' });

      await render(
        <template>
          <PreviewDatePicker @value="2026-01-05" as |Input|>
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );
      await click(input());

      assert.dom('.cds--date-picker__current-month').hasText('januari 2026');
    });

    test("the calendar's labels are translated", async function (assert) {
      this.owner.lookup('service:carbon.i18n').configure({
        translate: (id) =>
          ({
            'carbon.preview-date-picker.calendar': 'Kalender',
            'carbon.preview-date-picker.previous-month': 'Föregående månad',
            'carbon.preview-date-picker.next-month': 'Nästa månad',
            'carbon.preview-date-picker-input.icon-description': 'Öppna',
            'carbon.preview-date-picker-input.placeholder': 'åååå-mm-dd',
          })[id],
      });

      await render(
        <template>
          <PreviewDatePicker as |Input|>
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );
      await click(input());

      assert.dom('.cds--date-picker__calendar').hasAria('label', 'Kalender');
      assert
        .dom('.cds--date-picker__month-nav')
        .hasAria('label', 'Föregående månad');
      assert
        .dom('.cds--date-picker__month-nav ~ .cds--date-picker__month-nav')
        .hasAria('label', 'Nästa månad');
      assert.dom('button.cds--date-picker__icon').hasAria('label', 'Öppna');
      assert.dom(input()).hasAttribute('placeholder', 'åååå-mm-dd');
    });

    test('an input @value shows over the date, and is not typed over', async function (assert) {
      await render(
        <template>
          <PreviewDatePicker @value="2026-01-05" as |Input|>
            <Input @labelText="Date" @value="Soon" />
          </PreviewDatePicker>
        </template>,
      );

      assert.dom(input()).hasValue('Soon');

      await fillIn(input(), '01/20/2026');

      assert.dom(input()).hasValue('Soon');
    });

    test('a read-only picker has read-only inputs, a disabled button and no calendar', async function (assert) {
      await render(
        <template>
          <PreviewDatePicker @readOnly={{true}} @value="2026-01-05" as |Input|>
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );

      assert.dom(input()).hasAttribute('readonly').hasValue('01/05/2026');
      assert.dom('button.cds--date-picker__icon').isDisabled();

      await click(input());
      await press(input(), 'Tab');

      assert.dom('.cds--date-picker__calendar').doesNotExist();

      const event = await press(input(), 'Tab');

      assert.false(event.defaultPrevented, 'Tab goes on');
    });

    test('a disabled input is disabled, and so is its button', async function (assert) {
      await render(
        <template>
          <PreviewDatePicker as |Input|>
            <Input @labelText="Date" @disabled={{true}} />
          </PreviewDatePicker>
        </template>,
      );

      assert.dom(input()).isDisabled();
      assert.dom('button.cds--date-picker__icon').isDisabled();
      assert.dom('label.cds--label').hasClass('cds--label--disabled');
    });

    test('a picker made read-only closes its calendar', async function (assert) {
      const readOnly = tracked(false);

      await render(
        <template>
          <PreviewDatePicker @readOnly={{readOnly.value}} as |Input|>
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );
      await click(input());
      assert.dom('.cds--date-picker__calendar').exists();

      readOnly.value = true;
      await settled();

      assert.dom('.cds--date-picker__calendar').doesNotExist();
      assert.dom(input()).hasAttribute('readonly');
    });

    test('a changed minDate and maxDate apply to the open calendar', async function (assert) {
      const max = tracked('01/20/2026');

      await render(
        <template>
          <PreviewDatePicker
            @value="2026-01-15"
            @maxDate={{max.value}}
            as |Input|
          >
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );
      await click(input());
      assert.dom(day('January 25, 2026')).isDisabled();

      max.value = '01/30/2026';
      await settled();

      assert.dom(day('January 25, 2026')).isNotDisabled();
    });

    test('the keyboard moves through the calendar, selects, and Escape closes it', async function (assert) {
      const changes: string[][] = [];
      const change = (dates: Date[]) => changes.push(iso(dates));

      await render(
        <template>
          <PreviewDatePicker
            @value="2026-01-05"
            @onChange={{change}}
            as |Input|
          >
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );
      await focusGrid();

      assert.strictEqual(document.activeElement, grid(), 'Tab goes in');

      await press(grid()!, 'ArrowRight');
      assert.dom(day('January 6, 2026')).hasClass('focused');
      assert.dom(day('January 5, 2026')).doesNotHaveClass('focused');

      await press(grid()!, 'ArrowDown');
      assert.dom(day('January 13, 2026')).hasClass('focused');

      await press(grid()!, 'ArrowLeft');
      await press(grid()!, 'ArrowUp');
      assert.dom(day('January 5, 2026')).hasClass('focused');

      await press(grid()!, 'End');
      assert.dom(day('January 10, 2026')).hasClass('focused');

      await press(grid()!, 'Home');
      assert.dom(day('January 4, 2026')).hasClass('focused');

      await press(grid()!, 'ArrowLeft');
      await press(grid()!, 'ArrowLeft');
      await press(grid()!, 'ArrowLeft');
      await press(grid()!, 'ArrowLeft');
      assert.dom('.cds--date-picker__current-month').hasText('December 2025');
      assert.dom(day('December 31, 2025')).hasClass('focused');

      await press(grid()!, 'PageDown');
      assert.dom('.cds--date-picker__current-month').hasText('January 2026');
      assert.dom(day('January 31, 2026')).hasClass('focused');

      await press(grid()!, 'PageUp');
      assert.dom('.cds--date-picker__current-month').hasText('December 2025');

      await press(grid()!, 'Enter');

      assert.dom(input()).hasValue('12/31/2025').isFocused();
      assert.dom('.cds--date-picker__calendar').doesNotExist();
      assert.deepEqual(changes, [['2025-12-31']]);

      await focusGrid();
      await press(grid()!, 'Escape');

      assert.dom('.cds--date-picker__calendar').doesNotExist();
      assert.dom(input()).isFocused();
      assert.deepEqual(changes, [['2025-12-31']], 'Escape picks nothing');
    });

    test('Escape closes the calendar, and only it', async function (assert) {
      let outer = 0;
      const seen = () => outer++;

      await render(
        <template>
          {{! eslint-disable-next-line ember/template-no-invalid-interactive }}
          <div {{on "keydown" seen}}>
            <PreviewDatePicker as |Input|>
              <Input @labelText="Date" />
            </PreviewDatePicker>
          </div>
        </template>,
      );
      await click(input());

      const closing = await press(input(), 'Escape');

      assert.dom('.cds--date-picker__calendar').doesNotExist();
      assert.true(closing.defaultPrevented, 'no Modal gets a cancel for it');
      assert.strictEqual(outer, 0, 'and nothing around it sees it');

      const passing = await press(input(), 'Escape');

      assert.false(passing.defaultPrevented);
      assert.strictEqual(outer, 1, 'with no calendar it goes on');
    });

    test('Escape closes the calendar from outside it too', async function (assert) {
      await render(
        <template>
          <PreviewDatePicker as |Input|>
            <Input @labelText="Date" />
          </PreviewDatePicker>
          <button type="button" id="outside">Outside</button>
        </template>,
      );
      await click(input());
      await press(find('#outside')!, 'Escape');

      assert.dom('.cds--date-picker__calendar').doesNotExist();
    });

    test('a calendar in a Modal closes on Escape and the Modal stays', async function (assert) {
      let requests = 0;
      const request = () => requests++;

      await render(
        <template>
          <Modal
            @open={{true}}
            @modalHeading="Add"
            @passiveModal={{true}}
            @onRequestClose={{request}}
          >
            <PreviewDatePicker as |Input|>
              <Input @labelText="Date" />
            </PreviewDatePicker>
          </Modal>
        </template>,
      );
      await click(input());

      assert.strictEqual(await pressEscape(input()), 0, 'no cancel');
      assert.dom('.cds--date-picker__calendar').doesNotExist();
      assert.strictEqual(requests, 0);

      assert.strictEqual(await pressEscape(input()), 1, 'then a cancel');
      assert.strictEqual(requests, 1);
    });

    test('Tab from the input opens the calendar, then moves into it', async function (assert) {
      await render(
        <template>
          <PreviewDatePicker as |Input|>
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );
      await focus(input());
      await press(input(), 'Escape');
      assert.dom('.cds--date-picker__calendar').doesNotExist();

      const opening = await press(input(), 'Tab');

      assert.dom('.cds--date-picker__calendar').exists();
      assert.true(opening.defaultPrevented);
      assert.dom(input()).isFocused();

      const entering = await press(input(), 'Tab');

      assert.true(entering.defaultPrevented);
      assert.strictEqual(document.activeElement, grid());
    });

    test("a caller's keydown on the input can keep Tab from opening it", async function (assert) {
      const stop = (event: Event) => event.preventDefault();

      await render(
        <template>
          <PreviewDatePicker as |Input|>
            <Input @labelText="Date" {{on "keydown" stop}} />
          </PreviewDatePicker>
        </template>,
      );
      await focus(input());
      await press(input(), 'Escape');
      await press(input(), 'Tab');

      assert.dom('.cds--date-picker__calendar').doesNotExist();
    });

    test('Shift+Tab from the calendar goes back to the input', async function (assert) {
      await render(
        <template>
          <PreviewDatePicker as |Input|>
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );
      await focusGrid();

      const event = await press(grid()!, 'Tab', { shiftKey: true });

      assert.true(event.defaultPrevented);
      assert.dom(input()).isFocused();
      assert.dom('.cds--date-picker__calendar').exists();
    });

    test('Tab from the calendar closes it and hands the Tab to the stop after it', async function (assert) {
      let closed = 0;
      const close = () => closed++;

      await render(
        <template>
          <PreviewDatePicker @onClose={{close}} as |Input|>
            <Input @labelText="Date" />
          </PreviewDatePicker>
          <button type="button" id="after">After</button>
        </template>,
      );
      await focusGrid();

      const event = await press(grid()!, 'Tab');

      assert.false(event.defaultPrevented, 'the browser moves focus');
      assert.dom('.cds--date-picker__calendar').doesNotExist();
      assert.strictEqual(closed, 1);
      assert.strictEqual(exit().tabIndex, 0, 'the stop is the next Tab stop');
      assert.dom(exit()).hasAttribute('aria-hidden', 'true');

      exit().focus();
      await settled();

      assert.strictEqual(exit().tabIndex, -1, 'and is not one after that');
      assert.strictEqual(closed, 1);
    });

    test('typing a date picks it, and Enter or leaving the input commits it', async function (assert) {
      const changes: string[][] = [];
      const change = (dates: Date[]) => changes.push(iso(dates));

      await render(
        <template>
          <PreviewDatePicker @onChange={{change}} as |Input|>
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );
      await fillIn(input(), '1/20/2026');

      assert.dom(input()).hasValue('01/20/2026', 'in the format');
      assert.deepEqual(changes, [['2026-01-20']]);

      await click(input());

      assert.dom('.cds--date-picker__current-month').hasText('January 2026');
      assert.dom(day('January 20, 2026')).hasClass('selected');
    });

    test('a typed date that is no date, or not allowed, gives way to the date', async function (assert) {
      const changes: string[][] = [];
      const change = (dates: Date[]) => changes.push(iso(dates));

      await render(
        <template>
          <PreviewDatePicker
            @value="2026-01-15"
            @minDate="01/10/2026"
            @maxDate="01/20/2026"
            @onChange={{change}}
            as |Input|
          >
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );

      for (const text of [
        'soon',
        '01/32/2026',
        '13/01/2026',
        '01/09/2026',
        '01/21/2026',
        '1/1',
        '1/5/26',
      ]) {
        await fillIn(input(), text);

        assert.dom(input()).hasValue('01/15/2026', text);
      }

      assert.deepEqual(changes, []);
    });

    test('clearing the input clears the date', async function (assert) {
      const changes: string[][] = [];
      const change = (dates: Date[]) => changes.push(iso(dates));

      await render(
        <template>
          <PreviewDatePicker
            @value="2026-01-15"
            @onChange={{change}}
            as |Input|
          >
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );
      await fillIn(input(), '');
      await click(input());

      assert.dom(input()).hasValue('');
      assert.deepEqual(changes, [[]]);
      assert.dom('.cds--date-picker__day.selected').doesNotExist();
    });

    test('allowInput={{false}} leaves the input read-only, and the calendar working', async function (assert) {
      await render(
        <template>
          <PreviewDatePicker
            @allowInput={{false}}
            @value="2026-01-05"
            as |Input|
          >
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );

      assert.dom(input()).hasAttribute('readonly');
      assert.dom('button.cds--date-picker__icon').isNotDisabled();

      await click(input());
      await click(day('January 15, 2026'));

      assert.dom(input()).hasValue('01/15/2026');
    });

    test('a year that is not four digits is no date', async function (assert) {
      const changes: string[][] = [];
      const change = (dates: Date[]) => changes.push(iso(dates));

      await render(
        <template>
          <PreviewDatePicker
            @value="2026-01-15"
            @onChange={{change}}
            as |Input|
          >
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );

      for (const text of [
        '1/5/26',
        '01/05/26',
        '01/05/0026',
        '01/05/226',
        '1/5/20266',
      ]) {
        await fillIn(input(), text);

        assert.dom(input()).hasValue('01/15/2026', text);
      }

      assert.deepEqual(changes, []);

      await fillIn(input(), '1/5/2026');

      assert.dom(input()).hasValue('01/05/2026', 'a month of one digit is one');
      assert.deepEqual(changes, [['2026-01-05']]);
    });

    test('a typed date moves the calendar, and its focus, to it', async function (assert) {
      await render(
        <template>
          <PreviewDatePicker @value="2026-01-05" as |Input|>
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );
      await click(input());
      assert.dom(day('January 5, 2026')).hasClass('focused');

      await fillIn(input(), '02/03/2026');

      assert.dom('.cds--date-picker__current-month').hasText('February 2026');
      assert
        .dom(day('February 3, 2026'))
        .hasClass('selected')
        .hasClass('focused')
        .hasAttribute('tabindex', '0');

      await press(input(), 'Tab');
      await press(grid()!, 'ArrowRight');

      assert.dom(day('February 4, 2026')).hasClass('focused');
      assert.dom(day('February 3, 2026')).doesNotHaveClass('focused');
    });

    test('@value is an ISO date, or mm/dd/yyyy whatever the format', async function (assert) {
      await render(
        <template>
          <PreviewDatePicker @value="04/17/2025" @dateFormat="Y-m-d" as |Input|>
            <Input @labelText="Date" />
          </PreviewDatePicker>
          <PreviewDatePicker @value="2025-04-18" @dateFormat="d.m.Y" as |Input|>
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );

      assert.dom(inputs()[0]).hasValue('2025-04-17');
      assert.dom(inputs()[1]).hasValue('18.04.2025');
    });

    test('an input that is neither the start nor the end takes no typed date', async function (assert) {
      const changes: string[][] = [];
      const change = (dates: Date[]) => changes.push(iso(dates));

      await render(
        <template>
          <PreviewDatePicker
            @value="2026-01-05"
            @onChange={{change}}
            as |Input|
          >
            <Input @labelText="Date" />
            <Input @labelText="Another" />
          </PreviewDatePicker>
        </template>,
      );

      const [first, second] = inputs();

      await fillIn(second!, '01/20/2026');

      assert.dom(first).hasValue('01/05/2026');
      assert.dom(second).hasValue('');
      assert.deepEqual(changes, []);
    });

    test('Escape in the calendar closes it and keeps focus in the input', async function (assert) {
      let opened = 0;
      const open = () => opened++;

      await render(
        <template>
          <PreviewDatePicker @onOpen={{open}} as |Input|>
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );
      await focusGrid();
      assert.strictEqual(document.activeElement, grid());

      await press(grid()!, 'Escape');

      assert.dom('.cds--date-picker__calendar').doesNotExist();
      assert.dom(input()).isFocused();
      assert.strictEqual(opened, 1, 'focus going back does not open it again');
    });

    test('Escape in the calendar of a Modal keeps focus in the input, and the Modal stays', async function (assert) {
      let requests = 0;
      const request = () => requests++;

      await render(
        <template>
          <Modal
            @open={{true}}
            @modalHeading="Add"
            @passiveModal={{true}}
            @onRequestClose={{request}}
          >
            <PreviewDatePicker as |Input|>
              <Input @labelText="Date" />
            </PreviewDatePicker>
          </Modal>
        </template>,
      );
      await focusGrid();

      assert.strictEqual(await pressEscape(grid()!), 0, 'no cancel');
      assert.dom('.cds--date-picker__calendar').doesNotExist();
      assert.dom(input()).isFocused();
      assert.strictEqual(requests, 0);
    });

    test('@closeOnSelect={{false}} keeps the calendar open, and working, after a pick', async function (assert) {
      const changes: string[][] = [];
      let opened = 0;
      let closed = 0;
      const change = (dates: Date[]) => changes.push(iso(dates));
      const open = () => opened++;
      const close = () => closed++;

      await render(
        <template>
          <PreviewDatePicker
            @value="2026-01-05"
            @closeOnSelect={{false}}
            @onChange={{change}}
            @onOpen={{open}}
            @onClose={{close}}
            as |Input|
          >
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );
      await click(input());
      await click(day('January 15, 2026'));

      assert.dom(input()).hasValue('01/15/2026').isFocused();
      assert.dom('.cds--date-picker__calendar').exists();
      assert.dom('.cds--date-picker').hasClass('cds--date-picker--open');
      assert.dom(day('January 15, 2026')).hasClass('selected');
      assert.deepEqual(changes, [['2026-01-15']]);
      assert.deepEqual([opened, closed], [1, 0]);

      await click('button[aria-label="Next month"]');
      await click(day('February 3, 2026'));

      assert.dom(input()).hasValue('02/03/2026');
      assert.dom('.cds--date-picker__calendar').exists();

      // The focus came along with the month, from the 5th to the 5th.
      await press(input(), 'Tab');
      await press(grid()!, 'ArrowRight');
      assert.dom(day('February 6, 2026')).hasClass('focused');

      await press(grid()!, 'Enter');

      assert.dom(input()).hasValue('02/06/2026');
      assert.dom('.cds--date-picker__calendar').exists();
      assert.strictEqual(document.activeElement, grid());
      assert.deepEqual(changes, [
        ['2026-01-15'],
        ['2026-02-03'],
        ['2026-02-06'],
      ]);
      assert.deepEqual([opened, closed], [1, 0]);

      await press(grid()!, 'Escape');

      assert.dom('.cds--date-picker__calendar').doesNotExist();
      assert.dom(input()).isFocused();
      assert.deepEqual([opened, closed], [1, 1]);
    });

    test('@closeOnSelect={{true}} closes it, and a change of it applies after render', async function (assert) {
      const closeOnSelect = tracked(true);

      await render(
        <template>
          <PreviewDatePicker
            @value="2026-01-05"
            @closeOnSelect={{closeOnSelect.value}}
            as |Input|
          >
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );
      await click(input());
      await click(day('January 15, 2026'));

      assert.dom('.cds--date-picker__calendar').doesNotExist();

      closeOnSelect.value = false;
      await settled();
      await click(input());
      await click(day('January 20, 2026'));

      assert.dom(input()).hasValue('01/20/2026');
      assert.dom('.cds--date-picker__calendar').exists();
    });
  });

  module('range', function () {
    test('the first input is the start and the second the end, in the containers React gives them', async function (assert) {
      await render(
        <template>
          <PreviewDatePicker
            @datePickerType="range"
            @value="2026-01-05/2026-01-12"
            as |Input|
          >
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </PreviewDatePicker>
        </template>,
      );

      const [start, end] = inputs();
      const containers = Array.from(
        document.querySelectorAll('.cds--date-picker-container'),
      );

      assert.dom(start).hasValue('01/05/2026');
      assert.dom(end).hasValue('01/12/2026');
      assert.dom(containers[0]).hasClass('cds--date-picker-container--from');
      assert.dom(containers[1]).hasClass('cds--date-picker-container--to');
      assert.dom('.cds--date-picker').hasClass('cds--date-picker--range');
      assert
        .dom(containers[0])
        .doesNotHaveClass('cds--date-picker-container--single');
    });

    test('picking two days fills the inputs, calls onChange for each, closes and focuses the end', async function (assert) {
      const changes: string[][] = [];
      let closed = 0;
      const change = (dates: Date[]) => changes.push(iso(dates));
      const close = () => closed++;

      await render(
        <template>
          <PreviewDatePicker
            @datePickerType="range"
            @value="2026-01-05/2026-01-12"
            @onChange={{change}}
            @onClose={{close}}
            as |Input|
          >
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </PreviewDatePicker>
        </template>,
      );

      const [start, end] = inputs();

      await click(start!);
      await click(day('January 20, 2026'));

      assert.dom('.cds--date-picker__calendar').exists('waits for the end');
      assert.dom(start).hasValue('01/20/2026');
      assert.dom(end).hasValue('', 'a new start clears the end');
      assert.deepEqual(changes, [['2026-01-20']]);
      assert.strictEqual(closed, 0);

      await click(day('January 25, 2026'));

      assert.dom('.cds--date-picker__calendar').doesNotExist();
      assert.dom(start).hasValue('01/20/2026');
      assert.dom(end).hasValue('01/25/2026').isFocused();
      assert.deepEqual(changes, [['2026-01-20'], ['2026-01-20', '2026-01-25']]);
      assert.strictEqual(closed, 1);
    });

    test('a click outside while the end is still to pick closes the calendar', async function (assert) {
      let closed = 0;
      const close = () => closed++;

      await render(
        <template>
          <PreviewDatePicker
            @datePickerType="range"
            @value="2026-01-05"
            @onClose={{close}}
            as |Input|
          >
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </PreviewDatePicker>
          <button type="button" id="outside">Outside</button>
        </template>,
      );

      const [start] = inputs();

      await click(start!);
      await click(day('January 20, 2026'));
      await click('#outside');

      assert.dom('.cds--date-picker__calendar').doesNotExist();
      assert.strictEqual(closed, 1);
      assert.dom(start).hasValue('01/20/2026');
    });

    test('an end before the start swaps them', async function (assert) {
      await render(
        <template>
          <PreviewDatePicker
            @datePickerType="range"
            @value="2026-01-05"
            as |Input|
          >
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </PreviewDatePicker>
        </template>,
      );

      const [start, end] = inputs();

      await click(start!);
      await click(day('January 25, 2026'));
      await click(day('January 20, 2026'));

      assert.dom(start).hasValue('01/20/2026');
      assert.dom(end).hasValue('01/25/2026');
    });

    test('the days between the dates, and up to the one the pointer is over, are in the range', async function (assert) {
      await render(
        <template>
          <PreviewDatePicker
            @datePickerType="range"
            @value="2026-01-05"
            as |Input|
          >
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </PreviewDatePicker>
        </template>,
      );
      await click(inputs()[0]!);
      await click(day('January 20, 2026'));

      assert.deepEqual(
        Array.from(
          document.querySelectorAll('.cds--date-picker__day.inRange'),
        ).map((element) => element.textContent),
        ['20'],
        'the start, with nothing under the pointer',
      );

      await triggerEvent(day('January 23, 2026'), 'mouseenter');

      assert.deepEqual(
        Array.from(
          document.querySelectorAll('.cds--date-picker__day.inRange'),
        ).map((element) => element.textContent),
        ['20', '21', '22', '23'],
      );

      await triggerEvent(day('January 23, 2026'), 'mouseleave');
      await click(day('January 25, 2026'));
      await click(inputs()[0]!);

      assert.deepEqual(
        Array.from(
          document.querySelectorAll('.cds--date-picker__day.inRange'),
        ).map((element) => element.textContent),
        ['21', '22', '23', '24'],
        'the days between the start and the end',
      );
    });

    test('typing the dates picks them, and an end before the start is not taken', async function (assert) {
      const changes: string[][] = [];
      const change = (dates: Date[]) => changes.push(iso(dates));

      await render(
        <template>
          <PreviewDatePicker
            @datePickerType="range"
            @onChange={{change}}
            as |Input|
          >
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </PreviewDatePicker>
        </template>,
      );

      const [start, end] = inputs();

      await fillIn(start!, '01/20/2026');
      await fillIn(end!, '01/10/2026');
      assert.dom(end).hasValue('');

      await fillIn(end!, '01/25/2026');

      assert.dom(start).hasValue('01/20/2026');
      assert.dom(end).hasValue('01/25/2026');
      assert.deepEqual(changes, [['2026-01-20'], ['2026-01-20', '2026-01-25']]);
    });

    test('Shift+Tab from the calendar goes back to the input the user came from', async function (assert) {
      await render(
        <template>
          <PreviewDatePicker @datePickerType="range" as |Input|>
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </PreviewDatePicker>
        </template>,
      );

      const [, end] = inputs();

      await click(end!);
      await press(end!, 'Tab');
      assert.strictEqual(document.activeElement, grid());

      await press(grid()!, 'Tab', { shiftKey: true });

      assert.dom(end).isFocused();
    });

    test('Enter in the calendar picks the start, then the end', async function (assert) {
      await render(
        <template>
          <PreviewDatePicker
            @datePickerType="range"
            @value="2026-01-05"
            as |Input|
          >
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </PreviewDatePicker>
        </template>,
      );

      const [start, end] = inputs();

      await click(start!);
      await press(start!, 'Tab');
      await press(grid()!, 'ArrowRight');
      await press(grid()!, 'Enter');
      assert.dom(start).hasValue('01/06/2026');
      assert.dom('.cds--date-picker__calendar').exists();

      await press(grid()!, 'ArrowDown');
      await press(grid()!, 'Enter');

      assert.dom(end).hasValue('01/13/2026').isFocused();
      assert.dom('.cds--date-picker__calendar').doesNotExist();
    });

    for (const [how, pick] of [
      ['clicked', () => click(day('March 20, 2026'))],
      [
        'chosen with Enter',
        async () => {
          await press(input(), 'Tab');
          await press(grid()!, 'ArrowDown');
          await press(grid()!, 'ArrowRight');
          await press(grid()!, 'ArrowRight');
          await press(grid()!, 'ArrowRight');
          await press(grid()!, 'Enter');
        },
      ],
      [
        'clicked from the end input',
        async () => {
          await click(inputs()[1]!);
          await click(day('March 20, 2026'));
        },
      ],
    ] as const) {
      test(`a day ${how} after a typed start is the end`, async function (assert) {
        const changes: string[][] = [];
        const change = (dates: Date[]) => void changes.push(iso(dates));

        await render(
          <template>
            <PreviewDatePicker
              @datePickerType="range"
              @onChange={{change}}
              as |Input|
            >
              <Input @labelText="Start date" />
              <Input @labelText="End date" />
            </PreviewDatePicker>
          </template>,
        );

        await click(input());
        await fillIn(input(), '03/10/2026');
        await pick();

        assert.deepEqual(changes, [
          ['2026-03-10'],
          ['2026-03-10', '2026-03-20'],
        ]);
        assert.deepEqual(
          inputs().map(({ value }) => value),
          ['03/10/2026', '03/20/2026'],
        );
      });
    }

    test('a day picked after the start is cleared is the start', async function (assert) {
      await render(
        <template>
          <PreviewDatePicker
            @datePickerType="range"
            @value="2026-03-01"
            as |Input|
          >
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </PreviewDatePicker>
        </template>,
      );

      await click(input());
      await click(day('March 10, 2026'));
      await fillIn(input(), '');
      await click(day('March 12, 2026'));
      assert.dom(input()).hasValue('03/12/2026');

      await click(day('March 15, 2026'));
      assert.dom(inputs()[1]).hasValue('03/15/2026');
    });

    test('Enter on a month button does not pick a day', async function (assert) {
      await render(
        <template>
          <PreviewDatePicker @datePickerType="range" as |Input|>
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </PreviewDatePicker>
        </template>,
      );

      await click(input());
      await click('.cds--date-picker__day');
      const next = find('[aria-label="Next month"]') as HTMLElement;

      await focus(next);
      const enter = await press(next, 'Enter');

      assert.false(enter.defaultPrevented, 'it clicks the button');
      assert.dom(inputs()[1]).hasNoValue();
    });

    test('@value can be a start alone, in any format', async function (assert) {
      await render(
        <template>
          <PreviewDatePicker
            @datePickerType="range"
            @value="04/17/2025"
            as |Input|
          >
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </PreviewDatePicker>
        </template>,
      );

      const [start, end] = inputs();

      assert.dom(start).hasValue('04/17/2025');
      assert.dom(end).hasValue('');
    });

    test('an input that is neither the start nor the end takes no typed date', async function (assert) {
      await render(
        <template>
          <PreviewDatePicker
            @datePickerType="range"
            @value="2026-01-05/2026-01-10"
            as |Input|
          >
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
            <Input @labelText="Another" />
          </PreviewDatePicker>
        </template>,
      );

      const [start, end, third] = inputs();

      await fillIn(third!, '01/20/2026');

      assert.dom(start).hasValue('01/05/2026');
      assert.dom(end).hasValue('01/10/2026');
      assert.dom(third).hasValue('');
    });

    test('Escape in the calendar goes back to the input the user came from', async function (assert) {
      await render(
        <template>
          <PreviewDatePicker @datePickerType="range" as |Input|>
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </PreviewDatePicker>
        </template>,
      );

      const [, end] = inputs();

      await click(end!);
      await press(end!, 'Tab');
      await press(grid()!, 'Escape');

      assert.dom('.cds--date-picker__calendar').doesNotExist();
      assert.dom(end).isFocused();
    });

    test('@closeOnSelect={{false}} keeps the calendar open after the end of a range', async function (assert) {
      const changes: string[][] = [];
      let closed = 0;
      const change = (dates: Date[]) => changes.push(iso(dates));
      const close = () => closed++;

      await render(
        <template>
          <PreviewDatePicker
            @datePickerType="range"
            @value="2026-01-05/2026-01-12"
            @closeOnSelect={{false}}
            @onChange={{change}}
            @onClose={{close}}
            as |Input|
          >
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </PreviewDatePicker>
        </template>,
      );

      const [start, end] = inputs();

      await click(start!);
      await click(day('January 20, 2026'));
      await click(day('January 25, 2026'));

      assert.dom(start).hasValue('01/20/2026').isFocused();
      assert.dom(end).hasValue('01/25/2026');
      assert.dom('.cds--date-picker__calendar').exists();
      assert.dom(day('January 25, 2026')).hasClass('selected');
      assert.deepEqual(changes, [['2026-01-20'], ['2026-01-20', '2026-01-25']]);
      assert.strictEqual(closed, 0);

      await click('button[aria-label="Next month"]');
      assert.dom('.cds--date-picker__current-month').hasText('February 2026');

      await click(day('February 3, 2026'));

      assert.dom(start).hasValue('02/03/2026');
      assert.dom(end).hasValue('', 'a pick after a range starts another');

      await click(day('February 6, 2026'));

      assert.dom(end).hasValue('02/06/2026');
      assert.dom('.cds--date-picker__calendar').exists();
      assert.strictEqual(closed, 0);
    });

    test('@closeOnSelect={{false}} keeps it open for the keyboard too', async function (assert) {
      await render(
        <template>
          <PreviewDatePicker
            @datePickerType="range"
            @value="2026-01-05"
            @closeOnSelect={{false}}
            as |Input|
          >
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </PreviewDatePicker>
        </template>,
      );

      const [start, end] = inputs();

      await click(start!);
      await press(start!, 'Tab');
      await press(grid()!, 'ArrowRight');
      await press(grid()!, 'Enter');
      await press(grid()!, 'ArrowDown');
      await press(grid()!, 'Enter');

      assert.dom(start).hasValue('01/06/2026');
      assert.dom(end).hasValue('01/13/2026');
      assert.dom('.cds--date-picker__calendar').exists();
      assert.strictEqual(document.activeElement, grid());

      await press(grid()!, 'ArrowRight');

      assert.dom(day('January 14, 2026')).hasClass('focused');
    });
  });

  module('simple', function () {
    test('has a plain input with no calendar, button or trap for Tab', async function (assert) {
      let opened = 0;
      const open = () => opened++;

      await render(
        <template>
          <PreviewDatePicker
            @datePickerType="simple"
            @onOpen={{open}}
            as |Input|
          >
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );
      await click(input());

      const event = await press(input(), 'Tab');

      assert.dom('.cds--date-picker').hasClass('cds--date-picker--simple');
      assert.dom('.cds--date-picker__calendar').doesNotExist();
      assert.dom('button.cds--date-picker__icon').doesNotExist();
      assert
        .dom('.cds--date-picker')
        .doesNotHaveClass('cds--date-picker--open');
      assert.false(event.defaultPrevented);
      assert.strictEqual(opened, 0);
    });

    test('takes a typed date', async function (assert) {
      const changes: string[][] = [];
      const change = (dates: Date[]) => changes.push(iso(dates));

      await render(
        <template>
          <PreviewDatePicker
            @datePickerType="simple"
            @value="2026-01-05"
            @onChange={{change}}
            as |Input|
          >
            <Input @labelText="Date" />
          </PreviewDatePicker>
        </template>,
      );

      assert.dom(input()).hasValue('01/05/2026');

      await fillIn(input(), '02/03/2026');

      assert.dom(input()).hasValue('02/03/2026');
      assert.deepEqual(changes, [['2026-02-03']]);
    });
  });

  test('an input that renders later is the next of its picker', async function (assert) {
    const showEnd = tracked(false);

    await render(
      <template>
        <PreviewDatePicker @datePickerType="range" as |Input|>
          <Input @labelText="Start date" />
          {{#if showEnd.value}}<Input @labelText="End date" />{{/if}}
        </PreviewDatePicker>
      </template>,
    );
    assert.dom('.cds--date-picker-container--to').doesNotExist();

    showEnd.value = true;
    await settled();

    assert.dom('.cds--date-picker-container--to').exists();
    assert.dom('.cds--date-picker-container--from').exists();

    showEnd.value = false;
    await settled();

    assert.dom('.cds--date-picker-container--to').doesNotExist();
  });

  test('a type changed after render closes the calendar of a range being picked', async function (assert) {
    const type = tracked<'range' | 'single'>('range');
    const changes: string[][] = [];
    const change = (dates: Date[]) => changes.push(iso(dates));

    await render(
      <template>
        <PreviewDatePicker
          @datePickerType={{type.value}}
          @value="2026-01-05/2026-01-10"
          @onChange={{change}}
          as |Input|
        >
          <Input @labelText="Date" />
          {{#if (eq type.value "range")}}<Input @labelText="End date" />{{/if}}
        </PreviewDatePicker>
      </template>,
    );
    await click(input());
    await click(day('January 15, 2026'));
    assert.dom('.cds--date-picker__calendar').exists('it waits for the end');

    type.value = 'single';
    await settled();

    assert.dom('.cds--date-picker__calendar').doesNotExist();
    assert.dom('.cds--date-picker').hasClass('cds--date-picker--single');
    assert.dom(input()).hasValue('01/15/2026');

    await click(input());
    await click(day('January 20, 2026'));

    assert.dom(input()).hasValue('01/20/2026');
    assert.deepEqual(changes.at(-1), ['2026-01-20']);
  });

  test('a range changed to a single date picker keeps no end', async function (assert) {
    const type = tracked<'range' | 'single'>('range');
    const changes: string[][] = [];
    const change = (dates: Date[]) => changes.push(iso(dates));

    await render(
      <template>
        <PreviewDatePicker
          @datePickerType={{type.value}}
          @value="2026-01-05/2026-01-10"
          @onChange={{change}}
          as |Input|
        >
          <Input @labelText="Date" />
          {{#if (eq type.value "range")}}<Input @labelText="End date" />{{/if}}
        </PreviewDatePicker>
      </template>,
    );

    type.value = 'single';
    await settled();

    assert.deepEqual(changes, [['2026-01-05']], 'onChange gets what is left');

    await click(input());
    await click(day('January 20, 2026'));

    assert.deepEqual(changes, [['2026-01-05'], ['2026-01-20']]);
  });

  test('a format changed after render shows the date, and takes a typed one, in it', async function (assert) {
    const format = tracked('m/d/Y');
    const changes: string[][] = [];
    const change = (dates: Date[]) => changes.push(iso(dates));

    await render(
      <template>
        <PreviewDatePicker
          @value="2026-01-05"
          @dateFormat={{format.value}}
          @onChange={{change}}
          as |Input|
        >
          <Input @labelText="Date" />
        </PreviewDatePicker>
      </template>,
    );
    assert.dom(input()).hasValue('01/05/2026');

    format.value = 'Y-m-d';
    await settled();

    assert.dom(input()).hasValue('2026-01-05');

    await fillIn(input(), '2026-02-03');

    assert.dom(input()).hasValue('2026-02-03');
    assert.deepEqual(changes, [['2026-02-03']]);
  });

  test('light and short', async function (assert) {
    await render(
      <template>
        <PreviewDatePicker @light={{true}} @short={{true}} as |Input|>
          <Input @labelText="Date" />
        </PreviewDatePicker>
      </template>,
    );

    assert
      .dom('.cds--date-picker')
      .hasClass('cds--date-picker--light')
      .hasClass('cds--date-picker--short');
  });

  test('a form reset puts its inputs and its calendar back to @value, without calling @onChange', async function (assert) {
    const changes: string[][] = [];
    const change = (dates: Date[]) => changes.push(iso(dates));

    await render(
      <template>
        <form aria-label="Dates">
          <PreviewDatePicker as |Input|>
            <Input @labelText="Empty" />
          </PreviewDatePicker>
          <PreviewDatePicker
            @datePickerType="range"
            @value="2026-01-05/2026-01-09"
            @onChange={{change}}
            as |Input|
          >
            <Input @labelText="Start" />
            <Input @labelText="End" />
          </PreviewDatePicker>
          <button type="reset">Reset</button>
        </form>
      </template>,
    );

    const [empty, start, end] = inputs();
    const values = () => inputs().map(({ value }) => value);

    // Again once the inputs have the defaults of the first.
    for (const resets of [1, 2]) {
      await fillIn(empty!, '02/01/2026');
      await fillIn(end!, '02/04/2026');
      await fillIn(start!, '02/03/2026');
      assert.deepEqual(changes.at(-1), ['2026-02-03', '2026-02-04']);
      changes.length = 0;

      await click('[type="reset"]');
      assert.deepEqual(
        values(),
        ['', '01/05/2026', '01/09/2026'],
        `after ${resets}`,
      );
      assert.deepEqual(changes, []);
    }

    await focus(start!);
    assert.dom(day('January 5, 2026')).hasClass('selected');
    assert.dom(day('January 9, 2026')).hasClass('selected');

    // The next day picked is a new start.
    await click(day('January 7, 2026'));
    assert.deepEqual(changes, [['2026-01-07']]);
  });
});
