/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { service } from '@ember/service';
import { ThemeContext } from './-private/theme-context.ts';
import { ContextConsumer } from '../utils/context.ts';
import { isDarkTheme } from '../utils/theme.ts';

import type ThemeService from '../services/theme.ts';
import type { CarbonTheme } from '../utils/theme.ts';

export interface CurrentThemeSignature {
  Blocks: {
    /** Yields the theme here, and whether it's a dark one. */
    default: [{ theme: CarbonTheme; isDark: boolean }];
  };
}

/**
 * Tells what it holds which theme it's in: the Ember analog of Carbon React's
 * `useTheme` hook, for a component that can be in any `Theme`. That's the
 * nearest `Theme`'s, or else the app's, from the `carbon.theme` service. It
 * renders no element. With server-side rendering, it's always the app's.
 *
 * ```gjs
 * import { CurrentTheme } from 'carbon-components-ember/components';
 *
 * <template>
 *   <CurrentTheme as |current|>
 *     {{if current.isDark "Dark" "Light"}}: {{current.theme}}
 *   </CurrentTheme>
 * </template>
 * ```
 */
export default class CurrentTheme extends Component<CurrentThemeSignature> {
  @service('carbon.theme') declare globalTheme: ThemeService;

  parent = new ContextConsumer(ThemeContext);

  get theme(): CarbonTheme {
    return this.parent.value ?? this.globalTheme.theme;
  }

  get isDark(): boolean {
    return isDarkTheme(this.theme);
  }

  // eslint-disable-next-line ember/template-require-splattributes -- like Carbon React's hook, it renders no element
  <template>
    {{~this.parent.marker~}}
    {{~yield (hash theme=this.theme isDark=this.isDark)~}}
  </template>
}
