# Tag

Tags label, categorize or organize items with a keyword or two. `@type` picks the color, `@size` the size (`sm`, `md` or `lg`), and `@renderIcon` adds an icon. A label too long for the tag is cut off and shows in a tooltip on a press or focus, as in Carbon React. With `@href`, or `@route` (plus `@models` and `@query`) for one of the app's routes, the tag's icon and label are a link, and a cut-off label gets no tooltip. `@as` renders another element in place of the `<div>`, such as a `<button>`, or an `<a>` that `@href` goes on, as in Carbon React. Its `<:decorator>` block takes an AI label. An `<a>` or `<button>` can't hold another control, so it shows no tooltip for a cut-off label and no decorator.

Three interactive tags take their text as `@text`: `DismissibleTag` has a button that calls `@onClose`, for applied filters; `OperationalTag` is a button, with its handler in `{{on "click"}}`; and `SelectableTag` toggles, calling `@onChange` with whether it's selected (`@selected` wins over its own state, which `@defaultSelected` starts).

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/tag.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/tag/usage) | [Accessibility](https://www.carbondesignsystem.com/components/tag/accessibility)

```js
import { Tag } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@route` | `string` |  | Links to this route through the Ember router, in place of `@href`, as Ember's `LinkTo`: the link navigates without reloading the page. |
| `@externalRoute` | `string` |  | Links out of an ember-engines engine to one of its `externalRoutes`, by the name the engine gives it, as ember-engines' `LinkToExternal`. Outside an engine it's a route of the app. |
| `@models` | `unknown[]` |  | The models for the route's dynamic segments, in order. |
| `@query` | `Record<string, unknown>` |  | Query params for the route. |
| `@as` | `keyof HTMLElementTagNameMap` | `'div'` | The element to render, as Carbon React's `as`: a `<div>` by default. A `<button>` gets `type="button"`. `@href` goes on the element itself, so `@as="a"` with `@href` is a link, as in Carbon React; `@route` doesn't apply. An `<a>` or `<button>` can't hold another control, so it shows no tooltip for a cut-off label and no decorator. |
| `@id` | `string` |  | Specify the id for the tag. |
| `@title` | `string` |  | Provide a custom title for the tag. If not provided, the title will be derived from the text content. |
| `@disabled` | `boolean` |  | Specify if the `Tag` is disabled. |
| `@href` | `string` |  | Makes the tag's icon and label a link to this URL. `@route` links them to one of the app's routes. |
| `@renderIcon` | `IconComponent` |  | A component used to render an icon. |
| `@size` | `"sm" \| "md" \| "lg"` | `'md'` | Specify the size of the Tag. |
| `@tabIndex` | `number` |  | Specify the tab index of the `Tag`. When a `DefinitionTooltip` is rendered for a truncated label, `tabIndex` is applied to the tooltip trigger. |
| `@type` | `"red" \| "magenta" \| "purple" \| "blue" \| "cyan" \| "teal" \| "green" \| "gray" \| "cool-gray" \| "warm-gray" \| "high-contrast" \| "outline"` |  | The tag's color, gray if not set. |

## Blocks

- default block
- `<:decorator>`: **Experimental:** an AI label, or any other decorator, shown after the tag's text. Yields an `AILabel` already set up for it. Not shown in an `<a>` or `<button>`, which can't hold its button.
  - yields `AILabel` (component)

## Element

`...attributes` are applied to `HTMLButtonElement | HTMLAnchorElement | HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { Tag } from 'carbon-components-ember/components';

<template>
  <Tag @type="gray">
    Tag content
  </Tag>
</template>
```

### Blue

```gts
import { Tag } from 'carbon-components-ember/components';

<template>
  <Tag @type="blue">
    Tag content
  </Tag>
</template>
```

### Small

```gts
import { Tag } from 'carbon-components-ember/components';

<template>
  <Tag @type="purple" @size="sm">
    Tag content
  </Tag>
</template>
```

### Disabled

```gts
import { Tag } from 'carbon-components-ember/components';

<template>
  <Tag @type="teal" @disabled={{true}}>
    Tag content
  </Tag>
</template>
```

### Read Only

One tag of every type. The first label is too long for its tag, so it is cut off and shows in a tooltip on a press or focus.

```gts
import { Tag } from 'carbon-components-ember/components';

import type { TagSignature } from 'carbon-components-ember/components/tag';

const TYPES: TagSignature['Args']['type'][] = [
  'red',
  'magenta',
  'purple',
  'blue',
  'cyan',
  'teal',
  'green',
  'gray',
  'cool-gray',
  'warm-gray',
  'high-contrast',
  'outline',
];

<template>
  <div>
    {{#each TYPES as |type index|}}
      <Tag @type={{type}}>
        {{if index "Tag content" "Tag content with a long text description"}}
      </Tag>
    {{/each}}
  </div>
</template>
```

### Sizes

```gts
import { Tag } from 'carbon-components-ember/components';

<template>
  <Tag @type="blue" @size="sm">Small</Tag>
  <Tag @type="blue" @size="md">Medium</Tag>
  <Tag @type="blue" @size="lg">Large</Tag>
</template>
```

### As A Link

With `@href`, or `@route` (plus `@models` and `@query`) for one of the app's routes, the tag's icon and label are a link. A decorator stays outside the link, so its button isn't nested in it.

```gts
import { Tag } from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

<template>
  <Tag @type="gray" @href="#">
    <:default>Tag content</:default>
    <:decorator as |AILabel|>
      <AILabel @align="bottom-start" as |label|>
        <ExplainedLabel @label={{label}} />
      </AILabel>
    </:decorator>
  </Tag>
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

### With Icon

```gts
import { Tag } from 'carbon-components-ember/components';
import Asleep from 'carbon-components-ember/components/icons/asleep';

<template>
  <Tag @type="blue" @renderIcon={{Asleep}}>
    With icon
  </Tag>
</template>
```

### With AI Label

Experimental: the `<:decorator>` block yields an `AILabel` sized for the tag. `Tag`'s text goes in `<:default>`, and `DismissibleTag` takes it as `@text`.

```gts
// As in an example above: app/fixtures/ai-label.gts.

import { DismissibleTag, Tag } from 'carbon-components-ember/components';
import Asleep from 'carbon-components-ember/components/icons/asleep';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

<template>
  <div class="tag-story__group tag-story__ai-label">
    <Tag @title="Clear Filter" @type="red">
      <:default>Tag content</:default>
      <:decorator as |AILabel|>
        <AILabel @align="bottom-start" as |label|>
          <ExplainedLabel @label={{label}} />
        </AILabel>
      </:decorator>
    </Tag>
    <DismissibleTag @text="Tag content" @title="Clear Filter" @type="purple">
      <:decorator as |AILabel|>
        <AILabel @align="bottom-start" as |label|>
          <ExplainedLabel @label={{label}} />
        </AILabel>
      </:decorator>
    </DismissibleTag>
    <Tag @renderIcon={{Asleep}} @title="Clear Filter" @type="blue">
      <:default>Tag content</:default>
      <:decorator as |AILabel|>
        <AILabel @align="bottom-start" as |label|>
          <ExplainedLabel @label={{label}} />
        </AILabel>
      </:decorator>
    </Tag>
    <DismissibleTag
      @renderIcon={{Asleep}}
      @text="Tag content"
      @title="Clear Filter"
      @type="green"
    >
      <:decorator as |AILabel|>
        <AILabel @align="bottom-start" as |label|>
          <ExplainedLabel @label={{label}} />
        </AILabel>
      </:decorator>
    </DismissibleTag>
  </div>
</template>
```

### Skeleton

`TagSkeleton` stands in for the component while its content loads. Its own page has controls for its arguments.

```gts
import { TagSkeleton } from 'carbon-components-ember/components';

<template><TagSkeleton /></template>
```

### Selectable

`SelectableTag` toggles on a press and calls `@onChange` with whether it is selected. Here the story keeps the selection, passing it back as `@selected`.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { SelectableTag } from 'carbon-components-ember/components';
import Asleep from 'carbon-components-ember/components/icons/asleep';

const SELECTABLE = [
  { id: 1, text: 'Tag content with a long text description' },
  { id: 2, text: 'Tag content 1' },
  { id: 3, text: 'Tag content 2' },
  { id: 4, text: 'Tag content 3' },
];

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

const state = trackedObject({ selected: [2] as number[] });
const isSelected = (id: number) => state.selected.includes(id);

const change = (id: number, selected: boolean) => {
  state.selected = selected
    ? [...state.selected, id]
    : state.selected.filter((other) => other !== id);
  onChange?.(selected);
};

<template>
  <div class="tag-story__group" aria-label="Selectable tags" role="group">
    {{#each SELECTABLE as |tag|}}
      <SelectableTag
        @disabled={{false}}
        @onChange={{fn change tag.id}}
        @renderIcon={{Asleep}}
        @selected={{isSelected tag.id}}
        @text={{tag.text}}
      />
    {{/each}}
  </div>
</template>
```

### Operational

`OperationalTag` is a button, so a tag can open more, such as a popover listing other tags. Its handler goes on it with `{{on "click"}}`, and a `Popover`'s `trigger` modifier too.

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  OperationalTag,
  Popover,
  Tag,
} from 'carbon-components-ember/components';
import Asleep from 'carbon-components-ember/components/icons/asleep';

import type { OperationalTagSignature } from 'carbon-components-ember/components/operational-tag';

const OPERATIONAL_TYPES: OperationalTagSignature['Args']['type'][] = [
  'red',
  'magenta',
  'purple',
  'blue',
  'cyan',
  'teal',
  'green',
  'gray',
  'cool-gray',
  'warm-gray',
];

const state = trackedObject({ open: false, openHighContrast: false });

const toggle = () => {
  state.openHighContrast = false;
  state.open = !state.open;
};

const toggleHighContrast = () => {
  state.open = false;
  state.openHighContrast = !state.openHighContrast;
};

const close = () => (state.open = false);
const closeHighContrast = () => (state.openHighContrast = false);

<template>
  <div
    class="tag-story__group tag-story__operational"
    aria-label="Operational tags"
    role="group"
  >
    {{#each OPERATIONAL_TYPES as |type index|}}
      <OperationalTag
        @disabled={{false}}
        @renderIcon={{Asleep}}
        @size="md"
        @text={{if
          index
          "Tag content"
          "Tag content with a long text description"
        }}
        @type={{type}}
      />
    {{/each}}
  </div>

  <h4>Interactive examples</h4>
  <div
    class="tag-story__group tag-story__popovers"
    aria-label="Operational tags with Popover"
    role="group"
  >
    <Popover
      @highContrast={{true}}
      @onRequestClose={{closeHighContrast}}
      @open={{state.openHighContrast}}
      as |PopoverContent trigger|
    >
      <OperationalTag
        @disabled={{false}}
        @renderIcon={{Asleep}}
        @size="md"
        @text="Tag content"
        aria-expanded={{if state.openHighContrast "true" "false"}}
        {{on "click" toggleHighContrast}}
        {{trigger}}
      />
      <PopoverContent class="tag-story__popover-content">
        <p>Tag 1 name</p>
        <p>Tag 2 name</p>
        <p>Tag 3 name</p>
        <p>Tag 4 name</p>
        <p>Tag 5 name</p>
      </PopoverContent>
    </Popover>
    <Popover
      @onRequestClose={{close}}
      @open={{state.open}}
      as |PopoverContent trigger|
    >
      <OperationalTag
        @disabled={{false}}
        @renderIcon={{Asleep}}
        @size="md"
        @text="Tag content"
        aria-expanded={{if state.open "true" "false"}}
        {{on "click" toggle}}
        {{trigger}}
      />
      <PopoverContent>
        <div class="tag-story__group tag-story__group--column">
          <Tag @size="md" @type="blue">Tag 1 name</Tag>
          <Tag @size="md" @type="blue">Tag 2 name</Tag>
          <Tag @size="md" @type="blue">Tag 3 name</Tag>
          <Tag @size="md" @type="blue">Tag 4 name</Tag>
          <Tag @size="md" @type="blue">Tag 5 name</Tag>
        </div>
      </PopoverContent>
    </Popover>
  </div>
</template>
```

### Dismissible

`DismissibleTag`'s button calls `@onClose`; the tag stays until the caller removes it, as this story does. Reset brings them all back.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Button, DismissibleTag } from 'carbon-components-ember/components';
import Asleep from 'carbon-components-ember/components/icons/asleep';

import type { TagSignature } from 'carbon-components-ember/components/tag';

const TYPES: TagSignature['Args']['type'][] = [
  'red',
  'magenta',
  'purple',
  'blue',
  'cyan',
  'teal',
  'green',
  'gray',
  'cool-gray',
  'warm-gray',
  'high-contrast',
  'outline',
];

const DISMISSIBLE: {
  type: TagSignature['Args']['type'];
  text: string;
  tagTitle?: string;
}[] = [
  {
    type: 'red',
    text: 'Tag content with a long text description',
    tagTitle: 'Provide a custom title to the tag',
  },
  ...TYPES.slice(1).map((type, index) => ({
    type,
    text: `Tag content ${index + 1}`,
  })),
];

const onClose = (...values: unknown[]) => console.log('onClose', ...values);

const state = trackedObject({ tags: DISMISSIBLE });

const dismiss = (tag: (typeof DISMISSIBLE)[number], event: MouseEvent) => {
  state.tags = state.tags.filter((other) => other !== tag);
  onClose?.(event);
};

const reset = () => (state.tags = DISMISSIBLE);

<template>
  <Button class="tag-story__reset" {{on "click" reset}}>Reset</Button>
  <div class="tag-story__group" aria-label="Dismissible tags" role="group">
    {{#each state.tags as |tag|}}
      <DismissibleTag
        @disabled={{false}}
        @dismissTooltipAlignment="bottom"
        @onClose={{fn dismiss tag}}
        @renderIcon={{Asleep}}
        @size="md"
        @tagTitle={{tag.tagTitle}}
        @text={{tag.text}}
        @title="Dismiss"
        @type={{tag.type}}
      />
    {{/each}}
  </div>
</template>
```
