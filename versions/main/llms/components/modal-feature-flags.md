# Modal/Feature Flags

Carbon React's Modal reads three flags. With `enable-dialog-element` it's a native `<dialog>`, and with `enable-focus-wrap-without-sentinels` focus stays in it without hidden elements around it; this one works both ways without them. With `enable-presence`, a closed modal isn't rendered: it renders as it opens, and goes once its exit animation ends. Carbon's styles play that animation with their own `enable-presence` Sass flag, which the compiled styles this Storybook loads leave off, or for a modal in a `ModalPresence`, which does the same without the flag:

```hbs
<ModalPresence @open={{this.open}}>
  <Modal @modalHeading="Add a custom domain" @onRequestClose={{this.close}}>…</Modal>
</ModalPresence>
```

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/modal.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/modal/usage) | [Accessibility](https://www.carbondesignsystem.com/components/modal/accessibility)

```js
import { Modal } from 'carbon-components-ember/components';
```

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

### enable-dialog-element

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  Dropdown,
  FeatureFlags,
  Modal,
  MultiSelect,
  Select,
  TextInput,
} from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';

const DROPDOWN_ITEMS = [
  { id: 'one', text: 'one' },
  { id: 'two', text: 'two' },
];

const MULTISELECT_ITEMS = [
  { id: 'downshift-1-item-0', text: 'Option 1' },
  { id: 'downshift-1-item-1', text: 'Option 2' },
];

const itemText = (item: { text: string }) => item.text;

const onRequestSubmit = (...values: unknown[]) =>
  console.log('onRequestSubmit', ...values);
const onRequestClose = (...values: unknown[]) =>
  console.log('onRequestClose', ...values);

const state = trackedObject({ open: false });

const launch = () => {
  state.open = true;
};

const close = (event: Event) => {
  state.open = false;
  onRequestClose?.(event);
};

<template>
  <div class="decorators-story__annotation">
    <div class="decorators-story__annotation-label cds--type-code-01">
      <Chemistry />
      <span>
        This story is rendered with
        <a
          href="./?path=/docs/getting-started-feature-flags--docs"
          target="_top"
        >enable-dialog-element</a>
        enabled
      </span>
    </div>
    <div class="decorators-story__annotation-content">
      <FeatureFlags @enableDialogElement={{true}}>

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
          <p class="modal-feature-flags-story__paragraph">
            Custom domains direct requests for your apps in this Cloud Foundry
            organization to a URL that you own. A custom domain can be a shared
            domain, a shared subdomain, or a shared domain and host.
          </p>
          <TextInput
            @labelText="Domain name"
            placeholder="e.g. github.com"
            class="modal-feature-flags-story__field"
            data-modal-primary-focus
          />
          <Select @labelText="Region" @defaultValue="us-south" as |SelectItem|>
            <SelectItem @value="us-south" @text="US South" />
            <SelectItem @value="us-east" @text="US East" />
          </Select>
          <Dropdown
            @titleText="Dropdown"
            @label="Dropdown"
            @items={{DROPDOWN_ITEMS}}
            @itemToString={{itemText}}
          />
          <MultiSelect
            @titleText="Multiselect"
            @label="Multiselect"
            @items={{MULTISELECT_ITEMS}}
            @itemToString={{itemText}}
          />
        </Modal>

      </FeatureFlags>
    </div>
  </div>
</template>
```

### enable-focus-wrap-without-sentinels

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  Dropdown,
  FeatureFlags,
  Modal,
  MultiSelect,
  Select,
  TextInput,
} from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';

const DROPDOWN_ITEMS = [
  { id: 'one', text: 'one' },
  { id: 'two', text: 'two' },
];

const MULTISELECT_ITEMS = [
  { id: 'downshift-1-item-0', text: 'Option 1' },
  { id: 'downshift-1-item-1', text: 'Option 2' },
];

const itemText = (item: { text: string }) => item.text;

const onRequestSubmit = (...values: unknown[]) =>
  console.log('onRequestSubmit', ...values);
const onRequestClose = (...values: unknown[]) =>
  console.log('onRequestClose', ...values);

const state = trackedObject({ open: false });

const launch = () => {
  state.open = true;
};

const close = (event: Event) => {
  state.open = false;
  onRequestClose?.(event);
};

<template>
  <div class="decorators-story__annotation">
    <div class="decorators-story__annotation-label cds--type-code-01">
      <Chemistry />
      <span>
        This story is rendered with
        <a
          href="./?path=/docs/getting-started-feature-flags--docs"
          target="_top"
        >enable-focus-wrap-without-sentinels</a>
        enabled
      </span>
    </div>
    <div class="decorators-story__annotation-content">
      <FeatureFlags @enableFocusWrapWithoutSentinels={{true}}>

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
          <p class="modal-feature-flags-story__paragraph">
            Custom domains direct requests for your apps in this Cloud Foundry
            organization to a URL that you own. A custom domain can be a shared
            domain, a shared subdomain, or a shared domain and host.
          </p>
          <TextInput
            @labelText="Domain name"
            placeholder="e.g. github.com"
            class="modal-feature-flags-story__field"
            data-modal-primary-focus
          />
          <Select @labelText="Region" @defaultValue="us-south" as |SelectItem|>
            <SelectItem @value="us-south" @text="US South" />
            <SelectItem @value="us-east" @text="US East" />
          </Select>
          <Dropdown
            @titleText="Dropdown"
            @label="Dropdown"
            @items={{DROPDOWN_ITEMS}}
            @itemToString={{itemText}}
          />
          <MultiSelect
            @titleText="Multiselect"
            @label="Multiselect"
            @items={{MULTISELECT_ITEMS}}
            @itemToString={{itemText}}
          />
        </Modal>

      </FeatureFlags>
    </div>
  </div>
</template>
```

### enable-presence

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  Dropdown,
  FeatureFlags,
  Modal,
  MultiSelect,
  Select,
  TextInput,
} from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';

const DROPDOWN_ITEMS = [
  { id: 'one', text: 'one' },
  { id: 'two', text: 'two' },
];

const MULTISELECT_ITEMS = [
  { id: 'downshift-1-item-0', text: 'Option 1' },
  { id: 'downshift-1-item-1', text: 'Option 2' },
];

const itemText = (item: { text: string }) => item.text;

const onRequestSubmit = (...values: unknown[]) =>
  console.log('onRequestSubmit', ...values);
const onRequestClose = (...values: unknown[]) =>
  console.log('onRequestClose', ...values);

const state = trackedObject({ open: false });

const launch = () => {
  state.open = true;
};

const close = (event: Event) => {
  state.open = false;
  onRequestClose?.(event);
};

<template>
  <div class="decorators-story__annotation">
    <div class="decorators-story__annotation-label cds--type-code-01">
      <Chemistry />
      <span>
        This story is rendered with
        <a
          href="./?path=/docs/getting-started-feature-flags--docs"
          target="_top"
        >enable-presence</a>
        enabled
      </span>
    </div>
    <div class="decorators-story__annotation-content">
      <FeatureFlags @enablePresence={{true}}>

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
          <p class="modal-feature-flags-story__paragraph">
            Custom domains direct requests for your apps in this Cloud Foundry
            organization to a URL that you own. A custom domain can be a shared
            domain, a shared subdomain, or a shared domain and host.
          </p>
          <TextInput
            @labelText="Domain name"
            placeholder="e.g. github.com"
            class="modal-feature-flags-story__field"
            data-modal-primary-focus
          />
          <Select @labelText="Region" @defaultValue="us-south" as |SelectItem|>
            <SelectItem @value="us-south" @text="US South" />
            <SelectItem @value="us-east" @text="US East" />
          </Select>
          <Dropdown
            @titleText="Dropdown"
            @label="Dropdown"
            @items={{DROPDOWN_ITEMS}}
            @itemToString={{itemText}}
          />
          <MultiSelect
            @titleText="Multiselect"
            @label="Multiselect"
            @items={{MULTISELECT_ITEMS}}
            @itemToString={{itemText}}
          />
        </Modal>

      </FeatureFlags>
    </div>
  </div>
</template>
```
