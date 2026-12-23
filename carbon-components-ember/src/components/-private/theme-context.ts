/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { Context } from '../../utils/context.ts';

import type { CarbonTheme } from '../../utils/theme.ts';

/** The theme of the nearest `Theme`, as Carbon React's `ThemeContext`. */
export const ThemeContext = new Context<CarbonTheme>('Theme');
