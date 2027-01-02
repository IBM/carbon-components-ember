# StatusIndicators/preview__ShapeIndicator

Shape indicators can take the form of failed, critical, high, medium, low, cautious, undefined, stable, informative, incomplete, and draft. They are useful for conveying status where color alone would not be accessible.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/shape-indicator.gts)

```js
import { ShapeIndicator } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@align` | `"top-left" \| "top-right" \| "bottom-left" \| "bottom-right" \| "left-bottom" \| "left-top" \| "right-bottom" \| "right-top" \| "top" \| "top-start" \| "top-end" \| "bottom" \| "bottom-start" \| "bottom-end" \| "left" \| "left-start" \| "left-end" \| "right" \| "right-start" \| "right-end"` | `'right'` | Specify how the tooltip should align with the shape in compact mode |
| `@autoAlign` | `boolean` |  | Will auto-align the tooltip in compact mode so it stays within the viewport, moving it to another side when it would otherwise overflow |
| `@kind` (required) | `"undefined" \| "failed" \| "incomplete" \| "informative" \| "critical" \| "high" \| "medium" \| "low" \| "cautious" \| "stable" \| "draft"` |  | The status to show, which picks the shape and its color. |
| `@label` (required) | `string` |  | The text beside the shape. |
| `@compact` | `boolean` |  | `true` to show only the shape, with the label in a tooltip. |
| `@shapeDescription` | `string` |  | Describes the shape for assistive technology. Defaults to `@label`. |
| `@textSize` | `12 \| 14` | `12` | The label's font size in pixels, `12` or `14`. |
| `@tabIndex` | `number` |  | The tooltip trigger's tab order with `@compact`. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`ShapeIndicator` shows every kind with its label. `@textSize` takes 12, the default, or 14.

```gts
import {
  ShapeIndicator,
  ShapeIndicatorKinds,
} from 'carbon-components-ember/components';

const KINDS = ShapeIndicatorKinds.map((kind) => ({
  kind,
  label: kind.charAt(0).toUpperCase() + kind.slice(1),
}));

<template>
  <div class="shape-indicator-story__column">
    {{#each KINDS as |k|}}
      <ShapeIndicator
        @kind={{k.kind}}
        @label={{k.label}}
        @align="right"
        @compact={{false}}
        @shapeDescription="Shape"
        @textSize={{12}}
      />
    {{/each}}
  </div>
</template>
```

### Default With Text Size 14

Shape indicators have two text size options, 12 (default) and 14.

```gts
import {
  ShapeIndicator,
  ShapeIndicatorKinds,
} from 'carbon-components-ember/components';

const KINDS = ShapeIndicatorKinds.map((kind) => ({
  kind,
  label: kind.charAt(0).toUpperCase() + kind.slice(1),
}));

<template>
  <div class="shape-indicator-story__column">
    {{#each KINDS as |k|}}
      <ShapeIndicator
        @kind={{k.kind}}
        @label={{k.label}}
        @align="right"
        @compact={{false}}
        @shapeDescription="Shape"
        @textSize={{14}}
      />
    {{/each}}
  </div>
</template>
```

### Compact

When `@compact` is `true`, the shape indicator displays only the shape, with the label shown in a tooltip on hover/focus. `@shapeDescription` overrides the accessible name (defaults to `@label`).

```gts
import { ShapeIndicator } from 'carbon-components-ember/components';

<template>
  <ShapeIndicator @kind="failed" @label="Failed" @compact={{true}} />
</template>
```
