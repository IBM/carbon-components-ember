# Theme/CurrentTheme

Yields the `theme` it's in and whether that's a dark one, as Carbon React's `useTheme` hook returns them: the nearest `Theme`'s, or else the app's, from the `carbon.theme` service. Use it in a component that has to differ from theme to theme in more than Carbon's tokens, such as one with an image for dark themes. It renders no element.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/current-theme.gts)

```js
import { CurrentTheme } from 'carbon-components-ember/components';
```

## Blocks

- default block: Yields the theme here, and whether it's a dark one.
  - yields a hash:
    - `theme`: `CarbonTheme`
    - `isDark`: `boolean`

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

Inside a `Theme`, it yields the theme that one sets.

```gts
import { CurrentTheme, Theme } from 'carbon-components-ember/components';

<template>
  <Theme @theme="g100">
    <CurrentTheme as |current|>
      <p>{{current.theme}}, a {{if current.isDark "dark" "light"}} theme</p>
    </CurrentTheme>
  </Theme>
</template>
```
