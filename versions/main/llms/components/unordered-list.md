# UnorderedList

Unordered lists are groupings of related content that have no priority.

Each item is a `ListItem`: a single `<li>` with the styles it needs to work as a child of `OrderedList` or `UnorderedList`. It has no arguments of its own; any attributes passed to it (`id`, `class`, ...) are applied to the underlying `<li>`. A `ListItem` can contain a nested list (with `@nested={{true}}`) to build multi-level lists.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/unordered-list.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/list/usage) | [Accessibility](https://www.carbondesignsystem.com/components/list/accessibility)

```js
import { UnorderedList } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@nested` | `boolean` | `false` | `true` for a list inside another list's item. |
| `@isExpressive` | `boolean` | `false` | `true` to use the expressive type. |

## Blocks

- default block
  - yields `ListItem` (component)

## Element

`...attributes` are applied to `HTMLUListElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`UnorderedList` renders a `<ul>` of `ListItem`s.

```gts
import { ListItem, UnorderedList } from 'carbon-components-ember/components';

<template>
  <UnorderedList @isExpressive={{false}} @nested={{false}}>
    <ListItem>Review pull requests</ListItem>
    <ListItem>Update dependencies</ListItem>
    <ListItem>Publish the release notes</ListItem>
  </UnorderedList>
</template>
```

### nested

`@nested` lists inside a `ListItem` take the nested list styles.

```gts
import { ListItem, UnorderedList } from 'carbon-components-ember/components';

<template>
  <UnorderedList @isExpressive={{false}}>
    <ListItem>
      Prepare the release
      <UnorderedList @isExpressive={{false}} @nested={{true}}>
        <ListItem>Review pull requests</ListItem>
        <ListItem>
          Update dependencies
          <UnorderedList @isExpressive={{false}} @nested={{true}}>
            <ListItem>Run the test suite</ListItem>
            <ListItem>Resolve security alerts</ListItem>
          </UnorderedList>
        </ListItem>
      </UnorderedList>
    </ListItem>
    <ListItem>Publish the release notes</ListItem>
    <ListItem>Notify maintainers</ListItem>
  </UnorderedList>
</template>
```
