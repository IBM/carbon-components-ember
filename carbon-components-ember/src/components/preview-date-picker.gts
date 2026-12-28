/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { concat } from '@ember/helper';
import { modifier } from 'ember-modifier';
import { task, timeout } from 'ember-concurrency';
import {
  DatePickerEvent,
  DatePickerState,
  DatePickerStateMachine,
  areDatesEqual,
  comparePlainDates,
  formatPlainDate,
  isDateInRange,
  mapKeyboardToStateMachineEvent,
  parseDateString,
  parseDateToPlainDate,
  plainDateToDate,
} from '@carbon/utilities/date-picker';
import PreviewDatePickerInput from './preview-date-picker-input.gts';
import Calendar from './-private/preview-date-picker/calendar.gts';
import captureElement from '../modifiers/capture-element.ts';
import closeOnOutsideClick from '../modifiers/close-on-outside-click.ts';
import { afterRender } from '../utils/after-render.ts';
import { stopKey } from '../utils/keyboard.ts';
import { appLocale } from '../utils/translator.ts';
import './preview-date-picker.scss';

import type Owner from '@ember/owner';
import type { WithBoundArgs } from '@glint/template';
import type {
  DatePickerContext,
  InputType,
  StateTransition,
} from '@carbon/utilities/date-picker';
import type { DatePickerType } from './date-picker.gts';

export interface PreviewDatePickerSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * `simple` renders a text field with no calendar. `single` opens a
     * calendar for one date, and `range` takes two inputs, for the start and
     * the end, and picks both from one calendar.
     * @default 'single'
     */
    datePickerType?: DatePickerType;
    /**
     * How a date shows in the input, in Flatpickr's format: `Y` and `y` for
     * the year, `m` and `n` for the month, `d` and `j` for the day. Defaults
     * to `m/d/Y`. A date typed into the input is read only in a format of
     * `m`, `d` and `Y`.
     * @default 'm/d/Y'
     */
    dateFormat?: string;
    /**
     * The earliest date that can be picked, as `mm/dd/yyyy` or an ISO date.
     * Earlier days are disabled in the calendar.
     */
    minDate?: string;
    /**
     * The latest date that can be picked, as `mm/dd/yyyy` or an ISO date.
     * Later days are disabled in the calendar.
     */
    maxDate?: string;
    /**
     * A BCP 47 tag for the calendar's month, weekday and day names. Defaults
     * to the app's locale (`carbon.i18n`), else `en`.
     */
    locale?: string;
    /**
     * Whether the date can't be changed: the inputs are read-only, and the
     * calendar doesn't open.
     * @default false
     */
    readOnly?: boolean;
    /**
     * `true` to use the light version.
     * @default false
     */
    light?: boolean;
    /**
     * Renders the compact version.
     * @default false
     */
    short?: boolean;
    /**
     * Whether a date can be typed into the input, committed once the input
     * loses focus or on Enter, as well as picked from the calendar. Defaults
     * to `true`.
     * @default true
     */
    allowInput?: boolean;
    /**
     * Whether the calendar closes once a date is picked, or for a `range` its
     * end.
     * @default true
     */
    closeOnSelect?: boolean;
    /**
     * The date to start with: an ISO date such as `2026-01-05`, or
     * `mm/dd/yyyy` as in `04/17/2025`, whatever the `@dateFormat`. A `range`
     * takes two ISO dates joined by `/`, or one for its start. It's read
     * once, and a `value` on an input shows over it.
     */
    value?: string;
    /**
     * Called with the selected dates, one or in a `range` two, when the
     * selection changes.
     */
    onChange?: (dates: Date[]) => void;
    /** Called when the calendar closes. */
    onClose?: () => void;
    /** Called when the calendar opens. */
    onOpen?: () => void;
  };
  Blocks: {
    /**
     * Yields `PreviewDatePickerInput`, pre-bound to this picker. Render one
     * for `simple` and `single`, two (start, then end) for `range`.
     */
    default: [
      PreviewDatePickerInput: WithBoundArgs<
        typeof PreviewDatePickerInput,
        'picker'
      >,
    ];
  };
}

// The events that pick a date, and those of them that close the calendar.
const CLOSING_SELECTIONS = new Set<string>([
  DatePickerEvent.DATE_SELECT,
  DatePickerEvent.RANGE_END_SELECT,
]);
const SELECTIONS = new Set<string>([
  ...CLOSING_SELECTIONS,
  DatePickerEvent.RANGE_START_SELECT,
]);

const CALENDAR_CONTAINER = '.cds--date-picker__calendar-container';
const CALENDAR = '.cds--date-picker__calendar';
const MONTH_BUTTON = '.cds--date-picker__month-nav';

// What `@value` starts the picker with: ISO dates, or one in another form.
function initialDates(value: string | undefined) {
  const dates = value?.match(/\d{4}-\d{2}-\d{2}/g) ?? (value ? [value] : []);

  return dates
    .slice(0, 2)
    .map((date) => parseDateToPlainDate(date))
    .filter((date) => date !== null);
}

// The digits of a typed date without their leading zeros, so `1/5/2026`
// reads the same as `01/05/2026`.
const bareNumbers = (text: string) => text.replace(/\b0+(?=\d)/g, '');

const TOKEN_SHAPES: Record<string, string> = {
  Y: '[1-9]\\d{3}',
  m: '\\d{1,2}',
  d: '\\d{1,2}',
};

// Whether typed text has the shape of the format: a year of four digits, as
// `1/5/26` and `1/5/0026` would be the year 26, and a month and a day of one
// or two.
function hasShapeOf(text: string, format: string) {
  const shape = [...format]
    .map(
      (character) =>
        TOKEN_SHAPES[character] ??
        character.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'),
    )
    .join('');

  return new RegExp(`^${shape}$`).test(text);
}

/**
 * Carbon React's preview `DatePicker` (`preview__DatePicker`): a date, or a
 * range of dates, typed into one or two inputs or picked from a calendar. It
 * replaces Flatpickr with Carbon's own calendar and a state machine
 * (`@carbon/utilities/date-picker`) that Carbon's web components share.
 *
 * ```gjs
 * import { PreviewDatePicker } from 'carbon-components-ember/components';
 *
 * <template>
 *   <PreviewDatePicker @datePickerType="single" @onChange={{this.save}} as |Input|>
 *     <Input @labelText="Date" />
 *   </PreviewDatePicker>
 * </template>
 * ```
 */
export default class PreviewDatePicker extends Component<PreviewDatePickerSignature> {
  @tracked context: DatePickerContext;
  @tracked state: DatePickerState;
  // Registered by the inputs, in the order they render.
  @tracked inputs: PreviewDatePickerInput[] = [];

  #machine: DatePickerStateMachine;
  #appLocale = appLocale(this);
  #root?: HTMLElement;
  #exit?: HTMLElement;
  // The dates `@value` started it with.
  #initialDates: Temporal.PlainDate[];
  // The dates `@onChange` last got, to call it only when they change.
  #selected = '';
  // Set while focus goes back to an input, which mustn't open the calendar.
  #restoringFocus = false;
  // Whether the start was typed, or the end cleared, so the next date picked
  // is the end.
  #awaitingEnd = false;
  // Set while a selection that mustn't close the calendar is made.
  #keepingOpen = false;

  constructor(owner: Owner, args: PreviewDatePickerSignature['Args']) {
    super(owner, args);
    this.#initialDates = initialDates(args.value);

    const [startDate = null, endDate = null] = this.#initialDates;

    this.#machine = new DatePickerStateMachine({
      mode: this.datePickerType,
      value: args.value ?? '',
      startDate,
      endDate: this.datePickerType === 'range' ? endDate : null,
      minDate: parseDateToPlainDate(args.minDate),
      maxDate: parseDateToPlainDate(args.maxDate),
      dateFormat: this.dateFormat,
      isReadonly: !!args.readOnly,
      closeOnSelect: this.closeOnSelect,
    });
    this.context = this.#machine.getContext();
    this.state = this.#machine.getState();
    this.#selected = this.#selectedKey();
    this.#machine.subscribe(this.#transitioned);
  }

  get datePickerType(): DatePickerType {
    return this.args.datePickerType ?? 'single';
  }

  get dateFormat() {
    return this.args.dateFormat ?? 'm/d/Y';
  }

  get locale() {
    return this.args.locale ?? this.#appLocale() ?? 'en';
  }

  get readOnly() {
    return !!this.args.readOnly;
  }

  get allowInput() {
    return this.args.allowInput ?? true;
  }

  get closeOnSelect() {
    return this.args.closeOnSelect ?? true;
  }

  // A `simple` picker has no calendar, and never opens one.
  get hasCalendar() {
    return this.datePickerType !== 'simple';
  }

  get showCalendar() {
    return this.hasCalendar && this.context.isOpen;
  }

  setRoot = (element: HTMLElement) => {
    this.#root = element;
  };

  setExit = (element: HTMLElement) => {
    this.#exit = element;
  };

  registerInput(input: PreviewDatePickerInput) {
    this.inputs = [...this.inputs, input];
  }

  unregisterInput(input: PreviewDatePickerInput) {
    this.inputs = this.inputs.filter((registered) => registered !== input);
  }

  #input(type: InputType | null) {
    return this.inputs[type === 'to' ? 1 : 0]?.element;
  }

  #send(eventType: string, payload?: unknown) {
    this.#machine.send(eventType, payload);
  }

  // Focus goes to an input without opening the calendar, as focusing one does.
  #focusInput(type: InputType | null) {
    this.#restoringFocus = true;

    try {
      this.#input(type)?.focus();
    } finally {
      this.#restoringFocus = false;
    }
  }

  // The machine takes `closeOnSelect` into the date it commits, but leaves an
  // open calendar in `date_selected`, which has no navigation, and a range's
  // end closes it anyway. Without `@closeOnSelect` the calendar is kept open,
  // and moved back to `calendar_open`.
  #select(eventType: string, payload: unknown) {
    const keepOpen = !this.closeOnSelect && CLOSING_SELECTIONS.has(eventType);

    this.#keepingOpen = keepOpen;

    try {
      this.#send(eventType, payload);
    } finally {
      this.#keepingOpen = false;
    }

    if (keepOpen && this.state === DatePickerState.DATE_SELECTED) {
      this.#send(DatePickerEvent.CALENDAR_ICON_CLICK);
    }
  }

  // As Carbon React's `useDatePicker` does from the machine's transitions:
  // the context and state follow, `@onOpen`, `@onClose` and `@onChange` are
  // called, and focus goes back to the input after a selection closes it.
  #transitioned = (transition: StateTransition) => {
    // The end of a range closes the calendar whatever `@closeOnSelect` says.
    if (this.#keepingOpen && !transition.context.isOpen) {
      this.#machine.updateContext({
        isOpen: true,
        shouldRestoreFocus: false,
        restoreFocusTo: null,
      });
    }

    const context = this.#machine.getContext();
    const wasOpen = this.context.isOpen;

    this.context = context;
    this.state = transition.to as DatePickerState;

    if (!wasOpen && context.isOpen) {
      this.args.onOpen?.();
    } else if (wasOpen && !context.isOpen) {
      this.args.onClose?.();
    }

    this.#notifyChange();

    if (context.shouldRestoreFocus && !this.#restoringFocus) {
      void this.restoreFocus.perform();
    }
  };

  #selectedDates() {
    const { startDate, endDate } = this.context;

    return [startDate, endDate]
      .filter((date) => date !== null)
      .map((date) => plainDateToDate(date));
  }

  #selectedKey() {
    return this.#selectedDates()
      .map((date) => date.toISOString())
      .join(',');
  }

  #notifyChange() {
    const key = this.#selectedKey();

    if (key !== this.#selected) {
      this.#selected = key;
      this.args.onChange?.(this.#selectedDates());
    }
  }

  // The machine asks for focus to go back to the input once the calendar
  // closes, after the render that takes it away.
  restoreFocus = task({ restartable: true }, async () => {
    await timeout(0);

    const { shouldRestoreFocus, restoreFocusTo } = this.#machine.getContext();

    // Focusing the input is itself a transition, which asks again.
    if (!shouldRestoreFocus) {
      return;
    }

    this.#focusInput(restoreFocusTo);
    this.#machine.updateContext({
      shouldRestoreFocus: false,
      restoreFocusTo: null,
    });
    this.context = this.#machine.getContext();
  });

  // Nothing opens the calendar of a `simple` picker, which has none.
  openCalendar() {
    if (this.hasCalendar) {
      this.#send(DatePickerEvent.CALENDAR_ICON_CLICK);
    }
  }

  // The machine's CALENDAR_CLOSE leaves an open calendar open; Escape closes
  // it, and keeps focus where it is.
  closeCalendar() {
    this.#send(DatePickerEvent.ESCAPE_KEY);
  }

  toggleCalendar() {
    if (this.context.isOpen) {
      this.closeCalendar();
    } else {
      this.openCalendar();
    }
  }

  handleInputFocus(type: InputType) {
    this.#send(DatePickerEvent.INPUT_FOCUS, { inputType: type });

    if (this.hasCalendar && !this.#restoringFocus) {
      this.#send(DatePickerEvent.CALENDAR_OPEN);
    }
  }

  handleInputBlur() {
    this.#send(DatePickerEvent.INPUT_BLUR);
  }

  handleInputClick() {
    if (!this.context.isOpen) {
      this.openCalendar();
    }
  }

  // Picks a range's start, or its end once it has a start.
  #selectInRange(date: Temporal.PlainDate) {
    const { startDate } = this.context;
    const selectingEnd = this.state === DatePickerState.SELECTING_END;

    // The machine takes an end only after a start it picked itself.
    if (startDate && this.#awaitingEnd && !selectingEnd) {
      this.#send(DatePickerEvent.RANGE_START_SELECT, { date: startDate });
    }

    const isEnd = !!startDate && (selectingEnd || this.#awaitingEnd);

    this.#awaitingEnd = false;
    this.#select(
      isEnd
        ? DatePickerEvent.RANGE_END_SELECT
        : DatePickerEvent.RANGE_START_SELECT,
      { date },
    );
  }

  selectDate = (date: Temporal.PlainDate) => {
    if (this.datePickerType === 'range') {
      this.#selectInRange(date);
    } else {
      this.#select(DatePickerEvent.DATE_SELECT, { date });
    }

    if (this.closeOnSelect) {
      this.#send(DatePickerEvent.CALENDAR_CLOSE);
    }
  };

  navigate = (event: DatePickerEvent) => {
    this.#send(event);
  };

  /**
   * A date typed into an input, in the picker's `@dateFormat`, or none to
   * clear it. Carbon's machine has no event for it, so it's put in the
   * context. Returns whether the picker took it: a start can't come after the
   * end, and a date has to be one, within `@minDate` and `@maxDate`.
   */
  commitText(type: InputType, text: string) {
    const { startDate, endDate, minDate, maxDate, dateFormat } =
      this.#machine.getContext();
    const typed = text.trim();
    let date: Temporal.PlainDate | null = null;

    if (typed) {
      date = parseDateString(typed, dateFormat);

      // A month or day out of range is moved into it, not refused.
      if (
        !hasShapeOf(typed, dateFormat) ||
        !date ||
        bareNumbers(formatPlainDate(date, dateFormat)) !== bareNumbers(typed) ||
        !isDateInRange(date, minDate, maxDate)
      ) {
        return false;
      }
    }

    const start = type === 'to' ? startDate : date;
    const end = type === 'to' ? date : endDate;

    if (start && end && comparePlainDates(start, end) > 0) {
      return false;
    }

    this.#awaitingEnd = !!start && !end;
    this.#putDates(start, end, date);
    this.#notifyChange();

    return true;
  }

  #putDates(
    start: Temporal.PlainDate | null,
    end: Temporal.PlainDate | null,
    focusedDate: Temporal.PlainDate | null,
  ) {
    this.#machine.updateContext({
      startDate: start,
      endDate: this.datePickerType === 'range' ? end : null,
      value: [start, end]
        .filter((part) => part !== null)
        .map((part) => part.toString())
        .join('/'),
      viewDate: focusedDate ?? this.context.viewDate,
      focusedDate,
    });
    this.context = this.#machine.getContext();
  }

  /** A form reset goes back to the dates it started with. */
  resetDates() {
    const [start = null, end = null] = this.#initialDates;

    this.#awaitingEnd = false;
    this.#putDates(start, end, start);
    this.#selected = this.#selectedKey();
  }

  // Keys inside the picker, as Carbon React's, which listens on the document.
  handleKeydown = (event: KeyboardEvent) => {
    const { key, shiftKey } = event;
    const target = event.target as Element;
    const { isOpen, lastFocusedInput, focusedDate } = this.context;
    const calendar = this.#root?.querySelector(CALENDAR_CONTAINER);
    const inInput = this.inputs.some(({ element }) => element === target);
    const inCalendar = !!calendar?.contains(target);

    if (key === 'Escape') {
      if (isOpen) {
        // The calendar uses it, so a Modal around it stays open.
        stopKey(event);
        this.#send(DatePickerEvent.ESCAPE_KEY);

        // The focus in the calendar goes with it, so it goes to the input.
        if (inCalendar && !this.context.isOpen) {
          this.#focusInput(lastFocusedInput === 'to' ? 'to' : 'from');
        }
      }

      return;
    }

    if (key === 'Tab') {
      this.#handleTab(event, { inInput, inCalendar, lastFocusedInput });

      return;
    }

    // The calendar's own keys, which focus in its grid is for.
    if (!isOpen || !inCalendar || inInput) {
      return;
    }

    // It clicks the button, where Carbon React picks the focused day.
    if (key === 'Enter' && target.closest(MONTH_BUTTON)) {
      return;
    }

    const mapped = mapKeyboardToStateMachineEvent({
      key,
      shiftKey,
      mode: this.datePickerType,
      state: this.state,
      focusedDate,
    });

    if (mapped) {
      if (mapped.preventDefault) {
        event.preventDefault();
      }

      if (this.datePickerType === 'range' && focusedDate && key === 'Enter') {
        this.#selectInRange(focusedDate);
      } else if (mapped.eventType && SELECTIONS.has(mapped.eventType)) {
        this.#select(mapped.eventType, mapped.payload);
      } else if (mapped.eventType) {
        this.#send(mapped.eventType, mapped.payload);
      }
    }
  };

  #handleTab(
    event: KeyboardEvent,
    {
      inInput,
      inCalendar,
      lastFocusedInput,
    }: {
      inInput: boolean;
      inCalendar: boolean;
      lastFocusedInput: InputType | null;
    },
  ) {
    const grid = this.#root?.querySelector<HTMLElement>(CALENDAR);

    // From an input, Tab opens the calendar, and then moves into it.
    if (inInput && !event.shiftKey) {
      if (this.context.isOpen) {
        if (grid) {
          event.preventDefault();
          grid.focus();
        }
      } else if (this.hasCalendar && !event.defaultPrevented) {
        this.openCalendar();

        // A calendar that stays shut, as a read-only one's, lets Tab go on.
        if (this.context.isOpen) {
          event.preventDefault();
        }
      }

      return;
    }

    if (!inCalendar) {
      return;
    }

    if (event.shiftKey) {
      // Back to the input the user came from.
      event.preventDefault();
      this.#input(lastFocusedInput === 'to' ? 'to' : 'from')?.focus();

      return;
    }

    // Out of the calendar: the machine closes it, and the exit stop, made
    // tabbable, takes this Tab. As upstream's, it needs another to go on to
    // what follows the picker.
    this.#send(DatePickerEvent.TAB_KEY);

    if (this.#exit) {
      this.#exit.tabIndex = 0;
    }
  }

  handleExitFocus = () => {
    if (this.#exit) {
      this.#exit.tabIndex = -1;
    }

    if (this.context.isOpen) {
      this.#send(DatePickerEvent.TAB_KEY);
    }
  };

  // A click outside the picker closes the calendar. The picker's own parts
  // (its inputs, labels, icons and calendar) are inside.
  dismiss = () => {
    if (!this.context.isOpen) {
      return;
    }

    // The machine leaves the calendar open on a click outside while a range's
    // end is still to pick: Escape closes it, and the input has lost focus.
    if (this.state === DatePickerState.SELECTING_END) {
      this.#send(DatePickerEvent.ESCAPE_KEY);
      this.#send(DatePickerEvent.INPUT_BLUR);

      return;
    }

    this.#send(DatePickerEvent.OUTSIDE_CLICK);
  };

  // Escape closes the calendar from anywhere, as in React. Inside the picker
  // `handleKeydown` has it.
  watchEscape = modifier((element: HTMLElement) => {
    const onKeydown = (event: KeyboardEvent) => {
      if (
        event.key === 'Escape' &&
        this.context.isOpen &&
        !element.contains(event.target as Node)
      ) {
        event.preventDefault();
        this.#send(DatePickerEvent.ESCAPE_KEY);
      }
    };

    document.addEventListener('keydown', onKeydown);

    return () => document.removeEventListener('keydown', onKeydown);
  });

  // Carbon's machine takes these once, so a change after the first render is
  // put in its context, once the render that changed it is done.
  configure = modifier<{
    Element: HTMLElement;
    Args: {
      Named: {
        datePickerType: DatePickerType;
        dateFormat: string;
        minDate?: string;
        maxDate?: string;
        readOnly: boolean;
        closeOnSelect: boolean;
      };
    };
  }>(
    (
      _element,
      _positional,
      { datePickerType, dateFormat, minDate, maxDate, readOnly, closeOnSelect },
    ) =>
      afterRender(this, () => {
        const current = this.#machine.getContext();
        const min = parseDateToPlainDate(minDate);
        const max = parseDateToPlainDate(maxDate);

        if (
          current.mode === datePickerType &&
          current.dateFormat === dateFormat &&
          current.isReadonly === readOnly &&
          current.closeOnSelect === closeOnSelect &&
          areDatesEqual(current.minDate, min) &&
          areDatesEqual(current.maxDate, max)
        ) {
          return;
        }

        // A calendar that open can't be read-only, and one picking a range's
        // end can't go on once there is no range.
        if (current.isOpen && (readOnly || current.mode !== datePickerType)) {
          this.#send(DatePickerEvent.ESCAPE_KEY);
        }

        this.#machine.updateContext({
          mode: datePickerType,
          dateFormat,
          isReadonly: readOnly,
          minDate: min,
          maxDate: max,
          closeOnSelect,
          ...(datePickerType === 'range' ? {} : { endDate: null }),
        });
        this.context = this.#machine.getContext();
        this.#notifyChange();
      }),
  );

  <template>
    {{! eslint-disable-next-line ember/template-no-invalid-interactive -- the keydown is for the keys of the inputs and the calendar inside ~}}
    <div
      class="cds--date-picker cds--date-picker--next
        {{concat 'cds--date-picker--' this.datePickerType}}
        {{if @light 'cds--date-picker--light'}}
        {{if @short 'cds--date-picker--short'}}
        {{if this.context.isOpen 'cds--date-picker--open'}}"
      ...attributes
      {{captureElement this.setRoot}}
      {{on "keydown" this.handleKeydown}}
      {{this.watchEscape}}
      {{closeOnOutsideClick this.dismiss capture=true}}
      {{this.configure
        datePickerType=this.datePickerType
        dateFormat=this.dateFormat
        minDate=@minDate
        maxDate=@maxDate
        readOnly=this.readOnly
        closeOnSelect=this.closeOnSelect
      }}
    >
      {{~yield (component PreviewDatePickerInput picker=this)~}}
      {{#if this.showCalendar}}
        <div class="cds--date-picker__calendar-container">
          <Calendar
            @context={{this.context}}
            @locale={{this.locale}}
            @onDateSelect={{this.selectDate}}
            @onNavigate={{this.navigate}}
          />
        </div>
      {{/if}}
      <span
        class="cds--ember-preview-date-picker__exit"
        tabindex="-1"
        aria-hidden="true"
        {{captureElement this.setExit}}
        {{on "focus" this.handleExitFocus}}
      ></span>
    </div>
  </template>
}
