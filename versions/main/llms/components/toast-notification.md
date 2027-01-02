# Notifications/Toast

Toast notifications are non-modal, time-based messages that slide in at the top right of the screen. Like `InlineNotification`, they can't contain interactive elements or rich text and don't take focus. They have `role="status"`, which NVDA and VoiceOver don't read when it's added to the page with its text; a `ToastNotificationList` announces the toasts it shows. Toasts stay until closed unless `@timeout` is set; Carbon suggests 5 seconds. Unlike Carbon React's, the countdown pauses while the pointer or focus is on the toast. Make sure the information can be found elsewhere once a toast is gone. To show toasts from anywhere in an app, use the `carbon.notifications` service and a `ToastNotificationList`.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/notification/toast-notification.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/notification/usage) | [Accessibility](https://www.carbondesignsystem.com/components/notification/accessibility)

```js
import { ToastNotification } from 'carbon-components-ember/components';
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
| `@onClose` | `(event: Event \| undefined) => boolean \| void` |  | Provide a function that is called when the notification closes, from its close button or its timeout. Return `false` to keep it open after a click on the close button. |
| `@onCloseButtonClick` | `(event: MouseEvent) => void` |  | Provide a function that is called when the close button is clicked. |
| `@timeout` | `number` | `0` | Specify an optional duration, in milliseconds, after which the notification closes. `0` (the default) keeps it open. Unlike Carbon React's, the countdown pauses while the pointer or focus is on the notification. |

## Blocks

- default block: More content, after the caption. Don't put interactive elements here; use an `ActionableNotification` for those.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`ToastNotification` with a `@title`, `@subtitle` and `@caption`. `@timeout={{0}}` keeps it open until the user closes it.

```gts
import { ToastNotification } from 'carbon-components-ember/components';

const onClose = (...values: unknown[]) => console.log('onClose', ...values);
const onCloseButtonClick = (...values: unknown[]) =>
  console.log('onCloseButtonClick', ...values);

<template>
  <ToastNotification
    @ariaLabel="closes notification"
    @caption="00:00:00 AM"
    @hideCloseButton={{false}}
    @kind="error"
    @lowContrast={{false}}
    @onClose={{onClose}}
    @onCloseButtonClick={{onCloseButtonClick}}
    @statusIconDescription="notification"
    @subtitle="Subtitle text goes here"
    @timeout={{0}}
    @title="Notification title"
  />
</template>
```
