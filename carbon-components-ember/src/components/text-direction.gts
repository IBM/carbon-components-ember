/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { TextDirectionContext } from './-private/text-direction.ts';
import { ContextProvider } from '../utils/context.ts';

import type {
  GetTextDirection,
  TextDirectionScope,
} from './-private/text-direction.ts';
import type { TextDir } from './text.gts';

export type { GetTextDirection } from './-private/text-direction.ts';

export interface TextDirectionSignature {
  Args: {
    /**
     * The direction of what's around the `Text`s inside: `'ltr'`, `'rtl'` or
     * `'auto'`. One with the same `@dir` needs no `dir` of its own, and has
     * none.
     * @default 'auto'
     */
    dir?: TextDir;
    /**
     * Returns the direction of each `Text` inside, instead of its own `@dir`,
     * and of the labels and other texts that components inside render. It gets
     * the text, or a list where elements divide it: the texts between them.
     */
    getTextDirection?: GetTextDirection;
  };
  Blocks: {
    default: [];
  };
}

/**
 * Tells the `Text`s in its block the direction around them, or decides theirs
 * with `@getTextDirection`. It renders no element, so it sets no `dir` itself:
 * for the direction of the layout, use `LayoutDirection`.
 */
export default class TextDirection extends Component<TextDirectionSignature> {
  provider = new ContextProvider(TextDirectionContext, () => this.scope);

  get scope(): TextDirectionScope {
    return {
      direction: this.args.dir ?? 'auto',
      getTextDirection: this.args.getTextDirection,
      start: this.provider.start,
    };
  }

  // eslint-disable-next-line ember/template-require-splattributes -- like Carbon React's, it renders no element
  <template>
    {{~this.provider.start~}}
    {{~yield~}}
    {{~this.provider.end~}}
  </template>
}
