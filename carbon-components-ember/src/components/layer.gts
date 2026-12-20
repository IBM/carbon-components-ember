/**
 * Copyright IBM Corp. 2016, 2025
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { LayerContext } from './-private/layer-context.ts';
import { ContextConsumer, ContextProvider } from '../utils/context.ts';

import type { WithBoundArgs } from '@glint/template';

export type LayerLevel = 0 | 1 | 2;

const LEVEL_CLASSES = ['one', 'two', 'three'] as const;
const MIN_LEVEL = 0;
const MAX_LEVEL = 2;

function clampLevel(level: number): LayerLevel {
  return Math.min(Math.max(level, MIN_LEVEL), MAX_LEVEL) as LayerLevel;
}

export interface LayerSignature {
  Element: HTMLElement;
  Args: {
    /** Specify the element type to render, defaults to `div` */
    as?: keyof HTMLElementTagNameMap;
    /**
     * Specify the layer level and override any existing level based on
     * hierarchy. Defaults to one more than the `Layer` around it, or `1`
     * outside one, since the page is the first layer (`<Theme>` applies
     * `cds--layer-one`).
     */
    level?: LayerLevel;
    /** Applies a background color set to the layer's `$layer-background` token */
    withBackground?: boolean;
  };
  Blocks: {
    /**
     * Yields a `Layer` pre-bound to the next level, as a nested `<Layer>` is.
     * It also works with server-side rendering, where a nested `<Layer>`
     * can't find the one around it.
     */
    default: [Layer: WithBoundArgs<typeof Layer, 'level'>];
  };
}

/**
 * Renders content on a specific Carbon layer. Each layer has a set of token
 * values associated with it (`cds--layer-one`, `cds--layer-two`,
 * `cds--layer-three`), which components like `Tile` key off of to determine
 * their own background. A `Layer` inside another is one level up, to three
 * levels deep; past that, the level stays at three.
 *
 * ```gjs
 * import { Layer } from 'carbon-components-ember/components';
 *
 * <template>
 *   <ChildComponent />
 *   <Layer>
 *     <ChildComponent />
 *     <Layer>
 *       <ChildComponent />
 *     </Layer>
 *   </Layer>
 * </template>
 * ```
 */
export default class Layer extends Component<LayerSignature> {
  parent = new ContextConsumer(LayerContext);
  provider = new ContextProvider(LayerContext, () => this.nextLevel);

  get tag(): keyof HTMLElementTagNameMap {
    return this.args.as ?? 'div';
  }

  get level(): LayerLevel {
    return this.args.level ?? this.parent.value ?? 1;
  }

  get nextLevel(): LayerLevel {
    return clampLevel(this.level + 1);
  }

  get classes() {
    const classes = [`cds--layer-${LEVEL_CLASSES[this.level]}`];

    if (this.args.withBackground) {
      classes.push('cds--layer__with-background');
    }

    return classes.join(' ');
  }

  <template>
    {{~this.parent.marker~}}
    {{~#let (element this.tag) as |Tag|~}}
      <Tag class={{this.classes}} ...attributes>
        {{~this.provider.start~}}
        {{~yield (component Layer level=this.nextLevel)~}}
      </Tag>
    {{~/let~}}
  </template>
}
