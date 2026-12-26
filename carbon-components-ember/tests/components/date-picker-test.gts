import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  blur,
  click,
  fillIn,
  findAll,
  focus,
  triggerEvent,
  triggerKeyEvent,
  waitUntil,
  settled,
} from '@ember/test-helpers';
import DatePicker from '#src/components/date-picker.gts';
import Modal from '#src/components/modal.gts';
import Popover from '#src/components/popover.gts';
import Toggletip from '#src/components/toggletip.gts';
import { setupCarbon } from '#src/test-support.ts';
import { pressEscape, waitForAnimationFrame } from '../helpers';
import { tracked } from '@glimmer/tracking';
import { trackedObject } from '@ember/reactive/collections';
import { rawTimeout } from 'ember-concurrency';

import type { RenderingTestContext } from '@ember/test-helpers';
import type { DatePickerLocale } from '#src/components/date-picker.gts';

// DatePicker appends flatpickr's calendar to `document.body`, or to the Modal
// or popover it's in, outside Ember's render tree, so these helpers query the
// whole document rather than `#ember-testing`.
function flatpickrCalendar() {
  return document.querySelector<HTMLElement>('.flatpickr-calendar');
}

// A day by its date, `January 15, 2024`: its label starts with the weekday.
function flatpickrDay(date: string) {
  return document.querySelector<HTMLElement>(
    `.flatpickr-day:not(.prevMonthDay):not(.nextMonthDay)[aria-label$=", ${date}"]`,
  );
}

// `click` sends the whole press at once. A mouse takes longer, and a Popover
// forgets a press on its content right after it.
async function pressDay(date: string) {
  const day = flatpickrDay(date)!;

  await triggerEvent(day, 'mousedown');
  await focus(day);
  await rawTimeout(20);
  await triggerEvent(day, 'mouseup');
  await triggerEvent(day, 'click');
}

async function openCalendar() {
  await click('input.cds--date-picker__input');
  await waitUntil(() => flatpickrCalendar()?.classList.contains('open'));
}

// Whether the calendar opens just below or above the input, lined up with
// it.
function nextToInput(calendar: Element) {
  const input = document
    .querySelector('input.cds--date-picker__input')!
    .getBoundingClientRect();
  const rect = calendar.getBoundingClientRect();

  return (
    (Math.abs(rect.top - input.bottom) < 10 ||
      Math.abs(rect.bottom - input.top) < 10) &&
    Math.abs(rect.left - input.left) < 5
  );
}

// Whether nothing covers or clips the calendar's middle.
function onTop(calendar: Element) {
  const rect = calendar.getBoundingClientRect();

  return calendar.contains(
    document.elementFromPoint(
      rect.left + rect.width / 2,
      rect.top + rect.height / 2,
    ),
  );
}

function ariaLabelFor(date: Date) {
  return `${date.toLocaleDateString('en-US', { month: 'long' })} ${date.getDate()}, ${date.getFullYear()}`;
}

const inputs = () =>
  Array.from(
    document.querySelectorAll<HTMLInputElement>(
      'input.cds--date-picker__input',
    ),
  );
const isOpen = () => !!flatpickrCalendar()?.classList.contains('open');

// Focuses an input, which opens the calendar. Carbon's days transition
// their visibility, and a hidden day can't take focus.
async function focusInput(input: HTMLInputElement) {
  await focus(input);
  await waitUntil(() => {
    const day = flatpickrCalendar()?.querySelector('.flatpickr-day');

    return day && getComputedStyle(day).visibility === 'visible';
  });
}

const RANGE = ['01/10/2024', '01/20/2024'];

function mdyFor(date: Date) {
  const month = String(date.getMonth() + 1).padStart(2, '0');
  const day = String(date.getDate()).padStart(2, '0');

  return `${month}/${day}/${date.getFullYear()}`;
}

module('Integration | Component | DatePicker', (hooks) => {
  setupRenderingTest(hooks);
  setupCarbon(hooks);

  test('simple: renders a plain input with no calendar', async function (assert) {
    await render(
      <template>
        <DatePicker @datePickerType="simple" as |Input|>
          <Input @labelText="Date" placeholder="mm/dd/yyyy" />
        </DatePicker>
      </template>,
    );

    assert.dom('.cds--date-picker--simple').exists();
    assert.dom('input.cds--date-picker__input').exists({ count: 1 });
    assert
      .dom('input.cds--date-picker__input')
      .hasAttribute('placeholder', 'mm/dd/yyyy');
    assert.notOk(flatpickrCalendar(), 'no flatpickr calendar is created');
  });

  test('its input takes type and pattern attributes over its defaults', async function (assert) {
    await render(
      <template>
        <DatePicker @datePickerType="simple" as |Input|>
          <Input @labelText="Default" />
        </DatePicker>
        <DatePicker @datePickerType="simple" as |Input|>
          <Input @labelText="Mine" type="tel" pattern="[0-9/]+" />
        </DatePicker>
      </template>,
    );

    const [byDefault, mine] = findAll('input.cds--date-picker__input');

    assert
      .dom(byDefault)
      .hasAttribute('type', 'text')
      .hasAttribute('pattern', '\\d{1,2}\\/\\d{1,2}\\/\\d{4}')
      .doesNotHaveAttribute('placeholder');
    assert
      .dom(mine)
      .hasAttribute('type', 'tel')
      .hasAttribute('pattern', '[0-9/]+');
  });

  test('simple: seeds the input from @value', async function (assert) {
    await render(
      <template>
        <DatePicker @datePickerType="simple" @value="01/15/2024" as |Input|>
          <Input @labelText="Date" />
        </DatePicker>
      </template>,
    );

    assert.dom('input.cds--date-picker__input').hasValue('01/15/2024');
  });

  test('simple: formats a Date @value through @dateFormat instead of stringifying it raw', async function (assert) {
    const jan15 = new Date(2024, 0, 15);

    await render(
      <template>
        <DatePicker @datePickerType="simple" @value={{jan15}} as |Input|>
          <Input @labelText="Date" />
        </DatePicker>
      </template>,
    );

    assert.dom('input.cds--date-picker__input').hasValue('01/15/2024');
  });

  test('simple: re-syncs the input when a controlled @value changes after mount', async function (assert) {
    const jan15 = new Date(2024, 0, 15);
    const value = tracked<Date>(jan15);

    await render(
      <template>
        <DatePicker @datePickerType="simple" @value={{value.value}} as |Input|>
          <Input @labelText="Date" />
        </DatePicker>
      </template>,
    );

    assert.dom('input.cds--date-picker__input').hasValue('01/15/2024');

    // `simple` mode never has a flatpickr instance, so this must write
    // through to the raw `<input>` directly (`syncValue`'s no-calendar
    // branch) - there is no `minDate`/`allowInput`/etc. change here to
    // trigger `attachFlatpickr`'s rebuild path instead.
    value.value = new Date(2024, 0, 20);
    await settled();

    assert.dom('input.cds--date-picker__input').hasValue('01/20/2024');
  });

  test('single: opens a calendar and selecting a day fills the field and calls onChange', async function (assert) {
    const jan15 = new Date(2024, 0, 15);
    let receivedDates: Date[] | undefined;
    let receivedDateStr: string | undefined;

    const handleChange = (dates: Date[], dateStr: string) => {
      receivedDates = dates;
      receivedDateStr = dateStr;
    };

    await render(
      <template>
        <DatePicker
          @datePickerType="single"
          @value={{jan15}}
          @onChange={{handleChange}}
          as |Input|
        >
          <Input @labelText="Date" />
        </DatePicker>
      </template>,
    );

    assert.dom('.cds--date-picker--single').exists();

    await openCalendar();
    await click(flatpickrDay('January 20, 2024')!);

    assert.dom('input.cds--date-picker__input').hasValue('01/20/2024');
    assert.strictEqual(receivedDateStr, '01/20/2024');
    assert.strictEqual(receivedDates?.length, 1);
  });

  test('single: prev/next month arrows render a properly-sized 16px chevron icon', async function (assert) {
    await render(
      <template>
        <DatePicker @datePickerType="single" as |Input|>
          <Input @labelText="Date" />
        </DatePicker>
      </template>,
    );

    await openCalendar();

    const prevSvg = document.querySelector('.flatpickr-prev-month svg');
    const nextSvg = document.querySelector('.flatpickr-next-month svg');

    for (const svg of [prevSvg, nextSvg]) {
      assert.strictEqual(svg?.getAttribute('width'), '16px');
      assert.strictEqual(svg?.getAttribute('height'), '16px');
    }
  });

  test('single: days are buttons named with their weekday, and today loses its border once a date is picked', async function (assert) {
    await render(
      <template>
        <DatePicker @datePickerType="single" as |Input|>
          <Input @labelText="Date" />
        </DatePicker>
      </template>,
    );
    await openCalendar();

    const today = () => document.querySelector('.flatpickr-day.today');
    const label = new Intl.DateTimeFormat('en-US', { dateStyle: 'full' });

    assert
      .dom(today())
      .hasAttribute('role', 'button')
      .hasAttribute('aria-label', label.format(new Date()))
      .doesNotHaveClass('no-border');

    await click(today()!);
    await openCalendar();
    assert.dom(today()).hasClass('no-border');
  });

  test('single: labels the month arrows as Carbon React does, or with @nextMonthAriaLabel and @prevMonthAriaLabel, without rebuilding the calendar', async function (assert) {
    const labels = {
      next: tracked<string | undefined>(undefined),
      prev: tracked<string | undefined>(undefined),
    };

    await render(
      <template>
        <DatePicker
          @datePickerType="single"
          @nextMonthAriaLabel={{labels.next.value}}
          @prevMonthAriaLabel={{labels.prev.value}}
          as |Input|
        >
          <Input @labelText="Date" />
        </DatePicker>
      </template>,
    );
    await openCalendar();

    const arrow = (which: string) =>
      document.querySelector(`.flatpickr-${which}-month svg`);

    assert.strictEqual(arrow('next')?.getAttribute('aria-label'), 'Next month');
    assert.strictEqual(arrow('next')?.getAttribute('role'), 'img');
    assert.strictEqual(
      arrow('prev')?.getAttribute('aria-label'),
      'Previous month',
    );

    labels.next.value = 'Mois "suivant"';
    labels.prev.value = 'Mois précédent';
    await settled();

    assert
      .dom('.flatpickr-calendar')
      .hasClass('open', 'the open calendar keeps its state');
    assert.strictEqual(
      arrow('next')?.getAttribute('aria-label'),
      'Mois "suivant"',
    );
    assert.strictEqual(
      arrow('prev')?.getAttribute('aria-label'),
      'Mois précédent',
    );
  });

  test("single: the calendar's header shows the month as text, as Carbon React does", async function (assert) {
    const value = tracked(new Date(2024, 0, 10));

    await render(
      <template>
        <DatePicker @datePickerType="single" @value={{value.value}} as |Input|>
          <Input @labelText="Date" />
        </DatePicker>
      </template>,
    );
    await openCalendar();

    const header = document.querySelector('.flatpickr-current-month')!;
    const month = () => header.querySelector('.cur-month')?.textContent;

    assert.dom('select', header).doesNotExist();
    assert.deepEqual(
      [...header.children].map((child) => child.className),
      ['cur-month', 'numInputWrapper'],
    );
    assert.strictEqual(month(), 'January');
    assert.deepEqual(
      findAll('.flatpickr-weekday').map((day) => day.textContent?.trim()),
      ['S', 'M', 'T', 'W', 'Th', 'F', 'S'],
      'English weekdays, shortened as Carbon React shortens them',
    );

    await click('.flatpickr-next-month');
    assert.strictEqual(month(), 'February');

    value.value = new Date(2024, 5, 1);
    await settled();
    assert.strictEqual(month(), 'June');
  });

  test("@locale names the calendar's months and days, and puts the month where the locale does", async function (assert) {
    const locale = tracked<DatePickerLocale>('fr');
    const date = new Date(2024, 0, 10);

    await render(
      <template>
        <DatePicker
          @datePickerType="single"
          @locale={{locale.value}}
          @value={{date}}
          as |Input|
        >
          <Input @labelText="Date" />
        </DatePicker>
      </template>,
    );

    const header = () => document.querySelector('.flatpickr-current-month')!;
    const parts = () => [...header().children].map((child) => child.className);
    const month = () => header().querySelector('.cur-month')?.textContent;
    const firstDay = () =>
      document.querySelector('.flatpickr-weekday')?.textContent?.trim();

    await openCalendar();
    assert.strictEqual(month(), 'janvier');
    assert.strictEqual(firstDay(), 'lun');
    assert.deepEqual(parts(), ['cur-month', 'numInputWrapper']);

    locale.value = 'ja';
    await settled();
    await openCalendar();
    assert.strictEqual(month(), '1月');
    assert.deepEqual(
      parts(),
      ['numInputWrapper', 'cur-month'],
      'the month follows the year',
    );

    locale.value = { locale: 'fr', firstDayOfWeek: 0 };
    await settled();
    await openCalendar();
    assert.strictEqual(month(), 'janvier', 'an object extends its locale');
    assert.strictEqual(firstDay(), 'dim');

    locale.value = 'default';
    await settled();
    await openCalendar();
    assert.strictEqual(firstDay(), 'S', "English's short weekdays");

    locale.value = 'zh_tw';
    await settled();
    await openCalendar();
    assert.strictEqual(month(), '一月', "a key that isn't a language tag");
    assert.deepEqual(parts(), ['numInputWrapper', 'cur-month']);
  });

  test('@locale formats the dates in range and simple pickers', async function (assert) {
    const range = [new Date(2024, 0, 10), new Date(2024, 1, 5)];
    const day = new Date(2024, 0, 10);

    await render(
      <template>
        <DatePicker
          @datePickerType="range"
          @locale="fr"
          @dateFormat="F j, Y"
          @value={{range}}
          as |Input|
        >
          <Input @labelText="Start" />
          <Input @labelText="End" />
        </DatePicker>
        <DatePicker
          @datePickerType="simple"
          @locale="fr"
          @dateFormat="F j, Y"
          @value={{day}}
          as |Input|
        >
          <Input @labelText="Day" />
        </DatePicker>
      </template>,
    );

    assert.deepEqual(
      findAll('input.cds--date-picker__input').map(
        (input) => (input as HTMLInputElement).value,
      ),
      ['janvier 10, 2024', 'février 5, 2024', 'janvier 10, 2024'],
    );
  });

  test("a year past @maxDate moves the header's month with it", async function (assert) {
    const value = new Date(2024, 5, 15);
    const max = new Date(2025, 2, 31);

    await render(
      <template>
        <DatePicker
          @datePickerType="single"
          @value={{value}}
          @maxDate={{max}}
          as |Input|
        >
          <Input @labelText="Date" />
        </DatePicker>
      </template>,
    );
    await openCalendar();

    const year = document.querySelector<HTMLInputElement>('.cur-year')!;

    year.value = '2025';
    await triggerEvent(year, 'keyup');
    assert.dom('.flatpickr-current-month .cur-month').hasText('March');
  });

  test('single: without @appendTo, the calendar opens in document.body, outside an overflow: hidden ancestor, as in Carbon React', async function (this: RenderingTestContext, assert) {
    // As in an app: only `setupCarbon` puts it in the test root.
    this.owner.lookup('service:carbon.layers').root = null;

    await render(
      <template>
        <div id="clip">
          <DatePicker @datePickerType="single" as |Input|>
            <Input @labelText="Date" />
          </DatePicker>
        </div>
      </template>,
    );
    const clip = document.querySelector<HTMLElement>('#clip')!;

    clip.style.overflow = 'hidden';
    clip.style.height = '80px';

    await openCalendar();
    // Its fade-in moves it.
    await waitForAnimationFrame();

    const calendar = flatpickrCalendar()!;

    assert.strictEqual(calendar.parentElement, document.body);
    assert.true(nextToInput(calendar), 'next to its input');
    assert.true(onTop(calendar), 'not clipped');
  });

  test('single: a calendar that would run past the viewport lines up with the right edge of its input, as flatpickr places it', async function (this: RenderingTestContext, assert) {
    this.owner.lookup('service:carbon.layers').root = null;

    await render(
      <template>
        <div id="far-right">
          <DatePicker @datePickerType="single" as |Input|>
            <Input @labelText="Date" />
          </DatePicker>
        </div>
      </template>,
    );
    // Past the right edge, however wide the window.
    document.querySelector<HTMLElement>('#far-right')!.style.marginLeft =
      '4000px';

    await openCalendar();
    // Its fade-in moves it.
    await waitForAnimationFrame();

    const calendar = flatpickrCalendar()!;
    const input = document
      .querySelector('input.cds--date-picker__input')!
      .getBoundingClientRect();

    assert.dom(calendar).hasClass('rightMost');
    assert.true(
      Math.abs(calendar.getBoundingClientRect().right - input.right) < 5,
    );
  });

  test('range: a calendar that would run past both edges of a narrow viewport is centered in it, as flatpickr places it', async function (this: RenderingTestContext, assert) {
    this.owner.lookup('service:carbon.layers').root = null;

    // A phone's width, with the picker 40px in: lined up with the start
    // input's right edge, the calendar would start left of the viewport.
    const target = document.createElement('div');

    target.style.position = 'fixed';
    target.style.insetBlockStart = '40px';
    target.style.insetInlineStart = '40px';
    document.body.append(target);
    Object.defineProperty(document.documentElement, 'clientWidth', {
      configurable: true,
      get: () => 320,
    });

    try {
      await render(
        <template>
          {{#in-element target}}
            <DatePicker @datePickerType="range" as |Input|>
              <Input @labelText="Start date" />
              <Input @labelText="End date" />
            </DatePicker>
          {{/in-element}}
        </template>,
      );
      await click(target.querySelector('input.cds--date-picker__input')!);
      await waitUntil(() => flatpickrCalendar()?.classList.contains('open'));
      // Its fade-in moves it.
      await waitForAnimationFrame();

      const calendar = flatpickrCalendar()!;
      const { left } = calendar.getBoundingClientRect();

      assert.dom(calendar).hasClass('centerMost').doesNotHaveClass('rightMost');
      assert.true(
        Math.abs(left - (320 - calendar.offsetWidth) / 2) < 5,
        `left is ${left}`,
      );
    } finally {
      Reflect.deleteProperty(document.documentElement, 'clientWidth');
      target.remove();
    }
  });

  test('single: in a Modal, the calendar opens in its dialog, though the Modal opens in the same render', async function (assert) {
    await render(
      <template>
        <Modal @open={{true}} @modalHeading="Pick a date">
          <DatePicker @datePickerType="single" as |Input|>
            <Input @labelText="Date" />
          </DatePicker>
        </Modal>
      </template>,
    );

    // Its opening transition moves the input.
    await waitForAnimationFrame();
    await openCalendar();
    // Its fade-in moves it.
    await waitForAnimationFrame();

    const calendar = flatpickrCalendar()!;

    assert.strictEqual(
      calendar.parentElement,
      document.querySelector('dialog.cds--modal'),
    );
    assert.true(nextToInput(calendar), 'next to its input');
    assert.true(onTop(calendar), 'over the modal, not under it');
  });

  test('single: in a Modal that closes and opens again, the calendar opens in its dialog again', async function (assert) {
    const state = trackedObject({ open: true });

    await render(
      <template>
        <Modal @open={{state.open}} @modalHeading="Pick a date">
          <DatePicker @datePickerType="single" as |Input|>
            <Input @labelText="Date" />
          </DatePicker>
        </Modal>
      </template>,
    );

    await openCalendar();
    await triggerKeyEvent(document.activeElement!, 'keydown', 'Escape');
    state.open = false;
    await settled();
    state.open = true;
    await settled();
    await waitForAnimationFrame();
    await openCalendar();
    // Its fade-in moves it.
    await waitForAnimationFrame();

    const calendar = flatpickrCalendar()!;

    assert.strictEqual(
      calendar.parentElement,
      document.querySelector('dialog.cds--modal'),
    );
    assert.true(nextToInput(calendar), 'next to its input');
    assert.true(onTop(calendar), 'over the modal');
  });

  test('single: in a Modal, @appendTo still wins', async function (assert) {
    const container = document.createElement('div');

    document.body.append(container);

    try {
      await render(
        <template>
          <Modal @open={{true}} @modalHeading="Pick a date">
            <DatePicker
              @datePickerType="single"
              @appendTo={{container}}
              as |Input|
            >
              <Input @labelText="Date" />
            </DatePicker>
          </Modal>
        </template>,
      );

      await openCalendar();

      assert.strictEqual(flatpickrCalendar()?.parentElement, container);
    } finally {
      container.remove();
    }
  });

  test('single: in an open popover in the top layer, the calendar opens in it', async function (assert) {
    await render(
      <template>
        <Popover @open={{true}} @autoAlign={{true}} as |PopoverContent trigger|>
          <button type="button" {{trigger}}>Trigger</button>
          <PopoverContent>
            <DatePicker @datePickerType="single" as |Input|>
              <Input @labelText="Date" />
            </DatePicker>
          </PopoverContent>
        </Popover>
      </template>,
    );

    await openCalendar();
    await waitForAnimationFrame();

    const content = document.querySelector('.cds--popover-content')!;
    const calendar = flatpickrCalendar()!;

    assert.true(content.matches(':popover-open'));
    assert.strictEqual(calendar.parentElement, content);
    assert.true(nextToInput(calendar), 'next to its input');
    assert.true(onTop(calendar), 'over the popover, not under it');
  });

  for (const controlled of [true, false]) {
    test(`range: in an open popover, picking each day keeps it open, and focus in the calendar (${controlled ? '@value' : 'no @value'})`, async function (assert) {
      const open = tracked(true);
      const value = tracked<Date[] | undefined>(controlled ? [] : undefined);
      const close = () => (open.value = false);

      const pick = (dates: Date[]) => {
        if (controlled) {
          value.value = dates;
        }
      };

      await render(
        <template>
          <Popover
            @open={{open.value}}
            @onRequestClose={{close}}
            as |PopoverContent trigger|
          >
            <button type="button" {{trigger}}>Trigger</button>
            <PopoverContent>
              <DatePicker
                @datePickerType="range"
                @minDate="01/01/2024"
                @maxDate="01/31/2024"
                @value={{value.value}}
                @onChange={{pick}}
                as |Input|
              >
                <Input @labelText="From" />
                <Input @labelText="To" />
              </DatePicker>
            </PopoverContent>
          </Popover>
          <button type="button" id="outside">Outside</button>
        </template>,
      );

      await openCalendar();
      await pressDay('January 10, 2024');
      assert.true(open.value, 'the first day');
      assert.strictEqual(
        document.activeElement,
        flatpickrDay('January 10, 2024'),
        'focus is on the day',
      );

      await pressDay('January 15, 2024');
      assert.true(open.value, 'the last day');
      assert.deepEqual(
        findAll('.cds--date-picker__input').map(
          (input) => (input as HTMLInputElement).value,
        ),
        ['01/10/2024', '01/15/2024'],
      );

      await click('#outside');
      assert.false(open.value, 'a click outside still closes it');
    });
  }

  test('single: in a Toggletip, the calendar opens in its content, so picking a day keeps it open', async function (assert) {
    await render(
      <template>
        <Toggletip @defaultOpen={{true}} as |t|>
          <t.Button @label="Pick a date">i</t.Button>
          <t.Content>
            <DatePicker @datePickerType="single" as |Input|>
              <Input @labelText="Date" />
            </DatePicker>
          </t.Content>
        </Toggletip>
      </template>,
    );

    await openCalendar();

    const calendar = flatpickrCalendar()!;

    assert.strictEqual(
      calendar.parentElement,
      document.querySelector('.cds--popover-content'),
    );

    await click(
      calendar.querySelector<HTMLElement>(
        '.flatpickr-day:not(.prevMonthDay):not(.nextMonthDay)',
      )!,
    );

    assert.dom('input.cds--date-picker__input').hasAnyValue();
    assert.dom('.cds--popover-container').hasClass('cds--popover--open');
  });

  test('single: @appendTo redirects the calendar dropdown into a custom root instead of document.body', async function (assert) {
    const container = document.createElement('div');

    document.body.appendChild(container);

    try {
      await render(
        <template>
          <DatePicker
            @datePickerType="single"
            @appendTo={{container}}
            as |Input|
          >
            <Input @labelText="Date" />
          </DatePicker>
        </template>,
      );

      await openCalendar();

      assert.strictEqual(
        flatpickrCalendar()?.parentElement,
        container,
        'the calendar is appended into @appendTo, not document.body directly',
      );
    } finally {
      container.remove();
    }
  });

  test('single: the calendar dropdown lands next to its input even when @appendTo sits under a position:relative ancestor', async function (assert) {
    // flatpickr places the calendar in document coordinates, which a
    // positioned ancestor away from the document's origin would offset.
    const ancestor = document.createElement('div');

    ancestor.style.position = 'relative';
    ancestor.style.marginTop = '500px';
    ancestor.style.marginLeft = '300px';
    document.body.appendChild(ancestor);

    const container = document.createElement('div');

    ancestor.appendChild(container);

    try {
      await render(
        <template>
          <DatePicker
            @datePickerType="single"
            @appendTo={{container}}
            as |Input|
          >
            <Input @labelText="Date" />
          </DatePicker>
        </template>,
      );

      await openCalendar();
      await waitForAnimationFrame();

      assert.true(nextToInput(flatpickrCalendar()!));
    } finally {
      ancestor.remove();
    }
  });

  test('single: the calendar lands next to its input whether <body> has a margin or a transform', async function (this: RenderingTestContext, assert) {
    this.owner.lookup('service:carbon.layers').root = null;

    // A margin leaves the calendar placed against the document; a transform
    // makes <body> what it's placed against.
    for (const [property, value] of [
      ['margin', '40px'],
      ['transform', 'translateX(100px)'],
    ] as const) {
      document.body.style.setProperty(property, value);

      try {
        await render(
          <template>
            <DatePicker @datePickerType="single" as |Input|>
              <Input @labelText="Date" />
            </DatePicker>
          </template>,
        );

        await openCalendar();
        // Its fade-in moves it.
        await waitForAnimationFrame();

        assert.true(nextToInput(flatpickrCalendar()!), property);
      } finally {
        document.body.style.removeProperty(property);
      }
    }
  });

  test('single: the calendar stays interactive across two selections when @value is controlled', async function (assert) {
    const date = tracked<Date | undefined>(new Date(2024, 0, 15));

    const handleChange = (dates: Date[]) => {
      date.value = dates[0];
    };

    await render(
      <template>
        <DatePicker
          @datePickerType="single"
          @value={{date.value}}
          @onChange={{handleChange}}
          as |Input|
        >
          <Input @labelText="Date" />
        </DatePicker>
      </template>,
    );

    await openCalendar();
    await click(flatpickrDay('January 20, 2024')!);

    assert.dom('input.cds--date-picker__input').hasValue('01/20/2024');

    // A second, independent selection must still work - if `@value`
    // changing had torn down and rebuilt the flatpickr instance, the
    // calendar re-opened here would be a fresh, disconnected instance.
    await openCalendar();
    await click(flatpickrDay('January 25, 2024')!);

    assert.dom('input.cds--date-picker__input').hasValue('01/25/2024');
  });

  test('range: renders two fields sharing one calendar and selecting a range fills both', async function (assert) {
    // No `@value` here (unlike the `single` tests above): seeding `@value`
    // with a single `Date` for a `range` picker pre-populates flatpickr's
    // internal `selectedDates` with one entry, which would make the very
    // first click below complete (and close) the range immediately. Since
    // there's no defaultDate to pin the visible month, the two days picked
    // here are relative to today's month/year instead of hardcoded.
    const now = new Date();
    const rangeStart = new Date(now.getFullYear(), now.getMonth(), 10);
    const rangeEnd = new Date(now.getFullYear(), now.getMonth(), 15);
    let receivedDates: Date[] | undefined;

    const handleChange = (dates: Date[]) => {
      receivedDates = dates;
    };

    await render(
      <template>
        <DatePicker
          @datePickerType="range"
          @onChange={{handleChange}}
          as |Input|
        >
          <Input @labelText="Start date" />
          <Input @labelText="End date" />
        </DatePicker>
      </template>,
    );

    assert.dom('.cds--date-picker--range').exists();
    assert.dom('input.cds--date-picker__input').exists({ count: 2 });

    await openCalendar();
    await click(flatpickrDay(ariaLabelFor(rangeStart))!);
    await click(flatpickrDay(ariaLabelFor(rangeEnd))!);

    const inputs = Array.from(
      document.querySelectorAll<HTMLInputElement>(
        'input.cds--date-picker__input',
      ),
    );

    assert.strictEqual(inputs[0]?.value, mdyFor(rangeStart));
    assert.strictEqual(inputs[1]?.value, mdyFor(rangeEnd));
    assert.strictEqual(receivedDates?.length, 2);
  });

  test('range: a controlled @value update after mount syncs both fields', async function (assert) {
    // Regression test: flatpickr's `setDate(dates, false)` (used by
    // `syncValue` to re-sync a controlled `@value` without rebuilding the
    // calendar) only writes the *start* input directly - the stock
    // `rangePlugin` only ever writes the *end* input from inside its own
    // `onValueUpdate` handler, which flatpickr skips firing when
    // `triggerChange` is falsy. Without `syncValue`'s own end-input write,
    // the end field would keep showing the initial value below.
    const initial = new Date(2024, 0, 10);
    const initialEnd = new Date(2024, 0, 15);
    const value = tracked<Date[]>([initial, initialEnd]);

    await render(
      <template>
        <DatePicker @datePickerType="range" @value={{value.value}} as |Input|>
          <Input @labelText="Start date" />
          <Input @labelText="End date" />
        </DatePicker>
      </template>,
    );

    const inputs = () =>
      Array.from(
        document.querySelectorAll<HTMLInputElement>(
          'input.cds--date-picker__input',
        ),
      );

    assert.strictEqual(inputs()[0]?.value, mdyFor(initial));
    assert.strictEqual(inputs()[1]?.value, mdyFor(initialEnd));

    const newStart = new Date(2024, 1, 5);
    const newEnd = new Date(2024, 1, 10);

    value.value = [newStart, newEnd];
    await settled();

    assert.strictEqual(inputs()[0]?.value, mdyFor(newStart));
    assert.strictEqual(
      inputs()[1]?.value,
      mdyFor(newEnd),
      'the end field is re-synced too, not left showing the initial value',
    );
  });

  test('minDate disables earlier days in the calendar', async function (assert) {
    const jan15 = new Date(2024, 0, 15);
    const jan10 = new Date(2024, 0, 10);

    await render(
      <template>
        <DatePicker
          @datePickerType="single"
          @value={{jan15}}
          @minDate={{jan10}}
          as |Input|
        >
          <Input @labelText="Date" />
        </DatePicker>
      </template>,
    );

    await openCalendar();

    assert.dom(flatpickrDay('January 5, 2024')).hasClass('flatpickr-disabled');
    assert
      .dom(flatpickrDay('January 15, 2024'))
      .doesNotHaveClass('flatpickr-disabled');
  });

  test('single: changing minDate after a selection preserves the current value instead of reverting to the initial @value', async function (assert) {
    const jan15 = new Date(2024, 0, 15);
    const minDate = tracked(new Date(2024, 0, 1));

    await render(
      <template>
        <DatePicker
          @datePickerType="single"
          @value={{jan15}}
          @minDate={{minDate.value}}
          as |Input|
        >
          <Input @labelText="Date" />
        </DatePicker>
      </template>,
    );

    await openCalendar();
    await click(flatpickrDay('January 20, 2024')!);

    assert.dom('input.cds--date-picker__input').hasValue('01/20/2024');

    // `minDate` is one of `attachFlatpickr`'s tracked args, so changing it
    // tears down and rebuilds the flatpickr instance - the rebuild must
    // reseed from the user's current selection, not the original `@value`
    // the picker was constructed with.
    minDate.value = new Date(2024, 0, 2);
    await settled();

    assert.dom('input.cds--date-picker__input').hasValue('01/20/2024');
  });

  test('single: an @value before minDate shows once a new minDate allows it', async function (assert) {
    const jan5 = new Date(2024, 0, 5);
    const minDate = tracked(new Date(2024, 0, 10));

    await render(
      <template>
        <DatePicker
          @datePickerType="single"
          @value={{jan5}}
          @minDate={{minDate.value}}
          as |Input|
        >
          <Input @labelText="Date" />
        </DatePicker>
      </template>,
    );
    minDate.value = new Date(2024, 0, 1);
    await settled();

    assert.dom('input.cds--date-picker__input').hasValue('01/05/2024');
  });

  test('range: a rebuild keeps its two dates', async function (assert) {
    const value = [new Date(2024, 0, 10), new Date(2024, 0, 12)];
    const minDate = tracked(new Date(2024, 0, 1));

    await render(
      <template>
        <DatePicker
          @datePickerType="range"
          @value={{value}}
          @minDate={{minDate.value}}
          as |Input|
        >
          <Input @labelText="Start" />
          <Input @labelText="End" />
        </DatePicker>
      </template>,
    );
    minDate.value = new Date(2024, 0, 2);
    await settled();

    const [start] = findAll('input.cds--date-picker__input');
    const calendar = (
      start as unknown as { _flatpickr: { selectedDates: Date[] } }
    )._flatpickr;

    assert.deepEqual(calendar.selectedDates, value);
    assert.deepEqual(
      findAll('input.cds--date-picker__input').map(
        (input) => (input as HTMLInputElement).value,
      ),
      ['01/10/2024', '01/12/2024'],
    );
  });

  test('@allowInput={{false}} does not make the input read-only, as in Carbon React', async function (assert) {
    await render(
      <template>
        <DatePicker @datePickerType="single" @allowInput={{false}} as |Input|>
          <Input @labelText="Date" />
        </DatePicker>
      </template>,
    );

    assert
      .dom('input.cds--date-picker__input')
      .doesNotHaveAttribute('readonly');
  });

  test('readOnly is passed down to the yielded DatePickerInput', async function (assert) {
    await render(
      <template>
        <DatePicker @datePickerType="single" @readOnly={{true}} as |Input|>
          <Input @labelText="Date" />
        </DatePicker>
      </template>,
    );

    assert.dom('input.cds--date-picker__input').hasAttribute('readonly');
    assert.dom('.cds--label').hasClass('cds--label--readonly');
  });

  test('a disabled input is not read-only, as in Carbon React', async function (assert) {
    await render(
      <template>
        <DatePicker @datePickerType="single" @readOnly={{true}} as |Input|>
          <Input @labelText="Date" @disabled={{true}} />
        </DatePicker>
      </template>,
    );

    assert
      .dom('input.cds--date-picker__input')
      .isDisabled()
      .doesNotHaveAttribute('readonly');
    assert
      .dom('.cds--label')
      .hasClass('cds--label--disabled')
      .doesNotHaveClass('cds--label--readonly');
  });

  test('a read-only range keeps both inputs read-only once flatpickr starts', async function (assert) {
    await render(
      <template>
        <DatePicker @datePickerType="range" @readOnly={{true}} as |Input|>
          <Input @labelText="Start" />
          <Input @labelText="End" @disabled={{true}} />
        </DatePicker>
      </template>,
    );

    const [start, end] = findAll('input.cds--date-picker__input');

    assert.dom(start).hasAttribute('readonly');
    assert.dom(end).isDisabled().doesNotHaveAttribute('readonly');
  });

  test('a read-only input stays read-only when flatpickr rebuilds', async function (assert) {
    const minDate = tracked(new Date(2024, 0, 1));

    await render(
      <template>
        <DatePicker
          @datePickerType="single"
          @readOnly={{true}}
          @minDate={{minDate.value}}
          as |Input|
        >
          <Input @labelText="Date" />
        </DatePicker>
      </template>,
    );

    minDate.value = new Date(2024, 0, 2);
    await settled();

    assert.dom('input.cds--date-picker__input').hasAttribute('readonly');
  });

  test('destroys the flatpickr instance on teardown', async function (assert) {
    const show = tracked(true);

    await render(
      <template>
        {{#if show.value}}
          <DatePicker @datePickerType="single" as |Input|>
            <Input @labelText="Date" />
          </DatePicker>
        {{/if}}
      </template>,
    );

    assert.ok(flatpickrCalendar(), 'the calendar is created on render');

    show.value = false;
    await settled();

    assert.notOk(flatpickrCalendar(), 'the calendar is removed on teardown');
  });

  test('DatePickerInput: shows the invalid state and message', async function (assert) {
    await render(
      <template>
        <DatePicker @datePickerType="single" as |Input|>
          <Input
            @labelText="Date"
            @invalid={{true}}
            @invalidText="Enter a valid date"
          />
        </DatePicker>
      </template>,
    );
    assert
      .dom('input.cds--date-picker__input')
      .hasClass('cds--date-picker__input--invalid');
    assert.dom('.cds--date-picker__icon--invalid').exists();
    assert.dom('.cds--form-requirement').hasText('Enter a valid date');
  });

  test('DatePickerInput: shows the warn state and message when not invalid', async function (assert) {
    await render(
      <template>
        <DatePicker @datePickerType="single" as |Input|>
          <Input
            @labelText="Date"
            @warn={{true}}
            @warnText="Double check this date"
          />
        </DatePicker>
      </template>,
    );

    assert
      .dom('input.cds--date-picker__input')
      .hasClass('cds--date-picker__input--warn');
    assert.dom('.cds--form-requirement').hasText('Double check this date');
  });

  test("@invalid reaches both range inputs and wins over the input's own", async function (assert) {
    await render(
      <template>
        <DatePicker @datePickerType="range" @invalid={{true}} as |Input|>
          <Input @labelText="Start" @invalidText="Bad start" />
          <Input @labelText="End" @invalid={{false}} @invalidText="Bad end" />
        </DatePicker>
      </template>,
    );

    assert
      .dom('input.cds--date-picker__input.cds--date-picker__input--invalid')
      .exists({ count: 2 });
    assert.dom('.cds--form-requirement').exists({ count: 2 });
  });

  test('@warn reaches both range inputs, and @invalid cancels it', async function (assert) {
    const invalid = tracked(false);

    await render(
      <template>
        <DatePicker
          @datePickerType="range"
          @warn={{true}}
          @invalid={{invalid.value}}
          as |Input|
        >
          <Input @labelText="Start" @warnText="Check start" />
          <Input @labelText="End" @warnText="Check end" />
        </DatePicker>
      </template>,
    );

    assert
      .dom('input.cds--date-picker__input--warn')
      .exists({ count: 2 }, 'warn reaches both inputs');

    invalid.value = true;
    await settled();

    assert
      .dom('input.cds--date-picker__input--invalid')
      .exists({ count: 2 }, 'invalid reaches both inputs');
    assert
      .dom('input.cds--date-picker__input--warn')
      .doesNotExist('invalid cancels warn');
  });

  test("a picker's @invalid={{false}} wins over an input's own, as in Carbon React", async function (assert) {
    await render(
      <template>
        <DatePicker @datePickerType="single" @invalid={{false}} as |Input|>
          <Input @labelText="Date" @invalid={{true}} @invalidText="Bad date" />
        </DatePicker>
      </template>,
    );

    assert
      .dom('input.cds--date-picker__input')
      .doesNotHaveClass('cds--date-picker__input--invalid');
    assert.dom('.cds--form-requirement').doesNotExist();
  });

  test("a picker's @invalid and @warn skip a read-only picker and a disabled input", async function (assert) {
    await render(
      <template>
        <DatePicker
          @datePickerType="single"
          @readOnly={{true}}
          @invalid={{true}}
          as |Input|
        >
          <Input @labelText="Read-only" @invalidText="Bad date" />
        </DatePicker>
        <DatePicker @datePickerType="single" @warn={{true}} as |Input|>
          <Input @labelText="Disabled" @disabled={{true}} @warnText="Check" />
        </DatePicker>
      </template>,
    );

    assert.dom('.cds--date-picker__input--invalid').doesNotExist();
    assert.dom('.cds--date-picker__input--warn').doesNotExist();
    assert.dom('.cds--form-requirement').doesNotExist();
  });

  test('DatePickerInput: shows the plain calendar icon instead of invalid/warn when disabled', async function (assert) {
    await render(
      <template>
        <DatePicker @datePickerType="single" as |Input|>
          <Input
            @labelText="Date"
            @disabled={{true}}
            @invalid={{true}}
            @invalidText="Enter a valid date"
          />
        </DatePicker>
      </template>,
    );

    assert.dom('.cds--date-picker__icon--invalid').doesNotExist();
    assert.dom('.cds--date-picker__icon').exists();
  });

  test('DatePickerInput: shows the plain calendar icon instead of invalid/warn when readOnly', async function (assert) {
    await render(
      <template>
        <DatePicker @datePickerType="single" as |Input|>
          <Input
            @labelText="Date"
            @readOnly={{true}}
            @warn={{true}}
            @warnText="Double check this date"
          />
        </DatePicker>
      </template>,
    );

    assert.dom('.cds--date-picker__icon--warn').doesNotExist();
    assert.dom('.cds--date-picker__icon').exists();
  });

  test('DatePickerInput: shows the helper text when not invalid or warn', async function (assert) {
    await render(
      <template>
        <DatePicker @datePickerType="single" as |Input|>
          <Input @labelText="Date" @helperText="Format: mm/dd/yyyy" />
        </DatePicker>
      </template>,
    );

    assert.dom('.cds--form__helper-text').hasText('Format: mm/dd/yyyy');
  });

  test('DatePickerInput: renders an AI label in its decorator block', async function (assert) {
    await render(
      <template>
        <DatePicker @datePickerType="single" as |Input|>
          <Input @labelText="Date">
            <:decorator as |AILabel|><AILabel /></:decorator>
          </Input>
        </DatePicker>
      </template>,
    );

    assert
      .dom(
        '.cds--date-picker-input__wrapper--decorator .cds--date-picker-input-inner-wrapper--decorator .cds--ai-label__button--mini',
      )
      .exists('the yielded AI label is mini, as in Carbon React');
  });

  test('class, attributes and {{on "click"}} go on the <input>', async function (assert) {
    let clicks = 0;
    const onClick = () => clicks++;

    await render(
      <template>
        <DatePicker @datePickerType="simple" as |Input|><Input
            @labelText="Date"
            class="my-input"
            data-test-date
            {{on "click" onClick}}
          /></DatePicker>
      </template>,
    );

    assert
      .dom('input.cds--date-picker__input')
      .hasClass('my-input')
      .hasAttribute('data-test-date');
    await click('input.cds--date-picker__input');
    assert.strictEqual(clicks, 1);
  });

  test('range: a start picked after @value is cleared gets no end from before', async function (assert) {
    const today = new Date();
    const inMonth = (day: number) =>
      new Date(today.getFullYear(), today.getMonth(), day);
    const value = tracked<Date[]>([inMonth(10), inMonth(20)]);
    const changes: string[][] = [];
    const change = (dates: Date[]) => void changes.push(dates.map(mdyFor));

    await render(
      <template>
        <DatePicker
          @datePickerType="range"
          @value={{value.value}}
          @onChange={{change}}
          as |Input|
        >
          <Input @labelText="Start date" />
          <Input @labelText="End date" />
        </DatePicker>
      </template>,
    );

    value.value = [];
    await settled();
    assert.deepEqual(
      inputs().map((input) => input.value),
      ['', ''],
    );

    await focusInput(inputs()[0]!);
    await click(flatpickrDay(ariaLabelFor(inMonth(5)))!);
    assert.deepEqual(
      inputs().map((input) => input.value),
      [mdyFor(inMonth(5)), ''],
    );
    assert.deepEqual(changes, [[mdyFor(inMonth(5))]]);
  });

  test('range: picking or typing one date of two leaves the other', async function (assert) {
    const change = () => {};

    await render(
      <template>
        <DatePicker
          @datePickerType="range"
          @value={{RANGE}}
          @onChange={{change}}
          as |Input|
        >
          <Input @labelText="Start date" />
          <Input @labelText="End date" />
        </DatePicker>
      </template>,
    );

    const [start, end] = inputs();
    const values = () => inputs().map((input) => input.value);

    await focusInput(end!);
    await click(flatpickrDay('January 25, 2024')!);
    assert.deepEqual(values(), ['01/10/2024', '01/25/2024'], 'the end');

    await focusInput(start!);
    await click(flatpickrDay('January 12, 2024')!);
    assert.deepEqual(values(), ['01/12/2024', '01/25/2024'], 'the start');

    await focusInput(start!);
    await fillIn(start!, '01/05/2024');
    await focus(end!);
    assert.deepEqual(values(), ['01/05/2024', '01/25/2024'], 'a typed start');

    await focusInput(start!);
    await fillIn(start!, '02/05/2024');
    await focus(end!);
    assert.deepEqual(
      values(),
      ['02/05/2024', '02/05/2024'],
      'a typed start after the end takes it along',
    );
  });

  for (const [how, commit] of [
    ['leaving it', () => focus('#outside')],
    [
      'Enter',
      () => triggerKeyEvent(document.activeElement!, 'keydown', 'Enter'),
    ],
  ] as const) {
    test(`range: clearing the end with ${how} leaves the start, and clearing the start leaves nothing`, async function (assert) {
      const changes: string[][] = [];
      const change = (dates: Date[]) => void changes.push(dates.map(mdyFor));

      await render(
        <template>
          <DatePicker
            @datePickerType="range"
            @value={{RANGE}}
            @onChange={{change}}
            as |Input|
          >
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </DatePicker>
          <button id="outside" type="button">Outside</button>
        </template>,
      );

      const [start, end] = inputs();

      await focusInput(end!);
      await fillIn(end!, '');
      await commit();
      await focusInput(end!);
      await fillIn(end!, '01/22/2024');
      await commit();
      await focusInput(start!);
      await fillIn(start!, '');
      await commit();

      assert.deepEqual(changes, [
        ['01/10/2024'],
        ['01/10/2024', '01/22/2024'],
        [],
      ]);
      assert.deepEqual(
        inputs().map((input) => input.value),
        ['', ''],
      );
    });
  }

  // Such as the longest stay from the start picked.
  test('a changed @minDate or @maxDate applies to the open calendar', async function (assert) {
    const today = new Date();
    const inMonth = (day: number) =>
      new Date(today.getFullYear(), today.getMonth(), day);
    const limits = trackedObject<{ min?: Date; max?: Date }>({});

    const change = (dates: Date[]) => {
      if (dates.length === 1) {
        limits.min = dates[0];
        limits.max = inMonth(12);
      }
    };

    await render(
      <template>
        <DatePicker
          @datePickerType="range"
          @minDate={{limits.min}}
          @maxDate={{limits.max}}
          @onChange={{change}}
          as |Input|
        >
          <Input @labelText="Start date" />
          <Input @labelText="End date" />
        </DatePicker>
      </template>,
    );

    await focusInput(inputs()[0]!);
    const calendar = flatpickrCalendar()!;

    await pressDay(ariaLabelFor(inMonth(5)));
    await settled();

    assert.strictEqual(flatpickrCalendar(), calendar, 'the same calendar');
    assert.true(isOpen());
    assert
      .dom(flatpickrDay(ariaLabelFor(inMonth(4))))
      .hasClass('flatpickr-disabled');
    assert
      .dom(flatpickrDay(ariaLabelFor(inMonth(13))))
      .hasClass('flatpickr-disabled');
    assert.true(calendar.contains(document.activeElement), 'focus stays in it');

    await pressDay(ariaLabelFor(inMonth(9)));
    assert.deepEqual(
      inputs().map((input) => input.value),
      [mdyFor(inMonth(5)), mdyFor(inMonth(9))],
    );
  });

  // As Carbon React's "invalid date month/day is correctly parsed when using
  // the default format".
  test('a typed month or day out of range is the first, and a date without a year is none', async function (assert) {
    await render(
      <template>
        <DatePicker @datePickerType="single" as |Input|>
          <Input @labelText="Date" />
        </DatePicker>
      </template>,
    );

    const [input] = inputs();

    await focusInput(input!);

    for (const [typed, expected] of [
      ['99/20/1989', '01/20/1989'],
      ['01/99/1989', '01/01/1989'],
      ['02/29/2023', '02/01/2023'],
      ['2/29/2024', '02/29/2024'],
      ['5/20', ''],
      ['5/20/26', ''],
    ] as const) {
      await fillIn(input!, typed);
      await triggerKeyEvent(input!, 'keydown', 'Enter');
      assert.dom(input).hasValue(expected, typed);
    }
  });

  test('@value can be a timestamp', async function (assert) {
    await render(
      <template>
        <DatePicker
          @datePickerType="single"
          @value="2024-01-15T12:00:00.000Z"
          as |Input|
        >
          <Input @labelText="Date" />
        </DatePicker>
      </template>,
    );

    assert.dom(inputs()[0]).hasValue('01/15/2024');
  });

  module('keyboard', function () {
    // flatpickr reads keyCode.
    const keyCodes: Record<string, number> = {
      Backspace: 8,
      Tab: 9,
      Enter: 13,
      Escape: 27,
      ArrowDown: 40,
      Delete: 46,
    };

    // Dispatches a cancelable key event, as a key press would, and says
    // whether the picker stopped the browser's default action.
    async function press(
      target: Element,
      key: string,
      { shiftKey = false, type = 'keydown' } = {},
    ) {
      const event = new KeyboardEvent(type, {
        key,
        keyCode: keyCodes[key],
        shiftKey,
        bubbles: true,
        cancelable: true,
      });

      target.dispatchEvent(event);
      await settled();

      return event.defaultPrevented;
    }

    async function blur(input: HTMLInputElement) {
      input.dispatchEvent(new FocusEvent('blur'));
      await settled();
    }

    test('single: Tab moves into the calendar, and Tab there leaves it from the input and closes it', async function (assert) {
      const jan15 = new Date(2024, 0, 15);
      let closes = 0;
      const handleClose = () => void closes++;

      await render(
        <template>
          <DatePicker
            @datePickerType="single"
            @value={{jan15}}
            @onClose={{handleClose}}
            as |Input|
          >
            <Input @labelText="Date" />
          </DatePicker>
        </template>,
      );
      const [input] = inputs();

      await focusInput(input!);
      assert.true(isOpen());

      assert.true(await press(input!, 'Tab'), 'the browser does not move on');
      assert.strictEqual(
        document.activeElement,
        flatpickrDay('January 15, 2024'),
      );

      assert.false(
        await press(document.activeElement!, 'Tab'),
        'the browser moves on from the input',
      );
      assert.strictEqual(document.activeElement, input);
      assert.false(isOpen());
      assert.strictEqual(closes, 1);
    });

    test("single: Tab focuses today's date without a selected one, and Shift+Tab returns to the input", async function (assert) {
      await render(
        <template>
          <DatePicker @datePickerType="single" as |Input|>
            <Input @labelText="Date" />
          </DatePicker>
        </template>,
      );
      const [input] = inputs();

      await focusInput(input!);

      await press(input!, 'Tab');
      assert.dom(document.activeElement).hasClass('today');

      assert.true(
        await press(document.activeElement!, 'Tab', { shiftKey: true }),
      );
      assert.strictEqual(document.activeElement, input);
      assert.true(isOpen());
    });

    test('range: Tab from the start date goes to the end date while only the start is set', async function (assert) {
      const value = [new Date(2024, 0, 10)];

      await render(
        <template>
          <DatePicker @datePickerType="range" @value={{value}} as |Input|>
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </DatePicker>
        </template>,
      );
      const [start, end] = inputs();

      await focusInput(start!);

      assert.true(await press(start!, 'Tab'));
      assert.strictEqual(document.activeElement, end);
    });

    test('range: Tab from the start date goes to the calendar when the end date is disabled', async function (assert) {
      const value = [new Date(2024, 0, 10)];

      await render(
        <template>
          <DatePicker @datePickerType="range" @value={{value}} as |Input|>
            <Input @labelText="Start date" />
            <Input @labelText="End date" @disabled={{true}} />
          </DatePicker>
        </template>,
      );
      const [start] = inputs();

      await focusInput(start!);

      assert.true(await press(start!, 'Tab'));
      assert.strictEqual(
        document.activeElement,
        flatpickrDay('January 10, 2024'),
      );
    });

    test('range: Tab from the end date leaves the picker when the start date is disabled', async function (assert) {
      await render(
        <template>
          <DatePicker @datePickerType="range" as |Input|>
            <Input @labelText="Start date" @disabled={{true}} />
            <Input @labelText="End date" />
          </DatePicker>
        </template>,
      );
      const [, end] = inputs();

      await focus(end!);
      assert.false(isOpen(), 'flatpickr opens no calendar');

      assert.false(await press(end!, 'Tab'), 'the browser moves on');
      assert.false(isOpen());
    });

    test('range: Tab in the calendar goes to the end date, and closes it only when coming from there', async function (assert) {
      const value = [new Date(2024, 0, 10), new Date(2024, 0, 20)];

      await render(
        <template>
          <DatePicker @datePickerType="range" @value={{value}} as |Input|>
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </DatePicker>
        </template>,
      );
      const [start, end] = inputs();

      await focusInput(start!);
      await press(start!, 'Tab');
      assert.dom(document.activeElement).hasClass('flatpickr-day');
      assert.true(await press(document.activeElement!, 'Tab'));
      assert.strictEqual(document.activeElement, end);
      assert.true(isOpen());

      await press(end!, 'Tab');
      assert.dom(document.activeElement).hasClass('flatpickr-day');
      assert.true(
        await press(document.activeElement!, 'Tab', { shiftKey: true }),
      );
      assert.strictEqual(
        document.activeElement,
        end,
        'Shift+Tab goes back to the end date',
      );

      await press(end!, 'Tab');
      assert.false(await press(document.activeElement!, 'Tab'));
      assert.strictEqual(document.activeElement, end);
      assert.false(isOpen());
    });

    test('Shift+Tab from the start date closes the calendar', async function (assert) {
      let closes = 0;
      const handleClose = () => void closes++;

      await render(
        <template>
          <DatePicker
            @datePickerType="single"
            @onClose={{handleClose}}
            as |Input|
          >
            <Input @labelText="Date" />
          </DatePicker>
        </template>,
      );
      const [input] = inputs();

      await focusInput(input!);

      assert.false(await press(input!, 'Tab', { shiftKey: true }));
      assert.false(isOpen());
      assert.strictEqual(closes, 1);
    });

    test('Escape closes the calendar from the input, and ArrowDown opens it', async function (assert) {
      await render(
        <template>
          <DatePicker @datePickerType="single" as |Input|>
            <Input @labelText="Date" />
          </DatePicker>
        </template>,
      );
      const [input] = inputs();

      await focusInput(input!);

      await press(input!, 'Escape');
      assert.false(isOpen());
      assert.true(await press(input!, 'ArrowDown'));
      assert.true(isOpen());
    });

    test('Tab after Escape opens the calendar, so a click outside closes it', async function (assert) {
      await render(
        <template>
          <div id="outside"></div>
          <DatePicker @datePickerType="single" as |Input|>
            <Input @labelText="Date" />
          </DatePicker>
        </template>,
      );
      const [input] = inputs();

      await focusInput(input!);
      await press(input!, 'Escape');

      await press(input!, 'Tab');
      assert.true(isOpen());

      await click('#outside');
      assert.false(isOpen());
    });

    test('Escape closes only the calendar in a Modal', async function (assert) {
      let requests = 0;
      const handleRequestClose = () => void requests++;

      await render(
        <template>
          <Modal @open={{true}} @onRequestClose={{handleRequestClose}}>
            <DatePicker @datePickerType="single" as |Input|>
              <Input @labelText="Date" />
            </DatePicker>
          </Modal>
        </template>,
      );
      const dialog = document.querySelector('dialog.cds--modal')!;
      let reached = 0;
      let cancels = 0;

      dialog.addEventListener('keydown', (event) => {
        if ((event as KeyboardEvent).key === 'Escape') {
          reached++;
        }
      });

      const [input] = inputs();

      await focusInput(input!);

      await press(input!, 'Tab');
      cancels += await pressEscape(document.activeElement!);
      assert.false(isOpen(), 'from a day');
      assert.strictEqual(requests, 0, 'the Modal stays open');

      await press(input!, 'ArrowDown');
      cancels += await pressEscape(input!);
      assert.false(isOpen(), 'from the input');
      assert.strictEqual(requests, 0, 'the Modal stays open');
      assert.strictEqual(reached, 0, 'the Modal never sees those');
      assert.strictEqual(cancels, 0, 'nor gets a cancel for them');

      await pressEscape(input!);
      assert.strictEqual(requests, 1, 'the Modal closes once the calendar has');
    });

    test('range: Escape in the end date closes the calendar', async function (assert) {
      await render(
        <template>
          <DatePicker @datePickerType="range" as |Input|>
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </DatePicker>
        </template>,
      );
      const [, end] = inputs();

      await focusInput(end!);
      assert.true(isOpen());

      assert.true(await press(end!, 'Escape'));
      assert.false(isOpen());
    });

    test('range: Enter sets the typed dates, and closes the calendar from the end date', async function (assert) {
      let received: Date[] = [];
      const handleChange = (dates: Date[]) => void (received = dates);

      await render(
        <template>
          <DatePicker
            @datePickerType="range"
            @onChange={{handleChange}}
            as |Input|
          >
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </DatePicker>
        </template>,
      );
      const [start, end] = inputs();

      await focusInput(end!);
      start!.value = '01/10/2024';
      end!.value = '01/20/2024';

      await press(end!, 'Enter');
      assert.deepEqual(received.map(mdyFor), ['01/10/2024', '01/20/2024']);
      await waitForAnimationFrame();
      await waitUntil(() => !isOpen());
      assert.false(isOpen());
    });

    test('range: with @closeOnSelect={{false}}, Enter in the end date leaves the calendar open', async function (assert) {
      await render(
        <template>
          <DatePicker
            @datePickerType="range"
            @closeOnSelect={{false}}
            as |Input|
          >
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </DatePicker>
        </template>,
      );
      const [start, end] = inputs();

      await focusInput(end!);
      start!.value = '01/10/2024';
      end!.value = '01/20/2024';

      await press(end!, 'Enter');
      await waitForAnimationFrame();
      await waitForAnimationFrame();
      assert.true(isOpen());
    });

    test('single: Enter sets the typed date, and the input keeps focus', async function (assert) {
      let received: Date[] = [];
      const handleChange = (dates: Date[]) => void (received = dates);

      await render(
        <template>
          <DatePicker
            @datePickerType="single"
            @onChange={{handleChange}}
            as |Input|
          >
            <Input @labelText="Date" />
          </DatePicker>
        </template>,
      );
      const [input] = inputs();

      await focusInput(input!);
      input!.value = '02/03/2024';

      await press(input!, 'Enter');
      assert.deepEqual(received.map(mdyFor), ['02/03/2024']);
      assert.strictEqual(document.activeElement, input);
      assert.true(isOpen(), 'the keypress that follows closes it');
    });

    test('single: a fully typed date is set as it is typed, and Enter closes the calendar', async function (assert) {
      let received: Date[] = [];
      const handleChange = (dates: Date[]) => void (received = dates);

      await render(
        <template>
          <DatePicker
            @datePickerType="single"
            @onChange={{handleChange}}
            as |Input|
          >
            <Input @labelText="Date" />
          </DatePicker>
        </template>,
      );
      const [input] = inputs();

      await focusInput(input!);

      await fillIn(input!, '02/03/20');
      assert.deepEqual(received, [], 'a partly typed date is not set');
      await fillIn(input!, '02/03/2024');
      assert.deepEqual(received.map(mdyFor), ['02/03/2024']);
      assert.true(isOpen());

      await press(input!, 'Enter', { type: 'keypress' });
      assert.false(isOpen());
    });

    test('single: with @closeOnSelect={{false}}, Enter leaves the calendar open', async function (assert) {
      await render(
        <template>
          <DatePicker
            @datePickerType="single"
            @closeOnSelect={{false}}
            as |Input|
          >
            <Input @labelText="Date" />
          </DatePicker>
        </template>,
      );
      const [input] = inputs();

      await focusInput(input!);

      await press(input!, 'Enter', { type: 'keypress' });
      assert.true(isOpen());
    });

    test('range: a date typed in the end date is set when it loses focus', async function (assert) {
      let received: Date[] = [];
      const handleChange = (dates: Date[]) => void (received = dates);
      const value = [new Date(2024, 0, 10), new Date(2024, 0, 20)];

      await render(
        <template>
          <DatePicker
            @datePickerType="range"
            @value={{value}}
            @onChange={{handleChange}}
            as |Input|
          >
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </DatePicker>
        </template>,
      );
      const [, end] = inputs();

      end!.value = '01/25/2024';
      await blur(end!);

      assert.deepEqual(received.map(mdyFor), ['01/10/2024', '01/25/2024']);
    });

    test('range: a date typed in the end date is set when it loses focus after only the start date is', async function (assert) {
      let received: Date[] = [];
      const handleChange = (dates: Date[]) => void (received = dates);
      const value = [new Date(2024, 0, 10)];

      await render(
        <template>
          <DatePicker
            @datePickerType="range"
            @value={{value}}
            @onChange={{handleChange}}
            as |Input|
          >
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </DatePicker>
        </template>,
      );
      const [, end] = inputs();

      end!.value = 'soon';
      await blur(end!);
      assert.deepEqual(received, [], 'not a date');

      end!.value = '01/25/2024';
      await blur(end!);
      assert.deepEqual(received.map(mdyFor), ['01/10/2024', '01/25/2024']);
    });

    test('without @allowInput, Backspace and Delete do not clear the date, and Escape closes the calendar', async function (assert) {
      const jan15 = new Date(2024, 0, 15);

      await render(
        <template>
          <DatePicker
            @datePickerType="single"
            @value={{jan15}}
            @allowInput={{false}}
            as |Input|
          >
            <Input @labelText="Date" />
          </DatePicker>
        </template>,
      );
      const [input] = inputs();

      await focusInput(input!);

      assert.true(await press(input!, 'Backspace'));
      assert.true(await press(input!, 'Delete'));
      assert.dom(input).hasValue('01/15/2024');
      assert.true(isOpen());

      await press(input!, 'Escape');
      assert.false(isOpen());
      assert.false(
        await press(input!, 'Tab', { shiftKey: true }),
        'Tab is left to the browser',
      );
    });

    test('read-only: Tab does nothing special, and ArrowDown does not open the calendar', async function (assert) {
      const jan15 = new Date(2024, 0, 15);
      let opens = 0;
      const handleOpen = () => void opens++;

      await render(
        <template>
          <DatePicker
            @datePickerType="single"
            @value={{jan15}}
            @readOnly={{true}}
            @onOpen={{handleOpen}}
            as |Input|
          >
            <Input @labelText="Date" />
          </DatePicker>
        </template>,
      );
      const [input] = inputs();

      await focus(input!);

      assert.false(await press(input!, 'Tab'));
      assert.strictEqual(document.activeElement, input);
      await press(input!, 'ArrowDown');
      assert.false(isOpen());
      assert.strictEqual(opens, 0);
    });

    test('the keyboard follows @readOnly as it changes', async function (assert) {
      const readOnly = tracked(false);

      await render(
        <template>
          <DatePicker
            @datePickerType="single"
            @readOnly={{readOnly.value}}
            as |Input|
          >
            <Input @labelText="Date" />
          </DatePicker>
        </template>,
      );
      readOnly.value = true;
      await settled();
      const [input] = inputs();

      await focus(input!);

      assert.false(await press(input!, 'Tab'));
      assert.strictEqual(document.activeElement, input);
    });

    test('the calendar has an application role, as in Carbon React', async function (assert) {
      await render(
        <template>
          <DatePicker @datePickerType="single" as |Input|>
            <Input @labelText="Date" />
          </DatePicker>
        </template>,
      );

      assert
        .dom(flatpickrCalendar())
        .hasAttribute('role', 'application')
        .hasAria('label', 'calendar-container');
    });
  });

  module('closing', function () {
    // A real press: the browser takes focus from the input after the
    // mousedown.
    async function pressOutside() {
      await triggerEvent('#outside', 'pointerdown');
      await triggerEvent('#outside', 'mousedown');
      (document.activeElement as HTMLElement).blur();
      await settled();
      await triggerEvent('#outside', 'mouseup');
      await triggerEvent('#outside', 'click', { detail: 1 });
    }

    for (const [how, leave] of [
      ['a click outside', pressOutside],
      ['focus going elsewhere', () => focus('#outside')],
    ] as const) {
      test(`range: ${how} keeps the dates of @value, and changes nothing`, async function (assert) {
        const value = tracked(['01/10/2024', '01/20/2024']);
        const change = () => assert.step('change');

        await render(
          <template>
            <DatePicker
              @datePickerType="range"
              @value={{value.value}}
              @onChange={{change}}
              as |Input|
            >
              <Input @labelText="Start date" />
              <Input @labelText="End date" />
            </DatePicker>
            <button id="outside" type="button">Outside</button>
          </template>,
        );

        for (const dates of [value.value, ['03/04/2024', '03/08/2024']]) {
          value.value = dates;
          await settled();

          for (const input of inputs()) {
            await focusInput(input);
            await leave();
            assert.false(isOpen());
            assert.deepEqual(
              inputs().map((each) => each.value),
              dates,
            );
          }
        }

        assert.verifySteps([]);
      });

      test(`single: ${how} reports a date typed or cleared`, async function (assert) {
        const changes: string[][] = [];
        const change = (dates: Date[]) => void changes.push(dates.map(mdyFor));

        await render(
          <template>
            <DatePicker
              @datePickerType="single"
              @onChange={{change}}
              as |Input|
            >
              <Input @labelText="Date" />
            </DatePicker>
            <button id="outside" type="button">Outside</button>
          </template>,
        );

        const [input] = inputs();

        await focusInput(input!);
        await fillIn(input!, '5/1/2026');
        await leave();
        assert.dom(input).hasValue('05/01/2026');

        await focusInput(input!);
        await fillIn(input!, '');
        await leave();
        assert.dom(input).hasNoValue();
        assert.deepEqual(changes, [['05/01/2026'], []]);
      });
    }

    test("a caller's blur listener on an input still runs", async function (assert) {
      const blurred = () => assert.step('blur');

      await render(
        <template>
          <DatePicker @datePickerType="single" as |Input|>
            <Input @labelText="Date" {{on "blur" blurred}} />
          </DatePicker>
          <button id="outside" type="button">Outside</button>
        </template>,
      );

      await focusInput(inputs()[0]!);
      await focus('#outside');
      assert.verifySteps(['blur']);
    });

    test('a click outside closes the calendar, even one stopped on its way or with no press', async function (assert) {
      await render(
        <template>
          <div id="stops"></div>
          <div id="plain"></div>
          <DatePicker @datePickerType="single" as |Input|>
            <Input @labelText="Date" />
          </DatePicker>
        </template>,
      );
      const stop = (event: Event) => event.stopPropagation();
      const stops = document.querySelector('#stops')!;

      stops.addEventListener('mousedown', stop);
      stops.addEventListener('click', stop);
      const [input] = inputs();

      await focusInput(input!);
      await click(stops);
      assert.false(isOpen(), 'its mousedown stopped');

      await focusInput(input!);
      await triggerEvent('#plain', 'click');
      assert.false(isOpen(), 'no press, as from the keyboard');
    });

    test('a press that starts in the picker leaves it open, as does a click in a calendar appended elsewhere', async function (assert) {
      const elsewhere = document.createElement('div');

      document.body.append(elsewhere);

      try {
        await render(
          <template>
            <div id="outside"></div>
            <DatePicker
              @datePickerType="single"
              @appendTo={{elsewhere}}
              as |Input|
            >
              <Input @labelText="Date" />
            </DatePicker>
          </template>,
        );
        const [input] = inputs();

        await focusInput(input!);

        // A drag fires its click on the common ancestor.
        const outside = document.querySelector('#outside')!;

        await triggerEvent(input!, 'pointerdown');
        await triggerEvent(input!, 'mousedown');
        await triggerEvent(outside, 'mouseup');
        await triggerEvent(outside.parentElement!, 'click', { detail: 1 });
        assert.true(isOpen(), 'a press that ends outside');

        await click(
          flatpickrCalendar()!.querySelector<HTMLElement>(
            '.flatpickr-next-month',
          )!,
        );
        assert.true(isOpen(), 'a click in the calendar');
      } finally {
        elsewhere.remove();
      }
    });

    test('range: a click outside keeps the typed dates', async function (assert) {
      let received: Date[] = [];
      const handleChange = (dates: Date[]) => void (received = dates);

      await render(
        <template>
          <button id="outside" type="button">Outside</button>
          <DatePicker
            @datePickerType="range"
            @onChange={{handleChange}}
            as |Input|
          >
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </DatePicker>
        </template>,
      );
      const [start, end] = inputs();

      await focusInput(start!);
      await fillIn(start!, '01/10/2024');
      await focusInput(end!);
      await fillIn(end!, '01/20/2024');

      await click('#outside');
      await waitForAnimationFrame();

      assert.false(isOpen());
      assert.dom('#outside').isFocused();
      assert.deepEqual(
        [start!.value, end!.value],
        ['01/10/2024', '01/20/2024'],
      );
      assert.deepEqual(received.map(mdyFor), ['01/10/2024', '01/20/2024']);
    });

    for (const [how, leave] of [
      ['a press outside', () => click('#outside')],
      [
        'Tab through the calendar',
        async () => {
          const day = document.activeElement!;

          // From a day, Tab goes back to the last input and closes the
          // calendar, and the browser moves on from there.
          await triggerKeyEvent(day, 'keydown', 'Tab');
          await focus('#outside');
        },
      ],
    ] as const) {
      for (const [from, value] of [
        ['an empty range', undefined],
        ['a range with dates', RANGE],
      ] as const) {
        test(`range: ${how} keeps the dates typed with only the keyboard in ${from}`, async function (assert) {
          let received: Date[] = [];
          const handleChange = (dates: Date[]) => void (received = dates);

          await render(
            <template>
              <DatePicker
                @datePickerType="range"
                @value={{value}}
                @onChange={{handleChange}}
                as |Input|
              >
                <Input @labelText="Start date" />
                <Input @labelText="End date" />
              </DatePicker>
              <button type="button" id="outside">Outside</button>
            </template>,
          );
          const [start, end] = inputs();
          const texts = () => inputs().map((input) => input.value);

          await focusInput(start!);
          await fillIn(start!, '01/12/2024');
          await triggerKeyEvent(start!, 'keydown', 'Tab');

          // With both dates set, Tab goes by the calendar.
          if (value) {
            assert.true(
              flatpickrCalendar()!.contains(document.activeElement),
              'in the calendar',
            );
            assert.deepEqual(received.map(mdyFor), ['01/12/2024', RANGE[1]]);
            await triggerKeyEvent(document.activeElement!, 'keydown', 'Tab');
          }

          assert.strictEqual(document.activeElement, end);
          await fillIn(end!, '01/15/2024');
          await triggerKeyEvent(end!, 'keydown', 'Tab');
          await leave();

          assert.deepEqual(received.map(mdyFor), ['01/12/2024', '01/15/2024']);
          assert.deepEqual(texts(), ['01/12/2024', '01/15/2024']);
          assert.false(isOpen());
        });
      }
    }

    test('range: a start and an end typed around the calendar are both set', async function (assert) {
      let received: Date[] = [];
      const handleChange = (dates: Date[]) => void (received = dates);

      await render(
        <template>
          <DatePicker
            @datePickerType="range"
            @value={{RANGE}}
            @onChange={{handleChange}}
            as |Input|
          >
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </DatePicker>
          <button type="button" id="outside">Outside</button>
        </template>,
      );
      const [start, end] = inputs();
      const nextMonth = () =>
        flatpickrCalendar()!.querySelector<HTMLElement>(
          '.flatpickr-next-month',
        )!;

      // A press in the calendar takes focus there without setting the start.
      nextMonth().tabIndex = -1;
      await focusInput(start!);
      await fillIn(start!, '01/12/2024');
      await focus(nextMonth());
      await focus(end!);
      await click('#outside');
      assert.deepEqual(received.map(mdyFor), ['01/12/2024', '01/20/2024']);

      await focusInput(start!);
      await fillIn(start!, '01/13/2024');
      await focus(nextMonth());
      await focus(end!);
      await fillIn(end!, '01/15/2024');
      await click('#outside');
      assert.deepEqual(received.map(mdyFor), ['01/13/2024', '01/15/2024']);
    });

    test('range: focus leaving a typed end date stays where it went', async function (assert) {
      let received: Date[] = [];
      const handleChange = (dates: Date[]) => void (received = dates);
      const value = [new Date(2024, 0, 10), new Date(2024, 0, 20)];

      await render(
        <template>
          <DatePicker
            @datePickerType="range"
            @value={{value}}
            @onChange={{handleChange}}
            as |Input|
          >
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </DatePicker>
        </template>,
      );
      const [start, end] = inputs();

      await focusInput(end!);
      await fillIn(end!, '01/25/2024');

      await focus(start!);
      await waitForAnimationFrame();

      assert.strictEqual(document.activeElement, start);
      assert.deepEqual(received.map(mdyFor), ['01/10/2024', '01/25/2024']);
    });

    test('range: Tab from a typed end date keeps focus in the picker', async function (assert) {
      let received: Date[] = [];
      const handleChange = (dates: Date[]) => void (received = dates);
      const value = [new Date(2024, 0, 10), new Date(2024, 0, 20)];

      await render(
        <template>
          <DatePicker
            @datePickerType="range"
            @value={{value}}
            @onChange={{handleChange}}
            as |Input|
          >
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </DatePicker>
        </template>,
      );
      const [, end] = inputs();

      await focusInput(end!);
      await fillIn(end!, '01/25/2024');

      // Setting the date redraws the day focus went to.
      await triggerKeyEvent(end!, 'keydown', 'Tab');
      await waitForAnimationFrame();

      assert.notStrictEqual(document.activeElement, document.body);
      assert.true(document.activeElement!.isConnected);
      assert.deepEqual(received.map(mdyFor), ['01/10/2024', '01/25/2024']);
    });
  });

  test('a form reset puts its inputs and its calendar back to @value, without calling @onChange', async function (assert) {
    const changes: Date[][] = [];
    const handleChange = (dates: Date[]) => void changes.push(dates);
    const followed = trackedObject({ value: '01/05/2024' as string | Date[] });
    const follow = (dates: Date[]) => (followed.value = dates);

    await render(
      <template>
        <form aria-label="Dates">
          <DatePicker @value="01/05/2024" as |Input|>
            <Input @labelText="Simple" />
          </DatePicker>
          <DatePicker as |Input|>
            <Input @labelText="Its own default" value="01/06/2024" />
          </DatePicker>
          <DatePicker
            @datePickerType="single"
            @value="01/07/2024"
            @onChange={{handleChange}}
            as |Input|
          >
            <Input @labelText="Single" />
          </DatePicker>
          <DatePicker @datePickerType="single" as |Input|>
            <Input @labelText="Empty" />
          </DatePicker>
          <DatePicker
            @datePickerType="single"
            @value={{followed.value}}
            @onChange={{follow}}
            as |Input|
          >
            <Input @labelText="Controlled" />
          </DatePicker>
          <DatePicker
            @datePickerType="range"
            @value={{RANGE}}
            @onChange={{handleChange}}
            as |Input|
          >
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </DatePicker>
          <button type="reset">Reset</button>
        </form>
      </template>,
    );

    const fields = inputs();
    const values = () => fields.map(({ value }) => value);
    const initial = values();

    assert.deepEqual(initial, [
      '01/05/2024',
      '01/06/2024',
      '01/07/2024',
      '',
      '01/05/2024',
      ...RANGE,
    ]);

    // Again once the inputs have the defaults of the first.
    for (const resets of [1, 2]) {
      for (const [index, field] of fields.entries()) {
        await focus(field);
        await fillIn(field, `02/0${index + 1}/2024`);
      }

      await blur(fields.at(-1));
      assert.deepEqual(changes.at(-1)!.map(mdyFor), [
        '02/06/2024',
        '02/07/2024',
      ]);
      changes.length = 0;

      await click('[type="reset"]');
      assert.deepEqual(
        values(),
        initial.with(4, '02/05/2024'),
        `after ${resets}`,
      );
    }

    await focusInput(fields[2]!);
    assert
      .dom('.flatpickr-calendar.open .flatpickr-day.selected')
      .hasAttribute('aria-label', 'Sunday, January 7, 2024');

    await focusInput(fields[6]!);
    assert
      .dom('.flatpickr-calendar.open .flatpickr-day.endRange')
      .hasAttribute('aria-label', 'Saturday, January 20, 2024');

    await blur(fields[6]);
    assert.deepEqual(values(), initial.with(4, '02/05/2024'));
    assert.deepEqual(changes, []);
  });
});
