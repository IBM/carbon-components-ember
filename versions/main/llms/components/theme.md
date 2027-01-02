# Theme

The Theme component applies one of the Carbon themes (`white`, `g10`, `g90`, `g100`) to a section of your page. It renders a wrapper element with the corresponding Carbon zone class, which re-emits the theme's CSS custom properties scoped to that element — everything inside picks up the selected theme's tokens. Without `@theme` it keeps the theme around it.

The app's own theme, Carbon React's `GlobalTheme`, is the `carbon.theme` service. Carbon defines its tokens only under a theme's class, which the service puts on `<html>`. Call its `configure({ light: 'white', dark: 'g100', preference: 'system' })` when the app starts, in the application route: it follows the system's colour scheme, or `light` or `dark`, until the user picks one, which a theme switcher sets as `preference` and the service saves. An app with one theme sets `theme` instead. `prefersDarkScheme` is React's `usePrefersDarkScheme`. The README shows the head script that applies a saved theme before the page first paints.

`CurrentTheme` is React's `useTheme` hook: it yields the `theme` and `isDark` of the `Theme` around it, or else the app's. A `Theme`'s own block receives them too. (These stories' app theme is the toolbar's.)

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/theme.gts)

```js
import { Theme } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@as` | `keyof HTMLElementTagNameMap` | `'div'` | Specify the element type to render. |
| `@theme` | `"white" \| "g10" \| "g90" \| "g100"` |  | Specify the theme to apply to the contained content |

## Blocks

- default block
  - yields a hash:
    - `theme`: `CarbonTheme`
    - `isDark`: `boolean`

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

Each `Theme` applies one of the Carbon themes to its block: `white`, `g10`, `g90` and `g100`.

```gts
import { Theme } from 'carbon-components-ember/components';
import { THEMES } from '../utils/theme.ts';

<template>
  {{#each THEMES as |theme|}}
    <Theme @theme={{theme}}>
      <section class="theme-story__section">{{theme}}</section>
    </Theme>
  {{/each}}
</template>

// app/utils/theme.ts
/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */
export type CarbonTheme = 'white' | 'g10' | 'g90' | 'g100';

export const THEMES: readonly CarbonTheme[] = ['white', 'g10', 'g90', 'g100'];
```

### useTheme

`CurrentTheme` yields the `theme` and `isDark` of the `Theme` it's in, like React's `useTheme` hook, and the app's outside one.

```gts
import { CurrentTheme, Theme } from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';

const ThemeText: TOC<{ Blocks: { default: [] } }> = <template>
  <CurrentTheme as |current|>
    <p>{{yield}}
      useTheme reveals... { theme: '{{current.theme}}', isDark: '{{current.isDark}}'}</p>
  </CurrentTheme>
</template>;

<template>
  <div>
    <section class="theme-story__section">
      <ThemeText />
    </section>
    <Theme @theme="g100">
      <section class="theme-story__section">
        <ThemeText />
      </section>
    </Theme>
  </div>
</template>
```

### usePrefersDarkScheme

The `carbon.theme` service's `prefersDarkScheme` follows the system's colour scheme, like React's `usePrefersDarkScheme` hook; these themes follow it.

```gts
import { service } from '@ember/service';
import Component from '@glimmer/component';
import { CurrentTheme, Theme } from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';
import type ThemeService from 'carbon-components-ember/services/theme';
import type { CarbonTheme } from '../utils/theme.ts';

const ThemeText: TOC<{ Blocks: { default: [] } }> = <template>
  <CurrentTheme as |current|>
    <p>{{yield}}
      useTheme reveals... { theme: '{{current.theme}}', isDark: '{{current.isDark}}'}</p>
  </CurrentTheme>
</template>;

class PrefersDarkSchemeThemes extends Component {
  @service('carbon.theme') declare globalTheme: ThemeService;

  get prefersDark() {
    return this.globalTheme.prefersDarkScheme;
  }

  get themes(): Record<'theme1' | 'theme2' | 'theme3' | 'theme4', CarbonTheme> {
    const dark = this.prefersDark;

    return {
      theme1: dark ? 'g100' : 'white',
      theme2: dark ? 'white' : 'g100',
      theme3: dark ? 'g90' : 'g10',
      theme4: dark ? 'g10' : 'g90',
    };
  }

  <template>
    {{#let this.themes as |themes|}}
      <Theme @theme={{themes.theme1}} as |t|>
        <section class="theme-story__section">
          <ThemeText>
            usePrefersDarkScheme() is '{{this.prefersDark}}'. Theme set to '{{t.theme}}'.
          </ThemeText>
        </section>
        <Theme @theme={{themes.theme2}} as |t|>
          <section class="theme-story__section">
            <ThemeText>
              usePrefersDarkScheme() is '{{this.prefersDark}}'. An alternative
              theme set of '{{t.theme}}'.
            </ThemeText>
          </section>
        </Theme>
        <Theme @theme={{themes.theme3}} as |t|>
          <section class="theme-story__section">
            <ThemeText>
              usePrefersDarkScheme() is '{{this.prefersDark}}'. Theme set to '{{t.theme}}'.
            </ThemeText>
          </section>
        </Theme>
        <Theme @theme={{themes.theme4}} as |t|>
          <section class="theme-story__section">
            <ThemeText>
              usePrefersDarkScheme() is '{{this.prefersDark}}'. An alternative
              theme set of '{{t.theme}}'.
            </ThemeText>
          </section>
        </Theme>
      </Theme>
    {{/let}}
  </template>
}

<template><PrefersDarkSchemeThemes /></template>

// app/utils/theme.ts
/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */
export type CarbonTheme = 'white' | 'g10' | 'g90' | 'g100';
```

### With Layer

```gts
import { Layer, Stack, Theme } from 'carbon-components-ember/components';
import { THEMES } from '../utils/theme.ts';

import type { TOC } from '@ember/component/template-only';

const WithLayerTemplate: TOC<{ Blocks: { default: [] } }> = <template>
  {{yield}}
  <Layer @withBackground={{true}}>
    {{yield}}
    <Layer @withBackground={{true}}>
      {{yield}}
    </Layer>
  </Layer>
</template>;

<template>
  <Stack @gap={{7}}>
    {{#each THEMES as |theme|}}
      <Theme @theme={{theme}}>
        <article class="theme-story__section">
          <header class="theme-story__header">{{theme}} theme</header>
          <WithLayerTemplate>
            <div class="theme-story__layer-content">Content</div>
          </WithLayerTemplate>
        </article>
      </Theme>
    {{/each}}
  </Stack>
</template>

// app/utils/theme.ts
/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */
export type CarbonTheme = 'white' | 'g10' | 'g90' | 'g100';

export const THEMES: readonly CarbonTheme[] = ['white', 'g10', 'g90', 'g100'];
```
