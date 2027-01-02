# Notifications/Callout

A callout is the most passive notification: a styled block of information that loads with the page's content, next to what it relates to. It can't be closed and only comes in `info` and `warning` kinds. Screen readers don't announce it, so render it with the page (or modal), never in response to user input: users whose focus has already passed it won't know it appeared. Give any action or interactive element in its block an `aria-describedby` that matches `@titleId`.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/notification/callout.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/notification/usage) | [Accessibility](https://www.carbondesignsystem.com/components/notification/accessibility)

```js
import { Callout } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@actionButtonLabel` | `string` |  | Pass in the action button label that will be rendered within the Callout. Without it, there's no action button. |
| `@kind` | `"info" \| "warning"` | `'info'` | Specify what state the notification represents. |
| `@lowContrast` | `boolean` |  | Specify whether you are using the low contrast variant of the Callout. |
| `@onActionButtonClick` | `(event: MouseEvent) => void` |  | Provide a function that is called when the action is clicked. |
| `@statusIconDescription` | `string` |  | Provide a description for the "status" icon that can be read by screen readers. Defaults to `'<kind> icon'`. |
| `@subtitle` | `string` |  | Specify the subtitle. |
| `@title` | `string` |  | Specify the title. |
| `@titleId` | `string` |  | Specify the id for the element containing the title. Give interactive elements in the block an `aria-describedby` with this id. |

## Blocks

- default block: More content, after the subtitle, such as a link.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`Callout` is a notification that sits in the page's content. `@title` and `@subtitle` set its text, and `@kind` its colour and icon.

```gts
import { Callout } from 'carbon-components-ember/components';

<template>
  <Callout
    @kind="info"
    @lowContrast={{false}}
    @statusIconDescription="notification"
    @subtitle="Subtitle text goes here"
    @title="Notification title"
  />
</template>
```

### With Interactive Elements

A link in the block points `aria-describedby` at the title, through `@titleId`.

```gts
import { Callout, Link } from 'carbon-components-ember/components';

<template>
  <Callout
    @kind="info"
    @lowContrast={{true}}
    @statusIconDescription="notification"
    @title="Notification title"
    @titleId="callout-title-interactive"
  >
    <div class="cds--inline-notification__subtitle">
      Additional text can describe the notification, or a link to
      <Link
        @inline={{true}}
        @href="#"
        aria-describedby="callout-title-interactive"
      >
        learn more
      </Link>
    </div>
  </Callout>
</template>
```
