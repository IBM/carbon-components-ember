# Processing

`Processing` renders a three-dot "processing"/"thinking" animation, used to indicate an in-progress assistant response.

```js
import { Processing } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@loop` | `boolean` | `false` | Enables the linear looping animation variant. |
| `@quickLoad` | `boolean` | `false` | Removes the ~1s entry delay so the dots appear immediately. Composes with both the looping and non-looping variants. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Quick Load

```gts
import { Processing } from 'carbon-components-ember/ai-chat';

<template><Processing @quickLoad={{true}} @loop={{true}} /></template>
```

### Linear Loop

```gts
import { Processing } from 'carbon-components-ember/ai-chat';

<template><Processing @loop={{true}} /></template>
```

### Linear No Loop

```gts
import { Processing } from 'carbon-components-ember/ai-chat';

<template><Processing @loop={{false}} /></template>
```

### All Variants

```gts
import { Processing } from 'carbon-components-ember/ai-chat';

<template>
  <div class="ai-chat-processing-story__row">
    <Processing />
    <Processing @loop={{true}} />
    <Processing @quickLoad={{true}} />
  </div>
</template>
```
