/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { cached, tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import {
  TextDirectionContext,
  neededDir,
  watchText,
} from './-private/text-direction.ts';
import { ContextConsumer, ContextProvider } from '../utils/context.ts';

import type {
  GetTextDirection,
  TextDirectionScope,
} from './-private/text-direction.ts';

export type TextDir = 'ltr' | 'rtl' | 'auto';

export interface TextSignature {
  Element: HTMLElement;
  Args: {
    /**
     * The element to render.
     * @default 'span'
     */
    as?: keyof HTMLElementTagNameMap;
    /**
     * The text direction: `'ltr'`, `'rtl'` or `'auto'`, which follows the text.
     * The `@getTextDirection` of a `TextDirection` around it decides instead,
     * if it has one.
     * @default 'auto'
     */
    dir?: TextDir;
  };
  Blocks: {
    default: [];
  };
}

/**
 * Renders text in an element with a `dir`, so right-to-left and left-to-right
 * text each read the right way. Inside a `Text` or `TextDirection` with the
 * same direction, other than `auto`, the element has no `dir`: it isn't needed.
 */
export default class Text extends Component<TextSignature> {
  around = new ContextConsumer(TextDirectionContext);
  provider = new ContextProvider(TextDirectionContext, () => this.scope);

  // Only read for `getTextDirection`, once the block has rendered.
  @tracked text?: string | string[];

  get tag(): keyof HTMLElementTagNameMap {
    return this.args.as ?? 'span';
  }

  get getTextDirection(): GetTextDirection | undefined {
    return this.around.value?.getTextDirection;
  }

  @cached
  get direction(): TextDir {
    if (this.getTextDirection && this.text !== undefined) {
      return this.getTextDirection(this.text);
    }

    return this.args.dir ?? 'auto';
  }

  get scope(): TextDirectionScope {
    return {
      direction: this.direction,
      getTextDirection: this.getTextDirection,
      start: this.provider.start,
    };
  }

  get dir(): TextDir | undefined {
    return neededDir(
      this.direction,
      this.around.value,
      this.around.marker?.parentElement,
    );
  }

  readText = modifier(
    (element: Element, [getTextDirection]: [GetTextDirection | undefined]) => {
      if (!getTextDirection) {
        return;
      }

      return watchText(element, (text) => {
        this.text = text;
      });
    },
  );

  <template>
    {{~this.around.marker~}}
    {{~#let (element this.tag) as |Tag|~}}
      <Tag
        dir={{this.dir}}
        ...attributes
        {{this.readText this.getTextDirection}}
      >
        {{~this.provider.start~}}
        {{~yield~}}
      </Tag>
    {{~/let~}}
  </template>
}
