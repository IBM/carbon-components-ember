# ProgressBar

A progress bar shows how far a process, such as an upload, has got. Leave `@value` out for an indeterminate bar, when how long it takes is unknown.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/progress-bar.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/progress-bar/usage) | [Accessibility](https://www.carbondesignsystem.com/components/progress-bar/accessibility)

```js
import { ProgressBar } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@status` | `"active" \| "finished" \| "error"` | `'active'` | `finished` and `error` fill the bar in their color, or hide it when `@type` is `inline`, and show an icon after the label. |
| `@size` | `"small" \| "big"` | `'big'` | The height of the bar. |
| `@type` | `"default" \| "inline" \| "indented"` | `'default'` | `inline` puts the label beside the bar, and `indented` lines the text up with content that has padding. |
| `@value` | `number` |  | Leave it out for an indeterminate bar. |
| `@max` | `number` | `100` | The value of a full bar. |
| `@label` | `string` |  | The label above the bar. `@hideLabel` hides it visually. |
| `@helperText` | `string` |  | Text below the bar, which the bar's `aria-describedby` points at. |
| `@hideLabel` | `boolean` |  | Whether the label should be visually hidden. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`ProgressBar` shows how far a task has come: `@value` out of `@max`, with a `@label` and `@helperText`.

```gts
import { ProgressBar } from 'carbon-components-ember/components';

<template>
  <ProgressBar
    @helperText="75 MB of 100 MB"
    @hideLabel={{false}}
    @label="Uploading files"
    @max={{100}}
    @size="big"
    @status="active"
    @type="default"
    @value={{75}}
  />
</template>
```

### Indeterminate

```gts
import { ProgressBar } from 'carbon-components-ember/components';

<template>
  <ProgressBar
    @helperText="Preparing files..."
    @hideLabel={{false}}
    @label="Preparing upload"
    @max={{100}}
    @size="big"
    @status="active"
    @type="default"
  />
</template>
```

### Determinate

```gts
import { trackedObject } from '@ember/reactive/collections';
import { modifier } from 'ember-modifier';
import { ProgressBar } from 'carbon-components-ember/components';

const SIZE = 728;

const state = trackedObject({ progress: 0 });
const simulate = modifier(() => {
  let interval: ReturnType<typeof setInterval> | undefined;
  const start = setTimeout(() => {
    interval = setInterval(() => {
      state.progress = Math.min(SIZE, state.progress + Math.random() * 8);

      if (state.progress >= SIZE) {
        clearInterval(interval);
      }
    }, 50);
  }, 3000);

  return () => {
    clearTimeout(start);
    clearInterval(interval);
  };
});
const value = () => (state.progress > 0 ? state.progress : undefined);
const status = () => (state.progress >= SIZE ? 'finished' : 'active');

const helperText = () => {
  if (state.progress >= SIZE) {
    return 'Done';
  }

  if (state.progress > 0) {
    return `${state.progress.toFixed(1)}MB of ${SIZE}MB`;
  }

  return 'Fetching assets...';
};

<template>
  <div {{simulate}}>
    <ProgressBar
      @value={{(value)}}
      @max={{SIZE}}
      @status={{(status)}}
      @label="Exporting data"
      @helperText={{(helperText)}}
      @size="big"
      @type="default"
      @hideLabel={{false}}
    />
  </div>
</template>
```

### Error Status

```gts
import { ProgressBar } from 'carbon-components-ember/components';

<template>
  <ProgressBar
    @helperText="Upload failed"
    @hideLabel={{false}}
    @label="Uploading files"
    @max={{100}}
    @size="big"
    @status="error"
    @type="default"
    @value={{75}}
  />
</template>
```

### Finished Status

```gts
import { ProgressBar } from 'carbon-components-ember/components';

<template>
  <ProgressBar
    @helperText="Done"
    @hideLabel={{false}}
    @label="Uploading files"
    @max={{100}}
    @size="small"
    @status="finished"
    @type="default"
    @value={{100}}
  />
</template>
```

### Inline

```gts
import { ProgressBar } from 'carbon-components-ember/components';

<template>
  <ProgressBar
    @hideLabel={{false}}
    @label="inline"
    @max={{100}}
    @size="big"
    @status="active"
    @type="inline"
    @value={{50}}
  />
</template>
```

### Indented

```gts
import { ProgressBar } from 'carbon-components-ember/components';

<template>
  <ProgressBar
    @helperText="75 MB of 100 MB"
    @hideLabel={{false}}
    @label="indented"
    @max={{100}}
    @size="big"
    @status="active"
    @type="indented"
    @value={{50}}
  />
</template>
```

### With Layer

`ProgressBar` on the background and inside two nested `Layer`s.

```gts
import { Layer, ProgressBar } from 'carbon-components-ember/components';

const Story = <template>
  <ProgressBar
    @helperText="75 MB of 100 MB"
    @hideLabel={{false}}
    @label="Uploading files"
    @max={{100}}
    @size="big"
    @status="active"
    @type="default"
    @value={{42}}
  />
</template>;

<template>
  <div class="decorators-story__padded">
    <Story />
  </div>
  <Layer @withBackground={{true}} class="decorators-story__padded">
    <Story />
    <Layer @withBackground={{true}} class="decorators-story__next-layer">
      <Story />
    </Layer>
  </Layer>
</template>
```
