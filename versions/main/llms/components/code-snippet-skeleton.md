# CodeSnippet/CodeSnippetSkeleton

A loading placeholder for a `CodeSnippet`: one line for `single`, three for `multi`.

```js
import { CodeSnippetSkeleton } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@type` | `"single" \| "multi"` | `'single'` | `single` shows one line; `multi` shows three. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { CodeSnippetSkeleton } from 'carbon-components-ember/components';

<template><CodeSnippetSkeleton @type="single" /></template>
```
