/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import type { Plugin } from 'flatpickr/dist/types/options';
import type { Instance as FlatpickrInstance } from 'flatpickr/dist/types/instance';

interface Inputs {
  start: HTMLInputElement;
  end?: HTMLInputElement;
}

/**
 * The keyboard and blur handling of Carbon React's `fixEventsPlugin`. Its
 * listeners capture, so they run before flatpickr's own on the inputs.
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
      fp.setDate(
        end ? [start.value, end.value] : [start.value],
        true,
        fp.config.dateFormat,
      );

    const handleKeydown = (event: KeyboardEvent) => {
      if (event.target !== start && event.target !== end) return;
      if (event.key === 'Enter') {
        setTypedDates();
        event.stopPropagation();
        if (event.target === end && fp.config.closeOnSelect) {
          closeAfterFrame(fp);
        }
      } else if (event.key === 'ArrowDown') {
        event.preventDefault();
        // A read-only picker has no calendar to show.
        if (!readOnly) fp.open();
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
      if (!end || event.target !== end) return;
      const typed = parse(end.value);
      const selectedEnd = fp.selectedDates[1];
      if (
        selectedEnd &&
        typed &&
        new Date(selectedEnd).setHours(0, 0, 0, 0) !==
          new Date(typed).setHours(0, 0, 0, 0)
      ) {
        setTypedDates();
      }
      if (fp.selectedDates.length === 1 && typed) setTypedDates();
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
 * Carbon React's own keyboard handling around flatpickr: Tab and Shift+Tab
 * between the inputs and the calendar, Escape, and typing a date. Returns
 * the teardown.
 */
export function bindKeyboard(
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
    if (readOnly || event.key !== 'Tab') return;

    if (event.shiftKey) {
      if (calendar.isOpen && event.target === start) calendar.close();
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

    event.preventDefault();
    calendarContainer.classList.add('open');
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
    if (event.key === 'Escape') event.stopPropagation();
    if (event.key !== 'Tab') return;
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
    if (!value) return;
    const { dateFormat } = calendar.config;
    const selected = calendar.selectedDates[0];
    if (selected && calendar.formatDate(selected, dateFormat) === value) return;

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

  // As Carbon React, for IBM's Equal Access Accessibility Checker.
  calendarContainer.setAttribute('role', 'application');
  calendarContainer.setAttribute('aria-label', 'calendar-container');

  for (const input of [start, end]) {
    input?.addEventListener('keydown', handleInputKeydown);
    input?.addEventListener('keypress', handleKeypress);
  }
  start.addEventListener('input', handleInput);
  calendarContainer.addEventListener('keydown', handleCalendarKeydown);

  return () => {
    for (const input of [start, end]) {
      input?.removeEventListener('keydown', handleInputKeydown);
      input?.removeEventListener('keypress', handleKeypress);
    }
    start.removeEventListener('input', handleInput);
    calendarContainer.removeEventListener('keydown', handleCalendarKeydown);
  };
}
