# ListItem

A `ListItem` renders a single `<li>` element with the styles needed for it to work as a child of `OrderedList` or `UnorderedList`. It has no arguments of its own; any attributes passed to it (`id`, `class`, ...) are applied to the underlying `<li>`.

```js
import { ListItem } from 'carbon-components-ember/components';
```

## Blocks

- default block: Specify the content for the ListItem

## Element

`...attributes` are applied to `HTMLLIElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### ListItem

```gts
import { ListItem, UnorderedList } from 'carbon-components-ember/components';

<template>
  <UnorderedList>
    <ListItem>Item 1</ListItem>
    <ListItem>Item 2</ListItem>
    <ListItem>Item 3</ListItem>
  </UnorderedList>
</template>
```

### Within an OrderedList

```gts
import { ListItem, OrderedList } from 'carbon-components-ember/components';

<template>
  <OrderedList>
    <ListItem>Ordered List level 1</ListItem>
    <ListItem>Ordered List level 1</ListItem>
    <ListItem>Ordered List level 1</ListItem>
  </OrderedList>
</template>
```

### Nested

`ListItem` can contain a nested `OrderedList` or `UnorderedList` to build multi-level lists.

```gts
import { ListItem, OrderedList } from 'carbon-components-ember/components';

<template>
  <OrderedList>
    <ListItem>
      Ordered List level 1
      <OrderedList @nested={{true}}>
        <ListItem>Ordered List level 2</ListItem>
        <ListItem>
          Ordered List level 2
          <OrderedList @nested={{true}}>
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
