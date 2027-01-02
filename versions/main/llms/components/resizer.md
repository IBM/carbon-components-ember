# Resizer

A draggable (and keyboard-operable) handle placed between two sibling elements. By default `Resizer` resizes its previous and next DOM siblings directly as it's dragged; pass `@onResize` to take full control instead (for example, to drive a CSS Grid's `grid-template-columns`). Any content passed to the default block is rendered inside the handle, which is useful for a custom drag icon.

Drag the handle with a mouse, or focus it and use the arrow keys (hold <kbd>Shift</kbd> for larger steps, or press <kbd>Home</kbd>/<kbd>End</kbd> to jump to a boundary). Double-clicking the handle resets the siblings to the size they had when it was inserted.

By design, the resting handle is a subtle `border-subtle`-colored 4px bar, much more visible on hover/focus (`border-interactive`). Carbon's docs suggest enhancing the trigger cue with a pseudo-element or custom children if needed; every story here widens the hit area with an invisible `::before`.

```js
import { Resizer } from 'carbon-components-ember/components';
```

## A11y

The handle is a `separator` that takes focus. Name it with `aria-label`, after what it resizes, such as "Resize the side panel".

It tells screen reader users its position, `aria-valuenow`, as the first panel's share of the two from 0 to 100. With `@onResize`, where you size the panels, set `aria-valuenow` yourself if that share isn't what counts.

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@orientation` (required) | `"horizontal" \| "vertical"` |  | Whether the resizer handle is oriented horizontally (resize up/down) or vertically (resize left/right). |
| `@onResize` | `(event: MouseEvent \| KeyboardEvent, delta: number) => void` |  | Called on every resize movement with the delta (px) from the drag/key start position, positive when the previous sibling grows: a move down, or right (left, in right to left). When provided the component becomes fully controlled — sibling sizes are NOT updated automatically, nor `aria-valuenow` if the caller sets it. |
| `@onResizeEnd` | `(event: MouseEvent \| KeyboardEvent, element: HTMLDivElement) => void` |  | Called once when a resize interaction ends (mouse-up, or a debounced moment after the last key-driven resize). Receives the resizer's element. |
| `@onDoubleClick` | `(event: MouseEvent) => void` |  | Called on double-click. When provided, the default reset-to-initial- sizes behavior is suppressed. |
| `@thickness` | `number` | `4` | Thickness of the handle in px. |

## Blocks

- default block: Optional content rendered inside the handle (e.g. custom drag icons).

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Single panel (no boundaries)

```gts
import { Resizer } from 'carbon-components-ember/components';

<template>
  <div class="resizer-story">

    <div class="resizer-story__frame">
      <div class="resizer-story__panel" data-test-panel>
        <h5>Single panel</h5>
        <p>Drag the handle below, or focus it and use the arrow keys.</p>
      </div>
      <Resizer @orientation="horizontal" />
    </div>

  </div>
</template>
```

### Single panel (bounded)

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Resizer } from 'carbon-components-ember/components';

const onResizeEnd = (...values: unknown[]) =>
  console.log('onResizeEnd', ...values);

const state = trackedObject({ lastHeight: 'initial' });

const announce = (
  event: MouseEvent | KeyboardEvent,
  element: HTMLDivElement,
) => {
  const panel = element.previousElementSibling as HTMLElement | null;

  state.lastHeight = panel?.style.height || 'initial';
  onResizeEnd?.(event, element);
};

<template>
  <div class="resizer-story">

    <div class="resizer-story__frame-fixed">
      <div class="resizer-story__body">
        <h5>Single panel (bounded)</h5>
        <p>Constrained within a 200px-tall container.</p>
      </div>
      <Resizer @orientation="horizontal" @onResizeEnd={{announce}} />
    </div>
    <p data-test-announcement>Last announced height:
      {{state.lastHeight}}</p>

  </div>
</template>
```

### Single panel (overlay)

```gts
import { Resizer } from 'carbon-components-ember/components';

<template>
  <div class="resizer-story">

    <div class="resizer-story__overlay-host">
      <div class="resizer-story__main">
        <h5>Main content</h5>
        <p>This stays fixed in the background while the overlay panel below is
          resized from its top edge.</p>
      </div>
      <div class="resizer-story__overlay">
        <Resizer @orientation="horizontal" />
        <div class="resizer-story__overlay-body">
          <h5>Overlay panel</h5>
          <p>Resize me from the top edge.</p>
        </div>
      </div>
    </div>

  </div>
</template>
```

### Two panels (horizontal)

```gts
import { Resizer } from 'carbon-components-ember/components';

<template>
  <div class="resizer-story">

    <div class="resizer-story__vertical">
      <div class="resizer-story__pane">
        <h5>Top panel</h5>
      </div>
      <Resizer @orientation="horizontal" />
      <div class="resizer-story__pane">
        <h5>Bottom panel</h5>
      </div>
    </div>

  </div>
</template>
```

### Two panels (vertical)

`@orientation="vertical"` makes a vertical divider, which resizes the panels on its left and right. Arrow keys move it, and Home collapses the first panel.

```gts
import { Resizer } from 'carbon-components-ember/components';

<template>
  <div class="resizer-story">

    <div class="resizer-story__horizontal">
      <div class="resizer-story__side-pane" data-test-left>
        <h5>Left panel</h5>
      </div>
      <Resizer @orientation="vertical" />
      <div class="resizer-story__side-pane">
        <h5>Right panel</h5>
      </div>
    </div>

  </div>
</template>
```

### Four panels

```gts
import { Resizer } from 'carbon-components-ember/components';

<template>
  <div class="resizer-story">

    <div class="resizer-story__split">
      <div class="resizer-story__split-column">
        <div class="resizer-story__half-panel"><h5>Top left</h5></div>
        <Resizer @orientation="horizontal" />
        <div class="resizer-story__half-panel"><h5>Bottom left</h5></div>
      </div>
      <Resizer @orientation="vertical" />
      <div class="resizer-story__split-column">
        <div class="resizer-story__half-panel"><h5>Top right</h5></div>
        <Resizer @orientation="horizontal" />
        <div class="resizer-story__half-panel"><h5>Bottom right</h5></div>
      </div>
    </div>

  </div>
</template>
```

### Two panels vertical (grid)

```gts
import { trackedObject } from '@ember/reactive/collections';
import style from 'ember-style-modifier';
import { Resizer } from 'carbon-components-ember/components';

const args = {
  onResize: (...values: unknown[]) => console.log('onResize', ...values),
};
const onDoubleClick = (...values: unknown[]) =>
  console.log('onDoubleClick', ...values);

const state = trackedObject({ fraction: 0.5 });

const onResize = (event: MouseEvent | KeyboardEvent, delta: number) => {
  state.fraction = Math.max(0.1, Math.min(0.9, state.fraction + delta / 600));
  args.onResize?.(event, delta);
};

const reset = (event: MouseEvent) => {
  state.fraction = 0.5;
  onDoubleClick?.(event);
};

const gridStyle = (fraction: number) => ({
  display: 'grid',
  gridTemplateColumns: `${fraction}fr auto ${1 - fraction}fr`,
  width: '100%',
  maxWidth: '600px',
  height: '200px',
});

<template>
  <div class="resizer-story">

    <div {{style (gridStyle state.fraction)}} data-test-grid>
      <div class="resizer-story__grid-pane">
        <h5>Left panel</h5>
      </div>
      <Resizer
        @orientation="vertical"
        @onResize={{onResize}}
        @onDoubleClick={{reset}}
      />
      <div class="resizer-story__grid-pane">
        <h5>Right panel</h5>
      </div>
    </div>

  </div>
</template>
```

### With custom handles

```gts
import { Resizer } from 'carbon-components-ember/components';
import DragVertical from 'carbon-components-ember/components/icons/drag-vertical';

<template>
  <div class="resizer-story">

    <div class="resizer-story__examples">
      <div class="resizer-story__small-frame">
        <div class="resizer-story__panel">
          <p>This panel demonstrates a custom drag handle with an icon</p>
        </div>
        <Resizer @orientation="horizontal">
          <DragVertical @size="16" @svgClass="custom-drag-handler-1" />
        </Resizer>
      </div>
      <div class="resizer-story__small-frame">
        <div class="resizer-story__panel">
          <p>This panel demonstrates a custom drag handle with static divs</p>
        </div>
        <Resizer @orientation="horizontal">
          <div class="custom-drag-handler-4">
            <div></div>
            <div></div>
          </div>
        </Resizer>
      </div>
    </div>

  </div>
</template>
```
