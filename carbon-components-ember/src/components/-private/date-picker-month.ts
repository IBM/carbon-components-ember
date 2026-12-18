/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { datePartsOrder } from '@carbon/utilities';

import type { Plugin } from 'flatpickr/dist/types/options';
import type { Instance as FlatpickrInstance } from 'flatpickr/dist/types/instance';

const monthName = (fp: FlatpickrInstance) =>
  fp.l10n.months.longhand[fp.currentMonth] ?? '';

/** Shows the calendar's current month, as Carbon React's `updateCurrentMonth`. */
export function updateCurrentMonth(fp: FlatpickrInstance) {
  for (const month of fp.monthElements ?? []) {
    month.textContent = monthName(fp);
  }
}

// Flatpickr's locale keys that aren't language tags: Intl rejects the first
// two and reads the others as the browser's language.
const LANGUAGE_TAGS: Record<string, string> = {
  zh_tw: 'zh-TW',
  uz_latn: 'uz-Latn',
  at: 'de-AT',
  gr: 'el',
  kz: 'kk',
  vn: 'vi',
  default: 'en',
};

/**
 * Carbon React's `carbonFlatpickrMonthSelectPlugin`: the calendar's header
 * shows the month as text, before or after the year as the locale writes
 * them, rather than flatpickr's month `<select>`.
 */
export function monthTextPlugin(locale: string): Plugin {
  const monthFirst = datePartsOrder.isMonthFirst(
    LANGUAGE_TAGS[locale] ?? locale,
  );

  return (fp) => ({
    onReady: [
      () => {
        if (!fp.monthElements) {
          return;
        }

        const months = fp.monthElements.map((select) => {
          select.remove();
          const month = fp._createElement<HTMLSpanElement>('span', 'cur-month');
          const year = fp.yearElements[0]?.closest('.numInputWrapper');
          const header = year?.closest('.flatpickr-current-month');

          if (year && header) {
            if (monthFirst) {
              header.insertBefore(month, year);
            } else {
              header.append(month);
            }
          }

          return month;
        });

        fp.monthElements.splice(0, fp.monthElements.length, ...months);
        updateCurrentMonth(fp);
        fp.loadedPlugins.push('carbonFlatpickrMonthSelectPlugin');
      },
    ],
    onMonthChange: () => updateCurrentMonth(fp),
    // A year past @minDate or @maxDate moves the month too, without
    // onMonthChange.
    onYearChange: () => updateCurrentMonth(fp),
    onValueUpdate: () => updateCurrentMonth(fp),
    onOpen: () => updateCurrentMonth(fp),
  });
}
