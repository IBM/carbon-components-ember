# Chat shell/Header

Use `ChatHeader` for the header of a chat window, on top of `Toolbar`: navigation (a back button or an overflow menu), a title and name, actions that can overflow, and `title`, `navigation`, `decorator` and `fixedActions` blocks. `@onReady` hands over `requestFocus()`.

[Source code](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/chat-shell) | [Feedback](https://github.com/carbon-design-system/carbon-ai-chat/issues)

```js
import { ChatHeader } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@actions` | `ToolbarAction[]` |  | Actions, as Toolbar's. |
| `@overflow` | `boolean` | `false` | Collapses actions that don't fit into an overflow menu. |
| `@headerTitle` | `string` |  | The title. With it or `@headerName`, the `title` block isn't used. |
| `@headerName` | `string` |  | The name shown after the title. |
| `@navigationType` | `"overflow" \| "none" \| "back"` | `'none'` | The navigation to render from the `@navigation*` arguments. With `'none'`, the default, the `navigation` block is rendered instead. |
| `@navigationBackIcon` | `IconComponent` |  | The back button's icon. There is no button without it. |
| `@navigationBackLabel` | `string` | `'Back'` | The back button's label and tooltip. |
| `@navigationBackOnClick` | `() => void` |  | Called when the back button is clicked. |
| `@navigationOverflowItems` | `NavigationOverflowItem[]` |  | The navigation overflow menu's items. There is no menu without them. |
| `@navigationOverflowLabel` | `string` | `'Options'` | The overflow menu button's label and tooltip. |
| `@navigationOverflowAriaLabel` | `string` |  | Names the overflow menu itself for assistive technology. |
| `@navigationOverflowIcon` | `IconComponent` |  | The overflow menu button's icon. Defaults to OverflowMenuVertical. |
| `@navigationOverflowOnClick` | `() => void` |  | Called when the overflow menu button is clicked. |
| `@onReady` | `(header: ChatHeaderHandle) => void` |  | Called once rendered, with the header's `requestFocus()`. |
| `@windowActions` | `ComponentLike` |  | The buttons of what the header is in, after its own. SessionShell sets it. |

## Blocks

- `<:navigation>`: Upstream `navigation` slot, used when `@navigationType` is `'none'`.
- `<:title>`: Upstream `title` slot.
- `<:decorator>`: Upstream `decorator` slot, such as an AI label.
- `<:fixedActions>`: Upstream `fixed-actions` slot: actions that never overflow.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { ChatHeader, ChatShell } from 'carbon-components-ember/ai-chat';
import { Button } from 'carbon-components-ember/components';
import ChevronLeft from 'carbon-components-ember/components/icons/chevron-left';
import Close from 'carbon-components-ember/components/icons/close';
import Menu from 'carbon-components-ember/components/icons/menu';
import Restart from 'carbon-components-ember/components/icons/restart';

import type { ChatHeaderSignature } from 'carbon-components-ember/components/ai-chat/chat-header';

type StoryArgs = ChatHeaderSignature['Args'] & {
  /** Story-only: renders the sample actions. */
  showActions?: boolean;
  /** Story-only: what the `fixedActions` block holds. */
  fixedActions?: 'custom button' | 'none';
  /** Story-only: renders an AI label in the `decorator` block. */
  aiLabel?: boolean;
  /** Story-only: called by the sample actions and menu items. */
  onAction?: (text: string) => void;
  /** Story-only: called with what `requestFocus()` returns. */
  onRequestFocus?: (focused: boolean) => void;
};

const sampleActions = (args: StoryArgs) =>
  args.showActions
    ? [
        {
          text: 'Restart conversation',
          icon: Restart,
          onClick: () => args.onAction?.('Restart conversation'),
        },
        {
          text: 'Close chat',
          icon: Close,
          onClick: () => args.onAction?.('Close chat'),
          fixed: true,
        },
      ]
    : [];

const overflowItems = (args: StoryArgs) =>
  ['Settings', 'Help', 'About'].map((text) => ({
    text,
    onClick: () => args.onAction?.(text),
  }));

const isCustomButton = (value: StoryArgs['fixedActions']) =>
  value === 'custom button';

const args: StoryArgs = {
  headerTitle: 'title',
  headerName: 'name',
  showActions: true,
  fixedActions: 'none',
  aiLabel: false,
  onAction: (...values: unknown[]) => console.log('onAction', ...values),
};

<template>
  <ChatShell class="ai-chat-chat-shell-header-story__shell">
    <:header>
      <ChatHeader
        @headerTitle="title"
        @headerName="name"
        @actions={{sampleActions args}}
        @navigationBackIcon={{ChevronLeft}}
        @navigationOverflowIcon={{Menu}}
        @navigationOverflowItems={{overflowItems args}}
      >
        <:decorator></:decorator>
        <:fixedActions>
          {{~#if (isCustomButton "none")~}}
            <Button @size="md">Custom</Button>
          {{~/if~}}
        </:fixedActions>
      </ChatHeader>
    </:header>
    <:messages>
      <div
        class="ai-chat-chat-shell-header-story__sample ai-chat-chat-shell-header-story__sample--messages"
      >Messages</div>
    </:messages>
    <:input>
      <div
        class="ai-chat-chat-shell-header-story__sample ai-chat-chat-shell-header-story__sample--input"
      >Input</div>
    </:input>
  </ChatShell>
</template>
```

### With Overflow Navigation

```gts
// As in an example above: StoryArgs, sampleActions.

import { ChatHeader, ChatShell } from 'carbon-components-ember/ai-chat';
import { Button } from 'carbon-components-ember/components';
import ChevronLeft from 'carbon-components-ember/components/icons/chevron-left';
import Close from 'carbon-components-ember/components/icons/close';
import Menu from 'carbon-components-ember/components/icons/menu';
import Restart from 'carbon-components-ember/components/icons/restart';

import type { ChatHeaderSignature } from 'carbon-components-ember/components/ai-chat/chat-header';

const overflowItems = (args: StoryArgs) =>
  ['Settings', 'Help', 'About'].map((text) => ({
    text,
    onClick: () => args.onAction?.(text),
  }));

const isCustomButton = (value: StoryArgs['fixedActions']) =>
  value === 'custom button';

const args: StoryArgs = {
  headerTitle: 'title',
  headerName: 'name',
  showActions: true,
  fixedActions: 'none',
  aiLabel: false,
  onAction: (...values: unknown[]) => console.log('onAction', ...values),
  navigationType: 'overflow',
  navigationOverflowLabel: 'Menu',
  navigationOverflowAriaLabel: 'Open menu',
};

<template>
  <ChatShell class="ai-chat-chat-shell-header-story__shell">
    <:header>
      <ChatHeader
        @headerTitle="title"
        @headerName="name"
        @actions={{sampleActions args}}
        @navigationType="overflow"
        @navigationBackIcon={{ChevronLeft}}
        @navigationOverflowIcon={{Menu}}
        @navigationOverflowItems={{overflowItems args}}
        @navigationOverflowLabel="Menu"
        @navigationOverflowAriaLabel="Open menu"
      >
        <:decorator></:decorator>
        <:fixedActions>
          {{~#if (isCustomButton "none")~}}
            <Button @size="md">Custom</Button>
          {{~/if~}}
        </:fixedActions>
      </ChatHeader>
    </:header>
    <:messages>
      <div
        class="ai-chat-chat-shell-header-story__sample ai-chat-chat-shell-header-story__sample--messages"
      >Messages</div>
    </:messages>
    <:input>
      <div
        class="ai-chat-chat-shell-header-story__sample ai-chat-chat-shell-header-story__sample--input"
      >Input</div>
    </:input>
  </ChatShell>
</template>
```

### With Focus Management

```gts
// As in an example above: StoryArgs, sampleActions.

import { ChatHeader, ChatShell } from 'carbon-components-ember/ai-chat';
import { Button } from 'carbon-components-ember/components';
import ChevronLeft from 'carbon-components-ember/components/icons/chevron-left';
import Close from 'carbon-components-ember/components/icons/close';
import Restart from 'carbon-components-ember/components/icons/restart';

import type {
  ChatHeaderHandle,
  ChatHeaderSignature,
} from 'carbon-components-ember/components/ai-chat/chat-header';

const args: StoryArgs = {
  headerTitle: 'title',
  headerName: 'name',
  showActions: true,
  fixedActions: 'none',
  aiLabel: false,
  onAction: (...values: unknown[]) => console.log('onAction', ...values),
  navigationType: 'back',
  navigationBackLabel: 'Back',
  overflow: false,
  navigationBackOnClick: (...values: unknown[]) =>
    console.log('navigationBackOnClick', ...values),
  onRequestFocus: (...values: unknown[]) =>
    console.log('onRequestFocus', ...values),
};
const navigationBackOnClick = (...values: unknown[]) =>
  console.log('navigationBackOnClick', ...values);
const onRequestFocus = (...values: unknown[]) =>
  console.log('onRequestFocus', ...values);

let header: ChatHeaderHandle | undefined;
const ready = (value: ChatHeaderHandle) => (header = value);

const focusHeader = () => {
  onRequestFocus?.(header?.requestFocus() ?? false);
};

<template>
  <Button
    class="ai-chat-chat-shell-header-story__request-focus"
    {{on "click" focusHeader}}
  >Request Focus on Header</Button>
  <ChatShell class="ai-chat-chat-shell-header-story__shell">
    <:header>
      <ChatHeader
        @headerTitle="title"
        @headerName="name"
        @actions={{sampleActions args}}
        @overflow={{false}}
        @navigationType="back"
        @navigationBackIcon={{ChevronLeft}}
        @navigationBackLabel="Back"
        @navigationBackOnClick={{navigationBackOnClick}}
        @onReady={{ready}}
      />
    </:header>
    <:messages>
      <div
        class="ai-chat-chat-shell-header-story__sample ai-chat-chat-shell-header-story__sample--messages"
      >Messages</div>
    </:messages>
    <:input>
      <div
        class="ai-chat-chat-shell-header-story__sample ai-chat-chat-shell-header-story__sample--input"
      >Input</div>
    </:input>
  </ChatShell>
</template>
```
