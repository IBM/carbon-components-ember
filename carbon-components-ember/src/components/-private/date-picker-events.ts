/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import baseRangePlugin from 'flatpickr/dist/plugins/rangePlugin';
import { stopKey } from '../../utils/keyboard.ts';

import type { DateOption, Hook, Plugin } from 'flatpickr/dist/types/options';
import type { Instance as FlatpickrInstance } from 'flatpickr/dist/types/instance';

interface Inputs {
  start: HTMLInputElement;
  end?: HTMLInputElement;
}

const typedDates = ({ start, end }: Inputs) =>
  end ? [start.value, end.value] : [start.value];

const settingAsFocusLeaves = new WeakSet<FlatpickrInstance>();
// Writes a range's selected dates in its inputs, and remembers them.
const writeRange = new WeakMap<FlatpickrInstance, () => void>();

/** Sets the dates of a calendar and its inputs, without calling `@onChange`. */
export function setDates(
  fp: FlatpickrInstance,
  dates: DateOption | DateOption[] | null | undefined,
) {
  fp.setDate(dates ?? [], false);
  writeRange.get(fp)?.();
}

/**
 * flatpickr's range plugin, which focuses the end input after a change
 * made while it last had focus, except for dates set as focus leaves.
 */
export function rangePlugin(end: HTMLInputElement): Plugin {
  const factory = baseRangePlugin({ input: end });

  return (fp) => {
    const plugin = factory(fp);
    const onReady = plugin.onReady as Hook;
    const onChange = plugin.onChange as Hook;
    let endFocused = false;
    let range: Date[] = [];

    const write = () => {
      range = [...fp.selectedDates];
      const [start, last] = range.map((date) =>
        fp.formatDate(date, fp.config.dateFormat),
      );

      fp._input.value = start ?? '';
      end.value = last ?? '';
    };

    writeRange.set(fp, write);

    plugin.onReady = (...args: Parameters<Hook>) => {
      fp._bind(fp._input, 'focus', () => (endFocused = false));
      fp._bind(end, ['focus', 'click'], () => (endFocused = true));
      onReady(...args);
    };

    // As flatpickr's, one date set in a range replaces the start or the end,
    // whichever had focus last. Its own takes the other from before the last
    // `@value`.
    plugin.onValueUpdate = () => {
      const [date, second] = fp.selectedDates;
      const [start, last] = range;

      if (date && !second && start && last) {
        const [from, to] = endFocused ? [start, date] : [date, last];

        fp.setDate(from > to ? [date, date] : [from, to], false);
      }

      write();
    };

    plugin.onChange = (...args: Parameters<Hook>) => {
      // Clearing them doesn't update the value.
      if (!fp.selectedDates.length) {
        write();
      }

      if (!settingAsFocusLeaves.has(fp)) {
        onChange(...args);
      }
    };

    return plugin;
  };
}

// Sets dates as focus leaves the picker, so it stays where it went.
function asFocusLeaves(fp: FlatpickrInstance, set: () => void) {
  settingAsFocusLeaves.add(fp);

  try {
    set();
  } finally {
    settingAsFocusLeaves.delete(fp);
  }
}

/**
 * The keyboard and blur handling of Carbon React's `fixEventsPlugin`. Its
 * keydown listener captures, so it runs before flatpickr's own on the inputs.
 *
 * It also stands in for two of flatpickr's own, which DatePicker's config
 * turns off: setting the start date as it loses focus, which flatpickr does
 * in the middle of a render that removes the input, and closing the calendar
 * as focus or a press goes elsewhere, which drops a range's start date and
 * sets a typed one without calling `@onChange`.
 */
export function fixEventsPlugin({
  start,
  end,
  readOnly,
  allowInput,
  closeAfterFrame,
  afterBlur,
  afterRender,
}: Inputs & {
  readOnly: boolean;
  allowInput: boolean;
  // Carbon React closes the calendar a frame after an Enter in the end input.
  closeAfterFrame: (calendar: FlatpickrInstance) => void;
  // These run the callback once any render is done, which can be what moved
  // focus. `afterBlur` doesn't if that took the input away.
  afterBlur: (event: FocusEvent, callback: () => void) => void;
  afterRender: (callback: () => void) => void;
}): Plugin {
  return (fp) => {
    const parse = (value: string) => fp.parseDate(value, fp.config.dateFormat);

    // Just the typed dates: without the ones set before, one of a range would
    // bring the other back.
    const setTypedDates = (dates = typedDates({ start, end })) => {
      setDates(fp, []);
      fp.setDate(dates, true, fp.config.dateFormat);
    };

    const handleKeydown = (event: KeyboardEvent) => {
      if (event.target !== start && event.target !== end) {
        return;
      }

      if (event.key === 'Enter') {
        // Clearing the start clears the end, as when it loses focus.
        setTypedDates(
          event.target === start && !start.value.trim() ? [] : undefined,
        );
        event.stopPropagation();

        if (event.target === end && fp.config.closeOnSelect) {
          closeAfterFrame(fp);
        }
      } else if (event.key === 'Tab') {
        // Before it moves into the calendar, which draws the days again.
        setTyped();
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
      } else if (!fp.config.allowInput) {
        // flatpickr would clear the date on Backspace and Delete.
        event.stopPropagation();
        event.preventDefault();
      }
    };

    let released = false;

    // Text that isn't a date waits as typed.
    const isEndTyped = () => {
      const selected = fp.selectedDates[1];

      if (!end) {
        return false;
      }

      if (!end.value.trim()) {
        return !!selected;
      }

      const typed = parse(end.value);

      return (
        !!typed &&
        new Date(selected ?? NaN).setHours(0, 0, 0, 0) !==
          new Date(typed).setHours(0, 0, 0, 0)
      );
    };

    // Sets the dates typed since the last ones. A new start keeps the end, and
    // none clears it.
    const setTyped = () => {
      const [selected, selectedEnd] = fp.selectedDates;
      const written = selected
        ? fp.formatDate(selected, fp.config.dateFormat)
        : '';

      if (!allowInput) {
        return;
      }

      if (start.value.trimEnd() === written) {
        if (selected && isEndTyped()) {
          asFocusLeaves(fp, setTypedDates);
        }

        return;
      }

      const typed = parse(start.value);

      asFocusLeaves(fp, () => {
        if (!typed || !fp.isEnabled(typed, false)) {
          fp.setDate([start.value], true, fp.config.dateFormat);
        } else if (isEndTyped()) {
          setTypedDates();
        } else {
          const last = selectedEnd && typed > selectedEnd ? typed : selectedEnd;

          fp.setDate(last ? [typed, last] : [typed], true);
        }
      });
    };

    const handleBlur = (event: FocusEvent) => {
      const { relatedTarget } = event;

      // A press on a day needs it to stay, and setting the dates draws the
      // days again. They're set once focus leaves the calendar.
      if (
        relatedTarget instanceof Node &&
        fp.calendarContainer.contains(relatedTarget)
      ) {
        return;
      }

      // Before the other input's focus says which of the dates is edited.
      if (relatedTarget === start || relatedTarget === end) {
        setTyped();
      } else {
        afterBlur(event, () => {
          if (!released) {
            setTyped();
          }
        });
      }
    };

    let isOutside = false;

    const closeOutside = (event: Event) => {
      const [target] = event.composedPath();
      const parts = [start, end, fp.calendarContainer];

      isOutside =
        target instanceof Node && !parts.some((part) => part?.contains(target));

      if (isOutside && fp.isOpen) {
        afterRender(() => {
          if (isOutside && !released && fp.isOpen) {
            setTyped();
            fp.close();
          }
        });
      }
    };

    const release = () => {
      released = true;

      for (const input of [start, end]) {
        input?.removeEventListener('keydown', handleKeydown, true);
        input?.removeEventListener('blur', handleBlur);
      }

      document.removeEventListener('mousedown', closeOutside);
      document.removeEventListener('focus', closeOutside, true);
    };

    const init = () => {
      // Off until now, so flatpickr didn't add its own blur listener.
      fp.config.allowInput = allowInput;

      for (const input of [start, end]) {
        input?.addEventListener('keydown', handleKeydown, true);
        input?.addEventListener('blur', handleBlur);
      }

      document.addEventListener('mousedown', closeOutside);
      document.addEventListener('focus', closeOutside, true);
    };

    return { onReady: [init], onDestroy: [release] };
  };
}

/**
 * Carbon React's own event handling around flatpickr: Tab and Shift+Tab
 * between the inputs and the calendar, Escape, and typing a date. Returns the
 * teardown.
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
