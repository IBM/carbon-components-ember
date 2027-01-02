# Modal

Modals focus the user's attention exclusively on one task or piece of information. `Modal` is a native `<dialog>` opened with `showModal()`: it shows above the rest of the page, which is inert while it's open, and returns focus to where it was when it closes. It needs no element in the application template. Menus, portals and the `ToastNotificationList` render into the topmost open modal, so they can be used over it; anything else rendered outside it stays under it and can't be used while it's open.

`@open` shows it. Closing is up to you: the close button, Escape, the secondary button and, for a passive modal, a click outside call `@onRequestClose`, and the primary button calls `@onRequestSubmit`. A component of yours in it that uses Escape, as this addon's tooltips and menus do, should prevent the keydown as well as stop it: the browser asks the dialog to close for an Escape nothing prevented.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/modal.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/modal/usage) | [Accessibility](https://www.carbondesignsystem.com/components/modal/accessibility)

```js
import { Modal } from 'carbon-components-ember/components';
```

## Opening/closing modal

Your component keeps whether the modal is open. The modal never closes by itself: it calls `@onRequestClose` or `@onRequestSubmit`, and you clear `@open` there.

The close button, <kbd>Escape</kbd> and the button with `@secondaryButtonText` (unless it has `@onSecondarySubmit`) call `@onRequestClose`. So does a click outside a passive modal, but not one outside a modal with action buttons, so that a stray click doesn't lose what the user filled in. Carbon's guidelines say the same of [passive](https://www.carbondesignsystem.com/components/modal/usage/#dismissing-a-passive-modal) and [transactional](https://www.carbondesignsystem.com/components/modal/usage/#dismissing-a-transactional-modal) modals. `@preventCloseOnClickOutside` changes it: `true` keeps a passive modal open, and `false` lets one with action buttons close, which Carbon advises against.

[With State Manager](#with-state-manager) shows it with a button that opens the modal.

Render it wherever suits your component, next to the button that opens it, for example. An open modal is in the browser's top layer, so it needs no portal, and no ancestor's `overflow` or `z-index` affects it.

## Modal sizes

There are four responsive [sizes](https://www.carbondesignsystem.com/components/modal/usage/#modal-sizes), each a share of the window's width: `xs`, `sm`, `md` (the default) and `lg`. Set one with `@size`.

### Alignment

A paragraph directly in the modal leaves the last 20% of its line empty in most sizes, which keeps long text readable, while fields and other content take the full width. Put `cds--modal-content__regular-content` on text deeper in your markup to line it up with those paragraphs.

### Overflow content

Content taller than the modal scrolls, and fades out at the bottom to show there is more. The modal measures its content, so this needs no argument; `@hasScrollingContent={{true}}` turns it on whatever the content's height.

## Modal button variants

| Buttons | Arguments |
| --- | --- |
| None, a [passive modal](https://www.carbondesignsystem.com/components/modal/usage#passive-modal) | `@passiveModal={{true}}` |
| One | `@primaryButtonText` |
| Two | `@primaryButtonText` and `@secondaryButtonText` |
| Three | `@primaryButtonText`, and `@secondaryButtons` with two buttons |
| A dangerous primary action | `@danger={{true}}` with any of the above |

`ComposedModal` takes buttons of your own in its footer.

## Showing progress

When the action takes time, set `@loadingStatus` to `active` and `@loadingDescription` to what's happening, such as "Deleting...". They replace the primary button's text, and it's disabled meanwhile, as is the one with `@secondaryButtonText`. The close button isn't, nor are the buttons of `@secondaryButtons`, so `@onRequestClose` and their own `onClick` decide whether the user can leave.

Once it's done, set the status to `finished`, and close the modal in `@onLoadingSuccess`, which follows 1.5 seconds later. If it fails, set it back to `inactive` so the user can try again, and say what went wrong in the body. [With Inline Loading](#with-inline-loading) shows the status.

## Using modal title as message

When the message is one short sentence, make it the `@modalHeading` and leave out the block, rather than repeat it in the body.

## Focus management

While the modal is open, the rest of the page is inert: <kbd>Tab</kbd> can't reach it, and screen readers skip it. Menus and toasts of this addon render into the open modal, so they stay usable.

When it opens, focus goes to the first of these that it has:

1. the element that `@selectorPrimaryFocus` or `data-modal-primary-focus` marks
2. in a `@danger` modal, the secondary button, so that <kbd>Enter</kbd> doesn't run the dangerous action by accident
3. the primary button, or a passive modal's close button

When it closes, focus goes back to the element that had it before. If that element is gone by then, such as a button in a popover that closed as the modal opened, give `@launcherButtonRef` the element to focus instead: the popover's trigger, for example.

A button in a list goes too when its action refreshes the list with new objects, as `{{#each}}` then renders every row again. Give the `{{#each}}` a `key`, such as `key="id"`, and the row and its focused button stay.

When its content changes while it's open, from a form to the result for example, the focused element may go with the old content. Move focus to the new content then, such as its heading with `tabindex="-1"`.

### Specifying a query selector to the target element

Put `data-modal-primary-focus` on the element to focus, such as the first field of a form. Where you can't, give `@selectorPrimaryFocus` a CSS selector that matches it, such as `#domain`.

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@alert` | `boolean` |  | Specify whether the Modal is displaying an alert, error or warning Should go hand in hand with the danger prop. |
| `@closeButtonLabel` | `string` | `'Close'` | Specify label for the close button of the modal |
| `@danger` | `boolean` |  | Specify whether the Modal is for dangerous actions |
| `@dangerDescription` | `string` |  | Specify the message read by screen readers for the danger primary button. Defaults to an empty string; provide localized text to opt in. |
| `@hasScrollingContent` | `boolean` |  | Specify whether the modal contains scrolling content |
| `@id` | `string` |  | Specify the DOM element ID of the top-level node. |
| `@isFullWidth` | `boolean` |  | Specify whether or not the Modal content should have any inner padding. |
| `@launcherButtonRef` | `HTMLElement` |  | The element to return focus to once the modal closes. It needs one only when the element that had focus as it opened is gone by then, as a button in a popover that closes is. |
| `@loadingDescription` | `string` |  | What the primary button says while `@loadingStatus` isn't `inactive`. |
| `@loadingIconDescription` | `string` |  | Labels the loading icon. Defaults to "loading", or to the status when it's finished or an error. |
| `@loadingStatus` | `"inactive" \| "active" \| "finished" \| "error"` | `'inactive'` | Any status but `inactive`, the default, shows an InlineLoading in the primary button, and disables it and `@secondaryButtonText`'s, though not those of `@secondaryButtons`. |
| `@modalAriaLabel` | `string` |  | Specify a label to be read by screen readers on the modal root node |
| `@modalHeading` | `string` |  | Specify the content of the modal header title. |
| `@modalLabel` | `string` |  | Specify the content of the modal header label. |
| `@onLoadingSuccess` | `() => void` |  | Called 1.5 seconds after `@loadingStatus` becomes `finished`, to close the modal, for example. |
| `@onRequestClose` | `(event: Event) => void` |  | Specify a handler for closing modal. The handler should take care of closing modal, e.g. changing `@open`. |
| `@onRequestSubmit` | `(event: Event) => void` |  | Specify a handler for "submitting" modal. The handler should take care of closing modal, e.g. changing `@open`, if necessary. |
| `@onSecondarySubmit` | `(event: MouseEvent) => void` |  | Specify a handler for the secondary button. Useful if separate handler from `onRequestClose` is desirable |
| `@open` | `boolean` |  | Specify whether the Modal is currently open |
| `@passiveModal` | `boolean` |  | Specify whether the modal should be button-less |
| `@preventCloseOnClickOutside` | `boolean` |  | Prevent closing on click outside of modal. A passive modal closes on one unless this is set; any other closes only when it's `false`. |
| `@primaryButtonDisabled` | `boolean` |  | Specify whether the Button should be disabled, or not |
| `@primaryButtonText` | `string` |  | Specify the text for the primary button |
| `@secondaryButtonText` | `string` |  | Specify the text for the secondary button |
| `@secondaryButtons` | `ModalSecondaryButton[]` |  | Specify an array of config objects for secondary buttons, at most two |
| `@selectorPrimaryFocus` | `string` | `'[data-modal-primary-focus]'` | Specify a CSS selector that matches the DOM element that should be focused when the Modal opens |
| `@shouldSubmitOnEnter` | `boolean` |  | Specify if Enter key should be used as "submit" action. It isn't while the primary button is disabled or loading. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs"` |  | Specify the size variant. |

## Blocks

- default block: The modal's content.
- `<:decorator>`: **Experimental:** an AI label, or any other decorator, shown in the header. Yields an `AILabel` already set up for it.
  - yields `AILabel` (component)

## Element

`...attributes` are applied to `HTMLDialogElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  CheckboxGroup,
  ComboBox,
  Dropdown,
  Modal,
  MultiSelect,
  Select,
  TextInput,
} from 'carbon-components-ember/components';

import type { ModalSignature } from 'carbon-components-ember/components/modal';

type StoryArgs = ModalSignature['Args'];

function modalState(args: StoryArgs, open = true) {
  const state = trackedObject({ open });

  return {
    state,
    launch: () => {
      state.open = true;
    },
    close: (event: Event) => {
      state.open = false;
      args.onRequestClose?.(event);
    },
  };
}

const TLS_ITEMS = [
  { id: 'option-0', text: '1.0' },
  { id: 'option-1', text: '1.1' },
  { id: 'option-2', text: '1.2' },
];

const itemText = (item: { text: string }) => item.text;

const PERMISSIONS = ['Viewer', 'Editor', 'Manager'];

const DOMAINS = [
  { id: 'domain-0', text: 'Cloud Foundry' },
  { id: 'domain-1', text: 'Kubernetes Ingress' },
  { id: 'domain-2', text: 'VPC Load Balancer' },
];

const args: StoryArgs = {
  onRequestClose: (...values: unknown[]) =>
    console.log('onRequestClose', ...values),
  onRequestSubmit: (...values: unknown[]) =>
    console.log('onRequestSubmit', ...values),
  modalHeading: 'Add a custom domain',
  primaryButtonText: 'Add',
  secondaryButtonText: 'Cancel',
};
const onRequestSubmit = (...values: unknown[]) =>
  console.log('onRequestSubmit', ...values);

const { state, launch, close } = modalState(args);

<template>
  <Button {{on "click" launch}}>Launch modal</Button>
  <Modal
    @open={{state.open}}
    @onRequestClose={{close}}
    @onRequestSubmit={{onRequestSubmit}}
    @modalHeading="Add a custom domain"
    @primaryButtonText="Add"
    @secondaryButtonText="Cancel"
    aria-label="Modal content"
  >
    <p class="modal-story__intro">
      Custom domains direct requests for your apps in this Cloud Foundry
      organization to a URL that you own. A custom domain can be a shared
      domain, a shared subdomain, or a shared domain and host.
    </p>
    <TextInput
      @labelText="Domain name"
      placeholder="For example, GitHub.com"
      class="modal-story__field"
      data-modal-primary-focus
    />
    <div class="modal-story__field">
      <Select @defaultValue="us-south" @labelText="Region" as |SelectItem|>
        <SelectItem @value="us-south" @text="US South" />
        <SelectItem @value="us-east" @text="US East" />
      </Select>
    </div>
    <div class="modal-story__field">
      <ComboBox
        @allowCustomValue={{true}}
        @autoAlign={{true}}
        @items={{PERMISSIONS}}
        @titleText="Permissions (Example of Floating UI)"
      />
    </div>
    <div class="modal-story__field">
      <Dropdown
        @autoAlign={{true}}
        @titleText="TLS (Example of Floating UI)"
        @label="Option 1"
        @items={{TLS_ITEMS}}
        @itemToString={{itemText}}
      />
    </div>
    <div class="modal-story__field">
      <MultiSelect
        @label="Choose options"
        @titleText="Mapping domain"
        @autoAlign={{true}}
        @items={{DOMAINS}}
        @itemToString={{itemText}}
      />
    </div>
    <CheckboxGroup @legendText="Terms of Agreement" as |Checkbox|>
      <Checkbox
        @labelText="I confirm domain ownership and accept IBM service terms and applicable charges."
      />
    </CheckboxGroup>
  </Modal>
</template>
```

### Full Width

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  Modal,
  StructuredListBody,
  StructuredListCell,
  StructuredListHead,
  StructuredListWrapper,
} from 'carbon-components-ember/components';

import type { ModalSignature } from 'carbon-components-ember/components/modal';

type StoryArgs = ModalSignature['Args'];

function modalState(args: StoryArgs, open = true) {
  const state = trackedObject({ open });

  return {
    state,
    launch: () => {
      state.open = true;
    },
    close: (event: Event) => {
      state.open = false;
      args.onRequestClose?.(event);
    },
  };
}

const args: StoryArgs = {
  onRequestClose: (...values: unknown[]) =>
    console.log('onRequestClose', ...values),
  onRequestSubmit: (...values: unknown[]) =>
    console.log('onRequestSubmit', ...values),
  modalHeading: 'Full width modal',
  modalLabel: 'An example of a modal with no padding',
  primaryButtonText: 'Add',
  secondaryButtonText: 'Cancel',
  isFullWidth: true,
};
const onRequestSubmit = (...values: unknown[]) =>
  console.log('onRequestSubmit', ...values);

const { state, launch, close } = modalState(args);

<template>
  <Button {{on "click" launch}}>Launch modal</Button>
  <Modal
    @open={{state.open}}
    @onRequestClose={{close}}
    @onRequestSubmit={{onRequestSubmit}}
    @modalHeading="Full width modal"
    @modalLabel="An example of a modal with no padding"
    @primaryButtonText="Add"
    @secondaryButtonText="Cancel"
    @isFullWidth={{true}}
  >
    <StructuredListWrapper class="modal-story__list" as |StructuredListRow|>
      <StructuredListHead>
        <StructuredListRow @head={{true}}>
          <StructuredListCell @head={{true}} @noWrap={{true}}>Default size</StructuredListCell>
          <StructuredListCell
            @head={{true}}
            @noWrap={{true}}
          >Features</StructuredListCell>
          <StructuredListCell
            @head={{true}}
            @noWrap={{true}}
          >Pricing</StructuredListCell>
        </StructuredListRow>
      </StructuredListHead>
      <StructuredListBody>
        <StructuredListRow>
          <StructuredListCell @noWrap={{true}}>Lite</StructuredListCell>
          <StructuredListCell>2 vCPUs | 4GB RAM</StructuredListCell>
          <StructuredListCell>$0.12 USD / hourly</StructuredListCell>
        </StructuredListRow>
        <StructuredListRow>
          <StructuredListCell @noWrap={{true}}>Graduated tier</StructuredListCell>
          <StructuredListCell>2 vCPUs | 8GB RAM</StructuredListCell>
          <StructuredListCell>$0.13 USD / hourly</StructuredListCell>
        </StructuredListRow>
        <StructuredListRow>
          <StructuredListCell @noWrap={{true}}>Premium</StructuredListCell>
          <StructuredListCell>4 vCPUs | 10GB RAM</StructuredListCell>
          <StructuredListCell>$0.20 USD / hourly</StructuredListCell>
        </StructuredListRow>
      </StructuredListBody>
    </StructuredListWrapper>
  </Modal>
</template>
```

### Danger Modal

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Button, Modal } from 'carbon-components-ember/components';

import type { ModalSignature } from 'carbon-components-ember/components/modal';

type StoryArgs = ModalSignature['Args'];

function modalState(args: StoryArgs, open = true) {
  const state = trackedObject({ open });

  return {
    state,
    launch: () => {
      state.open = true;
    },
    close: (event: Event) => {
      state.open = false;
      args.onRequestClose?.(event);
    },
  };
}

const args: StoryArgs = {
  onRequestClose: (...values: unknown[]) =>
    console.log('onRequestClose', ...values),
  onRequestSubmit: (...values: unknown[]) =>
    console.log('onRequestSubmit', ...values),
  danger: true,
  modalHeading: 'Are you sure you want to delete this custom domain?',
  modalLabel: 'Account resources',
  primaryButtonText: 'Delete',
  secondaryButtonText: 'Cancel',
};
const onRequestSubmit = (...values: unknown[]) =>
  console.log('onRequestSubmit', ...values);

const { state, launch, close } = modalState(args);

<template>
  <Button {{on "click" launch}}>Launch modal</Button>
  <Modal
    @open={{state.open}}
    @onRequestClose={{close}}
    @onRequestSubmit={{onRequestSubmit}}
    @danger={{true}}
    @modalHeading="Are you sure you want to delete this custom domain?"
    @modalLabel="Account resources"
    @primaryButtonText="Delete"
    @secondaryButtonText="Cancel"
  >
    <p>
      Check for dependencies on the domain before deletion. For instance, if the
      domain is used as a primary domain for users or if it's associated with
      critical applications or services, those connections will need to be
      removed or reconfigured first.
    </p>
  </Modal>
</template>
```

### With Scrolling Content

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  ComboBox,
  Modal,
  MultiSelect,
  Select,
  TextInput,
} from 'carbon-components-ember/components';

import type { ModalSignature } from 'carbon-components-ember/components/modal';

type StoryArgs = ModalSignature['Args'];

function modalState(args: StoryArgs, open = true) {
  const state = trackedObject({ open });

  return {
    state,
    launch: () => {
      state.open = true;
    },
    close: (event: Event) => {
      state.open = false;
      args.onRequestClose?.(event);
    },
  };
}

const itemText = (item: { text: string }) => item.text;

const PERMISSIONS = ['Viewer', 'Editor', 'Manager'];

const DOMAINS = [
  { id: 'domain-0', text: 'Cloud Foundry' },
  { id: 'domain-1', text: 'Kubernetes Ingress' },
  { id: 'domain-2', text: 'VPC Load Balancer' },
];

const args: StoryArgs = {
  onRequestClose: (...values: unknown[]) =>
    console.log('onRequestClose', ...values),
  onRequestSubmit: (...values: unknown[]) =>
    console.log('onRequestSubmit', ...values),
  hasScrollingContent: true,
  modalHeading: 'Add a custom domain',
  modalLabel: 'Account resources',
  primaryButtonText: 'Add',
  secondaryButtonText: 'Cancel',
};
const onRequestSubmit = (...values: unknown[]) =>
  console.log('onRequestSubmit', ...values);

const { state, launch, close } = modalState(args);

<template>
  <Button {{on "click" launch}}>Launch modal</Button>
  <Modal
    @open={{state.open}}
    @onRequestClose={{close}}
    @onRequestSubmit={{onRequestSubmit}}
    @hasScrollingContent={{true}}
    @modalHeading="Add a custom domain"
    @modalLabel="Account resources"
    @primaryButtonText="Add"
    @secondaryButtonText="Cancel"
  >
    <p class="modal-story__paragraph">
      Custom domains direct requests for your apps in this Cloud Foundry
      organization to a URL that you own. A custom domain can be a shared
      domain, a shared subdomain, or a shared domain and host.
    </p>
    <p class="modal-story__intro">
      Domain mappings provide the URL route to your Code Engine application or
      function within a project. With Code Engine, these mappings are
      automatically created, by default, whenever you deploy an application or
      create a function. However, you can map your own custom domain to a Code
      Engine application or function. This option routes requests from your
      custom URL to your application or function. You can use the Code Engine
      CLI.
    </p>
    <TextInput
      @labelText="Domain name"
      placeholder="For example, GitHub.com"
      class="modal-story__field"
      data-modal-primary-focus
    />
    <div class="modal-story__field">
      <Select @defaultValue="us-south" @labelText="Region" as |SelectItem|>
        <SelectItem @value="us-south" @text="US South" />
        <SelectItem @value="us-east" @text="US East" />
      </Select>
    </div>
    <div class="modal-story__field">
      <ComboBox
        @allowCustomValue={{true}}
        @autoAlign={{true}}
        @items={{PERMISSIONS}}
        @titleText="Permissions (Example of Floating UI)"
      />
    </div>
    <MultiSelect
      @label="Choose options"
      @titleText="Mapping domain"
      @autoAlign={{true}}
      @items={{DOMAINS}}
      @itemToString={{itemText}}
    />
  </Modal>
</template>
```

### With State Manager

The modal starts closed, and the button opens it. Closing it returns focus to the button, as Carbon React does with `launcherButtonRef`.

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  Modal,
  Select,
  TextInput,
} from 'carbon-components-ember/components';

import type { ModalSignature } from 'carbon-components-ember/components/modal';

type StoryArgs = ModalSignature['Args'];

function modalState(args: StoryArgs, open = true) {
  const state = trackedObject({ open });

  return {
    state,
    launch: () => {
      state.open = true;
    },
    close: (event: Event) => {
      state.open = false;
      args.onRequestClose?.(event);
    },
  };
}

const args: StoryArgs = {
  onRequestClose: (...values: unknown[]) =>
    console.log('onRequestClose', ...values),
  onRequestSubmit: (...values: unknown[]) =>
    console.log('onRequestSubmit', ...values),
  modalHeading: 'Add a custom domain',
  modalLabel: 'Account resources',
  primaryButtonText: 'Add',
  secondaryButtonText: 'Cancel',
};
const onRequestSubmit = (...values: unknown[]) =>
  console.log('onRequestSubmit', ...values);

const { state, launch, close } = modalState(args, false);

<template>
  <Button {{on "click" launch}}>Launch modal</Button>
  <Modal
    @open={{state.open}}
    @onRequestClose={{close}}
    @onRequestSubmit={{onRequestSubmit}}
    @modalHeading="Add a custom domain"
    @modalLabel="Account resources"
    @primaryButtonText="Add"
    @secondaryButtonText="Cancel"
  >
    <p class="modal-story__paragraph">
      Custom domains direct requests for your apps in this Cloud Foundry
      organization to a URL that you own. A custom domain can be a shared
      domain, a shared subdomain, or a shared domain and host.
    </p>
    <TextInput
      @labelText="Domain name"
      placeholder="e.g. github.com"
      class="modal-story__paragraph"
      data-modal-primary-focus
    />
    <Select @defaultValue="us-south" @labelText="Region" as |SelectItem|>
      <SelectItem @value="us-south" @text="US South" />
      <SelectItem @value="us-east" @text="US East" />
    </Select>
  </Modal>
</template>
```

### Passive Modal

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Button, Modal } from 'carbon-components-ember/components';

import type { ModalSignature } from 'carbon-components-ember/components/modal';

type StoryArgs = ModalSignature['Args'];

function modalState(args: StoryArgs, open = true) {
  const state = trackedObject({ open });

  return {
    state,
    launch: () => {
      state.open = true;
    },
    close: (event: Event) => {
      state.open = false;
      args.onRequestClose?.(event);
    },
  };
}

const args: StoryArgs = {
  onRequestClose: (...values: unknown[]) =>
    console.log('onRequestClose', ...values),
  onRequestSubmit: (...values: unknown[]) =>
    console.log('onRequestSubmit', ...values),
  passiveModal: true,
  modalHeading: 'You are now signed out.',
};

const { state, launch, close } = modalState(args);

<template>
  <Button {{on "click" launch}}>Launch modal</Button>
  <Modal
    @open={{state.open}}
    @onRequestClose={{close}}
    @passiveModal={{true}}
    @modalHeading="You are now signed out."
  />
</template>
```

### With Inline Loading

```gts
import { trackedObject } from '@ember/reactive/collections';
import { modifier } from 'ember-modifier';
import { Button, Modal } from 'carbon-components-ember/components';

import type { ModalSignature } from 'carbon-components-ember/components/modal';

type StoryArgs = ModalSignature['Args'];

function modalState(args: StoryArgs, open = true) {
  const state = trackedObject({ open });

  return {
    state,
    launch: () => {
      state.open = true;
    },
    close: (event: Event) => {
      state.open = false;
      args.onRequestClose?.(event);
    },
  };
}

const DELETE_DURATION_MS = 2000;

const args: StoryArgs = {
  onRequestClose: (...values: unknown[]) =>
    console.log('onRequestClose', ...values),
  onRequestSubmit: (...values: unknown[]) =>
    console.log('onRequestSubmit', ...values),
  danger: true,
  modalHeading: 'Are you sure you want to delete this custom domain?',
  modalLabel: 'Account resources',
  primaryButtonText: 'Delete',
  secondaryButtonText: 'Cancel',
};
const onRequestSubmit = (...values: unknown[]) =>
  console.log('onRequestSubmit', ...values);

const { state, launch, close } = modalState(args);
const loading = trackedObject<{
  status: 'inactive' | 'active' | 'finished';
  description: string;
}>({ status: 'inactive', description: 'Deleting...' });
let timer: ReturnType<typeof setTimeout> | undefined;

const submit = (event: Event) => {
  onRequestSubmit?.(event);
  loading.status = 'active';
  timer = setTimeout(() => {
    loading.description = 'Deleted!';
    loading.status = 'finished';
  }, DELETE_DURATION_MS);
};

const reset = () => {
  loading.status = 'inactive';
  loading.description = 'Deleting...';
};

const cleanup = modifier(() => () => clearTimeout(timer));

<template>
  <div {{cleanup}}>
    <Button {{on "click" launch}}>Launch modal</Button>
    <Modal
      @open={{state.open}}
      @onRequestClose={{close}}
      @onRequestSubmit={{submit}}
      @onLoadingSuccess={{reset}}
      @loadingStatus={{loading.status}}
      @loadingDescription={{loading.description}}
      @danger={{true}}
      @modalHeading="Are you sure you want to delete this custom domain?"
      @modalLabel="Account resources"
      @primaryButtonText="Delete"
      @secondaryButtonText="Cancel"
    />
  </div>
</template>
```

### With AI Label

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  Modal,
  Select,
  TextArea,
  TextInput,
} from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

import type { ModalSignature } from 'carbon-components-ember/components/modal';

type StoryArgs = ModalSignature['Args'];

function modalState(args: StoryArgs, open = true) {
  const state = trackedObject({ open });

  return {
    state,
    launch: () => {
      state.open = true;
    },
    close: (event: Event) => {
      state.open = false;
      args.onRequestClose?.(event);
    },
  };
}

const args: StoryArgs = {
  onRequestClose: (...values: unknown[]) =>
    console.log('onRequestClose', ...values),
  onRequestSubmit: (...values: unknown[]) =>
    console.log('onRequestSubmit', ...values),
  modalHeading: 'Add a custom domain',
  modalLabel: 'Account resources',
  primaryButtonText: 'Add',
  secondaryButtonText: 'Cancel',
};
const onRequestSubmit = (...values: unknown[]) =>
  console.log('onRequestSubmit', ...values);

const { state, launch, close } = modalState(args);

<template>
  <Button {{on "click" launch}}>Launch modal</Button>
  <Modal
    @open={{state.open}}
    @onRequestClose={{close}}
    @onRequestSubmit={{onRequestSubmit}}
    @modalHeading="Add a custom domain"
    @modalLabel="Account resources"
    @primaryButtonText="Add"
    @secondaryButtonText="Cancel"
  >
    <:default>
      <p class="modal-story__intro">
        Custom domains direct requests for your apps in this Cloud Foundry
        organization to a URL that you own. A custom domain can be a shared
        domain, a shared subdomain, or a shared domain and host.
      </p>
      <TextInput
        @labelText="Domain name"
        placeholder="For example, GitHub.com"
        class="modal-story__field"
        data-modal-primary-focus
      />
      <div class="modal-story__field">
        <Select @defaultValue="us-south" @labelText="Region" as |SelectItem|>
          <SelectItem @value="us-south" @text="US South" />
          <SelectItem @value="us-east" @text="US East" />
        </Select>
      </div>
      <TextArea @labelText="Comments" />
    </:default>
    <:decorator as |AILabel|>
      <AILabel @align="bottom-start" as |label|>
        <ExplainedLabel @label={{label}} />
      </AILabel>
    </:decorator>
  </Modal>
</template>

// app/fixtures/ai-label.gts
import { Button } from 'carbon-components-ember/components';
import FolderOpen from 'carbon-components-ember/components/icons/folder-open';
import Folders from 'carbon-components-ember/components/icons/folders';
import View from 'carbon-components-ember/components/icons/view';

import type { TOC } from '@ember/component/template-only';
import type { AILabelSignature } from 'carbon-components-ember/components/ai-label';

export const AIExplanation: TOC<object> = <template>
  <div class="ai-label-explanation">
    <p class="secondary">AI Explained</p>
    <p class="heading">84%</p>
    <p class="secondary bold">Confidence score</p>
    <p class="secondary">
      Lorem ipsum dolor sit amet, di os consectetur adipiscing elit, sed do
      eiusmod tempor incididunt ut fsil labore et dolore magna aliqua.
    </p>
    <hr />
    <p class="secondary">Model type</p>
    <p class="bold">Foundation model</p>
  </div>
</template>;

export const ExplainedLabel: TOC<{
  Args: { label: AILabelSignature['Blocks']['default'][0] };
  Blocks: { default: [] };
}> = <template>
  <@label.Content>
    <AIExplanation />
    {{yield}}
    <@label.Actions>
      <Button @kind="ghost" @hasIconOnly={{true}} @iconDescription="View">
        <View />
      </Button>
      <Button
        @kind="ghost"
        @hasIconOnly={{true}}
        @iconDescription="Open Folder"
      >
        <FolderOpen />
      </Button>
      <Button @kind="ghost" @hasIconOnly={{true}} @iconDescription="Folders">
        <Folders />
      </Button>
      <Button>View details</Button>
    </@label.Actions>
  </@label.Content>
</template>;
```
