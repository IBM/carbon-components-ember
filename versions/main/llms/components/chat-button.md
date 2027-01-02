# preview__ChatButton

Chat buttons start or steer a conversation with an AI assistant. Pick the emphasis with `@kind` and the size with `@size` (`sm`, `md` or `lg`). `@isQuickAction` makes it a small ghost button for a suggested reply, whatever `@kind` and `@size` say, and `@isSelected` marks the quick action picked. Handle clicks with `{{on "click"}}`. AI Chat's own button is the `ChatButton` from `carbon-components-ember/ai-chat`.

```js
import { ChatButton } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@disabled` | `boolean` |  | Disables the button. |
| `@isQuickAction` | `boolean` |  | Renders a quick action: a small ghost button, whatever `@kind` and `@size` say. |
| `@isSelected` | `boolean` |  | Shows a quick action as the one picked. |
| `@kind` | `"primary" \| "secondary" \| "tertiary" \| "ghost" \| "danger"` | `'primary'` | The button's style. |
| `@renderIcon` | `IconComponent` |  | An icon component, shown at 16px after the label. |
| `@size` | `"sm" \| "md" \| "lg"` | `'lg'` | The button's size. |

## Blocks

- default block: The button's label.

## Element

`...attributes` are applied to `HTMLButtonElement | HTMLAnchorElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { ChatButton } from 'carbon-components-ember/components';
import Add from 'carbon-components-ember/components/icons/add';

import type { ChatButtonSignature } from 'carbon-components-ember/components/chat-button';

const ICONS = { Add, None: undefined } as const;

type StoryArgs = Omit<ChatButtonSignature['Args'], 'renderIcon'> & {
  /** Story-only: the button's label. */
  label?: string;
  /** Story-only: called on click, through `{{on "click"}}`. */
  onClick: () => void;
  /** Story-only: the icon `@renderIcon` gets, by name. */
  renderIcon?: keyof typeof ICONS;
};

const iconFor = (name: StoryArgs['renderIcon']) => ICONS[name ?? 'None'];

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <ChatButton
    @disabled={{false}}
    @isQuickAction={{false}}
    @isSelected={{false}}
    @kind="primary"
    @renderIcon={{iconFor "Add"}}
    @size="lg"
    {{on "click" onClick}}
  >Ask AI</ChatButton>
</template>
```

### Skeleton

```gts
import { ChatButtonSkeleton } from 'carbon-components-ember/components';

<template><ChatButtonSkeleton @size="lg" /></template>
```
