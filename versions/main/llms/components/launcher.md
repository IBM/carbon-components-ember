# Launcher

`Launcher` is the floating button that opens a [Carbon AI Chat](https://github.com/carbon-design-system/carbon-ai-chat) window.

It is stateless — it always renders its "open chat" appearance and fires `@onToggle` on click. The host application owns whether the chat window is open, and decides whether to keep rendering this button, swap it for a close button, or render `ChatShell` instead.

```js
import { Launcher } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@showUnreadIndicator` | `boolean` | `false` | Shows the unread indicator dot when `true` and `@unreadMessageCount` is 0. |
| `@unreadMessageCount` | `number` | `0` | Number of unread messages. Displays a count badge when greater than 0. |
| `@closedLabel` | `string` |  | Aria label shown when the chat window is closed (launcher is in its "open chat" state). |
| `@openLabel` | `string` |  | Not used, as upstream's `open-label` isn't: the launcher always shows its closed state, which `@closedLabel` names. |
| `@aiEnabled` | `boolean` | `false` | When `true`, renders the AI launch icon. When `false`, renders the standard chat launch icon. |
| `@launcherAvatarUrl` | `string` |  | Optional URL for a custom avatar image. When provided, the avatar replaces the default icon. |
| `@unreadLabel` | `string` |  | Pre-formatted screen-reader label suffix for the unread message count (e.g. "3 unread messages"). Appended to the button's aria-label when set. |
| `@tooltipPosition` | `"top" \| "bottom" \| "left" \| "right"` | `'top'` | Tooltip position when hovering over the launcher. |
| `@onToggle` | `() => void` |  | Called when the user clicks the launcher button. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { Launcher } from 'carbon-components-ember/ai-chat';

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

<template>
  <div class="ai-chat-launcher-story__padded">
    <Launcher
      @showUnreadIndicator={{false}}
      @unreadMessageCount={{0}}
      @closedLabel="Open chat"
      @openLabel="Close chat"
      @aiEnabled={{false}}
      @tooltipPosition="right"
      @onToggle={{onToggle}}
    />
  </div>
</template>
```

### AI enabled

```gts
import { Launcher } from 'carbon-components-ember/ai-chat';

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

<template>
  <div class="ai-chat-launcher-story__padded">
    <Launcher
      @showUnreadIndicator={{false}}
      @unreadMessageCount={{0}}
      @closedLabel="Open AI chat"
      @openLabel="Close AI chat"
      @aiEnabled={{true}}
      @tooltipPosition="right"
      @onToggle={{onToggle}}
    />
  </div>
</template>
```

### With unread count

```gts
import { Launcher } from 'carbon-components-ember/ai-chat';

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

<template>
  <div class="ai-chat-launcher-story__padded">
    <Launcher
      @showUnreadIndicator={{false}}
      @unreadMessageCount={{3}}
      @closedLabel="Open chat"
      @openLabel="Close chat"
      @aiEnabled={{false}}
      @tooltipPosition="right"
      @onToggle={{onToggle}}
      @unreadLabel="3 unread messages"
    />
  </div>
</template>
```

### With avatar

```gts
import { Launcher } from 'carbon-components-ember/ai-chat';

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

<template>
  <div class="ai-chat-launcher-story__padded">
    <Launcher
      @showUnreadIndicator={{false}}
      @unreadMessageCount={{0}}
      @closedLabel="Open chat"
      @openLabel="Close chat"
      @aiEnabled={{false}}
      @tooltipPosition="right"
      @onToggle={{onToggle}}
      @launcherAvatarUrl="demo-support/avatar.svg"
    />
  </div>
</template>
```

### With unread indicator

```gts
import { Launcher } from 'carbon-components-ember/ai-chat';

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

<template>
  <div class="ai-chat-launcher-story__padded">
    <Launcher
      @showUnreadIndicator={{true}}
      @unreadMessageCount={{0}}
      @closedLabel="Open chat"
      @openLabel="Close chat"
      @aiEnabled={{false}}
      @tooltipPosition="right"
      @onToggle={{onToggle}}
    />
  </div>
</template>
```

### All variants

```gts
import { Launcher } from 'carbon-components-ember/ai-chat';

const onToggle = (...values: unknown[]) => console.log('onToggle', ...values);

<template>
  <div class="ai-chat-launcher-story__padded">

    <div class="ai-chat-launcher-story__row">
      <Launcher @closedLabel="Open chat" @onToggle={{onToggle}} />
      <Launcher
        @closedLabel="Open chat"
        @unreadMessageCount={{3}}
        @unreadLabel="3 unread messages"
        @onToggle={{onToggle}}
      />
      <Launcher
        @closedLabel="Open chat"
        @showUnreadIndicator={{true}}
        @onToggle={{onToggle}}
      />
      <Launcher
        @closedLabel="Open AI chat"
        @aiEnabled={{true}}
        @tooltipPosition="left"
        @onToggle={{onToggle}}
      />
    </div>

  </div>
</template>
```
