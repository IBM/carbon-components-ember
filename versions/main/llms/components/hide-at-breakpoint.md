# HideAtBreakpoint

Carbon's `hide-at-*` Sass mixins hide an element at one breakpoint: `hide-at-md` hides it from the md breakpoint until lg, and `hide-at-max` from max up. There's no component: `@use '@carbon/styles/scss/utilities/hide-at-breakpoint' as *;` in your app's Sass and include one, as this page's stylesheet does. Resize the preview to see each box hide at its breakpoint.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/hide-at-breakpoint.stories.gts)

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Hide At Breakpoint

Each box includes the `hide-at-*` mixin for one breakpoint, so it disappears at that breakpoint and shows at the others. Resize the preview to see them change.

```gts
<template>
  <div class="hide-at-breakpoint-story__sm">
    <code>@include hide-at-sm</code>
    <br />
    <br />
    Only hidden on sm breakpoint
  </div>
  <div class="hide-at-breakpoint-story__md">
    <code>@include hide-at-md</code>
    <br />
    <br />
    Only hidden on md breakpoint
  </div>
  <div class="hide-at-breakpoint-story__lg">
    <code>@include hide-at-lg</code>
    <br />
    <br />
    Only hidden on lg breakpoint
  </div>
  <div class="hide-at-breakpoint-story__xlg">
    <code>@include hide-at-xlg</code>
    <br />
    <br />
    Only hidden on xlg breakpoint
  </div>
  <div class="hide-at-breakpoint-story__max">
    <code>@include hide-at-max</code>
    <br />
    <br />
    Only hidden on max breakpoint
  </div>
</template>
```
