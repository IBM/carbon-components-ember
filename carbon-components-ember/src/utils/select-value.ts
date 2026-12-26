/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

/**
 * As React and the browser choose for a single `<select>`: the option with that
 * value, or its default one, else the first enabled one.
 */
export function optionFor(select: HTMLSelectElement, value?: string | number) {
  const options = Array.from(select.options);

  return (
    options.find((option) =>
      value === undefined
        ? option.defaultSelected
        : option.value === String(value),
    ) ?? options.find((option) => !option.disabled)
  );
}

/**
 * Selects a value. A default value also becomes that option's default, which a
 * form reset goes back to.
 */
export function selectValue(
  select: HTMLSelectElement,
  value: string | number,
  isDefault = false,
) {
  const match = optionFor(select, value);

  if (!match) {
    return;
  }

  match.selected = true;

  if (isDefault && match.value === String(value)) {
    match.defaultSelected = true;
  }
}
