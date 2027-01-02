# Toggletip

A `Toggletip` is used to provide extra information about an element on the page. It renders a button that, when clicked, shows a popover with additional content. Unlike a `Tooltip`, its content can contain interactive elements like links and buttons, since it stays open until the user dismisses it (by clicking the button again, clicking outside, or pressing <kbd>Escape</kbd>).

`Toggletip` yields a `Button` and `Content` component that coordinate the open/closed state and accessibility attributes between them. `ToggletipLabel` and `ToggletipActions` are standalone helpers for the label next to it and the actions row inside the content.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/toggletip.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/toggletip/usage)

```js
import { Toggletip } from 'carbon-components-ember/components';
```

## Toggletips vs Tooltips

They look alike, but open and close differently. A `Tooltip` shows on hover or focus, for a short hint with nothing in it to interact with. A toggletip opens on a click, or <kbd>Enter</kbd>, and stays open, so its content can have links and buttons.

## Alignment

`@align` says which side of the button the content opens on. Add `-start` or `-end`, as in `top-start`, to line it up with one end of the button. [Alignment](#alignment-1) shows them.

## Customizing content

The yielded `Content` takes any markup or components.

## Actions

Put links and buttons in a `ToggletipActions` at the end of the content, one or two at most, with `sm` buttons:

```gts
<Toggletip as |toggletip|>
  <toggletip.Button @label="Show information"><Information /></toggletip.Button>
  <toggletip.Content>
    <p>Backups run every night.</p>
    <ToggletipActions>
      <Link @href="/backups">See backups</Link>
      <Button @size="sm">Back up now</Button>
    </ToggletipActions>
  </toggletip.Content>
</Toggletip>
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@align` | `"top-left" \| "top-right" \| "bottom-left" \| "bottom-right" \| "left-bottom" \| "left-top" \| "right-bottom" \| "right-top" \| "top" \| "top-start" \| "top-end" \| "bottom" \| "bottom-start" \| "bottom-end" \| "left" \| "left-start" \| "left-end" \| "right" \| "right-start" \| "right-end"` | `'bottom'` | Specify how the toggletip should align with its trigger button. |
| `@alignmentAxisOffset` | `number` |  | **Experimental:** Offsets the toggletip along its alignment axis, as `Popover`'s does, when it floats. |
| `@autoAlign` | `boolean` |  | **Experimental:** Keeps the toggletip within the viewport, as `Popover`'s `autoAlign` does. Defaults to the `enable-v12-autoalign` feature flag. |
| `@as` | `keyof HTMLElementTagNameMap` | `'span'` | The element type to render the outermost node as. |
| `@autoAlignBoundary` | `Element \| "clippingAncestors" \| Element[] \| { x: number; y: number; width: number; height: number; }` |  | **Experimental:** The element `autoAlign` keeps the toggletip within. Defaults to the viewport. |
| `@defaultOpen` | `boolean` | `false` | Specify if the toggletip should be open by default. |
| `@backgroundToken` | `"layer" \| "background"` | `'layer'` | Specify the background token to use. |
| `@border` | `boolean` |  | Specify whether a border should be rendered on the toggletip. |
| `@dropShadow` | `boolean` | `false` | Specify whether a drop shadow should be rendered on the toggletip. |
| `@highContrast` | `boolean` | `true` | Render the toggletip using the high-contrast variant. |
| `@isTabTip` | `boolean` |  | Render the toggletip using the tab tip variant. |
| `@onRequestClose` | `() => void` |  | Called when focus leaves the toggletip, as `Popover`'s `onRequestClose` is. The toggletip closes itself when focus moves to an element outside it. |

## Blocks

- default block
  - yields a hash:
    - `Button`: component
    - `Content`: component

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`Toggletip` yields a `Button` that opens its `Content` on a click. The content can hold interactive elements such as a link and a button; Escape or a click outside closes it.

```gts
import {
  Button,
  Link,
  Toggletip,
  ToggletipActions,
  ToggletipLabel,
} from 'carbon-components-ember/components';
import Information from 'carbon-components-ember/components/icons/information';

<template>
  <div class="toggletip-story__row">
    <ToggletipLabel>Toggletip label</ToggletipLabel>
    <Toggletip @align="bottom" @defaultOpen={{false}} as |t|>
      <t.Button @label="Show information">
        <Information />
      </t.Button>
      <t.Content>
        <p>Lorem ipsum dolor sit amet, di os consectetur adipiscing elit, sed do
          eiusmod tempor incididunt ut fsil labore et dolore magna aliqua.</p>
        <ToggletipActions>
          <Link @href="#">Link action</Link>
          <Button @size="sm">Button</Button>
        </ToggletipActions>
      </t.Content>
    </Toggletip>
  </div>
</template>
```

### Alignment

```gts
import {
  Button,
  Link,
  Toggletip,
  ToggletipActions,
  ToggletipLabel,
} from 'carbon-components-ember/components';
import Information from 'carbon-components-ember/components/icons/information';

<template>
  <div class="toggletip-story__row">
    <ToggletipLabel>Toggletip label</ToggletipLabel>
    <Toggletip @align="right" @defaultOpen={{false}} as |t|>
      <t.Button @label="Show information">
        <Information />
      </t.Button>
      <t.Content>
        <p>This toggletip is aligned to the right of its trigger button instead
          of the default bottom alignment.</p>
        <ToggletipActions>
          <Link @href="#">Link action</Link>
          <Button @size="sm">Button</Button>
        </ToggletipActions>
      </t.Content>
    </Toggletip>
  </div>
</template>
```

### Default Open

```gts
import {
  Button,
  Link,
  Toggletip,
  ToggletipActions,
  ToggletipLabel,
} from 'carbon-components-ember/components';
import Information from 'carbon-components-ember/components/icons/information';

<template>
  <div class="toggletip-story__row">
    <ToggletipLabel>Toggletip label</ToggletipLabel>
    <Toggletip @align="bottom-start" @defaultOpen={{true}} as |t|>
      <t.Button @label="Show information">
        <Information />
      </t.Button>
      <t.Content>
        <p>Lorem ipsum dolor sit amet, di os consectetur adipiscing elit, sed do
          eiusmod tempor incididunt ut fsil labore et dolore magna aliqua.</p>
        <ToggletipActions>
          <Link @href="#">Link action</Link>
          <Button @size="sm">Button</Button>
        </ToggletipActions>
      </t.Content>
    </Toggletip>
  </div>
</template>
```

### Experimental Auto Align

```gts
import { modifier } from 'ember-modifier';
import {
  Button,
  Link,
  Toggletip,
  ToggletipActions,
  ToggletipLabel,
} from 'carbon-components-ember/components';
import Information from 'carbon-components-ember/components/icons/information';

const scrollIntoView = modifier((element: HTMLElement) => {
  element.scrollIntoView({ block: 'center', inline: 'center' });
});

<template>
  <div class="toggletip-story__scroll-area">
    <div>
      <ToggletipLabel>Toggletip label</ToggletipLabel>
      <Toggletip
        @align="bottom"
        @autoAlign={{true}}
        @defaultOpen={{true}}
        as |t|
      >
        <t.Button @label="Show information" {{scrollIntoView}}>
          <Information />
        </t.Button>
        <t.Content>
          <p>Scroll the container up, down, left or right to observe how the
            Toggletip will automatically change its position in attempt to stay
            within the viewport. This works on initial render in addition to on
            scroll.</p>
          <ToggletipActions>
            <Link @href="#">Link action</Link>
            <Button @size="sm">Button</Button>
          </ToggletipActions>
        </t.Content>
      </Toggletip>
    </div>
  </div>
</template>
```
