/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { cached } from '@glimmer/tracking';
import { service } from '@ember/service';
import { modifier } from 'ember-modifier';
import { animationFrame, task } from 'ember-concurrency';
import flatpickr from 'flatpickr';
import l10n from 'flatpickr/dist/l10n/index.js';
import DatePickerInput from './date-picker-input.gts';
import closeOnOutsideClick from '../modifiers/close-on-outside-click.ts';
import { onFormReset } from '../modifiers/form-reset.ts';
import { afterBlur } from '../utils/after-blur.ts';
import { afterRender } from '../utils/after-render.ts';
import { appLocale, textDefaults } from '../utils/translator.ts';
import {
  bindEvents,
  fixEventsPlugin,
  rangePlugin,
  setDates,
} from './-private/date-picker-events.ts';
import {
  monthTextPlugin,
  updateCurrentMonth,
} from './-private/date-picker-month.ts';

import type Owner from '@ember/owner';
import type { WithBoundArgs } from '@glint/template';
import type LayersService from '../services/layers.ts';
import type {
  DateOption,
  Options as FlatpickrOptions,
} from 'flatpickr/dist/types/options';
import type { Instance as FlatpickrInstance } from 'flatpickr/dist/types/instance';
import type {
  CustomLocale,
  key as LocaleKey,
  Locale,
} from 'flatpickr/dist/types/locale';

export type DatePickerType = 'simple' | 'single' | 'range';
export type DatePickerValue = DateOption | DateOption[];
/**
 * A flatpickr locale's code, or a locale object, which extends the one its
 * `locale` names (the app's, else English, by default).
 */
export type DatePickerLocale =
  LocaleKey | (Partial<CustomLocale> & { locale?: LocaleKey });
export type DatePickerChangeHandler = (
  selectedDates: Date[],
  dateStr: string,
  instance: FlatpickrInstance,
) => void;

export interface DatePickerSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * `simple` renders a plain text field with no calendar. `single` and
     * `range` render a calendar dropdown (backed by flatpickr), for one
     * date or two (start/end) respectively.
     * @default 'simple'
     */
    datePickerType?: DatePickerType;
    /**
     * A flatpickr format string controlling how dates are displayed and
     * parsed.
     * @default 'm/d/Y'
     */
    dateFormat?: string;
    /**
     * The date (or, for `range`, the `[start, end]` dates) to seed the
     * field(s) with. Controlled: later changes to `@value` are re-synced
     * onto the field(s) (via the live flatpickr instance for
     * `single`/`range`, or written directly to the input for `simple`) -
     * see `syncValue`. Accepts anything flatpickr's own
     * `defaultDate`/`setDate` accept (a `Date`, a date string, a timestamp,
     * or - for `range` - an array of two).
     */
    value?: DatePickerValue;
    /**
     * The calendar's language: its month and weekday names, and whether
     * the month comes before the year. Defaults to the app's locale
     * (`carbon.i18n`) where flatpickr has it, else `'en'`.
     */
    locale?: DatePickerLocale;
    /**
     * The minimum selectable date.
     */
    minDate?: DateOption;
    /**
     * The maximum selectable date.
     */
    maxDate?: DateOption;
    /**
     * Flatpickr prop passthrough: whether the field(s) can be edited by
     * typing directly, in addition to picking from the calendar. As in
     * Carbon React, `false` doesn't make them read-only: `@readOnly` does.
     * @default true
     */
    allowInput?: boolean;
    /**
     * Whether the calendar dropdown closes as soon as a date is picked.
     * @default true
     */
    closeOnSelect?: boolean;
    /**
     * The element the calendar is appended to. By default it's
     * `document.body`, as in Carbon React, so no `overflow: hidden`
     * ancestor clips it, or the Modal or open popover the picker is in.
     */
    appendTo?: HTMLElement;
    /**
     * Whether the field(s) are read-only. A read-only picker has no
     * calendar and cannot be typed into.
     * @default false
     */
    readOnly?: boolean;
    /**
     * Whether the inputs are invalid. It wins over an input's own `@invalid`.
     */
    invalid?: boolean;
    /**
     * Whether the inputs show a warning. It wins over an input's own
     * `@warn`, and an invalid input doesn't show it.
     */
    warn?: boolean;
    /**
     * Renders the compact/short variant.
     * @default false
     */
    short?: boolean;
    /**
     * `true` to use the light version.
     *
     * @deprecated Use `Layer` to place the picker on a different background
     * instead.
     * @default false
     */
    light?: boolean;
    /**
     * The calendar's next month button's label.
     * @default 'Next month'
     */
    nextMonthAriaLabel?: string;
    /**
     * The calendar's previous month button's label.
     * @default 'Previous month'
     */
    prevMonthAriaLabel?: string;
    /**
     * Called whenever the selection changes.
     */
    onChange?: DatePickerChangeHandler;
    /**
     * Called when the calendar dropdown opens.
     */
    onOpen?: DatePickerChangeHandler;
    /**
     * Called when the calendar dropdown closes.
     */
    onClose?: DatePickerChangeHandler;
    /**
     * Set by FluidDatePicker, as Carbon React's `FormContext`: the calendar
     * gets the fluid style.
     * @internal
     */
    isFluid?: boolean;
  };
  Blocks: {
    /**
     * Yields `DatePickerInput`, pre-bound to this picker's `@datePickerType`,
     * `@readOnly`, `@invalid` and `@warn`. Render one for `simple`/`single`,
     * two (start, then end) for `range`.
     */
    default: [
      DatePickerInput: WithBoundArgs<
        typeof DatePickerInput,
        'datePickerType' | 'readOnly' | 'picker'
      >,
    ];
  };
}

// As Carbon React's: English weekdays read S M T W Th F S, in `default` too,
// which shares them.
const english: CustomLocale = {
  ...l10n.en,
  weekdays: {
    ...l10n.en.weekdays,
    shorthand: l10n.en.weekdays.shorthand.map((day) =>
      day === 'Thu' ? 'Th' : day.charAt(0),
    ) as CustomLocale['weekdays']['shorthand'],
  },
};
const localeFor = (key: LocaleKey) =>
  key === 'en' || key === 'default' ? english : l10n[key];

// flatpickr's codes for languages and regions it names otherwise.
const FLATPICKR_CODES: Record<string, LocaleKey> = {
  el: 'gr',
  kk: 'kz',
  nb: 'no',
  vi: 'vn',
  'de-AT': 'at',
  'uz-Latn': 'uz_latn',
  'zh-Hans': 'zh',
  'zh-Hant': 'zh_tw',
  'zh-HK': 'zh_tw',
  'zh-MO': 'zh_tw',
  'zh-TW': 'zh_tw',
};

/** flatpickr's locale for a valid BCP 47 tag, if it has one. */
function flatpickrLocale(tag: string | undefined) {
  if (!tag) {
    return undefined;
  }

  const { language, script, region } = new Intl.Locale(tag);

  for (const code of [
    script && `${language}-${script}`,
    region && `${language}-${region}`,
    language,
  ]) {
    const key = code && (FLATPICKR_CODES[code] ?? code);

    if (key && Object.hasOwn(l10n, key)) {
      return key as LocaleKey;
    }
  }

  return undefined;
}

// As Carbon React: a locale object extends the locale it names.
function localeData(locale: DatePickerLocale) {
  return typeof locale === 'object'
    ? { ...localeFor(locale.locale ?? 'en'), ...locale }
    : localeFor(locale);
}

// Carbon React's parser for its default format: a month or day out of range
// becomes 1, where flatpickr's goes on into another month or year. A date
// without a month, a day and a year of four digits isn't one.
function parseMonthDayYear(date: string) {
  // A timestamp, which flatpickr takes in any format.
  if (/(Z|GMT)$/.test(date)) {
    return new Date(date);
  }

  const [month = NaN, day = NaN, year = NaN] = date
    .split('/')
    .map((part) => parseInt(part, 10));

  if (!(year >= 1000)) {
    return new Date(NaN);
  }

  const orFirst = (part: number, last: number) =>
    part >= 1 && part <= last ? part : 1;
  const monthIndex = orFirst(month, 12) - 1;
  const lastDay = new Date(year, monthIndex + 1, 0).getDate();

  return new Date(year, monthIndex, orFirst(day, lastDay));
}

const isSameDate = (a?: DateOption, b?: DateOption) =>
  a === b ||
  (a instanceof Date && b instanceof Date && a.getTime() === b.getTime());

// Formats a `simple`-mode `@value` (a `Date`/timestamp accepted the same
// way `single`/`range` accept theirs) through flatpickr's own formatter
// against `dateFormat`. A string is assumed to already be formatted and is
// passed through as-is. Shared between `attachFlatpickr`'s construction-time
// seed and `syncValue`'s post-mount re-sync so the two don't drift.
function formatSimpleValue(
  raw: DateOption,
  dateFormat: string,
  locale: DatePickerLocale,
): string {
  if (typeof raw === 'string') {
    return raw;
  }

  const parsed = flatpickr.parseDate(raw, dateFormat);
  // Its formatter takes a locale third, which its types leave out.
  const format = flatpickr.formatDate as (
    date: Date,
    format: string,
    locale: Partial<Locale>,
  ) => string;

  return parsed
    ? format(parsed, dateFormat, { ...l10n.default, ...localeData(locale) })
    : String(raw);
}

// Carbon React's month arrows, labelled as it labels them. flatpickr's own have
// no size, which Carbon's styles don't give them either. Without a `fill` they
// take theirs from Carbon's styles, a disabled arrow's too.
function monthArrow(points: string, label: string): string {
  const ariaLabel = label
    .replaceAll('&', '&amp;')
    .replaceAll('"', '&quot;')
    .replaceAll('<', '&lt;');

  return `<svg aria-label="${ariaLabel}" role="img" width="16px" height="16px" viewBox="0 0 16 16"><polygon points="${points}" /></svg>`;
}

// The padding box the calendar is placed against: a positioned or
// transformed ancestor's, or the document's. A probe beside it lands there
// whatever sets it up, and, unlike the calendar, isn't moved by a fade-in.
function containingBlockBounds(calendar: HTMLElement): DOMRect {
  const probe = document.createElement('div');

  probe.style.position = 'absolute';
  probe.style.inset = '0 0 auto';
  probe.style.visibility = 'hidden';
  calendar.after(probe);

  const bounds = probe.getBoundingClientRect();

  probe.remove();

  return bounds;
}

// flatpickr positions the calendar in document coordinates, which puts it
// next to the input only when nothing between it and the document sets up
// its containing block. This positions it within that block instead: a
// Modal's dialog, a popover, an `@appendTo` under a positioned ancestor, or
// a transformed `<body>`. As flatpickr's, it lines the calendar up with the
// input's right edge when it would run past the viewport's.
function positionCalendarWithinAppendTo(
  instance: FlatpickrInstance,
  customPositionElement?: HTMLElement,
) {
  const calendar = instance.calendarContainer;
  const positionElement = customPositionElement ?? instance._positionElement;

  if (!calendar || !positionElement) {
    return;
  }

  const inputBounds = positionElement.getBoundingClientRect();
  const parentBounds = containingBlockBounds(calendar);
  const calendarHeight = Array.from(calendar.children).reduce(
    (acc, child) => acc + (child as HTMLElement).offsetHeight,
    0,
  );
  const showOnTop =
    window.innerHeight - inputBounds.bottom < calendarHeight &&
    inputBounds.top > calendarHeight;

  calendar.classList.toggle('arrowTop', !showOnTop);
  calendar.classList.toggle('arrowBottom', showOnTop);

  const top =
    (showOnTop
      ? inputBounds.top - calendarHeight - 2
      : inputBounds.bottom + 2) - parentBounds.top;

  const viewportWidth = document.documentElement.clientWidth;
  const calendarWidth = calendar.offsetWidth;
  const rightMost = inputBounds.left + calendarWidth > viewportWidth;
  // As flatpickr's, centered when lining up with the input would run past
  // the left edge too.
  const centerMost = rightMost && inputBounds.right < calendarWidth;

  calendar.classList.toggle('rightMost', rightMost && !centerMost);
  calendar.classList.toggle('centerMost', centerMost);
  calendar.style.top = `${top}px`;

  if (centerMost) {
    const left = Math.max(0, (viewportWidth - calendarWidth) / 2);

    calendar.style.left = `${left - parentBounds.left}px`;
    calendar.style.right = 'auto';
  } else if (rightMost) {
    calendar.style.left = 'auto';
    calendar.style.right = `${parentBounds.right - inputBounds.right}px`;
  } else {
    calendar.style.left = `${inputBounds.left - parentBounds.left}px`;
    calendar.style.right = 'auto';
  }
}

// Mirrors Carbon React's `updateClassNames`: flatpickr's calendar markup
// only carries its own `flatpickr-*` classes, but `@carbon/styles` themes
// the calendar through `cds--date-picker__*` classes layered on top. This
// has to re-run on every `onReady`/`onMonthChange`/`onYearChange`/
// `onValueUpdate`, since paging the calendar creates new day nodes that
// never picked up the `cds--` classes otherwise.
function addCarbonCalendarClasses(
  instance: FlatpickrInstance,
  isFluid: boolean,
) {
  const { calendarContainer, days, selectedDates } = instance;

  if (!calendarContainer || !days) {
    return;
  }

  calendarContainer.classList.add('cds--date-picker__calendar');
  calendarContainer.classList.toggle(
    'cds--date-picker__calendar--fluid',
    isFluid,
  );
  calendarContainer
    .querySelector('.flatpickr-month')
    ?.classList.add('cds--date-picker__month');
  calendarContainer
    .querySelector('.flatpickr-weekdays')
    ?.classList.add('cds--date-picker__weekdays');
  calendarContainer
    .querySelector('.flatpickr-days')
    ?.classList.add('cds--date-picker__days');
  calendarContainer
    .querySelectorAll('.flatpickr-weekday')
    .forEach((weekday) => {
      weekday.textContent = (weekday.textContent ?? '').replace(/\s+/g, '');
      weekday.classList.add('cds--date-picker__weekday');
    });
  days.querySelectorAll('.flatpickr-day').forEach((day) => {
    day.classList.add('cds--date-picker__day');
    day.setAttribute('role', 'button');

    // Today has no border once a date is picked.
    if (day.classList.contains('today')) {
      day.classList.toggle('no-border', selectedDates.length > 0);
    }
  });
}

/**
 * `DatePicker` wraps [flatpickr](https://flatpickr.js.org/) to provide a
 * `simple` (plain text field), `single` (one field plus a calendar), or
 * `range` (two fields sharing one calendar) date field. It never touches
 * `document`/`window` outside of the modifier below, so it's inert during
 * SSR/fastboot - the flatpickr instance is only ever created once the
 * picker's element is actually in the DOM, and torn down through the same
 * modifier's cleanup when it's removed.
 *
 * ```gjs
 * import { DatePicker } from 'carbon-components-ember/components';
 *
 * <template>
 *   <DatePicker @datePickerType='single' @onChange={{this.handleChange}} as |Input|>
 *     <Input @labelText='Date' placeholder='mm/dd/yyyy' />
 *   </DatePicker>
 * </template>
 * ```
 */
const UNSYNCED = Symbol('unsynced');

export default class DatePicker extends Component<DatePickerSignature> {
  @service('carbon.layers') declare layers: LayersService;

  #appLocale = appLocale(this);
  defaultText = textDefaults(this, 'date-picker', {
    'next-month-aria-label': 'Next month',
    'prev-month-aria-label': 'Previous month',
  });

  // Plain instance state, not `@tracked` - both live only inside the two
  // modifiers below and are never read from the template.
  calendar: FlatpickrInstance | null = null;
  // Seeded once from `@value` at construction, then updated from
  // `handleChange` (a user selection) and `syncValue` (a controlled
  // `@value` update) - not `@tracked`, and never read from the template.
  // `attachFlatpickr` reseeds `defaultDate` from this on every rebuild, so
  // tearing the calendar down and recreating it for a change to
  // `allowInput`/`readOnly`/`closeOnSelect`/`datePickerType` doesn't discard whatever the user (or a controlled
  // `@value`) most recently set. `attachFlatpickr` deliberately never
  // tracks `@value` itself - see the `syncValue` doc comment.
  currentValue: DatePickerSignature['Args']['value'];
  // What we last wrote into each `simple` input: a rebuild (such as for a new
  // locale) reformats it, but never what the user typed since.
  #written = new WeakMap<HTMLInputElement, string>();
  #syncedValue: unknown = UNSYNCED;
  // Set on the open calendar rather than rebuild it, as Carbon React does.
  #limits: { minDate?: DateOption; maxDate?: DateOption } = {};
  // The month arrows' labels, which change on the open calendar rather than
  // rebuild it.
  #monthLabels = { next: '', prev: '' };

  constructor(owner: Owner, args: DatePickerSignature['Args']) {
    super(owner, args);
    this.currentValue = args.value;
  }

  get datePickerType(): DatePickerType {
    return this.args.datePickerType ?? 'simple';
  }

  get hasCalendar() {
    return this.datePickerType !== 'simple';
  }

  get dateFormat() {
    return this.args.dateFormat ?? 'm/d/Y';
  }

  // As Carbon React's defaults, which only stand in for undefined.
  get nextMonthAriaLabel() {
    return (
      this.args.nextMonthAriaLabel ?? this.defaultText('next-month-aria-label')
    );
  }

  get prevMonthAriaLabel() {
    return (
      this.args.prevMonthAriaLabel ?? this.defaultText('prev-month-aria-label')
    );
  }

  get allowInput() {
    return this.args.allowInput ?? true;
  }

  get closeOnSelect() {
    return this.args.closeOnSelect ?? true;
  }

  get isFluid() {
    return !!this.args.isFluid;
  }

  // The app's locale, unless `@locale` names one.
  @cached
  get locale(): DatePickerLocale {
    const { locale } = this.args;
    const app = flatpickrLocale(this.#appLocale());

    if (typeof locale === 'object') {
      return locale.locale || !app ? locale : { ...locale, locale: app };
    }

    return locale ?? app ?? 'en';
  }

  get readOnly() {
    return !!this.args.readOnly;
  }

  get datePickerClasses() {
    const classes = [
      'cds--date-picker',
      `cds--date-picker--${this.datePickerType}`,
    ];

    if (this.args.short) {
      classes.push('cds--date-picker--short');
    }

    if (this.args.light) {
      classes.push('cds--date-picker--light');
    }

    return classes.join(' ');
  }

  closeAfterFrame = task(
    { restartable: true },
    async (calendar: FlatpickrInstance) => {
      await animationFrame();
      calendar.close();
    },
  );

  // As Carbon React, a click outside closes the calendar even when
  // something stops its press before `fixEventsPlugin` hears of it.
  closeCalendar = () => {
    if (this.calendar?.isOpen) {
      this.calendar.close();
    }
  };

  // The calendar can be appended outside the picker.
  isInCalendar = (node: Node) =>
    Boolean(this.calendar?.calendarContainer.contains(node));

  // `document.body`, or the test root that `setupCarbon` sets.
  #pageRoot(): HTMLElement {
    const { root } = this.layers;

    return root instanceof HTMLElement ? root : document.body;
  }

  // A picker in a Modal or an open popover opens its calendar there: the
  // rest of the page is under a Modal, and a popover closes on a click
  // outside it. Looked up on open, as a Modal opening in the same render
  // isn't open yet when the picker is set up.
  #openIn(picker: Element, calendar: HTMLElement) {
    const target =
      picker.closest(
        ':modal, :popover-open, .cds--popover--open > .cds--popover > .cds--popover-content',
      ) ?? this.#pageRoot();

    if (calendar.parentElement !== target) {
      target.append(calendar);
    }
  }

  handleChange = (
    selectedDates: Date[],
    dateStr: string,
    instance: FlatpickrInstance,
  ) => {
    if (this.readOnly) {
      return;
    }

    this.currentValue = selectedDates;
    this.args.onChange?.(selectedDates, dateStr, instance);
  };

  // Constructs the flatpickr instance once its two (or one, for
  // `single`/`simple`) `DatePickerInput`s are in the DOM, and destroys it on
  // teardown or whenever one of these named args changes identity - all
  // structural flatpickr config that's cheap to fully rebuild on change,
  // unlike `@value` (see `syncValue`).
  attachFlatpickr = modifier<{
    Element: HTMLDivElement;
    Args: {
      Named: {
        datePickerType: DatePickerType;
        dateFormat: string;
        allowInput: boolean;
        readOnly: boolean;
        closeOnSelect: boolean;
        appendTo?: HTMLElement;
        isFluid: boolean;
        locale: DatePickerLocale;
      };
    };
  }>(
    (
      element,
      _positional,
      {
        datePickerType,
        dateFormat,
        allowInput,
        readOnly,
        closeOnSelect,
        appendTo,
        isFluid,
        locale,
      },
    ) => {
      const inputs = element.querySelectorAll<HTMLInputElement>(
        '.cds--date-picker__input',
      );
      const start = inputs[0];

      if (datePickerType !== 'single' && datePickerType !== 'range') {
        // `simple` has no calendar - flatpickr never gets involved, but the
        // field still gets seeded with `@value` the same way an
        // uncontrolled `<input>` would. `@value` accepts a `Date`/timestamp
        // here too (same documented contract as `single`/`range`), so those
        // need to go through flatpickr's own formatter against `dateFormat`
        // rather than a raw `String(...)` - a string is assumed to already
        // be formatted and passed through as-is.
        if (!start) {
          return;
        }

        const written = this.#written.get(start);

        if (written === undefined || written === start.value) {
          this.#writeText(start, this.currentValue, dateFormat, locale);
        }

        return this.#resetWithForm(start);
      }

      const end = datePickerType === 'range' ? inputs[1] : undefined;

      if (!start) {
        return;
      }

      const appendTarget = appendTo ?? this.#pageRoot();
      const prevMonthArrow = monthArrow(
        '5,8 10,3 10.7,3.7 6.4,8 10.7,12.3 10,13 ',
        this.#monthLabels.prev,
      );
      const nextMonthArrow = monthArrow(
        '11,8 6,13 5.3,12.3 9.6,8 5.3,3.7 6,3 ',
        this.#monthLabels.next,
      );

      // As Carbon React's `onHook`. flatpickr's range plugin takes
      // `readonly` off both inputs when it starts, and a rebuild's
      // `destroy()` takes it off the first, so set it again each time.
      const onHook = (instance: FlatpickrInstance) => {
        addCarbonCalendarClasses(instance, isFluid);

        for (const input of [start, end]) {
          if (input) {
            input.readOnly = readOnly && !input.disabled;
          }
        }
      };

      const config: Partial<FlatpickrOptions> = {
        mode: datePickerType,
        dateFormat,
        // A day's label, as Carbon React's.
        ariaDateFormat: 'l, F j, Y',
        parseDate: dateFormat === 'm/d/Y' ? parseMonthDayYear : undefined,
        defaultDate: this.currentValue,
        // `fixEventsPlugin` turns it on.
        allowInput: false,
        ...this.#limits,
        closeOnSelect,
        locale: localeData(locale),
        clickOpens: !readOnly,
        noCalendar: readOnly,
        disableMobile: true,
        appendTo: appendTarget,
        // flatpickr ignores focus and presses in these. `fixEventsPlugin` sees
        // to all of them.
        ignoredFocusElements: [
          { contains: () => true } as unknown as HTMLElement,
        ],
        position: positionCalendarWithinAppendTo,
        prevArrow: prevMonthArrow,
        nextArrow: nextMonthArrow,
        plugins: [
          ...(end ? [rangePlugin(end)] : []),
          monthTextPlugin(
            typeof locale === 'object' ? (locale.locale ?? 'en') : locale,
          ),
          fixEventsPlugin({
            start,
            end,
            readOnly,
            allowInput,
            closeAfterFrame: (calendar) => {
              void this.closeAfterFrame.perform(calendar);
            },
            afterBlur: (event, callback) => afterBlur(this, event, callback),
            afterRender: (callback) => afterRender(this, callback),
          }),
        ],
        onChange: (selectedDates, dateStr, instance) =>
          this.handleChange(selectedDates, dateStr, instance),
        onOpen: (selectedDates, dateStr, instance) => {
          if (!appendTo) {
            this.#openIn(element, instance.calendarContainer);
          }

          onHook(instance);
          this.args.onOpen?.(selectedDates, dateStr, instance);
        },
        onClose: (selectedDates, dateStr, instance) => {
          this.args.onClose?.(selectedDates, dateStr, instance);
        },
        onReady: (_selectedDates, _dateStr, instance) => onHook(instance),
        onMonthChange: (_selectedDates, _dateStr, instance) => onHook(instance),
        onYearChange: (_selectedDates, _dateStr, instance) => onHook(instance),
        onValueUpdate: (_selectedDates, _dateStr, instance) => onHook(instance),
      };

      const instance = flatpickr(start, config);

      this.calendar = instance;
      const unbindEvents = bindEvents(instance, {
        start,
        end,
        datePickerType,
        readOnly,
        closeOnSelect,
      });
      const stopResetting = this.#resetWithForm(start, end);

      return () => {
        void this.closeAfterFrame.cancelAll();
        unbindEvents();
        stopResetting();

        // The rebuild gets parsed dates, as a string `@value` may not parse in
        // a new locale, unless there are none, as for an `@value` the old
        // `@minDate` ruled out.
        if (instance.selectedDates.length) {
          this.currentValue = [...instance.selectedDates];
        }

        // The range plugin would add the end input's date to them.
        if (end) {
          end.value = '';
        }

        instance.destroy();
        this.calendar = null;
      };
    },
  );

  labelMonthArrows = modifier(
    (_element: HTMLElement, [next, prev]: [string, string]) => {
      this.#monthLabels = { next, prev };
      const { calendar } = this;

      // A read-only picker's calendar has no arrows.
      if (!calendar || calendar.config.noCalendar) {
        return;
      }

      calendar.nextMonthNav
        .querySelector('svg')
        ?.setAttribute('aria-label', next);
      calendar.prevMonthNav
        .querySelector('svg')
        ?.setAttribute('aria-label', prev);
    },
  );

  followLimits = modifier(
    (
      _element: HTMLElement,
      [minDate, maxDate]: [DateOption | undefined, DateOption | undefined],
    ) => {
      const { calendar } = this;
      const last = this.#limits;

      this.#limits = { minDate, maxDate };

      if (
        calendar &&
        !(
          isSameDate(minDate, last.minDate) && isSameDate(maxDate, last.maxDate)
        )
      ) {
        this.#setDates(calendar, this.currentValue, this.#limits);
      }
    },
  );

  #setDates(
    calendar: FlatpickrInstance,
    dates: DatePickerSignature['Args']['value'],
    limits?: { minDate?: DateOption; maxDate?: DateOption },
  ) {
    const { calendarContainer } = calendar;
    const focused = calendarContainer.contains(document.activeElement);

    // It drops the dates they rule out, which new ones can allow again.
    if (limits) {
      calendar.set(limits);
    }

    setDates(calendar, dates);
    updateCurrentMonth(calendar);

    // It draws the days again, which removes the focused one. flatpickr
    // focuses the picked day only when it's the one drawing them.
    if (focused && !calendarContainer.contains(document.activeElement)) {
      calendar.selectedDateElem?.focus();
    }
  }

  // Writes a `simple` picker's date in its input, if it has one.
  #writeText(
    input: HTMLInputElement,
    value: DatePickerSignature['Args']['value'],
    dateFormat = this.dateFormat,
    locale = this.locale,
  ) {
    const raw = Array.isArray(value) ? value[0] : value;

    if (raw === undefined || raw === null) {
      return false;
    }

    input.value = formatSimpleValue(raw, dateFormat, locale);
    this.#written.set(input, input.value);

    return true;
  }

  // A form reset goes back to `@value`. The input of a `simple` picker without
  // one has its own default.
  #resetWithForm(start: HTMLInputElement, end?: HTMLInputElement) {
    return onFormReset(start, () => {
      const { value } = this.args;

      this.currentValue = value;

      if (this.calendar) {
        this.#setDates(this.calendar, value);
      } else if (!this.#writeText(start, value)) {
        return;
      }

      for (const input of [start, end]) {
        if (input) {
          input.defaultValue = input.value;
        }
      }
    });
  }

  // Syncs a controlled `@value` after mount without rebuilding
  // `attachFlatpickr` (which deliberately never reads `@value` for that
  // reason - see its doc comment). For `single`/`range`, writes through the
  // live flatpickr instance. `simple` mode never has a flatpickr instance
  // (`this.calendar` stays `null`), so it writes the formatted value
  // directly to the raw `<input>` instead - mirrors Carbon React's
  // `DatePicker.js`, which does the same `calendarRef.current` presence
  // check on every `value` change.
  syncValue = modifier<{
    Element: HTMLDivElement;
    Args: { Positional: [DatePickerSignature['Args']['value']] };
  }>((element, [value]) => {
    // It reads the locale and format too, so it runs again when they change:
    // write only a new `@value`, not over the user's.
    if (value === this.#syncedValue) {
      return;
    }

    this.#syncedValue = value;
    this.currentValue = value;

    if (this.calendar) {
      this.#setDates(this.calendar, value);

      return;
    }

    const start = element.querySelector<HTMLInputElement>(
      '.cds--date-picker__input',
    );

    if (start) {
      this.#writeText(start, value);
    }
  });

  <template>
    <div class="cds--form-item" ...attributes>
      <div
        class={{this.datePickerClasses}}
        {{this.followLimits @minDate @maxDate}}
        {{this.attachFlatpickr
          datePickerType=this.datePickerType
          dateFormat=this.dateFormat
          allowInput=this.allowInput
          readOnly=this.readOnly
          closeOnSelect=this.closeOnSelect
          appendTo=@appendTo
          isFluid=this.isFluid
          locale=this.locale
        }}
        {{this.syncValue @value}}
        {{this.labelMonthArrows
          this.nextMonthAriaLabel
          this.prevMonthAriaLabel
        }}
        {{(if this.hasCalendar closeOnOutsideClick)
          this.closeCalendar
          capture=true
          inside=this.isInCalendar
        }}
      >
        {{~yield
          (component
            DatePickerInput
            datePickerType=this.datePickerType
            readOnly=this.readOnly
            picker=(hash invalid=@invalid warn=@warn)
          )
        ~}}
      </div>
    </div>
  </template>
}
