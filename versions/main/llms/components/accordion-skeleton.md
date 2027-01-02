# Accordion/AccordionSkeleton

A loading placeholder for an `Accordion`: `@count` items, with the first one open unless `@open` is `false`.

```js
import { AccordionSkeleton } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@align` | `"start" \| "end"` | `'end'` | Which side the chevrons sit on. |
| `@count` | `number` | `4` | How many items to show. |
| `@isFlush` | `boolean` |  | Removes the items' side padding, unless `@align` is `start`. |
| `@open` | `boolean` | `true` | Shows the first item open. |
| `@ordered` | `boolean` | `false` | Renders an `<ol>` in place of a `<ul>`. |

## Element

`...attributes` are applied to `HTMLUListElement | HTMLOListElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { AccordionSkeleton } from 'carbon-components-ember/components';

<template>
  <div class="accordion-skeleton-story__container">
    <AccordionSkeleton
      @align="end"
      @count={{4}}
      @isFlush={{false}}
      @open={{true}}
      @ordered={{false}}
    />
  </div>
</template>
```
