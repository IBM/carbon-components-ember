# IconButton

An icon button shows only its icon, in a tooltip that names it with `@label`. Put the icon in its block, and handle clicks with `{{on "click"}}`. `@align` places the tooltip. Button renders one with `@hasIconOnly`.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/icon-button.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/button/usage)

```js
import { IconButton } from 'carbon-components-ember/components';
```

## Kind

`@kind` takes the kinds of a `Button`: `primary`, `secondary`, `tertiary`, `ghost` and the danger ones. With a danger kind, `@dangerDescription` tells screen reader users that the action is a dangerous one.

## Alignment

`@align` says which side of the button the tooltip opens on, `top` by default. Add `-start` or `-end`, as in `bottom-end`, to line it up with one end of the button, at the edge of the page for example.

## Customizing the label

`@label` is the tooltip's text and the button's accessible name, so say what the button does rather than what its icon shows. It can't hold anything to interact with.

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@route` | `string` |  | Links to this route through the Ember router, in place of `@href`, as Ember's `LinkTo`: the link navigates without reloading the page. |
| `@externalRoute` | `string` |  | Links out of an ember-engines engine to one of its `externalRoutes`, by the name the engine gives it, as ember-engines' `LinkToExternal`. Outside an engine it's a route of the app. |
| `@models` | `unknown[]` |  | The models for the route's dynamic segments, in order. |
| `@query` | `Record<string, unknown>` |  | Query params for the route. |
| `@align` | `"top-left" \| "top-right" \| "bottom-left" \| "bottom-right" \| "left-bottom" \| "left-top" \| "right-bottom" \| "right-top" \| "top" \| "top-start" \| "top-end" \| "bottom" \| "bottom-start" \| "bottom-end" \| "left" \| "left-start" \| "left-end" \| "right" \| "right-start" \| "right-end"` |  | How the tooltip lines up with the button. |
| `@as` | `keyof HTMLElementTagNameMap` |  | Button's `@as`, which Carbon React's Button passes on to its icon-only button. |
| `@autoAlign` | `boolean` |  | **Experimental:** Keeps the tooltip within the viewport. |
| `@badgeCount` | `number` |  | **Experimental:** Shows a badge on the button: a dot for `0`, the count above it. Use it with `@kind="ghost"` and `@size="lg"`, and with `0`, say in `@label` that there's something new. |
| `@closeOnActivation` | `boolean` | `true` | Closes the tooltip when the button is activated (clicked, or Enter or Space). |
| `@dangerDescription` | `string` |  | Describes what a danger button does, for assistive technology. |
| `@defaultOpen` | `boolean` | `false` | Opens the tooltip when it first renders. |
| `@disabled` | `boolean` |  | Disables the button, and hides the badge. |
| `@dropShadow` | `boolean` | `false` | Gives the tooltip a drop shadow. |
| `@enterDelayMs` | `number` | `100` | How long to wait, in milliseconds, before showing the tooltip. |
| `@highContrast` | `boolean` | `true` | Renders the tooltip in the high-contrast theme. |
| `@href` | `string` |  | Renders a link to this URL, styled as the button. |
| `@isExpressive` | `boolean` |  | Button's `@isExpressive`, which Carbon React's Button passes on. |
| `@isSelected` | `boolean` |  | Marks a ghost button as selected, with `aria-pressed`. |
| `@kind` | `"primary" \| "secondary" \| "tertiary" \| "ghost" \| "danger" \| "danger--primary" \| "danger--tertiary" \| "danger--ghost"` | `'primary'` | The button's style. |
| `@label` (required) | `string` |  | The tooltip's text, which names the button. Text in the block isn't announced. |
| `@leaveDelayMs` | `number` | `100` | How long to wait, in milliseconds, before hiding the tooltip. |
| `@renderIcon` | `IconComponent` |  | An icon to render in the button, as Button's `@renderIcon`. Carbon React's IconButton passes it to ButtonBase. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs"` | `'lg'` | The button's size. |
| `@wrapperClasses` | `string` |  | Classes for the tooltip that wraps the button. |

## Blocks

- default block: The icon.

## Element

`...attributes` are applied to `HTMLButtonElement | HTMLAnchorElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`IconButton` is a button with only an icon, which goes in its block. `@label` is the text of its tooltip and its accessible name, and `@align` sets where the tooltip sits.

```gts
import { IconButton } from 'carbon-components-ember/components';
import Edit from 'carbon-components-ember/components/icons/edit';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <div class="icon-button-story__frame">
    <IconButton
      @align="bottom"
      @closeOnActivation={{true}}
      @defaultOpen={{true}}
      @disabled={{false}}
      @dropShadow={{false}}
      @enterDelayMs={{100}}
      @highContrast={{true}}
      @isSelected={{false}}
      @kind="primary"
      @label="Custom label"
      @leaveDelayMs={{100}}
      @size="lg"
      {{on "click" onClick}}
    ><Edit /></IconButton>
  </div>
</template>
```

### With Badge Indicator

**Experimental:** `@badgeCount` shows a badge on a ghost button of size `lg`: a dot for `0`, the count above it, which describes the button.

```gts
import { IconButton } from 'carbon-components-ember/components';
import Notification from 'carbon-components-ember/components/icons/notification';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <div class="icon-button-story__frame">
    <IconButton
      @align="bottom"
      @autoAlign={{true}}
      @badgeCount={{4}}
      @closeOnActivation={{true}}
      @disabled={{false}}
      @dropShadow={{false}}
      @enterDelayMs={{100}}
      @highContrast={{true}}
      @isSelected={{false}}
      @kind="ghost"
      @label="Notifications"
      @leaveDelayMs={{100}}
      @size="lg"
      {{on "click" onClick}}
    ><Notification /></IconButton>
  </div>
</template>
```
