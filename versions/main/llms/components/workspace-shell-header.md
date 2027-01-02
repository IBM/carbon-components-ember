# Workspace shell/Header

The header section of a `WorkspaceShell`: a title, an optional subtitle/description, and action content - optionally collapsible.

Usually obtained via `WorkspaceShell`'s yielded `header` block param rather than imported directly - see `WorkspaceShell`'s docs.

```js
import { WorkspaceShellHeader } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@titleText` | `string` |  | The header's title. |
| `@subTitleText` | `string` |  | Text shown under the title. |
| `@collapsible` | `boolean` | `false` | When `true`, the header renders as a `<details>`/`<summary>` that starts collapsed and can be toggled open. When `false` (the default), the header always renders fully expanded. |
| `@onToggle` | `(open: boolean) => void` |  | Called with the new open state whenever a collapsible header is toggled. |
| `@onInsert` | `() => void` |  | Called once, as the header is created. `WorkspaceShell` passes it. |

## Blocks

- `<:headerDescription>`: Extra description content, rendered after `@subTitleText`.
- `<:headerAction>`: Action content (e.g. buttons), rendered outside the collapsible area.

## Element

`...attributes` are applied to `HTMLDivElement | HTMLDetailsElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import {
  WorkspaceShell,
  WorkspaceShellBody,
  WorkspaceShellHeader,
} from 'carbon-components-ember/ai-chat';

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

<template>
  <div class="ai-chat-workspace-shell-header-story__host">
    <WorkspaceShell class="ai-chat-workspace-shell-header-story__shell">
      <:header>
        <WorkspaceShellHeader
          @titleText="Workspace Title"
          @subTitleText="Workspace subtitle"
          @collapsible={{false}}
          @onToggle={{onToggle}}
        >
          <:headerDescription>

          </:headerDescription>
          <:headerAction>
          </:headerAction>
        </WorkspaceShellHeader>
      </:header>
      <:body>
        <WorkspaceShellBody>
          Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do
          eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad
          minim veniam, quis nostrud exercitation ullamco.
        </WorkspaceShellBody>
      </:body>
    </WorkspaceShell>
  </div>
</template>
```

### With Description

```gts
import {
  WorkspaceShell,
  WorkspaceShellBody,
  WorkspaceShellHeader,
} from 'carbon-components-ember/ai-chat';

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

<template>
  <div class="ai-chat-workspace-shell-header-story__host">
    <WorkspaceShell class="ai-chat-workspace-shell-header-story__shell">
      <:header>
        <WorkspaceShellHeader
          @titleText="Project Analysis"
          @subTitleText="Q4 2024 Performance Review"
          @collapsible={{false}}
          @onToggle={{onToggle}}
        >
          <:headerDescription>
            <div>
              Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do
              eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut
              enim ad minim veniam, quis nostrud exercitation ullamco.
            </div>
          </:headerDescription>
          <:headerAction>
          </:headerAction>
        </WorkspaceShellHeader>
      </:header>
      <:body>
        <WorkspaceShellBody>
          Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do
          eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad
          minim veniam, quis nostrud exercitation ullamco.
        </WorkspaceShellBody>
      </:body>
    </WorkspaceShell>
  </div>
</template>
```

### With Tags

```gts
import {
  WorkspaceShell,
  WorkspaceShellBody,
  WorkspaceShellHeader,
} from 'carbon-components-ember/ai-chat';
import { Tag } from 'carbon-components-ember/components';

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

<template>
  <div class="ai-chat-workspace-shell-header-story__host">
    <WorkspaceShell class="ai-chat-workspace-shell-header-story__shell">
      <:header>
        <WorkspaceShellHeader
          @titleText="Development Plan"
          @subTitleText="Sprint 23 - Feature Implementation"
          @collapsible={{false}}
          @onToggle={{onToggle}}
        >
          <:headerDescription>
            <div>
              Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do
              eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut
              enim ad minim veniam, quis nostrud exercitation ullamco.
            </div>

            <div>
              <Tag @size="sm" @type="gray">Tag</Tag>
              <Tag @size="sm" @type="gray">Tag</Tag>
              <Tag @size="sm" @type="gray">Tag</Tag>
              <Tag @size="sm" @type="gray">Tag</Tag>
              <Tag @size="sm" @type="gray">Tag</Tag>
            </div>
          </:headerDescription>
          <:headerAction>
          </:headerAction>
        </WorkspaceShellHeader>
      </:header>
      <:body>
        <WorkspaceShellBody>
          Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do
          eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad
          minim veniam, quis nostrud exercitation ullamco.
        </WorkspaceShellBody>
      </:body>
    </WorkspaceShell>
  </div>
</template>
```

### With Action

```gts
import {
  WorkspaceShell,
  WorkspaceShellBody,
  WorkspaceShellHeader,
} from 'carbon-components-ember/ai-chat';
import { Button } from 'carbon-components-ember/components';
import Edit from 'carbon-components-ember/components/icons/edit';

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

<template>
  <div class="ai-chat-workspace-shell-header-story__host">
    <WorkspaceShell class="ai-chat-workspace-shell-header-story__shell">
      <:header>
        <WorkspaceShellHeader
          @titleText="Deployment Strategy"
          @subTitleText="Production Release v2.5.0"
          @collapsible={{false}}
          @onToggle={{onToggle}}
        >
          <:headerDescription>
            <div>
              Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do
              eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut
              enim ad minim veniam, quis nostrud exercitation ullamco.
            </div>
          </:headerDescription>
          <:headerAction>
            <Button @kind="tertiary" @renderIcon={{Edit}}>
              Edit Plan
            </Button>
          </:headerAction>
        </WorkspaceShellHeader>
      </:header>
      <:body>
        <WorkspaceShellBody>
          Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do
          eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad
          minim veniam, quis nostrud exercitation ullamco.
        </WorkspaceShellBody>
      </:body>
    </WorkspaceShell>
  </div>
</template>
```

### Complete

```gts
import {
  WorkspaceShell,
  WorkspaceShellBody,
  WorkspaceShellHeader,
} from 'carbon-components-ember/ai-chat';
import { Button, Tag } from 'carbon-components-ember/components';
import Edit from 'carbon-components-ember/components/icons/edit';

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

<template>
  <div class="ai-chat-workspace-shell-header-story__host">
    <WorkspaceShell class="ai-chat-workspace-shell-header-story__shell">
      <:header>
        <WorkspaceShellHeader
          @titleText="Complete Header Example"
          @subTitleText="All features demonstrated"
          @collapsible={{false}}
          @onToggle={{onToggle}}
        >
          <:headerDescription>
            <div>
              Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do
              eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut
              enim ad minim veniam, quis nostrud exercitation ullamco.
            </div>

            <div>
              <Tag @size="sm" @type="gray">Tag</Tag>
              <Tag @size="sm" @type="gray">Tag</Tag>
              <Tag @size="sm" @type="gray">Tag</Tag>
              <Tag @size="sm" @type="gray">Tag</Tag>
              <Tag @size="sm" @type="gray">Tag</Tag>
            </div>
          </:headerDescription>
          <:headerAction>
            <Button @kind="tertiary" @renderIcon={{Edit}}>
              Edit Plan
            </Button>
          </:headerAction>
        </WorkspaceShellHeader>
      </:header>
      <:body>
        <WorkspaceShellBody>
          Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do
          eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad
          minim veniam, quis nostrud exercitation ullamco.
        </WorkspaceShellBody>
      </:body>
    </WorkspaceShell>
  </div>
</template>
```

### Collapsible

```gts
import {
  WorkspaceShell,
  WorkspaceShellBody,
  WorkspaceShellHeader,
} from 'carbon-components-ember/ai-chat';
import { Button } from 'carbon-components-ember/components';
import Edit from 'carbon-components-ember/components/icons/edit';

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

<template>
  <div class="ai-chat-workspace-shell-header-story__host">
    <WorkspaceShell class="ai-chat-workspace-shell-header-story__shell">
      <:header>
        <WorkspaceShellHeader
          @titleText="Collapsible Header"
          @subTitleText="Click title to expand/collapse"
          @collapsible={{true}}
          @onToggle={{onToggle}}
        >
          <:headerDescription>
            <div>
              Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do
              eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut
              enim ad minim veniam, quis nostrud exercitation ullamco.
            </div>
          </:headerDescription>
          <:headerAction>
            <Button @kind="tertiary" @renderIcon={{Edit}}>
              Edit Plan
            </Button>
          </:headerAction>
        </WorkspaceShellHeader>
      </:header>
      <:body>
        <WorkspaceShellBody>
          Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do
          eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad
          minim veniam, quis nostrud exercitation ullamco.
        </WorkspaceShellBody>
      </:body>
    </WorkspaceShell>
  </div>
</template>
```

### Standalone

```gts
import { WorkspaceShellHeader } from 'carbon-components-ember/ai-chat';

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

<template>
  <div class="ai-chat-workspace-shell-header-story__preview">
    <WorkspaceShellHeader
      @titleText="Order #1234"
      @subTitleText="Placed 2 days ago"
      @collapsible={{true}}
      @onToggle={{onToggle}}
    >
      <:headerDescription>Additional detail about this order.</:headerDescription>
    </WorkspaceShellHeader>
  </div>
</template>
```
