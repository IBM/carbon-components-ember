# preview__Dialog

The `Dialog` is a primitive that wraps the native `<dialog>` and yields a composable API of related parts that match the spec for modals and non-modal dialogs: `Dialog` yields `Header`, `Controls`, `CloseButton`, `Title`, `Subtitle`, `Body` and `Footer` (`as |D|`, then `<D.Title>`), each already connected to it. This is Carbon React's `preview__Dialog`.

`@open` shows it, with `showModal()` when it's `@modal`, else with `show()`; `@modal` can't change while it's open. It doesn't close itself: a click on a modal dialog's backdrop calls `@onRequestClose`, and Escape closes a modal one as the browser does, which `{{on "cancel"}}` and `{{on "close"}}` on it report, unless a component in it, such as an open menu, used the Escape. Keep `@open` in step with them, and return focus with `@focusAfterCloseRef`.

The `Title` names the dialog unless it has an `aria-label` or `aria-labelledby`, and a scrolling `Body` is a region named after the `Subtitle` or the `Title`. The `Footer` makes a secondary and a primary button from its arguments, or holds the buttons you put in it. Chrome's built-in focus wrap includes the browser bar in the tab order, as it does for `alert()`.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/dialog.gts)

```js
import { Dialog } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@focusAfterCloseRef` | `HTMLElement` |  | Provide an element to return focus to once the dialog is closed. |
| `@modal` | `boolean` |  | Specifies whether the dialog is modal or non-modal. This cannot be changed while `@open` is true. |
| `@onRequestClose` | `(event: Event) => void` |  | Specify a handler for closing Dialog: a click on a modal dialog's backdrop calls it, before the dialog's own click handlers. The handler should take care of closing Dialog, e.g. changing `@open`. |
| `@open` | `boolean` | `false` | Specify whether the Dialog is currently open |

## Blocks

- default block: The dialog's parts, each connected to it.
  - yields a hash:
    - `Header`: component
    - `Controls`: component
    - `CloseButton`: component
    - `Title`: component
    - `Subtitle`: component
    - `Body`: component
    - `Footer`: component

## Element

`...attributes` are applied to `HTMLDialogElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Modal

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  Dialog,
  Select,
  Stack,
  TextInput,
} from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';
import type { DialogSignature } from 'carbon-components-ember/components/dialog';

// React's stories close the dialog from `onRequestClose`; so do these, and
// `{{on "close"}}` keeps `open` in step when Escape closes it, which React's
// don't.
type StoryArgs = DialogSignature['Args'];

function dialogState(args: StoryArgs, open = args.open) {
  const state = trackedObject({ open: !!open });

  return {
    state,
    toggle: () => {
      state.open = !state.open;
    },
    close: (event?: Event) => {
      state.open = false;

      if (event) {
        args.onRequestClose?.(event);
      }
    },
    // Escape closes a dialog by itself.
    sync: () => {
      state.open = false;
    },
  };
}

const PARAGRAPH =
  'Elit hic at labore culpa itaque fugiat. Consequuntur iure autem autem officiis dolores facilis nulla earum! Neque quia nemo sequi assumenda ratione officia Voluptate beatae eligendi placeat nemo laborum, ratione.';

const Fields: TOC<object> = <template>
  <TextInput @labelText="Name" placeholder="Enter your name" />
  <Select @labelText="Region" @defaultValue="us-south" as |SelectItem|>
    <SelectItem @value="us-south" @text="US South" />
    <SelectItem @value="us-east" @text="US East" />
  </Select>
</template>;

const args: StoryArgs = {
  onRequestClose: (...values: unknown[]) =>
    console.log('onRequestClose', ...values),
  modal: true,
  open: true,
};

const { state, toggle, close, sync } = dialogState(args);

<template>
  <Button {{on "click" toggle}}>Toggle open</Button>
  <Dialog
    @open={{state.open}}
    @modal={{true}}
    @onRequestClose={{close}}
    {{on "close" sync}}
    as |D|
  >
    <D.Header>
      <D.Subtitle>Configure dialog settings</D.Subtitle>
      <D.Title @id="title">Modal Dialog Example</D.Title>
      <D.Controls><D.CloseButton {{on "click" close}} /></D.Controls>
    </D.Header>
    <D.Body>
      <Stack>
        <p>{{PARAGRAPH}}</p>
        <p>{{PARAGRAPH}}</p>
        <Fields />
        <p>{{PARAGRAPH}}</p>
        <p>{{PARAGRAPH}}</p>
        <p>{{PARAGRAPH}}</p>
        <p>{{PARAGRAPH}}</p>
        <p>{{PARAGRAPH}}</p>
        <p>{{PARAGRAPH}}</p>
      </Stack>
    </D.Body>
    <D.Footer>
      <Button @kind="secondary" {{on "click" close}}>Cancel</Button>
      <Button @kind="primary" {{on "click" close}}>Save</Button>
    </D.Footer>
  </Dialog>
</template>
```

### Non Modal

```gts
// As in an example above: dialogState, Fields.

import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  Dialog,
  Select,
  TextInput,
} from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';
import type { DialogSignature } from 'carbon-components-ember/components/dialog';

// React's stories close the dialog from `onRequestClose`; so do these, and
// `{{on "close"}}` keeps `open` in step when Escape closes it, which React's
// don't.
type StoryArgs = DialogSignature['Args'];

const PARAGRAPH =
  'Elit hic at labore culpa itaque fugiat. Consequuntur iure autem autem officiis dolores facilis nulla earum! Neque quia nemo sequi assumenda ratione officia Voluptate beatae eligendi placeat nemo laborum, ratione.';

const args: StoryArgs = {
  onRequestClose: (...values: unknown[]) =>
    console.log('onRequestClose', ...values),
  modal: false,
  open: true,
};

const { state, toggle, close, sync } = dialogState(args);

<template>
  <Button {{on "click" toggle}}>Toggle open</Button>
  <Dialog
    @open={{state.open}}
    @modal={{false}}
    @onRequestClose={{close}}
    {{on "close" sync}}
    as |D|
  >
    <D.Header>
      <D.Subtitle>Non-modal dialog example Subtitle</D.Subtitle>
      <D.Title>Non-Modal Dialog</D.Title>
      <D.Controls><D.CloseButton {{on "click" close}} /></D.Controls>
    </D.Header>
    <D.Body>
      <p>{{PARAGRAPH}}</p>
      <Fields />
      <p>{{PARAGRAPH}}</p>
    </D.Body>
    <D.Footer>
      <Button @kind="secondary" {{on "click" close}}>Cancel</Button>
      <Button @kind="primary" {{on "click" close}}>Submit</Button>
    </D.Footer>
  </Dialog>
</template>
```

### With Scrolling Content

```gts
// As in an example above: dialogState, Fields.

import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  Dialog,
  Select,
  Stack,
  TextInput,
} from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';
import type { DialogSignature } from 'carbon-components-ember/components/dialog';

// React's stories close the dialog from `onRequestClose`; so do these, and
// `{{on "close"}}` keeps `open` in step when Escape closes it, which React's
// don't.
type StoryArgs = DialogSignature['Args'];

const PARAGRAPH =
  'Elit hic at labore culpa itaque fugiat. Consequuntur iure autem autem officiis dolores facilis nulla earum! Neque quia nemo sequi assumenda ratione officia Voluptate beatae eligendi placeat nemo laborum, ratione.';

const LOREM =
  'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus eu nibh odio. Nunc a consequat est, id porttitor sapien. Proin vitae leo vitae orci tincidunt auctor eget eget libero. Ut tincidunt ultricies fringilla. Aliquam erat volutpat. Aenean arcu odio, elementum vel vehicula vitae, porttitor ac lorem. Sed viverra elit ac risus tincidunt fermentum. Ut sollicitudin nibh id risus ornare ornare. Etiam gravida orci ut lectus dictum, quis ultricies felis mollis. Mauris nec commodo est, nec faucibus nibh. Nunc commodo ante quis pretium consectetur. Ut ac nisl vitae mi mattis vulputate a at elit. Nullam porttitor ex eget mi feugiat mattis. Nunc non sodales magna. Proin ornare tellus quis hendrerit egestas. Donec pharetra leo nec molestie sollicitudin.';

const args: StoryArgs = {
  onRequestClose: (...values: unknown[]) =>
    console.log('onRequestClose', ...values),
  modal: true,
  open: true,
};

const { state, toggle, close, sync } = dialogState(args);

<template>
  <Button {{on "click" toggle}}>Toggle open</Button>
  <Dialog
    @open={{state.open}}
    @modal={{true}}
    @onRequestClose={{close}}
    {{on "close" sync}}
    as |D|
  >
    <D.Header>
      <D.Subtitle>Configure dialog settings</D.Subtitle>
      <D.Title>Modal Dialog Example</D.Title>
      <D.Controls><D.CloseButton {{on "click" close}} /></D.Controls>
    </D.Header>
    <D.Body @hasScrollingContent={{true}}>
      <Stack>
        <p>{{LOREM}}</p>
        <Fields />
        <p>{{PARAGRAPH}}</p>
        <p>{{PARAGRAPH}}</p>
        <Fields />
        <p>{{PARAGRAPH}}</p>
      </Stack>
    </D.Body>
    <D.Footer>
      <Button @kind="secondary" {{on "click" close}}>Close</Button>
      <Button @kind="primary" {{on "click" close}}>Save</Button>
    </D.Footer>
  </Dialog>
</template>
```

### Passive Dialog

```gts
// As in an example above: dialogState.

import { trackedObject } from '@ember/reactive/collections';
import { Button, Dialog } from 'carbon-components-ember/components';

import type { DialogSignature } from 'carbon-components-ember/components/dialog';

// React's stories close the dialog from `onRequestClose`; so do these, and
// `{{on "close"}}` keeps `open` in step when Escape closes it, which React's
// don't.
type StoryArgs = DialogSignature['Args'];

const args: StoryArgs = {
  onRequestClose: (...values: unknown[]) =>
    console.log('onRequestClose', ...values),
  open: true,
};

const { state, toggle, close, sync } = dialogState(args);

<template>
  <Button {{on "click" toggle}}>Toggle open</Button>
  <Dialog
    @open={{state.open}}
    @modal={{true}}
    @onRequestClose={{close}}
    {{on "close" sync}}
    as |D|
  >
    <D.Header>
      <D.Title>Information Message</D.Title>
      <D.Controls><D.CloseButton {{on "click" close}} /></D.Controls>
    </D.Header>
    <D.Body><p>You have been successfully signed out</p></D.Body>
  </Dialog>
</template>
```

### Danger Dialog

```gts
// As in an example above: dialogState.

import { trackedObject } from '@ember/reactive/collections';
import { Button, Dialog } from 'carbon-components-ember/components';

import type { DialogSignature } from 'carbon-components-ember/components/dialog';

// React's stories close the dialog from `onRequestClose`; so do these, and
// `{{on "close"}}` keeps `open` in step when Escape closes it, which React's
// don't.
type StoryArgs = DialogSignature['Args'];

const args: StoryArgs = {
  onRequestClose: (...values: unknown[]) =>
    console.log('onRequestClose', ...values),
  modal: true,
};

const { state, toggle, close, sync } = dialogState(args, false);

<template>
  <Button {{on "click" toggle}}>Toggle open</Button>
  <Dialog
    @open={{state.open}}
    @modal={{true}}
    @onRequestClose={{close}}
    {{on "close" sync}}
    as |D|
  >
    <D.Header>
      <D.Subtitle>Account resources</D.Subtitle>
      <D.Title>Are you sure you want to delete this custom domain?</D.Title>
      <D.Controls><D.CloseButton {{on "click" close}} /></D.Controls>
    </D.Header>
    <D.Body />
    <D.Footer
      @danger={{true}}
      @primaryButtonText="Delete"
      @secondaryButtonText="Cancel"
      @onRequestClose={{close}}
      @onRequestSubmit={{close}}
    />
  </Dialog>
</template>
```
