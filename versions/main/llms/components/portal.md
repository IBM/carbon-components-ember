# Portal

Helper component for rendering content within a portal. By default, the portal renders into the topmost open `Modal`, so the content can be used over it, else into `document.body`; it renders again whenever a modal opens or closes, unless you pass a `@container`. You can customize this behavior with the `@container` argument. Any content yielded to this component will be rendered inside of the container.

```js
import { Portal } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@container` | `HTMLElement` |  | Provide a DOM node to render the portal's content into. Defaults to the topmost open `Modal`, so the content can be used over it, else the `carbon.layers` service's `root`, else `document.body`. Without it, the content renders again whenever a modal opens or closes; pass one to keep it in place. With an open modal of its own, it stays below that one. |

## Blocks

- default block

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { trackedObject } from '@ember/reactive/collections';
import { modifier } from 'ember-modifier';
import { Portal } from 'carbon-components-ember/components';

const state = trackedObject<{ container?: HTMLElement }>({});
const setContainer = modifier((element: HTMLElement) => {
  state.container = element;
});

<template>
  <p>Portal target:</p>
  <div
    data-test-portal-target
    class="portal-story__target"
    {{setContainer}}
  ></div>

  <div data-test-portal-origin>
    This content renders in place.
    {{#if state.container}}
      <Portal @container={{state.container}}>
        <div>This content is rendered into the target above via a Portal.</div>
      </Portal>
    {{/if}}
  </div>
</template>
```

### Document Body

```gts
import { Portal } from 'carbon-components-ember/components';

<template>
  <p>The portaled content is appended to the end of the page.</p>
  <Portal>
    <div data-test-body-portal>This content is rendered into document.body.</div>
  </Portal>
</template>
```
