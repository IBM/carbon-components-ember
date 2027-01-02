# Link

Links are used as navigational elements. They may be used on their own, within a sentence or paragraph, or directly following the content they are relevant to. Link to a URL with `@href`, or to one of the app's routes with `@route` (plus `@models` and `@query`), which renders Ember's `LinkTo`: it navigates without reloading the page and has the `active` class while its route is current.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/link.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/link/usage) | [Accessibility](https://www.carbondesignsystem.com/components/link/accessibility)

```js
import { Link } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@route` | `string` |  | Links to this route through the Ember router, in place of `@href`, as Ember's `LinkTo`: the link navigates without reloading the page. |
| `@externalRoute` | `string` |  | Links out of an ember-engines engine to one of its `externalRoutes`, by the name the engine gives it, as ember-engines' `LinkToExternal`. Outside an engine it's a route of the app. |
| `@models` | `unknown[]` |  | The models for the route's dynamic segments, in order. |
| `@query` | `Record<string, unknown>` |  | Query params for the route. |
| `@as` | `keyof HTMLElementTagNameMap` | `'a'` | Provide a custom element or component to render the top-level node for the component. It overrides `@route`. |
| `@disabled` | `boolean` | `false` | Specify if the control should be disabled, or not. |
| `@href` | `string` |  | Provide the `href` attribute for the `<a>` node. |
| `@inline` | `boolean` | `false` | Specify whether you want the inline version of this control. |
| `@renderIcon` | `IconComponent` |  | A component used to render an icon. It gets no `@size`, as in Carbon React, so Carbon's icons draw at their default 16px. |
| `@size` | `"sm" \| "md" \| "lg"` | `'md'` | Specify the size of the Link. |
| `@target` | `string` |  | Specify the target attribute for the `<a>` node. |
| `@visited` | `boolean` | `false` | When enabled, applies Carbon's visited-link styles to browser-controlled `:visited` link state. |
| `@onClick` | `(event: MouseEvent) => void` |  | Called when the link is clicked, unless it is disabled. |

## Blocks

- default block

## Element

`...attributes` are applied to `HTMLAnchorElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`Link` navigates to its `@href`, or to one of the app's routes with `@route`. `@size`, `@visited` and `@disabled` change how it looks and acts.

```gts
import { Link } from 'carbon-components-ember/components';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <Link @href="#" @onClick={{onClick}}>Link</Link>
</template>
```

### Inline

`@inline` styles a link that sits in a sentence or paragraph, underlined so it reads as a link among the text around it. Use it sparingly.

```gts
import { Link } from 'carbon-components-ember/components';

<template>
  <Link @href="#" @inline={{true}}>Lorem ipsum dolor sit amet, consectetur
    adipiscing elit.</Link>
  <p>
    Ut facilisis semper lorem in aliquet. Aliquam accumsan ante justo, vitae
    fringilla eros vehicula id. Ut at enim quis libero pharetra ullamcorper.
    Maecenas feugiat sodales arcu ut porttitor. In blandit ultricies est.
    Vivamus risus massa, cursus eu tellus sed, sagittis commodo nunc.
    <Link @href="#" @inline={{true}}>Maecenas nunc mauris, consequat quis mauris
      sit amet</Link>, finibus suscipit nunc. Phasellus ex quam, placerat quis
    tempus sit amet, pretium nec sem.
  </p>
</template>
```

### Paired With Icon

`@renderIcon` adds an icon after the label.

```gts
import { Link } from 'carbon-components-ember/components';
import ArrowRight from 'carbon-components-ember/components/icons/arrow-right';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <Link @href="#" @renderIcon={{ArrowRight}} @onClick={{onClick}}>Carbon Docs</Link>
</template>
```

### With icon (Add)

```gts
import { Link } from 'carbon-components-ember/components';
import Add from 'carbon-components-ember/components/icons/add';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <Link @href="#" @renderIcon={{Add}} @onClick={{onClick}}>Link with icon</Link>
</template>
```

### Small

```gts
import { Link } from 'carbon-components-ember/components';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <Link @href="#" @size="sm" @onClick={{onClick}}>Small link</Link>
</template>
```

### Large

```gts
import { Link } from 'carbon-components-ember/components';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <Link @href="#" @size="lg" @onClick={{onClick}}>Large link</Link>
</template>
```

### Visited

```gts
import { Link } from 'carbon-components-ember/components';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <Link @href="#" @visited={{true}} @onClick={{onClick}}>Visited link</Link>
</template>
```

### Disabled

```gts
import { Link } from 'carbon-components-ember/components';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <Link @href="#" @disabled={{true}} @onClick={{onClick}}>Disabled link</Link>
</template>
```
