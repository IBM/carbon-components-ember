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

const LEVEL_CLASSES = ['one', 'two', 'three'] as const;

/** Carbon's class for a layer level: `cds--layer-one`, `-two` or `-three`. */
export function layerClass(level: LayerLevel): string {
  return `cds--layer-${LEVEL_CLASSES[level]}`;
}

/** The level of a layer inside one at `level`, up to the last. */
export function nextLayerLevel(level: number): LayerLevel {
  return Math.min(Math.max(level + 1, 0), 2) as LayerLevel;
}
