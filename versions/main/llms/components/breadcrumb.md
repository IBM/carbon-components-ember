# Breadcrumb

The breadcrumb is a secondary navigation pattern that helps a user understand the hierarchy among levels and navigate back through them. Its items are the `BreadcrumbItem` it yields: one with `@href`, or `@route` for one of the app's routes, is a link, one without is text, and `@isCurrentPage` marks the current page. To render your own link, give the item block params (`<BreadcrumbItem as |item|>`): `@href` is then unused, and `item.class` and `item.ariaCurrent` go on your link. `item.ariaCurrent` comes from `@ariaCurrent` only, as in Carbon React. For levels collapsed into a menu, render `item.OverflowMenu`, which the item sets up for a breadcrumb.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/breadcrumb.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/breadcrumb/usage) | [Accessibility](https://www.carbondesignsystem.com/components/breadcrumb/accessibility)

```js
import { Breadcrumb } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@noTrailingSlash` | `boolean` |  | Optional prop to omit the trailing slash for the breadcrumbs |
| `@size` | `"sm" \| "md"` | `'md'` | Specify the size of the Breadcrumb. |

## Blocks

- default block: The trail: the yielded `BreadcrumbItem`s.
  - yields `BreadcrumbItem` (component)

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`Breadcrumb` shows the path to the current page. Each `BreadcrumbItem` it yields takes an `@href`, or a link of your own.

```gts
import { Breadcrumb } from 'carbon-components-ember/components';

<template>
  <Breadcrumb
    @noTrailingSlash={{false}}
    @size="md"
    aria-label="Breadcrumb container"
    as |BreadcrumbItem|
  >
    <BreadcrumbItem as |item|>
      <a
        href="/#"
        class={{item.class}}
        aria-current={{item.ariaCurrent}}
      >Breadcrumb 1</a>
    </BreadcrumbItem>
    <BreadcrumbItem @href="#">Breadcrumb 2</BreadcrumbItem>
    <BreadcrumbItem @href="#">Breadcrumb 3</BreadcrumbItem>
    <BreadcrumbItem @href="#">Breadcrumb 4</BreadcrumbItem>
  </Breadcrumb>
</template>
```

### Current Page

The last item is the current page: `@isCurrentPage` styles it and sets `aria-current` on it.

```gts
import { Breadcrumb } from 'carbon-components-ember/components';

<template>
  <Breadcrumb @noTrailingSlash={{false}} @size="md" as |BreadcrumbItem|>
    <BreadcrumbItem @href="#">Breadcrumb 1</BreadcrumbItem>
    <BreadcrumbItem @href="#">Breadcrumb 2</BreadcrumbItem>
    <BreadcrumbItem @isCurrentPage={{true}}>Breadcrumb 3</BreadcrumbItem>
  </Breadcrumb>
</template>
```

### Breadcrumb With Overflow Menu

Levels in the middle collapse into an OverflowMenu: render `item.OverflowMenu`, which the item sets up as Carbon React sets up an OverflowMenu child, with the breadcrumb menu class and offset and the horizontal icon.

```gts
import { Breadcrumb } from 'carbon-components-ember/components';

<template>
  <Breadcrumb
    @noTrailingSlash={{true}}
    @size="md"
    aria-label="Breadcrumb container"
    as |BreadcrumbItem|
  >
    <BreadcrumbItem as |item|>
      <a
        href="/#"
        class={{item.class}}
        aria-current={{item.ariaCurrent}}
      >Breadcrumb 1</a>
    </BreadcrumbItem>
    <BreadcrumbItem @href="#">Breadcrumb 2</BreadcrumbItem>
    <BreadcrumbItem as |item|>
      <item.OverflowMenu
        @align="bottom"
        @ariaLabel="Overflow menu in a breadcrumb"
        as |OverflowMenuItem|
      >
        <OverflowMenuItem @itemText="Breadcrumb 3" />
        <OverflowMenuItem @itemText="Breadcrumb 4" />
      </item.OverflowMenu>
    </BreadcrumbItem>
    <BreadcrumbItem @href="#">Breadcrumb 5</BreadcrumbItem>
    <BreadcrumbItem @isCurrentPage={{true}}>Breadcrumb 6</BreadcrumbItem>
  </Breadcrumb>
</template>
```

### Skeleton

`BreadcrumbSkeleton` stands in for the component while its content loads. Its own page has controls for its arguments.

```gts
import { BreadcrumbSkeleton } from 'carbon-components-ember/components';

<template><BreadcrumbSkeleton /></template>
```
