/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import baseRangePlugin from 'flatpickr/dist/plugins/rangePlugin';
import { stopKey } from '../../utils/keyboard.ts';

import type { Hook, Plugin } from 'flatpickr/dist/types/options';
import type { Instance as FlatpickrInstance } from 'flatpickr/dist/types/instance';

interface Inputs {
  start: HTMLInputElement;
  end?: HTMLInputElement;
}

const typedDates = ({ start, end }: Inputs) =>
  end ? [start.value, end.value] : [start.value];

const settingAsFocusLeaves = new WeakSet<FlatpickrInstance>();

/**
 * flatpickr's range plugin, which focuses the end input after a change
 * made while it last had focus, except for dates set as focus leaves.
 */
export function rangePlugin(end: HTMLInputElement): Plugin {
  const factory = baseRangePlugin({ input: end });

  return (fp) => {
    const plugin = factory(fp);
    const onChange = plugin.onChange as Hook;

    plugin.onChange = (...args: Parameters<Hook>) => {
      // Once no dates are left it still runs, to reset, and focuses the end
      // input again.
      if (!settingAsFocusLeaves.has(fp) || !fp.selectedDates.length) {
        onChange(...args);
      }
    };

    return plugin;
  };
}

// Sets dates as focus leaves the picker, so it stays where it went.
function setDatesAsFocusLeaves(fp: FlatpickrInstance, dates: string[]) {
  settingAsFocusLeaves.add(fp);

  try {
    fp.setDate(dates, true, fp.config.dateFormat);
  } finally {
    settingAsFocusLeaves.delete(fp);
  }
}

/**
 * The keyboard and blur handling of Carbon React's `fixEventsPlugin`. Its
 * listeners capture, so they run before flatpickr's own on the inputs. Its
 * outside-click handling is `closeOnOutsideClick` on the picker.
 */
export function fixEventsPlugin({
  start,
  end,
  readOnly,
  closeAfterFrame,
}: Inputs & {
  readOnly: boolean;
  // Carbon React closes the calendar a frame after an Enter in the end input.
  closeAfterFrame: (calendar: FlatpickrInstance) => void;
}): Plugin {
  return (fp) => {
    const parse = (value: string) => fp.parseDate(value, fp.config.dateFormat);
    const setTypedDates = () =>
      fp.setDate(typedDates({ start, end }), true, fp.config.dateFormat);

    const handleKeydown = (event: KeyboardEvent) => {
      if (event.target !== start && event.target !== end) {
        return;
      }

      if (event.key === 'Enter') {
        setTypedDates();
        event.stopPropagation();

        if (event.target === end && fp.config.closeOnSelect) {
          closeAfterFrame(fp);
        }
      } else if (event.key === 'ArrowDown') {
        event.preventDefault();

        // A read-only picker has no calendar to show.
        if (!readOnly) {
          fp.open();
        }
      } else if (event.key === 'Escape') {
        // Closes only the calendar, so a dialog it's in stays open.
        if (fp.isOpen) {
          fp.close();
          event.stopPropagation();
          event.preventDefault();
        }
      } else if (!fp.config.allowInput && event.key !== 'Tab') {
        // flatpickr would clear the date on Backspace and Delete.
        event.stopPropagation();
        event.preventDefault();
      }
    };

    // flatpickr doesn't apply a date typed in the end input when it loses
    // focus.
    const handleBlur = (event: FocusEvent) => {
      if (!end || event.target !== end) {
        return;
      }

      // Into the calendar, focus goes back to the end input, as the dates
      // redraw the day it went to.
      const { relatedTarget } = event;
      const setDates =
        relatedTarget instanceof Node &&
        fp.calendarContainer.contains(relatedTarget)
          ? setTypedDates
          : () => setDatesAsFocusLeaves(fp, typedDates({ start, end }));
      const typed = parse(end.value);
      const selectedEnd = fp.selectedDates[1];

      if (
        selectedEnd &&
        typed &&
        new Date(selectedEnd).setHours(0, 0, 0, 0) !==
          new Date(typed).setHours(0, 0, 0, 0)
      ) {
        setDates();
      }

      if (fp.selectedDates.length === 1 && typed) {
        setDates();
      }
    };

    const release = () => {
      start.removeEventListener('keydown', handleKeydown, true);
      end?.removeEventListener('keydown', handleKeydown, true);
      end?.removeEventListener('blur', handleBlur, true);
    };

    const init = () => {
      release();
      start.addEventListener('keydown', handleKeydown, true);
      end?.addEventListener('keydown', handleKeydown, true);
      end?.addEventListener('blur', handleBlur, true);
    };

    return { onReady: [init], onDestroy: [release] };
  };
}

/**
 * Carbon React's own event handling around flatpickr: Tab and Shift+Tab
 * between the inputs and the calendar, Escape, typing a date, and keeping
 * the start date when the calendar closes. Returns the teardown.
 */
export function bindEvents(
  calendar: FlatpickrInstance,
  {
    start,
    end,
    datePickerType,
    readOnly,
    closeOnSelect,
  }: Inputs & {
    datePickerType: 'single' | 'range';
    readOnly: boolean;
    closeOnSelect: boolean;
  },
) {
  const { calendarContainer } = calendar;
  // The input focus goes back to from the calendar.
  let lastFocused: HTMLInputElement | undefined;

  const handleInputKeydown = (event: KeyboardEvent) => {
    if (readOnly || event.key !== 'Tab') {
      return;
    }

    if (event.shiftKey) {
      if (calendar.isOpen && event.target === start) {
        calendar.close();
      }

      return;
    }

    // Tab from a range's start date goes to its end date before the calendar.
    if (
      datePickerType === 'range' &&
      event.target === start &&
      calendar.selectedDates.length === 1 &&
      end &&
      !end.disabled
    ) {
      event.preventDefault();
      end.focus();
      lastFocused = end;

      return;
    }

    // Opened, not only shown as Carbon React does, so an outside click closes
    // it. flatpickr keeps it closed while the start date is disabled, and Tab
    // leaves the picker then.
    calendar.open();

    if (!calendar.isOpen) {
      return;
    }

    event.preventDefault();
    const target =
      (calendarContainer.querySelector('.selected') &&
        calendar.selectedDateElem) ||
      (calendarContainer.querySelector('.today') && calendar.todayDateElem) ||
      calendarContainer.querySelector<HTMLElement>(
        '.flatpickr-day[tabindex]',
      ) ||
      calendarContainer;

    target.focus();
    lastFocused = event.target === end ? end : start;
  };

  const handleCalendarKeydown = (event: KeyboardEvent) => {
    // flatpickr has closed the calendar; a Modal it's in stays open.
    if (event.key === 'Escape') {
      stopKey(event);
    }

    if (event.key !== 'Tab') {
      return;
    }

    const lastInput = datePickerType === 'range' && end ? end : start;

    if (event.shiftKey) {
      event.preventDefault();
      (lastFocused ?? start).focus();
    } else if (lastFocused === lastInput) {
      // Tab then leaves the picker from its last input.
      lastInput.focus();
      calendar.close();
    } else {
      event.preventDefault();
      lastInput.focus();
    }
  };

  // Sets a fully typed date in a single picker as it's typed.
  const handleInput = (event: Event) => {
    if (
      readOnly ||
      datePickerType !== 'single' ||
      !calendar.config.allowInput
    ) {
      return;
    }

    const { value } = event.target as HTMLInputElement;

    if (!value) {
      return;
    }

    const { dateFormat } = calendar.config;
    const selected = calendar.selectedDates[0];

    if (selected && calendar.formatDate(selected, dateFormat) === value) {
      return;
    }

    const { errorHandler } = calendar.config;
    let parsed: Date | undefined;

    try {
      // A partly typed date doesn't parse; that's expected.
      calendar.config.errorHandler = () => {};

      parsed = calendar.parseDate(value, dateFormat);
    } finally {
      calendar.config.errorHandler = errorHandler;
    }

    if (
      parsed &&
      calendar.isEnabled(parsed, false) &&
      calendar.formatDate(parsed, dateFormat) === value
    ) {
      calendar.setDate(parsed, true);
    }
  };

  const handleKeypress = (event: KeyboardEvent) => {
    if (
      event.key === 'Enter' &&
      closeOnSelect &&
      datePickerType === 'single' &&
      calendar.isOpen
    ) {
      calendar.close();
    }
  };

  // A click outside a range with a typed start date makes flatpickr drop
  // its dates; the start date it had is put back.
  let lastStartValue = '';
  let released = false;

  const handleChange = () => {
    lastStartValue = start.value;
  };

  const handleClose = (selectedDates: Date[]) => {
    // flatpickr empties the start input after it closes.
    queueMicrotask(() => {
      if (released || !lastStartValue || !selectedDates[0] || start.value) {
        return;
      }

      start.value = lastStartValue;
      setDatesAsFocusLeaves(calendar, typedDates({ start, end }));
    });
  };

  // As Carbon React, for IBM's Equal Access Accessibility Checker.
  calendarContainer.setAttribute('role', 'application');
  calendarContainer.setAttribute('aria-label', 'calendar-container');

  for (const input of [start, end]) {
    input?.addEventListener('keydown', handleInputKeydown);
    input?.addEventListener('keypress', handleKeypress);
  }

  start.addEventListener('input', handleInput);
  start.addEventListener('change', handleChange);
  calendarContainer.addEventListener('keydown', handleCalendarKeydown);
  calendar.config.onClose.push(handleClose);

  return () => {
    released = true;

    for (const input of [start, end]) {
      input?.removeEventListener('keydown', handleInputKeydown);
      input?.removeEventListener('keypress', handleKeypress);
    }

    start.removeEventListener('input', handleInput);
    start.removeEventListener('change', handleChange);
    calendarContainer.removeEventListener('keydown', handleCalendarKeydown);
    calendar.config.onClose = calendar.config.onClose.filter(
      (hook) => hook !== handleClose,
    );
  };
}
