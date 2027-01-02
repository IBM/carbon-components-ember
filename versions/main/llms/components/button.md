# Button

Buttons are used to initialize an action. Pick the emphasis with `@kind` and the size with `@size`. Handle clicks with `{{on "click"}}`, and make a submit button with `type="submit"`, as on a native `<button>`. With `@href` it renders a link styled as a button, and with `@route` (plus `@models` and `@query`) Ember's `LinkTo` to one of the app's routes.

With `@hasIconOnly`, it shows only its icon, in a tooltip naming it with `@iconDescription`. For a loading state, show an `InlineLoading` in its place while the work runs, as InlineLoading's UX example does.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/button.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/button/usage) | [Accessibility](https://www.carbondesignsystem.com/components/button/accessibility)

```js
import { Button } from 'carbon-components-ember/components';
```

## Radius

Buttons have square corners in Carbon v11 and fully rounded ones in v12. The corners are no argument of the component: they follow CSS custom properties, which a button takes from any element around it. These work in v11 too:

| Custom property | Corner |
| --- | --- |
| `--cds-button-radius` | All of them |
| `--cds-button-radius-ss` | Start-start |
| `--cds-button-radius-se` | Start-end |
| `--cds-button-radius-es` | End-start |
| `--cds-button-radius-ee` | End-end |

The corners follow the writing direction, so they need no other rules for right to left. In Sass, the `radius` mixin of `@carbon/styles/scss/components/button` sets the same properties.

### Flatten a region

Set `--cds-button-radius` on an element to change every button in it:

```css
.my-toolbar {
  --cds-button-radius: 0;
}
```

### Per-corner

A corner's own property wins over `--cds-button-radius`. To join two buttons, round them both and square the corners that meet:

```css
.my-split-primary {
  --cds-button-radius: 0.5rem;
  --cds-button-radius-se: 0;
  --cds-button-radius-ee: 0;
}

.my-split-trigger {
  --cds-button-radius: 0.5rem;
  --cds-button-radius-ss: 0;
  --cds-button-radius-es: 0;
}
```

### Nested regions

A region inside another can set `--cds-button-radius` again for its own buttons. A corner's property set further out still wins there, so set that one again too.

## Danger Button

Pick the danger kind by how much the destructive action stands out in the task. When it's the main or a required step, use `danger`. When it's one of several actions to choose from, use `danger--tertiary` or `danger--ghost`. `@dangerDescription` tells screen reader users that the action is a dangerous one.

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@route` | `string` |  | Links to this route through the Ember router, in place of `@href`, as Ember's `LinkTo`: the link navigates without reloading the page. |
| `@externalRoute` | `string` |  | Links out of an ember-engines engine to one of its `externalRoutes`, by the name the engine gives it, as ember-engines' `LinkToExternal`. Outside an engine it's a route of the app. |
| `@models` | `unknown[]` |  | The models for the route's dynamic segments, in order. |
| `@query` | `Record<string, unknown>` |  | Query params for the route. |
| `@as` | `keyof HTMLElementTagNameMap` |  | The element to render in place of the `<button>` (or, with `@href`, the `<a>`). It overrides `@route`. |
| `@autoAlign` | `boolean` |  | **Experimental:** Keeps an icon-only button's tooltip within the viewport. |
| `@badgeCount` | `number` |  | **Experimental:** Shows a badge on an icon-only button: a dot for `0`, the count above it. Use it with `@kind="ghost"` and `@size="lg"`. |
| `@dangerDescription` | `string` |  | Describes what a danger button does, for assistive technology: a visually hidden span the button points to with `aria-describedby`. For the danger kinds. |
| `@disabled` | `boolean` |  | Disables the button. With `@href` or `@route`, it renders a disabled `<button>` instead of the link. |
| `@href` | `string` |  | Renders a link to this URL, styled as a button. |
| `@hasIconOnly` | `boolean` | `false` | Shows only the icon, in a tooltip that names the button with `@iconDescription`. |
| `@iconDescription` | `string` |  | Names an icon-only button, in its tooltip. |
| `@isExpressive` | `boolean` |  | Uses Carbon's expressive button style. |
| `@isSelected` | `boolean` |  | Marks an icon-only ghost button as selected, with `aria-pressed`. |
| `@kind` | `"primary" \| "secondary" \| "tertiary" \| "ghost" \| "danger" \| "danger--primary" \| "danger--tertiary" \| "danger--ghost"` | `'primary'` | The button's style. |
| `@renderIcon` | `IconComponent` |  | An icon component, shown after the label, or alone with `@hasIconOnly`. It gets no `@size`, as in Carbon React, so Carbon's icons draw at their default 16px. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs" \| "xl" \| "2xl"` | `'lg'` | The button's size. |
| `@tooltipAlignment` | `"start" \| "end" \| "center"` | `'center'` | How an icon-only button's tooltip lines up with it, along `@tooltipPosition`. |
| `@tooltipDropShadow` | `boolean` | `false` | Gives an icon-only button's tooltip a drop shadow. |
| `@tooltipHighContrast` | `boolean` | `true` | Renders an icon-only button's tooltip in the high-contrast theme. |
| `@tooltipPosition` | `"top" \| "bottom" \| "left" \| "right"` | `'top'` | Which side of an icon-only button its tooltip is on. |

## Blocks

- default block: The button's label, or an icon-only button's icon when there's no `@renderIcon`.

## Element

`...attributes` are applied to `HTMLButtonElement | HTMLAnchorElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`Button` triggers an action. `@kind` sets its emphasis, `primary` here, and `@size` its size. Handle the click with `{{on "click"}}`.

```gts
import { Button } from 'carbon-components-ember/components';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <Button @kind="primary" {{on "click" onClick}}>
    Button
  </Button>
</template>
```

### Secondary

```gts
import { Button } from 'carbon-components-ember/components';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <Button @kind="secondary" {{on "click" onClick}}>
    Button
  </Button>
</template>
```

### Tertiary

```gts
import { Button } from 'carbon-components-ember/components';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <Button @kind="tertiary" {{on "click" onClick}}>
    Button
  </Button>
</template>
```

### Danger

`@dangerDescription` tells assistive technology what the button does. A danger button runs its click handler right away; ask for confirmation there if the action needs it.

```gts
import { Button } from 'carbon-components-ember/components';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <Button
    @kind="danger"
    @dangerDescription="Deletes the project"
    {{on "click" onClick}}
  >
    Delete
  </Button>
</template>
```

### Danger Tertiary

```gts
import { Button } from 'carbon-components-ember/components';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <Button @kind="danger--tertiary" {{on "click" onClick}}>
    Tertiary danger button
  </Button>
</template>
```

### Danger Ghost

```gts
import { Button } from 'carbon-components-ember/components';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <Button @kind="danger--ghost" {{on "click" onClick}}>
    Ghost danger button
  </Button>
</template>
```

### Ghost

```gts
import { Button } from 'carbon-components-ember/components';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <Button @kind="ghost" {{on "click" onClick}}>
    Button
  </Button>
</template>
```

### Icon Button

With `@hasIconOnly`, the button shows only `@renderIcon`, in a tooltip that names it with `@iconDescription`. `@tooltipPosition` and `@tooltipAlignment` place the tooltip.

```gts
import { Button } from 'carbon-components-ember/components';
import Add from 'carbon-components-ember/components/icons/add';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <Button
    @kind="primary"
    @hasIconOnly={{true}}
    @renderIcon={{Add}}
    @iconDescription="Icon Description"
    {{on "click" onClick}}
  />
</template>
```

### Icon Button With Badge

**Experimental:** `@badgeCount` shows a badge on an icon-only ghost button of size `lg`: a dot for `0`, the count above it.

```gts
import { Button } from 'carbon-components-ember/components';
import Notification from 'carbon-components-ember/components/icons/notification';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <Button
    @kind="ghost"
    @size="lg"
    @hasIconOnly={{true}}
    @renderIcon={{Notification}}
    @iconDescription="Notification"
    @badgeCount={{4}}
    {{on "click" onClick}}
  />
</template>
```

### With Icon

`@renderIcon` shows an icon after the label.

```gts
import { Button } from 'carbon-components-ember/components';
import Add from 'carbon-components-ember/components/icons/add';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <Button @renderIcon={{Add}} {{on "click" onClick}}>
    Button
  </Button>
</template>
```

### Link

With `@href`, the button is a link. With `@disabled` as well, it renders a disabled `<button>` instead.

```gts
import { Button } from 'carbon-components-ember/components';

<template>
  <Button @href="https://carbondesignsystem.com/components/button/usage/">
    Button usage
  </Button>
</template>
```

### Sizes

```gts
import { Button } from 'carbon-components-ember/components';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <div class="button-story__stack">
    <Button @size="xs" {{on "click" onClick}}>Extra small</Button>
    <Button @size="sm" {{on "click" onClick}}>Small</Button>
    <Button @size="md" {{on "click" onClick}}>Medium</Button>
    <Button @size="lg" {{on "click" onClick}}>Large</Button>
    <Button @size="xl" {{on "click" onClick}}>Extra large</Button>
    <Button @size="2xl" {{on "click" onClick}}>2XL</Button>
  </div>
</template>
```

### Disabled

`@disabled` turns the button off, so it can't be focused or pressed.

```gts
import { Button } from 'carbon-components-ember/components';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <Button @kind="primary" @disabled={{true}} {{on "click" onClick}}>
    Button
  </Button>
</template>
```

### Skeleton

`ButtonSkeleton` stands in for the component while its content loads. Its own page has controls for its arguments.

```gts
import { ButtonSkeleton } from 'carbon-components-ember/components';

<template><ButtonSkeleton /></template>
```
