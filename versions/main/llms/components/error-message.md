# Prompt line/Error message

`ErrorMessage` is an error above the prompt line, for `PromptLineShell`'s `<:fieldMessaging>`. Set the shell's `@hasError` with it. `@collapsible` hides the description until a button shows it, and `@fullscreen` puts the icon after the text.

It isn't announced, as upstream's isn't. Pass `role="alert"` where nothing else in the chat says it, unless it's `@collapsible`: the alert would include its button's label.

```js
import { ErrorMessage } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@title` | `string` |  | What went wrong, in a few words. |
| `@description` | `string` |  | A longer description, on the line below the title. |
| `@collapsible` | `boolean` | `false` | Starts with the description hidden, and adds a button that shows and hides it. |
| `@fullscreen` | `boolean` | `false` | Puts the icon after the text, as in a fullscreen chat. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { ErrorMessage } from 'carbon-components-ember/ai-chat';

<template>
  <ErrorMessage
    @title="Something went wrong."
    @description="Your message wasn't sent. Check your connection and try again."
    @collapsible={{false}}
    @fullscreen={{false}}
  />
</template>
```

### Collapsible

```gts
import { ErrorMessage } from 'carbon-components-ember/ai-chat';

<template>
  <ErrorMessage
    @title="Something went wrong."
    @description="Your message wasn't sent. Check your connection and try again."
    @collapsible={{true}}
    @fullscreen={{false}}
  />
</template>
```

### Fullscreen

```gts
import { ErrorMessage } from 'carbon-components-ember/ai-chat';

<template>
  <ErrorMessage
    @title="Something went wrong."
    @description="Your message wasn't sent. Check your connection and try again."
    @collapsible={{false}}
    @fullscreen={{true}}
  />
</template>
```
