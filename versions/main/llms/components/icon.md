# Icons

Every icon in `@carbon/icons` is a component exported from `carbon-components-ember/icons` (`<Bee />`), as `@carbon/icons-react` exports them. Find one by what it shows in the [icon library](https://ibm.github.io/carbon-components-ember/versions/main/?path=/story/elements-icon-library--default), and copy its import. `@size` takes a number, in pixels, 16 by default, or a string with a unit: `<Edit @size="1rem" />` scales with the browser's font size, which helps people who make text bigger. A component that renders an icon you give it as `@renderIcon` takes one with its size bound the same way: `@renderIcon={{component Edit size="1rem"}}`. `class`, `aria-label`, other attributes and modifiers go on the icon's `<svg>`; without a label, it's hidden from screen readers. A label that changes, or arrives late, goes in `@ariaLabel`.

To render an SVG from `@carbon/icons` by name, register it with `registerIcon(name, svg)` and render `<Icon @icon="name" />`.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/icon.gts) | [Usage guidelines](https://carbondesignsystem.com/elements/icons/usage/)

```js
import { Icon } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@icon` | `string \| IconType` |  | The icon to draw: the name it was registered with, or its descriptor. |
| `@size` | `string \| number` | `16` | Size of the icon, as in `@carbon/icons-react`. A size the icon has no artwork for scales its 32px drawing; `"glyph"` draws its glyph, where it has one. |
| `@svgClass` | `string` |  | Classes for the `<svg>`, as `class`. Components give the icons they take their classes with it. |
| `@fill` | `string` | `'currentColor'` | The `<svg>`'s `fill`. |
| `@title` | `string` |  | Text for an SVG `<title>` element inside the icon, making it accessible to screen readers. Matches `@carbon/icons-react`'s `children` pattern (callers pass `<title>{description}</title>` as children). An empty string renders an empty `<title></title>`, matching React's behaviour when a description prop is present but empty. |
| `@ariaLabel` | `string` |  | Labels the icon for assistive technology, making it an image (`role="img"`) rather than decorative. `aria-label` does too, but one that comes or goes after the icon renders needs this argument. |

## Element

`...attributes` are applied to `SVGSVGElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

Each icon is a component, rendered at 16px by default. `@size` takes a number of pixels.

```gts
import Bee from 'carbon-components-ember/components/icons/bee';

import type { IconSignature } from 'carbon-components-ember/components/icon';

const sizeLabel = (size: IconSignature['Args']['size']) => {
  if (typeof size === 'number') {
    return size === 16 ? `${size} pixel (default)` : `${size} pixel`;
  }

  return size?.includes('rem') ? `${size} (responsive)` : size;
};

<template>
  <section class="icon-story__example">
    <h2>{{sizeLabel 16}}</h2>
    <Bee @size={{16}} />
  </section>
</template>
```

### With Relative Size

`@size` also takes a string with a unit. `@size="1rem"` scales the icon with the browser's font size.

```gts
import Edit from 'carbon-components-ember/components/icons/edit';

import type { IconSignature } from 'carbon-components-ember/components/icon';

const sizeLabel = (size: IconSignature['Args']['size']) => {
  if (typeof size === 'number') {
    return size === 16 ? `${size} pixel (default)` : `${size} pixel`;
  }

  return size?.includes('rem') ? `${size} (responsive)` : size;
};

<template>
  <section class="icon-story__example">
    <h2>{{sizeLabel "1rem"}}</h2>
    <Edit @size="1rem" />
  </section>
</template>
```

### Registered By Name

An SVG from `@carbon/icons` registered with `registerIcon('bookmark', Bookmark32)` and rendered by name.

```gts
import BookmarkSvg from '@carbon/icons/es/bookmark/32';
import { Icon, registerIcon } from 'carbon-components-ember/components';

registerIcon('bookmark', BookmarkSvg);

<template><Icon @icon="bookmark" /></template>
```

### Icon Components

Icons at the size the control sets. A size an icon has no artwork for scales its 32px drawing, as in `@carbon/icons-react`.

```gts
import Bookmark from 'carbon-components-ember/components/icons/bookmark';
import Information from 'carbon-components-ember/components/icons/information';
import Task from 'carbon-components-ember/components/icons/task';

<template>
  <Bookmark @size={{32}} />
  <Task @size={{32}} />
  <Information @size={{32}} />
</template>
```

### Sizes

```gts
import Bookmark from 'carbon-components-ember/components/icons/bookmark';

<template>
  <Bookmark @size={{16}} />
  <Bookmark @size={{20}} />
  <Bookmark @size={{24}} />
  <Bookmark @size={{32}} />
</template>
```
