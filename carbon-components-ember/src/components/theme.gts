/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { service } from '@ember/service';
import { LayerContext } from './-private/layer-context.ts';
import { ThemeContext } from './-private/theme-context.ts';
import { ContextConsumer, ContextProvider } from '../utils/context.ts';
import { isDarkTheme, themeClass } from '../utils/theme.ts';

import type ThemeService from '../services/theme.ts';
import type { CarbonTheme } from '../utils/theme.ts';

export type { CarbonTheme } from '../utils/theme.ts';

export interface ThemeSignature {
  Element: HTMLElement;
  Args: {
    /**
     * Specify the element type to render.
     * @default 'div'
     */
    as?: keyof HTMLElementTagNameMap;
    /** Specify the theme to apply to the contained content */
    theme?: CarbonTheme;
  };
  Blocks: {
    default: [{ theme: CarbonTheme; isDark: boolean }];
  };
}

/**
 * Applies one of the Carbon themes (`white`, `g10`, `g90`, `g100`) to a
 * section of the page. Carbon emits the theme's CSS custom properties for
 * the `cds--<theme>` zone classes, so everything rendered inside picks up
 * the selected theme's tokens. Without `@theme` it keeps the theme around it.
 * Like the page, it's the first layer, so a `Layer` inside is the second.
 *
 * The block receives `theme` and `isDark`; without `@theme`, they are the
 * `Theme`'s around it, or else the app's, from the `carbon.theme` service.
 * With server-side rendering, they're the app's. `CurrentTheme`, the Ember
 * analog of React's `useTheme` hook, yields them to a component further inside.
 */
export default class Theme extends Component<ThemeSignature> {
  @service('carbon.theme') declare globalTheme: ThemeService;

  parent = new ContextConsumer(ThemeContext);
  themeProvider = new ContextProvider(ThemeContext, () => this.theme);
  layerProvider = new ContextProvider(LayerContext, () => 1);

  get tag(): keyof HTMLElementTagNameMap {
    return this.args.as ?? 'div';
  }

  get theme(): CarbonTheme {
    return this.args.theme ?? this.parent.value ?? this.globalTheme.theme;
  }

  get isDark() {
    return isDarkTheme(this.theme);
  }

  get classes() {
    return this.args.theme
      ? `${themeClass(this.args.theme)} cds--layer-one`
      : 'cds--layer-one';
  }

  <template>
    {{~this.parent.marker~}}
    {{~#let (element this.tag) as |Tag|~}}
      <Tag class={{this.classes}} ...attributes>
        {{~this.themeProvider.start~}}
        {{~this.layerProvider.start~}}
        {{~yield (hash theme=this.theme isDark=this.isDark)~}}
      </Tag>
    {{~/let~}}
  </template>
}
