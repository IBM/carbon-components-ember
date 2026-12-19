/**
 * Copyright IBM Corp. 2016, 2023
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

interface FlexGridOptions {
  condensed?: boolean;
  fullWidth?: boolean;
  narrow?: boolean;
  withRowGap?: boolean;
}

/**
 * The flexbox grid's class names, which `FlexGrid` renders, and `Grid` with
 * `enable-css-grid` off.
 */
export function flexGridClasses({
  condensed,
  fullWidth,
  narrow,
  withRowGap,
}: FlexGridOptions): string {
  const classes = ['cds--grid'];

  if (condensed) {
    classes.push('cds--grid--condensed');
  }

  if (narrow) {
    classes.push('cds--grid--narrow');
  }

  if (fullWidth) {
    classes.push('cds--grid--full-width');
  }

  if (withRowGap) {
    classes.push('cds--grid--with-row-gap');
  }

  return classes.join(' ');
}
