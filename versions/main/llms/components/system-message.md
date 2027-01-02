# Message item shell/System message

`SystemMessage` is a status line between messages. It has `role="status"`, which already announces changes politely. `@inline` drops its outer spacing for use inside a message bubble, `@divider` draws a line above it, and `@responseStopped` styles it as the "response stopped" indicator. `@icon` is decorative, so the text must carry the meaning.

```js
import { SystemMessage } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@inline` | `boolean` | `false` | The message sits inside a message bubble, which owns the spacing, so it adds no outer margin. By default it adds its own outer spacing. |
| `@divider` | `boolean` | `false` | Draws a divider line above the message. |
| `@responseStopped` | `boolean` | `false` | Renders the "response stopped" indicator styling. |
| `@icon` | `IconComponent` |  | An optional icon shown before the text. It's hidden from screen readers, so the text must carry the meaning. |

## Blocks

- default block: The text of the message.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { SystemMessage } from 'carbon-components-ember/ai-chat';

<template>
  <SystemMessage
    @inline={{false}}
    @divider={{false}}
    @responseStopped={{false}}
  >
    The agent joined the conversation
  </SystemMessage>
</template>
```

### Divider

```gts
import { SystemMessage } from 'carbon-components-ember/ai-chat';

<template>
  <SystemMessage @inline={{false}} @divider={{true}} @responseStopped={{false}}>
    The agent joined the conversation
  </SystemMessage>
</template>
```

### With Icon

```gts
import { SystemMessage } from 'carbon-components-ember/ai-chat';
import Headset from 'carbon-components-ember/components/icons/headset';

<template>
  <SystemMessage
    @inline={{false}}
    @divider={{false}}
    @responseStopped={{false}}
    @icon={{Headset}}
  >
    The agent joined the conversation
  </SystemMessage>
</template>
```

### Response Stopped

```gts
import { SystemMessage } from 'carbon-components-ember/ai-chat';

<template>
  <SystemMessage @inline={{false}} @divider={{false}} @responseStopped={{true}}>
    Response generation stopped
  </SystemMessage>
</template>
```
