# OrderedList

Ordered lists are groupings of related content where the order of the items within the group is meaningful.

Each item is a `ListItem`: a single `<li>` with the styles it needs to work as a child of `OrderedList` or `UnorderedList`. It has no arguments of its own; any attributes passed to it (`id`, `class`, ...) are applied to the underlying `<li>`. A `ListItem` can contain a nested list to build multi-level lists.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/ordered-list.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/list/usage) | [Accessibility](https://www.carbondesignsystem.com/components/list/accessibility)

```js
import { OrderedList } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@nested` | `boolean` | `false` | `true` for a list inside another list's item. |
| `@native` | `boolean` | `false` | `true` to number the items with the browser's own list numbering. |
| `@isExpressive` | `boolean` | `false` | `true` to use the expressive type. |

## Blocks

- default block
  - yields `ListItem` (component)

## Element

`...attributes` are applied to `HTMLOListElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`OrderedList` renders an `<ol>` of `ListItem`s.

```gts
import { ListItem, OrderedList } from 'carbon-components-ember/components';

const ITEMS = Array.from({ length: 13 });

<template>
  <OrderedList @isExpressive={{false}} @native={{false}} @nested={{false}}>
    {{#each ITEMS}}
      <ListItem>Ordered List level 1</ListItem>
    {{/each}}
  </OrderedList>
</template>
```

### Nested

Ordered lists can be nested inside of each other using the `@nested` argument on the inner lists.

```gts
import { ListItem, OrderedList } from 'carbon-components-ember/components';

<template>
  <OrderedList @isExpressive={{false}} @native={{false}}>
    <ListItem>
      Ordered List level 1
      <OrderedList @isExpressive={{false}} @native={{false}} @nested={{true}}>
        <ListItem>Ordered List level 2</ListItem>
        <ListItem>
          Ordered List level 2
          <OrderedList
            @isExpressive={{false}}
            @native={{false}}
            @nested={{true}}
          >
            <ListItem>Ordered List level 3</ListItem>
            <ListItem>Ordered List level 3</ListItem>
          </OrderedList>
        </ListItem>
      </OrderedList>
    </ListItem>
    <ListItem>Ordered List level 1</ListItem>
    <ListItem>Ordered List level 1</ListItem>
  </OrderedList>
</template>
```

### Native List Styles

Use the `@native` argument to render the list using the browser's native ordered list numbering instead of the custom Carbon counter.

```gts
import { ListItem, OrderedList } from 'carbon-components-ember/components';

const NATIVE_TAIL = Array.from({ length: 8 });

<template>
  <OrderedList @isExpressive={{false}} @native={{true}}>
    <ListItem>Ordered List level 1</ListItem>
    <ListItem>Ordered List level 1</ListItem>
    <ListItem>Ordered List level 1</ListItem>
    <ListItem>
      Ordered List level 1
      <OrderedList @isExpressive={{false}} @native={{true}} @nested={{true}}>
        <ListItem>Ordered List level 2</ListItem>
        <ListItem>Ordered List level 2</ListItem>
        <ListItem>Ordered List level 2</ListItem>
        <ListItem>Ordered List level 2</ListItem>
      </OrderedList>
    </ListItem>
    {{#each NATIVE_TAIL}}
      <ListItem>Ordered List level 1</ListItem>
    {{/each}}
  </OrderedList>
</template>
```
