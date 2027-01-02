# Chat button

`ChatButton` is a button styled for AI Chat surfaces: a taller pill
radius than this addon's plain `Button`, plus an `@isQuickAction` variant (a
small, outlined chip used for quick-reply-style options) that can be marked
`@isSelected` once chosen.

Exported from `carbon-components-ember/ai-chat`, so it doesn't collide
with Carbon React's `ChatButton`, which is in
`carbon-components-ember/components`.

```js
import { ChatButton } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@kind` | `"primary" \| "secondary" \| "tertiary" \| "ghost" \| "danger" \| "danger--primary" \| "danger--tertiary" \| "danger--ghost"` |  | Button kind. Defaults to `'primary'` (or `'ghost'` when `@isQuickAction` is set and no kind is given). |
| `@size` | `"sm" \| "md" \| "lg"` | `'lg'` | Button size. Defaults to `'lg'` (or `'sm'` when `@isQuickAction` is set). |
| `@isQuickAction` | `boolean` | `false` | Renders as a small, pill-shaped quick-action chip rather than a full-size button. |
| `@isSelected` | `boolean` |  | Marks a quick-action chip as the currently-selected option. Blocks both user interaction and programmatic clicks (via `inert` plus a capture- phase click guard), matching upstream's behavior. Without `@isQuickAction`, it marks an icon-only ghost button as selected, with `aria-pressed`, and the button still takes clicks; upstream's swallows them. |
| `@disabled` | `boolean` |  | `true` to disable the button. |
| `@renderIcon` | `IconComponent` |  | An icon after the text, upstream's `icon` slot. Without a block, the button shows only the icon, named by `@tooltipText`. |
| `@tooltipText` | `string` |  | Names an icon-only button, in its tooltip. An icon-only button needs it, or it has no accessible name. |
| `@tooltipAlignment` | `"start" \| "end" \| "center"` | `'center'` | How an icon-only button's tooltip lines up with it, along `@tooltipPosition`. |
| `@tooltipPosition` | `"top" \| "bottom" \| "left" \| "right"` | `'top'` | Which side of an icon-only button its tooltip is on. |
| `@dangerDescription` | `string` |  | Describes what a danger button does, for assistive technology. For the danger kinds. |
| `@href` | `string` |  | Renders a link to this URL, styled as a button. |
| `@isExpressive` | `boolean` |  | Uses Carbon's expressive button style. |

## Blocks

- default block

## Element

`...attributes` are applied to `HTMLButtonElement | HTMLAnchorElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Primary (default)

```gts
import { ChatButton } from 'carbon-components-ember/ai-chat';
import Add from 'carbon-components-ember/components/icons/add';
import Link from 'carbon-components-ember/components/icons/link';

import type { ChatButtonSignature } from 'carbon-components-ember/components/ai-chat/chat-button';

const ICONS = { None: undefined, Add16: Add, Link16: Link } as const;

type StoryArgs = ChatButtonSignature['Args'] & {
  /** Story-only: the button text. */
  buttonText?: string;
  /** Story-only: the icon, passed as `@renderIcon`. */
  iconSlot?: keyof typeof ICONS;
  /** Story-only: called on click, through `{{on "click"}}`. */
  onClick: () => void;
};

const iconFor = (name: StoryArgs['iconSlot']) => ICONS[name ?? 'None'];

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <ChatButton
    @kind="primary"
    @disabled={{false}}
    @renderIcon={{iconFor "None"}}
    {{on "click" onClick}}
  >Button</ChatButton>
</template>
```

### Secondary

```gts
import { ChatButton } from 'carbon-components-ember/ai-chat';
import Add from 'carbon-components-ember/components/icons/add';
import Link from 'carbon-components-ember/components/icons/link';

import type { ChatButtonSignature } from 'carbon-components-ember/components/ai-chat/chat-button';

const ICONS = { None: undefined, Add16: Add, Link16: Link } as const;

type StoryArgs = ChatButtonSignature['Args'] & {
  /** Story-only: the button text. */
  buttonText?: string;
  /** Story-only: the icon, passed as `@renderIcon`. */
  iconSlot?: keyof typeof ICONS;
  /** Story-only: called on click, through `{{on "click"}}`. */
  onClick: () => void;
};

const iconFor = (name: StoryArgs['iconSlot']) => ICONS[name ?? 'None'];

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <ChatButton
    @kind="secondary"
    @disabled={{false}}
    @renderIcon={{iconFor "None"}}
    {{on "click" onClick}}
  >Button</ChatButton>
</template>
```

### Tertiary

```gts
import { ChatButton } from 'carbon-components-ember/ai-chat';
import Add from 'carbon-components-ember/components/icons/add';
import Link from 'carbon-components-ember/components/icons/link';

import type { ChatButtonSignature } from 'carbon-components-ember/components/ai-chat/chat-button';

const ICONS = { None: undefined, Add16: Add, Link16: Link } as const;

type StoryArgs = ChatButtonSignature['Args'] & {
  /** Story-only: the button text. */
  buttonText?: string;
  /** Story-only: the icon, passed as `@renderIcon`. */
  iconSlot?: keyof typeof ICONS;
  /** Story-only: called on click, through `{{on "click"}}`. */
  onClick: () => void;
};

const iconFor = (name: StoryArgs['iconSlot']) => ICONS[name ?? 'None'];

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <ChatButton
    @kind="tertiary"
    @disabled={{false}}
    @renderIcon={{iconFor "None"}}
    {{on "click" onClick}}
  >Button</ChatButton>
</template>
```

### Danger

```gts
import { ChatButton } from 'carbon-components-ember/ai-chat';
import Add from 'carbon-components-ember/components/icons/add';
import Link from 'carbon-components-ember/components/icons/link';

import type { ChatButtonSignature } from 'carbon-components-ember/components/ai-chat/chat-button';

const ICONS = { None: undefined, Add16: Add, Link16: Link } as const;

type StoryArgs = ChatButtonSignature['Args'] & {
  /** Story-only: the button text. */
  buttonText?: string;
  /** Story-only: the icon, passed as `@renderIcon`. */
  iconSlot?: keyof typeof ICONS;
  /** Story-only: called on click, through `{{on "click"}}`. */
  onClick: () => void;
};

const iconFor = (name: StoryArgs['iconSlot']) => ICONS[name ?? 'None'];

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <ChatButton
    @kind="danger"
    @disabled={{false}}
    @dangerDescription="danger"
    @renderIcon={{iconFor "None"}}
    {{on "click" onClick}}
  >Button</ChatButton>
</template>
```

### Ghost

```gts
import { ChatButton } from 'carbon-components-ember/ai-chat';
import Add from 'carbon-components-ember/components/icons/add';
import Link from 'carbon-components-ember/components/icons/link';

import type { ChatButtonSignature } from 'carbon-components-ember/components/ai-chat/chat-button';

const ICONS = { None: undefined, Add16: Add, Link16: Link } as const;

type StoryArgs = ChatButtonSignature['Args'] & {
  /** Story-only: the button text. */
  buttonText?: string;
  /** Story-only: the icon, passed as `@renderIcon`. */
  iconSlot?: keyof typeof ICONS;
  /** Story-only: called on click, through `{{on "click"}}`. */
  onClick: () => void;
};

const iconFor = (name: StoryArgs['iconSlot']) => ICONS[name ?? 'None'];

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <ChatButton
    @kind="ghost"
    @disabled={{false}}
    @renderIcon={{iconFor "None"}}
    {{on "click" onClick}}
  >Button</ChatButton>
</template>
```

### With Icon

```gts
import { ChatButton } from 'carbon-components-ember/ai-chat';
import Add from 'carbon-components-ember/components/icons/add';
import Link from 'carbon-components-ember/components/icons/link';

import type { ChatButtonSignature } from 'carbon-components-ember/components/ai-chat/chat-button';

const ICONS = { None: undefined, Add16: Add, Link16: Link } as const;

type StoryArgs = ChatButtonSignature['Args'] & {
  /** Story-only: the button text. */
  buttonText?: string;
  /** Story-only: the icon, passed as `@renderIcon`. */
  iconSlot?: keyof typeof ICONS;
  /** Story-only: called on click, through `{{on "click"}}`. */
  onClick: () => void;
};

const iconFor = (name: StoryArgs['iconSlot']) => ICONS[name ?? 'None'];

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <ChatButton
    @disabled={{false}}
    @renderIcon={{iconFor "Add16"}}
    {{on "click" onClick}}
  >Button</ChatButton>
</template>
```

### Icon Only

Given `@renderIcon` and no block, `ChatButton` shows only the icon, named by `@tooltipText` in its tooltip.

```gts
import { ChatButton } from 'carbon-components-ember/ai-chat';
import Add from 'carbon-components-ember/components/icons/add';
import Link from 'carbon-components-ember/components/icons/link';

import type { ChatButtonSignature } from 'carbon-components-ember/components/ai-chat/chat-button';

const ICONS = { None: undefined, Add16: Add, Link16: Link } as const;

type StoryArgs = ChatButtonSignature['Args'] & {
  /** Story-only: the button text. */
  buttonText?: string;
  /** Story-only: the icon, passed as `@renderIcon`. */
  iconSlot?: keyof typeof ICONS;
  /** Story-only: called on click, through `{{on "click"}}`. */
  onClick: () => void;
};

const iconFor = (name: StoryArgs['iconSlot']) => ICONS[name ?? 'None'];

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <ChatButton
    @kind="primary"
    @disabled={{false}}
    @renderIcon={{iconFor "Add16"}}
    @tooltipText="Tooltip text"
    @tooltipAlignment="center"
    @tooltipPosition="top"
    {{on "click" onClick}}
  />
</template>
```

### Icon Only (danger)

`@tooltipText` names a danger icon-only button, and `@dangerDescription` tells assistive technology what it does.

```gts
import { ChatButton } from 'carbon-components-ember/ai-chat';
import Add from 'carbon-components-ember/components/icons/add';
import Link from 'carbon-components-ember/components/icons/link';

import type { ChatButtonSignature } from 'carbon-components-ember/components/ai-chat/chat-button';

const ICONS = { None: undefined, Add16: Add, Link16: Link } as const;

type StoryArgs = ChatButtonSignature['Args'] & {
  /** Story-only: the button text. */
  buttonText?: string;
  /** Story-only: the icon, passed as `@renderIcon`. */
  iconSlot?: keyof typeof ICONS;
  /** Story-only: called on click, through `{{on "click"}}`. */
  onClick: () => void;
};

const iconFor = (name: StoryArgs['iconSlot']) => ICONS[name ?? 'None'];

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <ChatButton
    @kind="danger"
    @disabled={{false}}
    @dangerDescription="danger"
    @renderIcon={{iconFor "Add16"}}
    @tooltipText="Tooltip text"
    @tooltipAlignment="center"
    @tooltipPosition="top"
    {{on "click" onClick}}
  />
</template>
```

### Quick Action

```gts
import { ChatButton } from 'carbon-components-ember/ai-chat';
import Add from 'carbon-components-ember/components/icons/add';
import Link from 'carbon-components-ember/components/icons/link';

import type { ChatButtonSignature } from 'carbon-components-ember/components/ai-chat/chat-button';

const ICONS = { None: undefined, Add16: Add, Link16: Link } as const;

type StoryArgs = ChatButtonSignature['Args'] & {
  /** Story-only: the button text. */
  buttonText?: string;
  /** Story-only: the icon, passed as `@renderIcon`. */
  iconSlot?: keyof typeof ICONS;
  /** Story-only: called on click, through `{{on "click"}}`. */
  onClick: () => void;
};

const iconFor = (name: StoryArgs['iconSlot']) => ICONS[name ?? 'None'];

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <ChatButton
    @isQuickAction={{true}}
    @isSelected={{false}}
    @disabled={{false}}
    @renderIcon={{iconFor "None"}}
    {{on "click" onClick}}
  >Quick action</ChatButton>
</template>
```

### Quick action (selected)

```gts
import { ChatButton } from 'carbon-components-ember/ai-chat';
import Add from 'carbon-components-ember/components/icons/add';
import Link from 'carbon-components-ember/components/icons/link';

import type { ChatButtonSignature } from 'carbon-components-ember/components/ai-chat/chat-button';

const ICONS = { None: undefined, Add16: Add, Link16: Link } as const;

type StoryArgs = ChatButtonSignature['Args'] & {
  /** Story-only: the button text. */
  buttonText?: string;
  /** Story-only: the icon, passed as `@renderIcon`. */
  iconSlot?: keyof typeof ICONS;
  /** Story-only: called on click, through `{{on "click"}}`. */
  onClick: () => void;
};

const iconFor = (name: StoryArgs['iconSlot']) => ICONS[name ?? 'None'];

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <ChatButton
    @isQuickAction={{true}}
    @isSelected={{true}}
    @disabled={{false}}
    @renderIcon={{iconFor "None"}}
    {{on "click" onClick}}
  >Quick action</ChatButton>
</template>
```

### Quick action (selected with disabled)

```gts
import { ChatButton } from 'carbon-components-ember/ai-chat';

<template>
  <div class="ai-chat-chat-button-story__row">
    {{#each
      (array
        "audio - mp3"
        "audio - soundcloud"
        "button"
        "card"
        "carousel"
        "code"
        "code (stream)"
        "conversational search"
        "conversational search (stream)"
      )
      as |label|
    }}
      <ChatButton
        @isQuickAction={{true}}
        @isSelected={{eq label "button"}}
        @disabled={{if (eq label "button") false true}}
      >{{label}}</ChatButton>
    {{/each}}
  </div>
</template>
```

### Selecting Quick Actions

Primary/secondary actions and a group of quick-action chips; the chosen chip is marked `@isSelected`.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { ChatButton } from 'carbon-components-ember/ai-chat';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

const state = trackedObject({ selected: 'red' });

const select = (value: string) => {
  state.selected = value;
  onClick();
};

<template>
  <div class="ai-chat-chat-button-story__actions">
    <ChatButton {{on "click" (fn select "primary")}}>Primary action</ChatButton>
    <ChatButton
      @kind="secondary"
      {{on "click" (fn select "secondary")}}
    >Secondary action</ChatButton>
  </div>
  <div class="ai-chat-chat-button-story__colors">
    {{#each (array "red" "green" "blue") as |color|}}
      <ChatButton
        @isQuickAction={{true}}
        @isSelected={{eq state.selected color}}
        {{on "click" (fn select color)}}
      >{{color}}</ChatButton>
    {{/each}}
  </div>
</template>
```

### Skeleton

`ChatButtonSkeleton` stands in for the button while it loads. Its own page has controls for its arguments.

```gts
import { ChatButtonSkeleton } from 'carbon-components-ember/ai-chat';

<template><ChatButtonSkeleton @size="md" /></template>
```
