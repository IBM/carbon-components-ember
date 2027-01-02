# Button/ButtonSkeleton

A loading placeholder for a `Button`, in any of its sizes.

```js
import { ButtonSkeleton } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@href` | `string` |  | Renders the placeholder as a link to this URL, as Carbon React's does. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs" \| "xl" \| "2xl"` | `'lg'` | The size of the button it stands in for. |

## Element

`...attributes` are applied to `HTMLAnchorElement | HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { ButtonSkeleton } from 'carbon-components-ember/components';

<template><ButtonSkeleton @size="lg" /></template>
```
