/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

// Carbon React's NumberInput helpers for `type="text"`, as they are in its
// NumberInput module, except that they take Persian digits and the Arabic
// decimal separator, which React's reject.

export const getSeparators = (locale: string) => {
  const numberWithGroupAndDecimal = 1234567.89;

  const formatted = new Intl.NumberFormat(locale).format(
    numberWithGroupAndDecimal,
  );

  // Comprehensive Unicode digit pattern that includes all common numeral systems
  // supported by Intl.NumberFormat across different locales
  const digitPattern =
    '[' +
    '\\u0030-\\u0039' + // Western
    '\\u0660-\\u0669' + // Eastern Arabic
    '\\u06F0-\\u06F9' + // Persian
    '\\u0966-\\u096F' + // Devanagari
    '\\u09E6-\\u09EF' + // Bengali
    '\\uFF10-\\uFF19' + // Fullwidth Japanese ０-９
    '一二三四五六七八九〇零' + // Kanji digits
    ']';

  // Non-digit pattern that excludes ALL digit types (not just ASCII 0-9)
  const nonDigitPattern =
    '[^' +
    '\\u0030-\\u0039' + // Western
    '\\u0660-\\u0669' + // Eastern Arabic
    '\\u06F0-\\u06F9' + // Persian
    '\\u0966-\\u096F' + // Devanagari
    '\\u09E6-\\u09EF' + // Bengali
    '\\uFF10-\\uFF19' + // Fullwidth Japanese ０-９
    '一二三四五六七八九〇零' + // Kanji digits
    ']+';

  // Extract separators using regex that handles all numeral systems
  // Use nonDigitPattern instead of \D+ to correctly identify separators
  const regex = new RegExp(
    `(${nonDigitPattern})${digitPattern}{3}(${nonDigitPattern})${digitPattern}{2}$`,
  );
  const match = formatted.match(regex);

  if (match) {
    const groupSeparator = match[1];
    const decimalSeparator = match[2];

    return { groupSeparator, decimalSeparator };
  } else {
    return { groupSeparator: null, decimalSeparator: null };
  }
};

// Normalizes all Unicode minus variants to ASCII hyphen-minus (-)
const normalizeMinus = (value: string) =>
  value.replace(/[\u2212\u2012\u2013\u2014\uFE63\uFF0D]/g, '-');

const normalizeNumericInput = (value: string) =>
  value
    // Remove bidi / direction control characters (Arabic keyboards)
    .replace(/[\u061C\u200E\u200F\u202A-\u202E\u2066-\u2069]/g, '')
    // Normalize Unicode minus variants to ASCII "-"
    .replace(/[\u2212\u2012\u2013\u2014\uFE63\uFF0D]/g, '-');

/**
 * Converts a string with any Unicode numeral system to a JavaScript number.
 * Handles all numeral systems supported by Intl.NumberFormat.
 *
 * @param {string} input - The input string with numerals in any Unicode system
 * @param {string} locale - The locale for parsing separators
 * @returns {number} The parsed number, or NaN if invalid
 */
export const parseNumberWithLocale = (
  input: string,
  locale: string,
): number => {
  // Handle empty, null, or undefined inputs
  if (input === '' || input === undefined || input === null) {
    return NaN;
  }

  input = normalizeNumericInput(input);

  const { groupSeparator, decimalSeparator } = getSeparators(locale);

  // Kanji digit map
  const kanjiMap: Record<string, string> = {
    零: '0',
    〇: '0',
    一: '1',
    二: '2',
    三: '3',
    四: '4',
    五: '5',
    六: '6',
    七: '7',
    八: '8',
    九: '9',
  };

  const digitRanges = [
    { start: 0x0030, end: 0x0039, base: 0x0030 },
    { start: 0x0660, end: 0x0669, base: 0x0660 },
    { start: 0x06f0, end: 0x06f9, base: 0x06f0 },
    { start: 0x0966, end: 0x096f, base: 0x0966 },
    { start: 0x09e6, end: 0x09ef, base: 0x09e6 },
    { start: 0xff10, end: 0xff19, base: 0xff10 },
  ];

  let normalized = Array.from(input)
    .map((char) => {
      // Preserve scientific notation characters
      if (char === 'e' || char === 'E' || char === '+' || char === '-') {
        return char;
      }

      // Check Kanji first
      if (kanjiMap[char] !== undefined) {
        return kanjiMap[char];
      }

      const code = char.charCodeAt(0);

      for (const range of digitRanges) {
        if (code >= range.start && code <= range.end) {
          return String(code - range.start);
        }
      }

      return char;
    })
    .join('');

  // Remove grouping separators
  if (groupSeparator) {
    if (groupSeparator?.trim() === '') {
      normalized = normalized?.replace(/[\u00A0\u202F\s]/g, '');
    } else {
      if (decimalSeparator !== ',' && decimalSeparator !== '٬') {
        normalized = normalized?.replace(/[,٬]/g, '');
      }

      if (groupSeparator !== ',' && groupSeparator !== '٬') {
        const escaped = groupSeparator?.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

        normalized = normalized?.replace(new RegExp(escaped, 'g'), '');
      }
    }
  }

  normalized = normalized.replace(/٫/g, '.');

  if (
    decimalSeparator &&
    decimalSeparator !== '.' &&
    decimalSeparator !== '٫'
  ) {
    const escaped = decimalSeparator.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

    normalized = normalized.replace(new RegExp(escaped, 'g'), '.');
  }

  normalized = normalizeMinus(normalized);

  return Number(normalized);
};

export const validateNumberSeparators = (
  input: string,
  locale: string,
): boolean => {
  if (input === '') {
    return true;
  }

  // Normalize bidi marks + minus signs FIRST
  input = normalizeNumericInput(input);

  const { groupSeparator, decimalSeparator } = getSeparators(locale);

  if (!decimalSeparator) {
    return !isNaN(Number(input));
  }

  const esc = (s: string) => s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

  const digit =
    '[' +
    '\\u0030-\\u0039' +
    '\\u0660-\\u0669' +
    '\\u06F0-\\u06F9' +
    '\\u0966-\\u096F' +
    '\\u09E6-\\u09EF' +
    '\\uFF10-\\uFF19' +
    '一二三四五六七八九〇零' +
    ']';

  // Group separator regex
  let group = '';

  if (groupSeparator) {
    if (groupSeparator?.trim() === '') {
      group = '[\\u00A0\\u202F\\s]';
    } else if (groupSeparator === ',' || groupSeparator === '٬') {
      group = '[,٬]';
    } else {
      group = esc(groupSeparator);
    }
  }

  // Decimal separator regex
  let decimal = esc(decimalSeparator);

  if (decimalSeparator === '.' || decimalSeparator === '٫') {
    decimal = '[.٫]';
  }

  const sign = '[\\-\\u2212]?';
  const scientific = `([eE][+-]?${digit}+)?`;

  // Detect if grouping is used AT ALL
  const usesGrouping =
    group &&
    (groupSeparator?.trim() === ''
      ? /[\u00A0\u202F\s]/.test(input)
      : groupSeparator === ',' || groupSeparator === '٬'
        ? /[,٬]/.test(input)
        : groupSeparator
          ? input.includes(groupSeparator)
          : false);

  const isIndianLocale =
    locale === 'en-IN' || locale.toLowerCase().endsWith('-in');
  const scientificMatch = input?.match(/^([^eE]+)([eE][+-]?.*)?$/);
  const baseNumber = scientificMatch ? scientificMatch[1] : input;

  // Split integer part from the base number - handle both decimal separator variants
  let integerPart: string;

  if (decimalSeparator === '.' || decimalSeparator === '٫') {
    // Split by either . or ٫ (Carbon React splits by . or , and so rejects ٫).
    integerPart = baseNumber?.split(/[.٫]/)[0] ?? '';
  } else {
    integerPart = baseNumber?.split(decimalSeparator)[0] ?? '';
  }

  // STEP 1: strict integer validation
  // When grouping is used, we need to handle two cases:
  // 1. Numbers with 1-3 digits (no separator required): 1, 12, 123
  // 2. Numbers with 4+ digits (separator required): 1,234 or 12,345 or 123,456
  let integerRegex: RegExp;

  if (!usesGrouping) {
    integerRegex = new RegExp(`^${sign}${digit}+$`);
  } else if (isIndianLocale) {
    // Indian grouping:
    // 1-3 digits
    // 1,234
    // 12,345
    // 1,23,456
    // 12,34,567
    // 1,23,45,678
    integerRegex = new RegExp(
      `^${sign}(` +
        `${digit}{1,3}` +
        `|${digit}{1,3}${group}${digit}{3}` +
        `|${digit}{1,2}(${group}${digit}{2})+${group}${digit}{3}` +
        `)$`,
    );
  } else {
    integerRegex = new RegExp(
      `^${sign}(${digit}{1,3}|${digit}{1,3}(${group}${digit}{3})+)$`,
    );
  }

  if (!integerRegex.test(integerPart)) {
    return false;
  }

  // STEP 2: full number validation
  let fullRegex: RegExp;

  if (!usesGrouping) {
    fullRegex = new RegExp(
      `^${sign}${digit}+(${decimal}${digit}+)?${scientific}$`,
    );
  } else if (isIndianLocale) {
    fullRegex = new RegExp(
      `^${sign}(` +
        `${digit}{1,3}` +
        `|${digit}{1,3}${group}${digit}{3}` +
        `|${digit}{1,2}(${group}${digit}{2})+${group}${digit}{3}` +
        `)` +
        `(${decimal}${digit}+)?${scientific}$`,
    );
  } else {
    fullRegex = new RegExp(
      `^${sign}${digit}{1,3}(${group}${digit}{3})*` +
        `(${decimal}${digit}+)?${scientific}$`,
    );
  }

  return fullRegex.test(input);
};
