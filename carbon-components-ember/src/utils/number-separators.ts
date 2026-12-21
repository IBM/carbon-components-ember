/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

// Carbon React's NumberInput helpers for `type="text"`, as they are in its
// NumberInput module, except where React's reject what Intl formats: digits of
// numbering systems they don't list (Persian, Myanmar...), the Arabic decimal
// separator, and Indian grouping in a locale without an IN region (hi, bn...).

// Any decimal digit, and the Kanji ones.
const DIGIT = '[\\p{Nd}一二三四五六七八九〇零]';
const NON_DIGITS = '[^\\p{Nd}一二三四五六七八九〇零]+';

const isDecimalDigit = (char: string) => /\p{Nd}/u.test(char);

// Unicode encodes each numbering system's digits together, 0 to 9, so a
// digit's value is its distance from the start of its run, modulo 10.
const decimalDigitValue = (char: string) => {
  const code = char.codePointAt(0) ?? 0;
  let start = code;

  while (isDecimalDigit(String.fromCodePoint(start - 1))) {
    start--;
  }

  return (code - start) % 10;
};

// Whether the locale groups 1234567 as 12,34,567, as Intl formats it.
const usesIndianGrouping = (locale: string) => {
  const groups = new Intl.NumberFormat(locale)
    .formatToParts(1234567)
    .filter(({ type }) => type === 'integer');

  return groups.length > 2 && Array.from(groups[1]?.value ?? '').length === 2;
};

export const getSeparators = (locale: string) => {
  const numberWithGroupAndDecimal = 1234567.89;

  const formatted = new Intl.NumberFormat(locale).format(
    numberWithGroupAndDecimal,
  );

  // Extract separators using regex that handles all numeral systems
  // Use NON_DIGITS instead of \D+ to correctly identify separators
  const regex = new RegExp(
    `(${NON_DIGITS})${DIGIT}{3}(${NON_DIGITS})${DIGIT}{2}$`,
    'u',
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

      return isDecimalDigit(char) ? String(decimalDigitValue(char)) : char;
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

  const digit = DIGIT;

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

  const isIndianLocale = usesIndianGrouping(locale);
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
    integerRegex = new RegExp(`^${sign}${digit}+$`, 'u');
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
      'u',
    );
  } else {
    integerRegex = new RegExp(
      `^${sign}(${digit}{1,3}|${digit}{1,3}(${group}${digit}{3})+)$`,
      'u',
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
      'u',
    );
  } else if (isIndianLocale) {
    fullRegex = new RegExp(
      `^${sign}(` +
        `${digit}{1,3}` +
        `|${digit}{1,3}${group}${digit}{3}` +
        `|${digit}{1,2}(${group}${digit}{2})+${group}${digit}{3}` +
        `)` +
        `(${decimal}${digit}+)?${scientific}$`,
      'u',
    );
  } else {
    fullRegex = new RegExp(
      `^${sign}${digit}{1,3}(${group}${digit}{3})*` +
        `(${decimal}${digit}+)?${scientific}$`,
      'u',
    );
  }

  return fullRegex.test(input);
};
