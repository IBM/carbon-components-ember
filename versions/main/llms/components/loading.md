# Loading

A spinner for content that is loading. `@small` draws the small one, `@active={{false}}` stops it, and `@description` is its accessible name (`loading` by default). By default it covers the page with an overlay (`@withOverlay`): while active, the overlay is a dialog that takes focus when nothing has it, keeps it from the page behind (Tab included), and gives it back when it stops or goes. A modal opened over it keeps its own focus.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/loading.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/loading/usage) | [Accessibility](https://www.carbondesignsystem.com/components/loading/accessibility)

```js
import { Loading } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@active` | `boolean` | `true` | Whether the spinner spins. |
| `@small` | `boolean` | `false` | `true` to use the small spinner. |
| `@withOverlay` | `boolean` | `true` | Whether it covers the page with an overlay. |
| `@description` | `string` | `'loading'` | Its accessible name. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

A spinner for content that is loading. `@description` is its accessible name.

```gts
import { Loading } from 'carbon-components-ember/components';

<template>
  <Loading
    @active={{true}}
    @withOverlay={{false}}
    @small={{false}}
    @description="Loading account settings"
  />
</template>
```

### Small

```gts
import { Loading } from 'carbon-components-ember/components';

<template>
  <Loading
    @active={{true}}
    @withOverlay={{false}}
    @small={{true}}
    @description="Loading account settings"
  />
</template>
```

### Inactive (active=false)

```gts
import { Loading } from 'carbon-components-ember/components';

<template>
  <Loading
    @active={{false}}
    @withOverlay={{false}}
    @small={{false}}
    @description="Loading account settings"
  />
</template>
```

### Overlay Loading

`@withOverlay` shows the spinner over the page in an overlay that blocks the content behind it. While it is active, focus moves to it and returns to the previous element when it ends. Select Start to load for two seconds.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { modifier } from 'ember-modifier';
import { Button, Loading } from 'carbon-components-ember/components';

const OVERLAY_LOADING_DURATION_MS = 2000;

// Shows the overlay for a couple of seconds; the pending timer is cleared if
// the story is torn down first.
function overlayState() {
  const state = trackedObject({ active: false, modalOpen: false });
  let timer: ReturnType<typeof setTimeout> | undefined;

  const startLoading = () => {
    clearTimeout(timer);
    state.active = true;
    timer = setTimeout(() => {
      state.active = false;
    }, OVERLAY_LOADING_DURATION_MS);
  };

  const cleanup = modifier(() => () => clearTimeout(timer));

  return { state, startLoading, cleanup };
}

const { state, startLoading, cleanup } = overlayState();

<template>
  <main {{cleanup}}>
    <Button {{on "click" startLoading}}>Start</Button>
    {{#if state.active}}
      <Loading
        @withOverlay={{true}}
        @small={{false}}
        @description="Loading account settings"
      />
    {{/if}}
  </main>
</template>
```

### Overlay Loading Behind Modal

When a modal is open above the overlay, the overlay doesn't take its focus. Open the modal and select Save to load for two seconds: focus stays on Save and Tab keeps cycling through the modal.

```gts
// As in an example above: overlayState.

import { trackedObject } from '@ember/reactive/collections';
import { modifier } from 'ember-modifier';
import { Button, Loading, Modal } from 'carbon-components-ember/components';

const OVERLAY_LOADING_DURATION_MS = 2000;

const { state, startLoading, cleanup } = overlayState();

const openModal = () => {
  state.modalOpen = true;
};

const closeModal = () => {
  state.modalOpen = false;
};

<template>
  {{! Like Carbon React's story, this wraps in <main>. Both overlay stories
        render in their own iframe (docs.story.inline is false), so a page
        never has two. }}
  {{! eslint-disable-next-line ember/template-no-duplicate-landmark-elements }}
  <main {{cleanup}}>
    <Button {{on "click" openModal}}>Open modal</Button>
    <Modal
      @open={{state.modalOpen}}
      @modalHeading="Account settings"
      @primaryButtonText="Save"
      @secondaryButtonText="Cancel"
      @onRequestClose={{closeModal}}
      @onRequestSubmit={{startLoading}}
    >
      <p>
        Select
        <strong>Save</strong>
        to trigger a two second loading state behind this modal. The overlay is
        the layer below, so it leaves focus alone.
      </p>
    </Modal>
    {{#if state.active}}
      <Loading
        @withOverlay={{true}}
        @small={{false}}
        @description="Loading account settings"
      />
    {{/if}}
  </main>
</template>
```
