# Notifications/Inline

Inline notifications show up in task flows, usually at the top of the primary content area or next to the item they relate to, to tell users the status of an action. They can't contain interactive elements or rich text and don't take focus. They have `role="status"`, which NVDA and VoiceOver don't read when it's added to the page with its text: set `role="alert"` on one that must be announced as it appears. They don't close on their own: they stay until the user closes them or resolves the issue, and the close button is optional (`@hideCloseButton`). For an action, use an `ActionableNotification` with `@inline`.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/notification/inline-notification.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/notification/usage) | [Accessibility](https://www.carbondesignsystem.com/components/notification/accessibility)

```js
import { InlineNotification } from 'carbon-components-ember/components';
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
| `@onClose` | `(event: MouseEvent) => boolean \| void` |  | Provide a function that is called when the close button closes the notification. Return `false` to keep it open. |
| `@onCloseButtonClick` | `(event: MouseEvent) => void` |  | Provide a function that is called when the close button is clicked. |

## Blocks

- default block: More content, after the subtitle. Don't put interactive elements here; use an `ActionableNotification` for those.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`@kind` sets the status, `@title` and `@subtitle` the message, and the close button, unless `@hideCloseButton`, calls `@onClose`.

```gts
import { InlineNotification } from 'carbon-components-ember/components';

const onClose = (...values: unknown[]) => console.log('onClose', ...values);
const onCloseButtonClick = (...values: unknown[]) =>
  console.log('onCloseButtonClick', ...values);

<template>
  <InlineNotification
    @ariaLabel="closes notification"
    @hideCloseButton={{false}}
    @kind="error"
    @lowContrast={{false}}
    @onClose={{onClose}}
    @onCloseButtonClick={{onCloseButtonClick}}
    @statusIconDescription="notification"
    @subtitle="Subtitle text goes here"
    @title="Notification title"
  />
</template>
```
