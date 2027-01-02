# AILabel

An AI label marks content that AI generated or influenced. Its button opens an explanation of how AI was used: put it in the yielded `Content`, with any buttons in `Actions`. Components such as Tag, TextArea, Dropdown and DatePickerInput take an AI label in their `<:decorator>` block, which yields an `AILabel` already sized for them.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/ai-label.gts)

```js
import { AILabel } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@className` | `string` |  | Classes for the wrapper, as Carbon React's `className`. `class` and the other attributes go on the toggletip, or on the revert button with `@revertActive`. |
| `@aiText` | `string` | `'AI'` | The text in the label's button. |
| `@textLabel` | `string` |  | With `@kind="inline"`, text shown after `@aiText`, which then also names the button. |
| `@kind` | `"default" \| "inline"` | `'default'` | `default` is a small tag-like button; `inline` sits in running text. |
| `@size` | `"sm" \| "md" \| "lg" \| "mini" \| "2xs" \| "xs" \| "xl"` | `'xs'` | Components that host an AI label pass their own. |
| `@align` | `"top-left" \| "top-right" \| "bottom-left" \| "bottom-right" \| "left-bottom" \| "left-top" \| "right-bottom" \| "right-top" \| "top" \| "top-start" \| "top-end" \| "bottom" \| "bottom-start" \| "bottom-end" \| "left" \| "left-start" \| "left-end" \| "right" \| "right-start" \| "right-end"` | `'bottom'` | Where the label's content opens relative to its button. |
| `@alignmentAxisOffset` | `number` |  | Offsets the content along its alignment axis when it floats. Defaults to `-24` for the `mini`, `2xs` and `xs` sizes, otherwise `0`. |
| `@autoAlign` | `boolean` | `true` | Keeps the content within the viewport, flipping it to another side when it doesn't fit. |
| `@autoAlignBoundary` | `Element \| "clippingAncestors" \| Element[] \| { x: number; y: number; width: number; height: number; }` |  | The element `@autoAlign` keeps the content within. |
| `@defaultOpen` | `boolean` |  | Opens the content, or the revert button's tooltip, on first render. |
| `@backgroundToken` | `"layer" \| "background"` | `'layer'` | Specify the background token to use. |
| `@border` | `boolean` |  | Specify whether a border should be rendered on the content. |
| `@dropShadow` | `boolean` | `false` | Specify whether a drop shadow should be rendered, on the content or on the revert button's tooltip. |
| `@highContrast` | `boolean` | `true` | Render the content, or the revert button's tooltip, using the high-contrast variant. |
| `@isTabTip` | `boolean` |  | Render the content using the tab tip variant. |
| `@onRequestClose` | `() => void` |  | Called when focus leaves the content, as `Toggletip`'s is. |
| `@ariaLabel` | `string` | `'Show information'` | Read after `@aiText` to name the button. |
| `@revertActive` | `boolean` |  | Shows a button that reverts AI-changed content, in place of the label, for when the user has edited it. |
| `@revertLabel` | `string` | `'Revert to AI input'` | Names the revert button. |
| `@onRevertClick` | `(event: MouseEvent) => void` |  | Called with the click when the revert button is clicked. |

## Blocks

- default block
  - yields a hash:
    - `Content`: component
    - `Actions`: component

## Element

`...attributes` are applied to `HTMLElement | HTMLButtonElement | HTMLAnchorElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

An `AILabel` is a button that opens an explanation of how AI was used. `@size` sets the button, `@aiText` its text, and `@align` where the callout opens.

```gts
import { AILabel, Link } from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

const onRevertClick = (...values: unknown[]) =>
  console.log('onRevertClick', ...values);

<template>
  <AILabel
    @aiText="AI"
    @kind="default"
    @size="md"
    @align="bottom"
    @autoAlign={{true}}
    @revertActive={{false}}
    @onRevertClick={{onRevertClick}}
    as |label|
  >
    <ExplainedLabel @label={{label}}>
      <div class="ai-label-story__links">
        <a href="#">normal link</a>
        <Link @href="#">cds link</Link>
      </div>
    </ExplainedLabel>
  </AILabel>
</template>

// app/fixtures/ai-label.gts
import { Button } from 'carbon-components-ember/components';
import FolderOpen from 'carbon-components-ember/components/icons/folder-open';
import Folders from 'carbon-components-ember/components/icons/folders';
import View from 'carbon-components-ember/components/icons/view';

import type { TOC } from '@ember/component/template-only';
import type { AILabelSignature } from 'carbon-components-ember/components/ai-label';

export const AIExplanation: TOC<object> = <template>
  <div class="ai-label-explanation">
    <p class="secondary">AI Explained</p>
    <p class="heading">84%</p>
    <p class="secondary bold">Confidence score</p>
    <p class="secondary">
      Lorem ipsum dolor sit amet, di os consectetur adipiscing elit, sed do
      eiusmod tempor incididunt ut fsil labore et dolore magna aliqua.
    </p>
    <hr />
    <p class="secondary">Model type</p>
    <p class="bold">Foundation model</p>
  </div>
</template>;

export const ExplainedLabel: TOC<{
  Args: { label: AILabelSignature['Blocks']['default'][0] };
  Blocks: { default: [] };
}> = <template>
  <@label.Content>
    <AIExplanation />
    {{yield}}
    <@label.Actions>
      <Button @kind="ghost" @hasIconOnly={{true}} @iconDescription="View">
        <View />
      </Button>
      <Button
        @kind="ghost"
        @hasIconOnly={{true}}
        @iconDescription="Open Folder"
      >
        <FolderOpen />
      </Button>
      <Button @kind="ghost" @hasIconOnly={{true}} @iconDescription="Folders">
        <Folders />
      </Button>
      <Button>View details</Button>
    </@label.Actions>
  </@label.Content>
</template>;
```

### Inline

`@kind="inline"` shows the AI text beside the icon in place of the icon-only button.

```gts
// As in an example above: app/fixtures/ai-label.gts.

import { AILabel } from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

const onRevertClick = (...values: unknown[]) =>
  console.log('onRevertClick', ...values);

<template>
  <AILabel
    @aiText="AI"
    @kind="inline"
    @size="md"
    @align="bottom"
    @autoAlign={{true}}
    @revertActive={{false}}
    @onRevertClick={{onRevertClick}}
    as |label|
  >
    <ExplainedLabel @label={{label}} />
  </AILabel>
</template>
```

### Inline With Content

`@kind="inline"` with `@textLabel` shows that text after the AI text.

```gts
// As in an example above: app/fixtures/ai-label.gts.

import { AILabel } from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

const onRevertClick = (...values: unknown[]) =>
  console.log('onRevertClick', ...values);

<template>
  <AILabel
    @aiText="AI"
    @textLabel="Text goes here"
    @kind="inline"
    @size="md"
    @align="bottom"
    @autoAlign={{true}}
    @revertActive={{false}}
    @onRevertClick={{onRevertClick}}
    as |label|
  >
    <ExplainedLabel @label={{label}} />
  </AILabel>
</template>
```

### Revert

Once the user changes AI-generated content, `@revertActive` swaps the label for a button that reverts to the AI input, calling `@onRevertClick`.

```gts
// As in an example above: app/fixtures/ai-label.gts.

import { AILabel } from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

const onRevertClick = (...values: unknown[]) =>
  console.log('onRevertClick', ...values);

<template>
  <AILabel
    @aiText="AI"
    @kind="default"
    @size="md"
    @align="bottom"
    @autoAlign={{true}}
    @revertActive={{true}}
    @onRevertClick={{onRevertClick}}
    as |label|
  >
    <ExplainedLabel @label={{label}} />
  </AILabel>
</template>
```
