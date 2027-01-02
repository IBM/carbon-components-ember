# ComposedModal

A modal put together from parts: `ComposedModal` yields a `ModalHeader`, a `ModalBody` and a `ModalFooter` (`as |ModalHeader ModalBody ModalFooter|`), each already connected to it. Like `Modal`, it's a native `<dialog>` opened with `showModal()`, so the rest of the page is inert while it's open, and focus goes back to where it was when it closes.

`@open` opens it. Unlike `Modal`, it closes itself: the close button, Escape, the footer's secondary button and, for a passive modal (one with no `ModalFooter`), a click outside call `@onClose` and close it, unless `@onClose` returns `false`. It opens again when `@open` does. A component of yours in it that uses Escape, as this addon's tooltips and menus do, should prevent the keydown as well as stop it: the browser asks the dialog to close for an Escape nothing prevented.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/composed-modal.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/modal/usage) | [Accessibility](https://www.carbondesignsystem.com/components/modal/accessibility)

```js
import { ComposedModal } from 'carbon-components-ember/components';
```

## Opening/closing modal

Set `@open` to open the modal, and clear it in `@onClose`, so that you can set it again. The modal closes itself on the close button, <kbd>Escape</kbd> and the footer's secondary button, and on a click outside it when it has no footer, unless `@onClose` returns `false`. One of `@secondaryButtons` with an `onClick` only calls that. The primary button only calls the footer's `@onRequestSubmit`: clear `@open` yourself once its work is done.

[With State Manager](#with-state-manager) shows it with a button that opens the modal.

Render it wherever suits your component, next to the button that opens it, for example. An open modal is in the browser's top layer, so it needs no portal, and no ancestor's `overflow` or `z-index` affects it.

## Modal sizes

There are four responsive [sizes](https://www.carbondesignsystem.com/components/modal/usage/#modal-sizes), each a share of the window's width: `xs`, `sm`, `md` (the default) and `lg`. Set one with `@size`.

### Alignment

A paragraph directly in `ModalBody` leaves the last 20% of its line empty in most sizes, which keeps long text readable. Fields should take the full width: set `@hasForm={{true}}` on a `ModalBody` that has them, and put `cds--modal-content__regular-content` on text deeper in your markup to line it up with those paragraphs.

### Overflow content

Content taller than the modal scrolls, and fades out at the bottom to show there is more. `ModalBody` measures its content, so this needs no argument; `@hasScrollingContent={{true}}` turns it on whatever the content's height.

## Modal button variants

| Buttons | `ModalFooter` |
| --- | --- |
| None, a [passive modal](https://www.carbondesignsystem.com/components/modal/usage#passive-modal) | Leave it out |
| One | `@primaryButtonText` |
| Two | `@primaryButtonText` and `@secondaryButtonText` |
| Three | `@primaryButtonText`, and `@secondaryButtons` with two buttons |
| A dangerous primary action | `@danger={{true}}` on `ComposedModal`, with any of the above |
| Your own | Its block |

Buttons in the footer's block are yours to handle, closing the modal included:

```gts
<ModalFooter>
  <Button @kind="secondary" {{on "click" this.hide}}>Cancel</Button>
  <Button {{on "click" this.save}}>Save</Button>
</ModalFooter>
```

## Using modal title as message

When the message is one short sentence, make it `ModalHeader`'s `@title` and leave out `ModalBody`, rather than repeat it there.

## Focus management

While the modal is open, the rest of the page is inert: <kbd>Tab</kbd> can't reach it, and screen readers skip it. Menus and toasts of this addon render into the open modal, so they stay usable.

When it opens, focus goes to the first of these that it has:

1. in a `@danger` modal, the secondary button, so that <kbd>Enter</kbd> doesn't run the dangerous action by accident; in any other, the element that `@selectorPrimaryFocus` or `data-modal-primary-focus` marks
2. the footer's primary button
3. the close button

When it closes, focus goes back to the element that had it before. If that element is gone by then, such as a button in a popover that closed as the modal opened, give `@launcherButtonRef` the element to focus instead: the popover's trigger, for example.

### Specifying a query selector to the target element

Put `data-modal-primary-focus` on the element to focus, such as the first field of a form. Where you can't, give `@selectorPrimaryFocus` a CSS selector that matches it, such as `#domain`.

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@containerClassName` | `string` |  | Specify an optional class to be applied to the modal node. |
| `@danger` | `boolean` |  | Specify whether the primary button should be replaced with danger button. Note that this prop is not applied if you render primary/danger button by yourself |
| `@isFullWidth` | `boolean` |  | Specify whether the Modal content should have any inner padding. |
| `@launcherButtonRef` | `HTMLElement` |  | The element to return focus to once it closes, as `Modal`'s. |
| `@onClose` | `(event: Event) => boolean \| void` |  | Specify an optional handler for closing modal. Returning `false` here prevents closing modal. |
| `@open` | `boolean` |  | Specify whether the Modal is currently open |
| `@preventCloseOnClickOutside` | `boolean` |  | Prevent closing on click outside of modal. A passive modal, one with no `ModalFooter`, closes on one unless this is set; any other closes only when it's `false`. |
| `@selectorPrimaryFocus` | `string` | `'[data-modal-primary-focus]'` | Specify a CSS selector that matches the DOM element that should be focused when the Modal opens |
| `@size` | `"sm" \| "md" \| "lg" \| "xs"` |  | Specify the size variant. |

## Blocks

- default block: The modal's header, body and footer.
  - yields `ModalHeader` (component)
  - yields `ModalBody` (component)
  - yields `ModalFooter` (component)
- `<:decorator>`: **Experimental:** an AI label, or any other decorator, shown in the modal's corner. Yields an `AILabel` already set up for it.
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
  ComposedModal,
  Select,
  TextInput,
} from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';
import type { ComposedModalSignature } from 'carbon-components-ember/components/composed-modal';
import type { ModalFooterSignature } from 'carbon-components-ember/components/composed-modal/modal-footer';
import type { ModalHeaderSignature } from 'carbon-components-ember/components/composed-modal/modal-header';

type StoryArgs = ComposedModalSignature['Args'] &
  Pick<ModalHeaderSignature['Args'], 'label' | 'title' | 'iconDescription'> &
  Pick<
    ModalFooterSignature['Args'],
    | 'primaryButtonText'
    | 'secondaryButtonText'
    | 'primaryButtonDisabled'
    | 'loadingStatus'
    | 'loadingDescription'
    | 'loadingIconDescription'
  >;

function modalState(args: StoryArgs, open = true) {
  const state = trackedObject({ open });

  return {
    state,
    launch: () => {
      state.open = true;
    },
    close: (event: Event) => {
      state.open = false;
      args.onClose?.(event);
    },
  };
}

const INTRO =
  'Custom domains direct requests for your apps in this Cloud Foundry organization to a URL that you own. A custom domain can be a shared domain, a shared subdomain, or a shared domain and host.';

const DomainForm: TOC<{ Args: { spaced?: boolean } }> = <template>
  <TextInput
    @labelText="Domain name"
    placeholder="e.g. github.com"
    class="composed-modal-story__field"
    data-modal-primary-focus
  />
  <div class={{if @spaced "composed-modal-story__field"}}>
    <Select @labelText="Region" @defaultValue="us-south" as |SelectItem|>
      <SelectItem @value="us-south" @text="US South" />
      <SelectItem @value="us-east" @text="US East" />
    </Select>
  </div>
</template>;

const args: StoryArgs = {
  danger: false,
  isFullWidth: false,
  preventCloseOnClickOutside: false,
  label: 'Account resources',
  title: 'Add a custom domain',
  iconDescription: 'Close the modal',
  primaryButtonText: 'Add',
  secondaryButtonText: 'Cancel',
  primaryButtonDisabled: false,
  loadingStatus: 'inactive',
  loadingDescription: 'Deleting...',
  loadingIconDescription: 'Loading',
  onClose: (...values: unknown[]) => console.log('onClose', ...values),
};

const { state, launch, close } = modalState(args);

<template>
  <Button {{on "click" launch}}>Launch composed modal</Button>
  <ComposedModal
    @open={{state.open}}
    @onClose={{close}}
    @danger={{false}}
    @isFullWidth={{false}}
    @preventCloseOnClickOutside={{false}}
    as |ModalHeader ModalBody ModalFooter|
  >
    <ModalHeader
      @label="Account resources"
      @title="Add a custom domain"
      @iconDescription="Close the modal"
    />
    <ModalBody>
      <p class="composed-modal-story__paragraph">{{INTRO}}</p>
      <DomainForm />
    </ModalBody>
    <ModalFooter
      @primaryButtonText="Add"
      @secondaryButtonText="Cancel"
      @primaryButtonDisabled={{false}}
      @loadingStatus="inactive"
      @loadingDescription="Deleting..."
      @loadingIconDescription="Loading"
    />
  </ComposedModal>
</template>
```

### Full Width

```gts
// As in an example above: StoryArgs.

import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  ComposedModal,
  StructuredListBody,
  StructuredListCell,
  StructuredListHead,
  StructuredListWrapper,
} from 'carbon-components-ember/components';

import type { ComposedModalSignature } from 'carbon-components-ember/components/composed-modal';
import type { ModalFooterSignature } from 'carbon-components-ember/components/composed-modal/modal-footer';
import type { ModalHeaderSignature } from 'carbon-components-ember/components/composed-modal/modal-header';

function modalState(args: StoryArgs, open = true) {
  const state = trackedObject({ open });

  return {
    state,
    launch: () => {
      state.open = true;
    },
    close: (event: Event) => {
      state.open = false;
      args.onClose?.(event);
    },
  };
}

const ROW =
  'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Nunc dui magna, finibus id tortor sed, aliquet bibendum augue. Aenean posuere sem vel euismod dignissim. Nulla ut cursus dolor. Pellentesque vulputate nisl a porttitor interdum.';

const args: StoryArgs = {
  danger: false,
  isFullWidth: true,
  preventCloseOnClickOutside: false,
  label: 'An example of a modal with no padding',
  title: 'Full Width Modal',
  iconDescription: 'Close the modal',
  primaryButtonText: 'Add',
  secondaryButtonText: 'Cancel',
  primaryButtonDisabled: false,
  loadingStatus: 'inactive',
  loadingDescription: 'Deleting...',
  loadingIconDescription: 'Loading',
  onClose: (...values: unknown[]) => console.log('onClose', ...values),
};

const { state, launch, close } = modalState(args);

<template>
  <Button {{on "click" launch}}>Launch composed modal</Button>
  <ComposedModal
    @open={{state.open}}
    @onClose={{close}}
    @isFullWidth={{true}}
    @danger={{false}}
    as |ModalHeader ModalBody ModalFooter|
  >
    <ModalHeader
      @label="An example of a modal with no padding"
      @title="Full Width Modal"
      @iconDescription="Close the modal"
    />
    <ModalBody>
      <StructuredListWrapper as |StructuredListRow|>
        <StructuredListHead>
          <StructuredListRow @head={{true}}>
            <StructuredListCell @head={{true}} @noWrap={{true}}>Column A</StructuredListCell>
            <StructuredListCell @head={{true}} @noWrap={{true}}>Column B</StructuredListCell>
            <StructuredListCell @head={{true}} @noWrap={{true}}>Column C</StructuredListCell>
          </StructuredListRow>
        </StructuredListHead>
        <StructuredListBody>
          <StructuredListRow>
            <StructuredListCell @noWrap={{true}}>Row 1</StructuredListCell>
            <StructuredListCell>Row 1</StructuredListCell>
            <StructuredListCell>{{ROW}}</StructuredListCell>
          </StructuredListRow>
          <StructuredListRow>
            <StructuredListCell @noWrap={{true}}>Row 2</StructuredListCell>
            <StructuredListCell>Row 2</StructuredListCell>
            <StructuredListCell>{{ROW}}</StructuredListCell>
          </StructuredListRow>
          <StructuredListRow>
            <StructuredListCell @noWrap={{true}}>Row 3</StructuredListCell>
            <StructuredListCell>Row 3</StructuredListCell>
            <StructuredListCell>{{ROW}}</StructuredListCell>
          </StructuredListRow>
        </StructuredListBody>
      </StructuredListWrapper>
    </ModalBody>
    <ModalFooter
      @primaryButtonText="Add"
      @secondaryButtonText="Cancel"
      @primaryButtonDisabled={{false}}
      @loadingStatus="inactive"
    />
  </ComposedModal>
</template>
```

### Passive Modal

```gts
// As in an example above: StoryArgs.

import { trackedObject } from '@ember/reactive/collections';
import { Button, ComposedModal } from 'carbon-components-ember/components';

import type { ComposedModalSignature } from 'carbon-components-ember/components/composed-modal';
import type { ModalFooterSignature } from 'carbon-components-ember/components/composed-modal/modal-footer';
import type { ModalHeaderSignature } from 'carbon-components-ember/components/composed-modal/modal-header';

function modalState(args: StoryArgs, open = true) {
  const state = trackedObject({ open });

  return {
    state,
    launch: () => {
      state.open = true;
    },
    close: (event: Event) => {
      state.open = false;
      args.onClose?.(event);
    },
  };
}

const args: StoryArgs = {
  danger: false,
  isFullWidth: false,
  preventCloseOnClickOutside: false,
  label: undefined,
  title: 'You have been successfully signed out',
  iconDescription: 'Close the modal',
  primaryButtonText: 'Add',
  secondaryButtonText: 'Cancel',
  primaryButtonDisabled: false,
  loadingStatus: 'inactive',
  loadingDescription: 'Deleting...',
  loadingIconDescription: 'Loading',
  onClose: (...values: unknown[]) => console.log('onClose', ...values),
};

const { state, launch, close } = modalState(args);

<template>
  <Button {{on "click" launch}}>Launch composed modal</Button>
  <ComposedModal
    @open={{state.open}}
    @onClose={{close}}
    @preventCloseOnClickOutside={{false}}
    as |ModalHeader ModalBody|
  >
    <ModalHeader
      @title="You have been successfully signed out"
      @iconDescription="Close the modal"
    />
    <ModalBody />
  </ComposedModal>
</template>
```

### With State Manager

The modal starts closed, and the button opens it. Closing it returns focus to the button, as Carbon React does with `launcherButtonRef`.

```gts
// As in an example above: StoryArgs, DomainForm.

import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  ComposedModal,
  Select,
  TextInput,
} from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';
import type { ComposedModalSignature } from 'carbon-components-ember/components/composed-modal';
import type { ModalFooterSignature } from 'carbon-components-ember/components/composed-modal/modal-footer';
import type { ModalHeaderSignature } from 'carbon-components-ember/components/composed-modal/modal-header';

function modalState(args: StoryArgs, open = true) {
  const state = trackedObject({ open });

  return {
    state,
    launch: () => {
      state.open = true;
    },
    close: (event: Event) => {
      state.open = false;
      args.onClose?.(event);
    },
  };
}

const INTRO =
  'Custom domains direct requests for your apps in this Cloud Foundry organization to a URL that you own. A custom domain can be a shared domain, a shared subdomain, or a shared domain and host.';

const args: StoryArgs = {
  danger: false,
  isFullWidth: false,
  preventCloseOnClickOutside: false,
  label: 'Account resources',
  title: 'Add a custom domain',
  iconDescription: 'Close the modal',
  primaryButtonText: 'Add',
  secondaryButtonText: 'Cancel',
  primaryButtonDisabled: false,
  loadingStatus: 'inactive',
  loadingDescription: 'Deleting...',
  loadingIconDescription: 'Loading',
  onClose: (...values: unknown[]) => console.log('onClose', ...values),
};

const { state, launch, close } = modalState(args, false);

<template>
  <Button {{on "click" launch}}>Launch composed modal</Button>
  <ComposedModal
    @open={{state.open}}
    @onClose={{close}}
    @danger={{false}}
    @isFullWidth={{false}}
    as |ModalHeader ModalBody ModalFooter|
  >
    <ModalHeader
      @label="Account resources"
      @title="Add a custom domain"
      @iconDescription="Close the modal"
    />
    <ModalBody>
      <p class="composed-modal-story__paragraph">{{INTRO}}</p>
      <DomainForm />
    </ModalBody>
    <ModalFooter
      @primaryButtonText="Add"
      @secondaryButtonText="Cancel"
      @primaryButtonDisabled={{false}}
      @loadingStatus="inactive"
    />
  </ComposedModal>
</template>
```

### With Scrolling Content

```gts
// As in an example above: StoryArgs, DomainForm.

import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  ComposedModal,
  Dropdown,
  MultiSelect,
  Select,
  TextInput,
} from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';
import type { ComposedModalSignature } from 'carbon-components-ember/components/composed-modal';
import type { ModalFooterSignature } from 'carbon-components-ember/components/composed-modal/modal-footer';
import type { ModalHeaderSignature } from 'carbon-components-ember/components/composed-modal/modal-header';

function modalState(args: StoryArgs, open = true) {
  const state = trackedObject({ open });

  return {
    state,
    launch: () => {
      state.open = true;
    },
    close: (event: Event) => {
      state.open = false;
      args.onClose?.(event);
    },
  };
}

const ITEMS = [
  { id: 'one', text: 'one' },
  { id: 'two', text: 'two' },
];

const OPTIONS = [
  { id: 'option-1', text: 'Option 1' },
  { id: 'option-2', text: 'Option 2' },
];

const itemText = (item: { text: string }) => item.text;

const INTRO =
  'Custom domains direct requests for your apps in this Cloud Foundry organization to a URL that you own. A custom domain can be a shared domain, a shared subdomain, or a shared domain and host.';

const LOREM =
  'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus eu nibh odio. Nunc a consequat est, id porttitor sapien. Proin vitae leo vitae orci tincidunt auctor eget eget libero. Ut tincidunt ultricies fringilla. Aliquam erat volutpat. Aenean arcu odio, elementum vel vehicula vitae, porttitor ac lorem. Sed viverra elit ac risus tincidunt fermentum. Ut sollicitudin nibh id risus ornare ornare. Etiam gravida orci ut lectus dictum, quis ultricies felis mollis. Mauris nec commodo est, nec faucibus nibh. Nunc commodo ante quis pretium consectetur. Ut ac nisl vitae mi mattis vulputate a at elit. Nullam porttitor ex eget mi feugiat mattis. Nunc non sodales magna. Proin ornare tellus quis hendrerit egestas. Donec pharetra leo nec molestie sollicitudin.';

const args: StoryArgs = {
  danger: false,
  isFullWidth: false,
  preventCloseOnClickOutside: false,
  label: 'Account resources',
  title: 'Add a custom domain',
  iconDescription: 'Close the modal',
  primaryButtonText: 'Add',
  secondaryButtonText: 'Cancel',
  primaryButtonDisabled: false,
  loadingStatus: 'inactive',
  loadingDescription: 'Deleting...',
  loadingIconDescription: 'Loading',
  onClose: (...values: unknown[]) => console.log('onClose', ...values),
};

const { state, launch, close } = modalState(args);

<template>
  <Button {{on "click" launch}}>Launch composed modal</Button>
  <ComposedModal
    @open={{state.open}}
    @onClose={{close}}
    @danger={{false}}
    @isFullWidth={{false}}
    as |ModalHeader ModalBody ModalFooter|
  >
    <ModalHeader
      @label="Account resources"
      @title="Add a custom domain"
      @iconDescription="Close the modal"
    />
    <ModalBody @hasScrollingContent={{true}}>
      <p class="composed-modal-story__paragraph">{{INTRO}}</p>
      <p class="composed-modal-story__paragraph">{{LOREM}}</p>
      <DomainForm @spaced={{true}} />
      <div class="composed-modal-story__field">
        <Dropdown
          @titleText="Dropdown"
          @label="Dropdown"
          @items={{ITEMS}}
          @itemToString={{itemText}}
        />
      </div>
      <MultiSelect
        @titleText="Multiselect"
        @label="Multiselect"
        @items={{OPTIONS}}
        @itemToString={{itemText}}
      />
    </ModalBody>
    <ModalFooter
      @primaryButtonText="Add"
      @secondaryButtonText="Cancel"
      @primaryButtonDisabled={{false}}
      @loadingStatus="inactive"
    />
  </ComposedModal>
</template>
```

### With Inline Loading

```gts
// As in an example above: StoryArgs, DomainForm.

import { trackedObject } from '@ember/reactive/collections';
import { modifier } from 'ember-modifier';
import {
  Button,
  ComposedModal,
  Select,
  TextInput,
} from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';
import type { ComposedModalSignature } from 'carbon-components-ember/components/composed-modal';
import type { ModalFooterSignature } from 'carbon-components-ember/components/composed-modal/modal-footer';
import type { ModalHeaderSignature } from 'carbon-components-ember/components/composed-modal/modal-header';

function modalState(args: StoryArgs, open = true) {
  const state = trackedObject({ open });

  return {
    state,
    launch: () => {
      state.open = true;
    },
    close: (event: Event) => {
      state.open = false;
      args.onClose?.(event);
    },
  };
}

const INTRO =
  'Custom domains direct requests for your apps in this Cloud Foundry organization to a URL that you own. A custom domain can be a shared domain, a shared subdomain, or a shared domain and host.';

const SUBMIT_DURATION_MS = 2000;

const args: StoryArgs = {
  danger: false,
  isFullWidth: false,
  preventCloseOnClickOutside: false,
  label: 'Account resources',
  title: 'Add a custom domain',
  iconDescription: 'Close the modal',
  primaryButtonText: 'Add',
  secondaryButtonText: 'Cancel',
  primaryButtonDisabled: false,
  loadingStatus: 'inactive',
  loadingDescription: 'Deleting...',
  loadingIconDescription: 'Loading',
  onClose: (...values: unknown[]) => console.log('onClose', ...values),
};

const { state, launch, close } = modalState(args);
const loading = trackedObject<{
  status: 'inactive' | 'active' | 'finished';
  description: string;
}>({ status: 'inactive', description: 'Submitting...' });
let timer: ReturnType<typeof setTimeout> | undefined;

const submit = () => {
  loading.status = 'active';
  timer = setTimeout(() => {
    loading.description = 'Submitted!';
    loading.status = 'finished';
  }, SUBMIT_DURATION_MS);
};

const reset = () => {
  loading.status = 'inactive';
  loading.description = 'Submitting...';
};

const cleanup = modifier(() => () => clearTimeout(timer));

<template>
  <div {{cleanup}}>
    <Button {{on "click" launch}}>Launch composed modal</Button>
    <ComposedModal
      @open={{state.open}}
      @onClose={{close}}
      @danger={{false}}
      @isFullWidth={{false}}
      as |ModalHeader ModalBody ModalFooter|
    >
      <ModalHeader
        @label="Account resources"
        @title="Add a custom domain"
        @iconDescription="Close the modal"
      />
      <ModalBody>
        <p class="composed-modal-story__paragraph">{{INTRO}}</p>
        <DomainForm />
      </ModalBody>
      <ModalFooter
        @primaryButtonText="Add"
        @secondaryButtonText="Cancel"
        @primaryButtonDisabled={{false}}
        @loadingStatus={{loading.status}}
        @loadingDescription={{loading.description}}
        @loadingIconDescription="Loading"
        @onRequestSubmit={{submit}}
        @onLoadingSuccess={{reset}}
      />
    </ComposedModal>
  </div>
</template>
```

### With AI Label

```gts
// As in an example above: StoryArgs, LOREM, DomainForm.

import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  ComposedModal,
  Select,
  TextInput,
} from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

import type { TOC } from '@ember/component/template-only';
import type { ComposedModalSignature } from 'carbon-components-ember/components/composed-modal';
import type { ModalFooterSignature } from 'carbon-components-ember/components/composed-modal/modal-footer';
import type { ModalHeaderSignature } from 'carbon-components-ember/components/composed-modal/modal-header';

function modalState(args: StoryArgs, open = true) {
  const state = trackedObject({ open });

  return {
    state,
    launch: () => {
      state.open = true;
    },
    close: (event: Event) => {
      state.open = false;
      args.onClose?.(event);
    },
  };
}

const INTRO =
  'Custom domains direct requests for your apps in this Cloud Foundry organization to a URL that you own. A custom domain can be a shared domain, a shared subdomain, or a shared domain and host.';

const args: StoryArgs = {
  danger: false,
  isFullWidth: false,
  preventCloseOnClickOutside: false,
  label: 'Account resources',
  title: 'Add a custom domain',
  iconDescription: 'Close the modal',
  primaryButtonText: 'Save',
  secondaryButtonText: 'Cancel',
  primaryButtonDisabled: false,
  loadingStatus: 'inactive',
  loadingDescription: 'Deleting...',
  loadingIconDescription: 'Loading',
  onClose: (...values: unknown[]) => console.log('onClose', ...values),
};

const { state, launch, close } = modalState(args);

<template>
  <Button {{on "click" launch}}>Launch composed modal</Button>
  <ComposedModal
    @open={{state.open}}
    @onClose={{close}}
    @danger={{false}}
    @isFullWidth={{false}}
  >
    <:default as |ModalHeader ModalBody ModalFooter|>
      <ModalHeader
        @label="Account resources"
        @title="Add a custom domain"
        @iconDescription="Close the modal"
      />
      <ModalBody>
        <p class="composed-modal-story__paragraph">{{INTRO}}</p>
        <p class="composed-modal-story__paragraph">{{LOREM}}</p>
        <DomainForm />
      </ModalBody>
      <ModalFooter
        @primaryButtonText="Save"
        @secondaryButtonText="Cancel"
        @primaryButtonDisabled={{false}}
        @loadingStatus="inactive"
      />
    </:default>
    <:decorator as |AILabel|>
      <AILabel @align="bottom-start" as |label|>
        <ExplainedLabel @label={{label}} />
      </AILabel>
    </:decorator>
  </ComposedModal>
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
