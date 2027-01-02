# StatusIndicators/preview__IconIndicator

Icon indicators pair a status icon with a label to communicate the state of an item. They support the kinds `failed`, `caution-major`, `caution-minor`, `undefined`, `succeeded`, `normal`, `in-progress`, `incomplete`, `not-started`, `pending`, `unknown`, and `informative`.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/icon-indicator.gts)

```js
import { IconIndicator } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@align` | `"top-left" \| "top-right" \| "bottom-left" \| "bottom-right" \| "left-bottom" \| "left-top" \| "right-bottom" \| "right-top" \| "top" \| "top-start" \| "top-end" \| "bottom" \| "bottom-start" \| "bottom-end" \| "left" \| "left-start" \| "left-end" \| "right" \| "right-start" \| "right-end"` | `'right'` | Specify how the tooltip should align with the icon in compact mode |
| `@autoAlign` | `boolean` |  | Will auto-align the tooltip in compact mode so it stays within the viewport, moving it to another side when it would otherwise overflow |
| `@compact` | `boolean` |  | When true, displays only the icon with the label in a tooltip |
| `@iconDescription` | `string` |  | Description for the icon announced to screen readers in compact mode. Defaults to `label` when not provided. |
| `@kind` (required) | `"undefined" \| "failed" \| "caution-major" \| "caution-minor" \| "succeeded" \| "normal" \| "in-progress" \| "incomplete" \| "not-started" \| "pending" \| "unknown" \| "informative"` |  | Specify the kind of icon to be used |
| `@label` (required) | `string` |  | Label next to the icon |
| `@size` | `16 \| 20` | `16` | Specify the size of the Icon Indicator. |
| `@tabIndex` | `number` |  | The tooltip trigger's tab order with `@compact`. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

One `IconIndicator` for each `@kind`, with its `@label` beside the icon. `@size` is `16` or `20`, and `@compact` shows only the icon, with the label in a tooltip.

```gts
import {
  IconIndicator,
  IconIndicatorKinds,
} from 'carbon-components-ember/components';

const KINDS = IconIndicatorKinds.map((kind) => {
  const words = kind.replace('-', ' ');

  return { kind, label: words.charAt(0).toUpperCase() + words.slice(1) };
});

<template>
  <div class="icon-indicator-story__column">
    {{#each KINDS as |k|}}
      <IconIndicator
        @kind={{k.kind}}
        @label={{k.label}}
        @align="right"
        @autoAlign={{false}}
        @compact={{false}}
        @iconDescription="Icon"
        @size={{16}}
      />
    {{/each}}
  </div>
</template>
```

### Default With Size 20

Icon indicators have two size options, 16 (default) and 20. `@autoAlign` keeps the compact-mode tooltip within the viewport, moving it to another side when it would otherwise overflow.

```gts
import {
  IconIndicator,
  IconIndicatorKinds,
} from 'carbon-components-ember/components';

const KINDS = IconIndicatorKinds.map((kind) => {
  const words = kind.replace('-', ' ');

  return { kind, label: words.charAt(0).toUpperCase() + words.slice(1) };
});

<template>
  <div class="icon-indicator-story__column">
    {{#each KINDS as |k|}}
      <IconIndicator
        @kind={{k.kind}}
        @label={{k.label}}
        @align="top"
        @autoAlign={{true}}
        @compact={{false}}
        @size={{20}}
      />
    {{/each}}
  </div>
</template>
```

### Compact

When `@compact` is `true`, the icon indicator displays only the icon, with the label shown in a tooltip on hover/focus. Use `@iconDescription` to provide a different accessible name than `@label`.

```gts
import { IconIndicator } from 'carbon-components-ember/components';

<template>
  <IconIndicator
    @kind="failed"
    @label="Failed"
    @compact={{true}}
    @iconDescription="Build failed"
  />
</template>
```
