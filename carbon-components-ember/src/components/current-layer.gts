/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { LayerContext } from './-private/layer-context.ts';
import { ContextConsumer } from '../utils/context.ts';

import type { LayerLevel } from './layer.gts';

export interface CurrentLayerSignature {
  Blocks: {
    /** Yields the level a `Layer` here would have: `1` or `2`. */
    default: [{ level: LayerLevel }];
  };
}

/**
 * Tells what it holds which layer it's on: the Ember analog of Carbon React's
 * `useLayer` hook, for a component that renders differently on each layer. The
 * level is what a `<Layer>` in its place would have, so `1` outside every
 * `Layer`, and follows the `Layer`s around it. It renders no element. With
 * server-side rendering, the level is always `1`.
 *
 * ```gjs
 * import { CurrentLayer } from 'carbon-components-ember/components';
 *
 * <template>
 *   <CurrentLayer as |layer|>
 *     Level {{layer.level}}
 *   </CurrentLayer>
 * </template>
 * ```
 */
export default class CurrentLayer extends Component<CurrentLayerSignature> {
  parent = new ContextConsumer(LayerContext);

  get level(): LayerLevel {
    return this.parent.value ?? 1;
  }

  // eslint-disable-next-line ember/template-require-splattributes -- like Carbon React's hook, it renders no element
  <template>
    {{~this.parent.marker~}}
    {{~yield (hash level=this.level)~}}
  </template>
}
