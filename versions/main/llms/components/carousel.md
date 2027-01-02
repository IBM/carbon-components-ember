# Carousel

`Carousel` is a view-stack carousel for
[Carbon AI Chat](https://github.com/carbon-design-system/carbon-ai-chat).
Each direct child passed to its default block becomes one view, also when it's
added, removed or moved later. Unlike the
rest of this addon's AI Chat components, navigation, the change event and the
`N / M` index readout aren't reimplemented here — they delegate directly to
`@carbon/utilities`'s `initCarousel`, the same view-stack engine upstream
itself uses.

```js
import { Carousel } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@nextBtnText` | `string` | `'Go to next slide.'` | Names the next button. |
| `@previousBtnText` | `string` | `'Go to previous slide.'` | Names the previous button. |
| `@currentIndex` | `number` |  | The view to show, moved to without reporting it through `@onChange`. It can be one that renders later. Leave it out for a carousel the user alone steps through. |
| `@onChange` | `(data: CarouselResponse) => void` |  | Called whenever the active view finishes transitioning, and once for the first view when the carousel starts (when it shows, if it mounts hidden), unless `@currentIndex` is set. Also called once if views being added, removed or moved change the index shown, or cut a move short. |

## Blocks

- default block: Each direct child is one view of the carousel.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { Card, Carousel } from 'carbon-components-ember/ai-chat';

const CARDS = Array.from({ length: 8 }, (_, index) => `Card ${index + 1}`);

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <Carousel
    @nextBtnText="Next"
    @previousBtnText="Previous"
    @onChange={{onChange}}
  >
    {{#each CARDS as |card|}}
      <Card>
        <:body><div
            class="ai-chat-carousel-story__padded"
          >{{card}}</div></:body>
      </Card>
    {{/each}}
  </Carousel>
</template>
```

### Reacting To View Changes

`@onChange` is called with `initCarousel`'s response object whenever the active view finishes transitioning, and once for the first view when the carousel starts (when it shows, if it mounts hidden).

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Carousel } from 'carbon-components-ember/ai-chat';

import type { CarouselResponse } from '@carbon/utilities/carousel';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject({ lastChange: 'none yet' });

const onChange = (data: CarouselResponse) => {
  state.lastChange = `view ${data.currentIndex + 1} of ${data.totalViews}`;
  args.onChange?.(data);
};

<template>
  <p>Last change: {{state.lastChange}}</p>
  <Carousel
    @previousBtnText="Previous"
    @nextBtnText="Next"
    @onChange={{onChange}}
  >
    <div>View 1</div>
    <div>View 2</div>
  </Carousel>
</template>
```

### Views Arriving Later

Views can be added, removed and moved after the carousel starts, as when sources stream in. The view shown stays shown.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Carousel } from 'carbon-components-ember/ai-chat';
import { Button } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

const views = trackedObject({ list: ['View 1', 'View 2'] });

const addView = () => {
  views.list = [...views.list, `View ${views.list.length + 1}`];
};

<template>
  <Button
    @kind="tertiary"
    @size="sm"
    class="ai-chat-carousel-story__add"
    {{on "click" addView}}
  >
    Add a view
  </Button>
  <Carousel
    @previousBtnText="Previous"
    @nextBtnText="Next"
    @onChange={{onChange}}
  >
    {{#each views.list as |label|}}
      <div class="ai-chat-carousel-story__padded">{{label}}</div>
    {{/each}}
  </Carousel>
</template>
```
