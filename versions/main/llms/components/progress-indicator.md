# ProgressIndicator

A progress indicator guides users through a task of several steps, showing the ones they've completed, the one they're on and those still to come.

The yielded `ProgressStep` is already bound to its indicator. `@currentIndex` picks the current step, and every step before it shows as complete. `@onChange` makes the other steps clickable, unless they're disabled, and gets the index of the one clicked.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/progress-indicator.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/progress-indicator/usage) | [Accessibility](https://www.carbondesignsystem.com/components/progress-indicator/accessibility)

```js
import { ProgressIndicator } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@currentIndex` | `number` | `0` | Optionally specify the current step array index |
| `@onChange` | `(index: number) => void` |  | Optional callback called if a ProgressStep is clicked on. Returns the index of the step. |
| `@spaceEqually` | `boolean` |  | Specify whether the progress steps should be split equally in size in the div |
| `@vertical` | `boolean` |  | Determines whether or not the ProgressIndicator should be rendered vertically. |

## Blocks

- default block
  - yields `ProgressStep` (component)

## Element

`...attributes` are applied to `HTMLUListElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`ProgressIndicator` lists the steps of a process, each a `Step` it yields. `@currentIndex` marks the current step. A step is `@complete`, `@invalid` or `@disabled`, and takes a `@secondaryLabel`.

```gts
import { ProgressIndicator } from 'carbon-components-ember/components';

<template>
  <ProgressIndicator
    @currentIndex={{1}}
    @spaceEqually={{false}}
    @vertical={{false}}
    as |Step|
  >
    <Step
      @complete={{true}}
      @label="First step"
      @description="Step 1: Getting started with Carbon Design System"
      @secondaryLabel="Optional label"
    />
    <Step
      @label="Second step with tooltip"
      @description="Step 2: Getting started with Carbon Design System"
    />
    <Step
      @label="Third step with tooltip"
      @description="Step 3: Getting started with Carbon Design System"
    />
    <Step
      @label="Fourth step"
      @description="Step 4: Getting started with Carbon Design System"
      @invalid={{true}}
      @secondaryLabel="Example invalid step"
    />
    <Step
      @label="Fifth step"
      @description="Step 5: Getting started with Carbon Design System"
      @disabled={{true}}
    />
  </ProgressIndicator>
</template>
```

### Interactive

With `@onChange`, the steps can be clicked, and the handler gets the index of the one clicked. The story keeps that index and passes it back as `@currentIndex`.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { ProgressIndicator } from 'carbon-components-ember/components';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject({ currentIndex: 1 });

const onChange = (index: number) => {
  state.currentIndex = index;
  args.onChange?.(index);
};

<template>
  <ProgressIndicator
    @currentIndex={{state.currentIndex}}
    @onChange={{onChange}}
    @spaceEqually={{false}}
    @vertical={{false}}
    as |Step|
  >
    <Step @label="Click me" @description="Step 1: getting started" />
    <Step
      @label="Second step"
      @secondaryLabel="Optional"
      @description="Step 2: getting started"
    />
    <Step
      @label="Third step"
      @invalid={{true}}
      @description="Step 3: invalid step"
    />
    <Step
      @label="Fourth step"
      @disabled={{true}}
      @description="Step 4: disabled step"
    />
  </ProgressIndicator>
</template>
```

### Vertical

```gts
import { ProgressIndicator } from 'carbon-components-ember/components';

<template>
  <ProgressIndicator
    @currentIndex={{1}}
    @spaceEqually={{false}}
    @vertical={{true}}
    as |Step|
  >
    <Step
      @complete={{true}}
      @label="First step"
      @description="Step 1: Getting started with Carbon Design System"
      @secondaryLabel="Optional label"
    />
    <Step
      @label="Second step with tooltip"
      @description="Step 2: Getting started with Carbon Design System"
    />
    <Step
      @label="Third step with tooltip"
      @description="Step 3: Getting started with Carbon Design System"
    />
    <Step
      @label="Fourth step"
      @description="Step 4: Getting started with Carbon Design System"
      @invalid={{true}}
      @secondaryLabel="Example invalid step"
    />
    <Step
      @label="Fifth step"
      @description="Step 5: Getting started with Carbon Design System"
      @disabled={{true}}
    />
  </ProgressIndicator>
</template>
```

### Skeleton

`ProgressIndicatorSkeleton` stands in for the component while its content loads. Its own page has controls for its arguments.

```gts
import { ProgressIndicatorSkeleton } from 'carbon-components-ember/components';

<template><ProgressIndicatorSkeleton /></template>
```
