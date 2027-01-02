# Notifications/Actionable

Use an actionable notification when the user needs to act. It can hold an action button (`@actionButtonLabel`, `@onActionButtonClick`), other interactive elements or rich text in its block, and has a toast's style unless `@inline` is set. It moves focus to the action button and keeps it inside the notification until the user acts on it or closes it; Escape closes it unless `@closeOnEscape` is `false`. It stays until closed, so it never times out.

`@role` defaults to `'alertdialog'`. Any other role turns the focus handling off, so use it with caution: before reaching for it, consider a `Callout`. To stay accessible, either render notifications into a region users can jump to with a hotkey, returning focus to where they were once they act or leave it, or collect them in a persistent place such as a side panel and tell users how to get there.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/notification/actionable-notification.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/notification/usage) | [Accessibility](https://www.carbondesignsystem.com/components/notification/accessibility)

```js
import { ActionableNotification } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@ariaLabel` | `string` |  | Provide a description for the "close" icon button that can be read by screen readers. Carbon React's `aria-label`; an `aria-label` attribute would label the notification instead. |
| `@hideCloseButton` | `boolean` | `false` | Specify whether the close button should be hidden. |
| `@kind` | `"error" \| "info" \| "info-square" \| "success" \| "warning" \| "warning-alt"` | `'error'` | Specify what state the notification represents. |
| `@lowContrast` | `boolean` |  | Specify whether you are using the low contrast variant of the notification. |
| `@statusIconDescription` | `string` |  | Provide a description for the "status" icon that can be read by screen readers. Defaults to `'<kind> icon'`. |
| `@subtitle` | `string` |  | Specify the subtitle. |
| `@title` | `string` |  | Specify the title. |
| `@caption` | `string` |  | Specify the caption. |
| `@actionButtonLabel` | `string` |  | Pass in the action button label that will be rendered within the ActionableNotification. Without it, there's no action button. |
| `@closeOnEscape` | `boolean` | `true` | Specify if pressing the escape key should close the notification. |
| `@inline` | `boolean` | `false` | Style the notification like an `InlineNotification` instead of a toast. |
| `@onActionButtonClick` | `(event: MouseEvent) => void` |  | Provide a function that is called when the action is clicked. |
| `@onClose` | `(event: MouseEvent \| KeyboardEvent) => boolean \| void` |  | Provide a function that is called when the close button or the escape key closes the notification. Return `false` to keep it open. |
| `@onCloseButtonClick` | `(event: MouseEvent \| KeyboardEvent) => void` |  | Provide a function that is called when the close button is clicked, or the escape key is pressed. |
| `@role` | `string` | `'alertdialog'` | Provide an accessible role. `'alertdialog'` moves focus to the action button and keeps it inside the notification. Any other role does neither, so make the notification reachable another way, or use a `Callout`. |

## Blocks

- default block: More content, after the caption: links, other interactive elements or rich text.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`ActionableNotification` with an action button (`@actionButtonLabel`, `@onActionButtonClick`). It takes focus, keeps it inside until the user acts on it or closes it, and Escape closes it.

```gts
import { renderActionableNotification } from '../fixtures/actionable-notification.gts';

const args = {
  actionButtonLabel: 'Action',
  inline: false,
  closeOnEscape: true,
  title: 'Notification title',
  subtitle: 'Subtitle text goes here',
  kind: 'error',
  lowContrast: false,
  hideCloseButton: false,
  ariaLabel: 'close notification',
  statusIconDescription: 'notification',
  onClose: (...values: unknown[]) => console.log('onClose', ...values),
  onCloseButtonClick: (...values: unknown[]) =>
    console.log('onCloseButtonClick', ...values),
  onActionButtonClick: (...values: unknown[]) =>
    console.log('onActionButtonClick', ...values),
};

const Story = renderActionableNotification(args);

<template><Story /></template>

// app/fixtures/actionable-notification.gts
import { ActionableNotification } from 'carbon-components-ember/components';

import type { ActionableNotificationSignature } from 'carbon-components-ember/components/notification/actionable-notification';

type Args = ActionableNotificationSignature['Args'];

export const renderActionableNotification = (args: Args) => <template>
  <ActionableNotification
    @actionButtonLabel={{args.actionButtonLabel}}
    @ariaLabel={{args.ariaLabel}}
    @caption={{args.caption}}
    @closeOnEscape={{args.closeOnEscape}}
    @hideCloseButton={{args.hideCloseButton}}
    @inline={{args.inline}}
    @kind={{args.kind}}
    @lowContrast={{args.lowContrast}}
    @onActionButtonClick={{args.onActionButtonClick}}
    @onClose={{args.onClose}}
    @onCloseButtonClick={{args.onCloseButtonClick}}
    @role={{args.role}}
    @statusIconDescription={{args.statusIconDescription}}
    @subtitle={{args.subtitle}}
    @title={{args.title}}
  />
</template>;
```
