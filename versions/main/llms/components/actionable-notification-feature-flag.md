# Notifications/Actionable/Feature Flag

With the `enable-focus-wrap-without-sentinels` flag, Carbon React's `ActionableNotification` keeps focus inside it without the hidden elements it otherwise puts around its content to catch it: Tab on its last control moves to its first, and Shift+Tab on its first to its last. Ours always works this way, so the flag changes nothing. This page turns every flag on, as Carbon React's does.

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

### Focus Wrap Without Sentinels

```gts
import { FeatureFlags } from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';
import { renderActionableNotification } from '../fixtures/actionable-notification.gts';

import type { ActionableNotificationSignature } from 'carbon-components-ember/components/notification/actionable-notification';

const args: ActionableNotificationSignature['Args'] = {
  kind: 'error',
  lowContrast: false,
  hideCloseButton: false,
  ariaLabel: 'closes notification',
  statusIconDescription: 'notification',
  onClose: (...values: unknown[]) => console.log('onClose', ...values),
  onCloseButtonClick: (...values: unknown[]) =>
    console.log('onCloseButtonClick', ...values),
  onActionButtonClick: (...values: unknown[]) =>
    console.log('onActionButtonClick', ...values),
  actionButtonLabel: 'Action',
  inline: false,
  title: 'Notification title',
  subtitle: 'Subtitle text goes here',
};

const Story = renderActionableNotification(args);

<template>
  <div class="decorators-story__annotation">
    <div class="decorators-story__annotation-label cds--type-code-01">
      <Chemistry />
      <span>
        This story is rendered with
        <a
          href="./?path=/docs/getting-started-feature-flags--docs"
          target="_top"
        >all available feature flags</a>
        enabled
      </span>
    </div>
    <div class="decorators-story__annotation-content">
      <FeatureFlags
        @enableV12Release={{true}}
        @enableTreeviewControllable={{true}}
        @enableDialogElement={{true}}
        @enableEnhancedFileUploader={{true}}
        @enablePresence={{true}}
      >
        <Story />
      </FeatureFlags>
    </div>
  </div>
</template>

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
