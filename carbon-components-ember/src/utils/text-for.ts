/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

/**
 * What a field showing `text` shows for `value`. As in React, a number stays as
 * it was typed, such as `1.0` on the way to `1.05`. A leading zero goes though:
 * an emptied field shows 0, which would stay in front.
 */
export function textFor(value: string | number, text = ''): string {
  const isTyped =
    typeof value === 'number' &&
    text !== '' &&
    !/^-?0\d/.test(text) &&
    Number(text) === value;

  return isTyped ? text : String(value);
}
