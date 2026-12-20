/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { Context } from '../../utils/context.ts';

import type { LayerLevel } from '../layer.gts';

/** The level of the `Layer`s inside, as Carbon React's `LayerContext`. */
export const LayerContext = new Context<LayerLevel>('Layer');
