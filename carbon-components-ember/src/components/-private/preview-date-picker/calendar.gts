/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { cached, tracked } from '@glimmer/tracking';
import {
  DatePickerEvent,
  comparePlainDates,
  generateCalendarGrid,
  getFullDateLabel,
  getMonthYearLabel,
  getWeekdayLabels,
} from '@carbon/utilities/date-picker';
import ChevronLeft from '../../icons/chevron-left.ts';
import ChevronRight from '../../icons/chevron-right.ts';
import { textDefaults } from '../../../utils/translator.ts';

import type { DatePickerContext } from '@carbon/utilities/date-picker';

export interface CalendarSignature {
  Element: HTMLDivElement;
  Args: {
    /** The date picker's state machine context. */
    context: DatePickerContext;
    /** BCP 47 locale tag for the month, weekday and day labels. */
    locale: string;
    /** Called with the date a day button was clicked for. */
    onDateSelect: (date: Temporal.PlainDate) => void;
    /** Called with the state machine event for a month button. */
    onNavigate: (event: DatePickerEvent) => void;
  };
}

interface Day {
  id: string;
  date: Temporal.PlainDate;
  label: string;
  isCurrentMonth: boolean;
  isDisabled: boolean;
  isToday: boolean;
}

const isBefore = (one: Temporal.PlainDate, other: Temporal.PlainDate) =>
  comparePlainDates(one, other) < 0;
const isSame = (
  one: Temporal.PlainDate | null,
  other: Temporal.PlainDate | null,
) => !!one && !!other && comparePlainDates(one, other) === 0;

/**
 * The calendar of `PreviewDatePicker`, as Carbon React's `Calendar`: the
 * month and its buttons, the weekdays and a grid of six weeks. The picker's
 * state machine decides what's focused and selected, and what a key does.
 */
export default class Calendar extends Component<CalendarSignature> {
  // The day the pointer is over, which previews a range's end.
  @tracked hovered: Temporal.PlainDate | null = null;

  defaultText = textDefaults(this, 'preview-date-picker', {
    calendar: 'Calendar',
    'previous-month': 'Previous month',
    'next-month': 'Next month',
  });

  get viewDate() {
    return this.args.context.viewDate;
  }

  get monthYear() {
    return this.viewDate
      ? getMonthYearLabel(this.viewDate, this.args.locale)
      : '';
  }

  get weekdays() {
    return getWeekdayLabels(this.args.locale);
  }

  @cached
  get days(): Day[] {
    const { viewDate, minDate, maxDate } = this.args.context;
    const { locale } = this.args;

    if (!viewDate) {
      return [];
    }

    return generateCalendarGrid(viewDate, minDate, maxDate)
      .flat()
      .map((day) => ({
        ...day,
        id: day.date.toString(),
        label: getFullDateLabel(day.date, locale),
      }));
  }

  previous = () => {
    this.args.onNavigate(DatePickerEvent.PREV_MONTH);
  };

  next = () => {
    this.args.onNavigate(DatePickerEvent.NEXT_MONTH);
  };

  select = (day: Day) => {
    if (!day.isDisabled) {
      this.args.onDateSelect(day.date);
    }
  };

  // A day takes no focus from the input when it's pressed, as in React.
  keepFocus = (event: MouseEvent) => {
    event.preventDefault();
  };

  // Only a range with a start and no end previews its end under the pointer.
  hover = (day: Day) => {
    const { mode, startDate, endDate } = this.args.context;

    if (mode === 'range' && startDate && !endDate) {
      this.hovered = day.date;
    }
  };

  leave = () => {
    this.hovered = null;
  };

  isSelected = (day: Day) => {
    const { startDate, endDate } = this.args.context;

    return isSame(day.date, startDate) || isSame(day.date, endDate);
  };

  isInRange = (day: Day) => {
    const { mode, startDate, endDate, minDate, maxDate, focusedDate } =
      this.args.context;
    const { date } = day;

    if (mode !== 'range' || !startDate) {
      return false;
    }

    if (endDate) {
      return isBefore(startDate, date) && isBefore(date, endDate);
    }

    // With no end yet, the range runs to the day the pointer or the keyboard
    // is on, unless it's disabled.
    const preview = this.hovered ?? focusedDate;

    if (
      !preview ||
      (minDate && isBefore(preview, minDate)) ||
      (maxDate && isBefore(maxDate, preview))
    ) {
      return false;
    }

    const [first, last] = isBefore(startDate, preview)
      ? [startDate, preview]
      : [preview, startDate];

    return !isBefore(date, first) && !isBefore(last, date);
  };

  isFocused = (day: Day) => isSame(day.date, this.args.context.focusedDate);

  dayClasses = (day: Day) => {
    const view = this.viewDate;
    const classes = ['cds--date-picker__day'];

    if (day.isToday) {
      classes.push('today');
    }

    if (this.isSelected(day)) {
      classes.push('selected');
    }

    if (this.isInRange(day)) {
      classes.push('inRange');
    }

    if (view && !day.isCurrentMonth) {
      // By year too, as December comes after the January it follows.
      const months = (date: Temporal.PlainDate) => date.year * 12 + date.month;

      classes.push(
        months(day.date) < months(view) ? 'prevMonthDay' : 'nextMonthDay',
      );
    }

    if (day.isDisabled) {
      classes.push('disabled');
    }

    if (this.isFocused(day)) {
      classes.push('focused');
    }

    return classes.join(' ');
  };

  <template>
    {{#if this.viewDate}}
      <div
        class="cds--date-picker__calendar"
        role="grid"
        aria-label={{this.defaultText "calendar"}}
        tabindex="0"
        ...attributes
      >
        <div class="cds--date-picker__month">
          {{! eslint-disable-next-line ember/template-no-nested-interactive -- the grid is Carbon React's markup }}
          <button
            type="button"
            class="cds--date-picker__month-nav"
            aria-label={{this.defaultText "previous-month"}}
            {{on "click" this.previous}}
          ><ChevronLeft @size="16" /></button>
          <div class="cds--date-picker__current-month">{{this.monthYear}}</div>
          {{! eslint-disable-next-line ember/template-no-nested-interactive -- the grid is Carbon React's markup }}
          <button
            type="button"
            class="cds--date-picker__month-nav"
            aria-label={{this.defaultText "next-month"}}
            {{on "click" this.next}}
          ><ChevronRight @size="16" /></button>
        </div>
        <div class="cds--date-picker__weekdays">
          {{#each this.weekdays as |weekday|}}
            <div
              class="cds--date-picker__weekday"
              title={{weekday}}
            >{{weekday}}</div>
          {{/each}}
        </div>
        <div class="cds--date-picker__days">
          {{#each this.days key="id" as |day|}}
            {{! eslint-disable-next-line ember/template-no-nested-interactive -- the grid is Carbon React's markup }}
            <button
              type="button"
              class={{this.dayClasses day}}
              disabled={{day.isDisabled}}
              aria-label={{day.label}}
              aria-pressed={{if (this.isSelected day) "true"}}
              aria-current={{if day.isToday "date"}}
              tabindex={{if (this.isFocused day) "0" "-1"}}
              {{! eslint-disable-next-line ember/template-no-pointer-down-event-binding -- it keeps focus in the input, see keepFocus }}
              {{on "mousedown" this.keepFocus}}
              {{on "mouseenter" (fn this.hover day)}}
              {{on "mouseleave" this.leave}}
              {{on "click" (fn this.select day)}}
            >{{day.date.day}}</button>
          {{/each}}
        </div>
      </div>
    {{/if}}
  </template>
}
