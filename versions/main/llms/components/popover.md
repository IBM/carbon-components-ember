# Popover

`Popover` is used for triggering a pop-up next to a trigger element, typically a button, in a given direction. It is a controlled component: the consumer owns the `@open` argument and toggles it (usually from the trigger's click handler), while `Popover` calls `@onRequestClose` whenever the user clicks outside of the popover, moves focus out of it, or presses <kbd>Escape</kbd> while focus is inside the popover content.

Render the trigger element with the `trigger` modifier `Popover` yields on it (`@autoAlign` and `@isTabTip` need it), then the `PopoverContent` it yields, bound to it: `<Popover @open={{this.open}} as |PopoverContent trigger|>`.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/popover.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/popover/usage) | [Accessibility](https://www.carbondesignsystem.com/components/popover/accessibility)

```js
import { Popover } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@align` | `"top-left" \| "top-right" \| "bottom-left" \| "bottom-right" \| "left-bottom" \| "left-top" \| "right-bottom" \| "right-top" \| "top" \| "top-start" \| "top-end" \| "bottom" \| "bottom-start" \| "bottom-end" \| "left" \| "left-start" \| "left-end" \| "right" \| "right-start" \| "right-end"` |  | Specify how the popover should align with the trigger element. |
| `@alignmentAxisOffset` | `number` |  | **Experimental:** Provide an offset value for alignment axis. Only takes effect when the content floats: with `autoAlign`, or Carbon's v12 floating flags. |
| `@as` | `keyof HTMLElementTagNameMap` | `'span'` | The element type to render the outermost node as. |
| `@autoAlign` | `boolean` |  | **Experimental:** Positions the content with Floating UI and keeps it within the viewport (or `autoAlignBoundary`, if provided), flipping it to another side when it doesn't fit. The content renders in the top layer, so overflowing ancestors don't clip it. Defaults to the `enable-v12-autoalign` feature flag. |
| `@autoAlignBoundary` | `Element \| "clippingAncestors" \| Element[] \| { x: number; y: number; width: number; height: number; }` |  | **Experimental:** Specify a bounding element to be used for autoAlign calculations. The viewport is used by default. |
| `@backgroundToken` | `"layer" \| "background"` | `'layer'` | Specify the background token to use. |
| `@border` | `boolean` | `false` | Specify whether a border should be rendered on the popover. |
| `@caret` | `boolean` |  | Specify whether a caret should be rendered. With the `enable-v12-release` feature flag, there's none. |
| `@dropShadow` | `boolean` | `true` | Specify whether a drop shadow should be rendered on the popover. |
| `@highContrast` | `boolean` | `false` | Render the component using the high-contrast variant. |
| `@isTabTip` | `boolean` |  | Render the component using the tab tip variant. |
| `@onRequestClose` | `() => void` |  | Specify a handler for closing the popover. The handler should take care of closing the popover, e.g. changing the `open` argument. Called when the user clicks outside of the popover, presses Escape while focus is inside the popover content, or moves focus out of the popover (and its content), as Carbon React's does. |
| `@open` (required) | `boolean` |  | Specify whether the component is currently open or closed. |

## Blocks

- default block: The trigger, with the yielded `trigger` modifier on it, then the yielded `PopoverContent`. Floating content positions against the element `trigger` marks (else the first other child, as in Carbon React), and `@isTabTip` styles it.
  - yields `PopoverContent` (component)
  - yields `trigger` (`ModifierLike<{ Element: HTMLElement; }>`)

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`Popover` is controlled: the story owns `@open` and toggles it from the trigger. `@onRequestClose` is called when a click outside, focus leaving or Escape asks to close it.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Popover } from 'carbon-components-ember/components';
import CheckboxIcon from 'carbon-components-ember/components/icons/checkbox';

import type { PopoverSignature } from 'carbon-components-ember/components/popover';

function openState(
  args: Partial<PopoverSignature['Args']>,
  initial = args.open ?? true,
) {
  const state = trackedObject({ open: initial });

  const toggle = () => {
    state.open = !state.open;
  };

  const close = () => {
    state.open = false;
    args.onRequestClose?.();
  };

  return { state, toggle, close };
}

const args = {
  open: true,
  caret: true,
  dropShadow: true,
  highContrast: false,
  border: false,
  onRequestClose: (...values: unknown[]) =>
    console.log('onRequestClose', ...values),
};

const { state, toggle, close } = openState(args);

<template>
  <div class="popover-story__centered-row">

    <Popover
      @open={{state.open}}
      @caret={{true}}
      @dropShadow={{true}}
      @border={{false}}
      @highContrast={{false}}
      @onRequestClose={{close}}
      as |PopoverContent trigger|
    >
      <button
        type="button"
        class="popover-story__trigger"
        aria-label="Checkbox"
        aria-expanded={{if state.open "true" "false"}}
        {{on "click" toggle}}
        {{trigger}}
      >
        <CheckboxIcon />
      </button>
      <PopoverContent class="popover-story__content">
        <h2 class="popover-story__title cds--type-heading-compact-01">Available
          storage</h2>
        <p class="cds--type-body-compact-01">
          This server has 150 GB of block storage remaining.
        </p>
      </PopoverContent>
    </Popover>

  </div>
</template>
```

### Tab Tip

`@isTabTip` renders the tab tip variant: no caret, `@align` defaults to `bottom-start`, and the trigger takes `cds--popover--tab-tip__button`.

```gts
// As in an example above: openState.

import { trackedObject } from '@ember/reactive/collections';
import {
  Checkbox,
  Popover,
  RadioButtonGroup,
} from 'carbon-components-ember/components';
import Settings from 'carbon-components-ember/components/icons/settings';

import type { PopoverSignature } from 'carbon-components-ember/components/popover';

const args = {
  open: true,
  caret: true,
  dropShadow: true,
  highContrast: false,
  border: false,
  onRequestClose: (...values: unknown[]) =>
    console.log('onRequestClose', ...values),
};

const one = openState(args, true);
const two = openState(args, false);

<template>
  <div class="popover-story__tab-tips">
    <Popover
      @open={{one.state.open}}
      @align="bottom-start"
      @dropShadow={{true}}
      @border={{false}}
      @isTabTip={{true}}
      @onRequestClose={{one.close}}
      as |PopoverContent trigger|
    >
      <button
        type="button"
        aria-label="Settings"
        aria-expanded={{if one.state.open "true" "false"}}
        {{on "click" one.toggle}}
        {{trigger}}
      >
        <Settings />
      </button>
      <PopoverContent
        class="popover-story__content popover-story__tab-tip-content"
      >
        <RadioButtonGroup
          @name="radio-button-group"
          @defaultSelected="small"
          @orientation="vertical"
        >
          <:legendText>Row height 1</:legendText>
          <:default as |Radio|>
            <Radio @value="small">Small</Radio>
            <Radio @value="large">Large</Radio>
          </:default>
        </RadioButtonGroup>
        <hr class="popover-story__divider" />
        <fieldset class="cds--fieldset">
          <legend class="cds--label">Edit columns</legend>
          <Checkbox @labelText="Name" @defaultChecked={{true}} />
          <Checkbox @labelText="Type" @defaultChecked={{true}} />
          <Checkbox @labelText="Location" @defaultChecked={{true}} />
        </fieldset>
      </PopoverContent>
    </Popover>
    <Popover
      @open={{two.state.open}}
      @align="bottom-end"
      @dropShadow={{true}}
      @border={{false}}
      @isTabTip={{true}}
      @onRequestClose={{two.close}}
      as |PopoverContent trigger|
    >
      <button
        type="button"
        aria-label="Settings"
        aria-expanded={{if two.state.open "true" "false"}}
        {{on "click" two.toggle}}
        {{trigger}}
      >
        <Settings />
      </button>
      <PopoverContent
        class="popover-story__content popover-story__tab-tip-content"
      >
        <RadioButtonGroup
          @name="radio-button-group-2"
          @defaultSelected="small-2"
          @orientation="vertical"
        >
          <:legendText>Row height 2</:legendText>
          <:default as |Radio|>
            <Radio @value="small-2">Small</Radio>
            <Radio @value="large-2">Large</Radio>
          </:default>
        </RadioButtonGroup>
        <hr class="popover-story__divider" />
        <fieldset class="cds--fieldset">
          <legend class="cds--label">Testing</legend>
          <Checkbox @labelText="Name" @defaultChecked={{true}} />
          <Checkbox @labelText="Type" @defaultChecked={{true}} />
          <Checkbox @labelText="Location" @defaultChecked={{true}} />
        </fieldset>
      </PopoverContent>
    </Popover>
  </div>
</template>
```

### Experimental Auto Align

Experimental: `@autoAlign` moves the content to a side that fits in the viewport, here from `top`, and keeps doing so as the page scrolls.

```gts
// As in an example above: openState.

import { trackedObject } from '@ember/reactive/collections';
import { modifier } from 'ember-modifier';
import { Popover } from 'carbon-components-ember/components';
import CheckboxIcon from 'carbon-components-ember/components/icons/checkbox';

import type { PopoverSignature } from 'carbon-components-ember/components/popover';

const scrollIntoView = modifier((element: HTMLElement) => {
  element.scrollIntoView({ block: 'center', inline: 'center' });
});

const args = {
  open: true,
  caret: true,
  dropShadow: true,
  highContrast: false,
  border: false,
  onRequestClose: (...values: unknown[]) =>
    console.log('onRequestClose', ...values),
};

const { state, toggle, close } = openState(args);

<template>
  <div class="popover-story__auto-align-container">
    <Popover
      @open={{state.open}}
      @align="top"
      @caret={{true}}
      @dropShadow={{true}}
      @border={{false}}
      @highContrast={{false}}
      @autoAlign={{true}}
      @onRequestClose={{close}}
      as |PopoverContent trigger|
    >
      <button
        type="button"
        class="popover-story__trigger"
        aria-label="Checkbox"
        aria-expanded={{if state.open "true" "false"}}
        {{scrollIntoView}}
        {{on "click" toggle}}
        {{trigger}}
      >
        <CheckboxIcon />
      </button>
      <PopoverContent class="popover-story__content">
        <p class="popover-story__title cds--type-heading-compact-01">This
          popover uses autoAlign</p>
        <p class="cds--type-body-compact-01">
          Scroll the trigger towards an edge of the viewport to see it pick a
          side that fits.
        </p>
      </PopoverContent>
    </Popover>
  </div>
</template>
```

### Experimental Auto Align Boundary

Experimental: `@autoAlignBoundary` measures the room against an element, here the dashed scrollable box, in place of the viewport.

```gts
// As in an example above: openState.

import { trackedObject } from '@ember/reactive/collections';
import { modifier } from 'ember-modifier';
import { Popover } from 'carbon-components-ember/components';
import CheckboxIcon from 'carbon-components-ember/components/icons/checkbox';

import type { PopoverSignature } from 'carbon-components-ember/components/popover';

const scrollIntoView = modifier((element: HTMLElement) => {
  element.scrollIntoView({ block: 'center', inline: 'center' });
});

const args = {
  open: true,
  caret: true,
  dropShadow: true,
  highContrast: false,
  border: false,
  onRequestClose: (...values: unknown[]) =>
    console.log('onRequestClose', ...values),
};

const { state, toggle, close } = openState(args);
const boundary = trackedObject<{ element?: HTMLElement }>({});
const setBoundary = modifier((element: HTMLElement) => {
  boundary.element = element;
});

<template>
  <div class="popover-story__scroller" {{setBoundary}}>
    <div class="popover-story__wide-spacer"></div>
    <div class="popover-story__anchor">
      {{#if boundary.element}}
        <Popover
          @open={{state.open}}
          @align="top"
          @caret={{true}}
          @dropShadow={{true}}
          @border={{false}}
          @highContrast={{false}}
          @autoAlign={{true}}
          @autoAlignBoundary={{boundary.element}}
          @onRequestClose={{close}}
          as |PopoverContent trigger|
        >
          <button
            type="button"
            class="popover-story__trigger"
            aria-label="Checkbox"
            aria-expanded={{if state.open "true" "false"}}
            {{scrollIntoView}}
            {{on "click" toggle}}
            {{trigger}}
          >
            <CheckboxIcon />
          </button>
          <PopoverContent class="popover-story__content">
            <p class="popover-story__title cds--type-heading-compact-01">This
              popover uses autoAlign</p>
            <p class="cds--type-body-compact-01">
              It stays within the dashed boundary while you scroll it.
            </p>
          </PopoverContent>
        </Popover>
      {{/if}}
      <div class="popover-story__tall-spacer"></div>
    </div>
  </div>
</template>
```

### Tab Tip Experimental Auto Align

Experimental: `@isTabTip` with `@autoAlign`. Requested to open at `bottom-end`, the content moves to a side that fits in the viewport.

```gts
// As in an example above: openState.

import { trackedObject } from '@ember/reactive/collections';
import { modifier } from 'ember-modifier';
import { Popover } from 'carbon-components-ember/components';
import CheckboxIcon from 'carbon-components-ember/components/icons/checkbox';

import type { PopoverSignature } from 'carbon-components-ember/components/popover';

const scrollIntoView = modifier((element: HTMLElement) => {
  element.scrollIntoView({ block: 'center', inline: 'center' });
});

const args = {
  open: true,
  caret: true,
  dropShadow: true,
  highContrast: false,
  border: false,
  onRequestClose: (...values: unknown[]) =>
    console.log('onRequestClose', ...values),
};

const { state, toggle, close } = openState(args);

<template>
  <div class="popover-story__auto-align-container">
    <Popover
      @open={{state.open}}
      @align="bottom-end"
      @dropShadow={{true}}
      @border={{false}}
      @highContrast={{false}}
      @autoAlign={{true}}
      @isTabTip={{true}}
      @onRequestClose={{close}}
      as |PopoverContent trigger|
    >
      <button
        type="button"
        class="popover-story__trigger"
        aria-label="Checkbox"
        aria-expanded={{if state.open "true" "false"}}
        {{scrollIntoView}}
        {{on "click" toggle}}
        {{trigger}}
      >
        <CheckboxIcon />
      </button>
      <PopoverContent class="popover-story__content">
        <p class="popover-story__title cds--type-heading-compact-01">
          This popover uses autoAlign with isTabTip
        </p>
        <p class="cds--type-body-compact-01">It picks a side that fits in the
          viewport.</p>
      </PopoverContent>
    </Popover>
  </div>
</template>
```

### Auto align (at the top of the page)

**Experimental:** `@autoAlign` positions the content with Floating UI, in the top layer, and moves it to another side when it would render outside of the viewport (or `@autoAlignBoundary`). Requested to align `top` right at the top of the page, there isn't enough room above the trigger, so it takes the first side in Carbon's fallback order that fits.

```gts
// As in an example above: openState.

import { trackedObject } from '@ember/reactive/collections';
import { Popover } from 'carbon-components-ember/components';
import CheckboxIcon from 'carbon-components-ember/components/icons/checkbox';

import type { PopoverSignature } from 'carbon-components-ember/components/popover';

const args = {
  open: true,
  caret: true,
  dropShadow: true,
  highContrast: false,
  border: false,
  onRequestClose: (...values: unknown[]) =>
    console.log('onRequestClose', ...values),
};

const { state, toggle, close } = openState(args);

<template>
  <Popover
    @open={{state.open}}
    @align="top"
    @autoAlign={{true}}
    @onRequestClose={{close}}
    as |PopoverContent trigger|
  >
    <button
      type="button"
      class="popover-story__trigger"
      aria-label="Available storage"
      aria-expanded={{if state.open "true" "false"}}
      {{on "click" toggle}}
      {{trigger}}
    >
      <CheckboxIcon />
    </button>
    <PopoverContent class="popover-story__content">
      <p class="popover-story__title cds--type-heading-compact-01">This popover
        uses autoAlign</p>
      <p class="cds--type-body-compact-01">
        It was requested to align on top, but moves to another side when there
        isn't enough room above it in the viewport.
      </p>
    </PopoverContent>
  </Popover>
</template>
```
