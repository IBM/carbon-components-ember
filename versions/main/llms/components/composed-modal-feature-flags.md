# ComposedModal/Feature Flags

Carbon React's ComposedModal reads three flags. With `enable-dialog-element` it's a native `<dialog>`, and with `enable-focus-wrap-without-sentinels` focus stays in it without hidden elements around it; this one works both ways without them. With `enable-presence`, a closed modal isn't rendered: it renders as it opens, and goes once its exit animation ends. Carbon's styles play that animation with their own `enable-presence` Sass flag, which the compiled styles this Storybook loads leave off, or for a modal in a `ComposedModalPresence`, which does the same without the flag:

```hbs
<ComposedModalPresence @open={{this.open}}>
  <ComposedModal @onClose={{this.close}} as |ModalHeader ModalBody ModalFooter|>…</ComposedModal>
</ComposedModalPresence>
```

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/composed-modal.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/modal/usage) | [Accessibility](https://www.carbondesignsystem.com/components/modal/accessibility)

```js
import { ComposedModal } from 'carbon-components-ember/components';
```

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

### enable-dialog-element

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  ComposedModal,
  FeatureFlags,
  Select,
  TextInput,
} from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';

const onClose = (...values: unknown[]) => console.log('onClose', ...values);

const state = trackedObject({ open: true });

const launch = () => {
  state.open = true;
};

const close = (event: Event) => {
  state.open = false;
  onClose?.(event);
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
          />
          <ModalBody>
            <p class="composed-modal-feature-flags-story__paragraph">
              Custom domains direct requests for your apps in this Cloud Foundry
              organization to a URL that you own. A custom domain can be a
              shared domain, a shared subdomain, or a shared domain and host.
            </p>
            <TextInput
              @labelText="Domain name"
              placeholder="e.g. github.com"
              class="composed-modal-feature-flags-story__field"
              data-modal-primary-focus
            />
            <Select
              @labelText="Region"
              @defaultValue="us-south"
              as |SelectItem|
            >
              <SelectItem @value="us-south" @text="US South" />
              <SelectItem @value="us-east" @text="US East" />
            </Select>
          </ModalBody>
          <ModalFooter @primaryButtonText="Add" @secondaryButtonText="Cancel" />
        </ComposedModal>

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
  ComposedModal,
  FeatureFlags,
  Select,
  TextInput,
} from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';

const onClose = (...values: unknown[]) => console.log('onClose', ...values);

const state = trackedObject({ open: true });

const launch = () => {
  state.open = true;
};

const close = (event: Event) => {
  state.open = false;
  onClose?.(event);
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
          />
          <ModalBody>
            <p class="composed-modal-feature-flags-story__paragraph">
              Custom domains direct requests for your apps in this Cloud Foundry
              organization to a URL that you own. A custom domain can be a
              shared domain, a shared subdomain, or a shared domain and host.
            </p>
            <TextInput
              @labelText="Domain name"
              placeholder="e.g. github.com"
              class="composed-modal-feature-flags-story__field"
              data-modal-primary-focus
            />
            <Select
              @labelText="Region"
              @defaultValue="us-south"
              as |SelectItem|
            >
              <SelectItem @value="us-south" @text="US South" />
              <SelectItem @value="us-east" @text="US East" />
            </Select>
          </ModalBody>
          <ModalFooter @primaryButtonText="Add" @secondaryButtonText="Cancel" />
        </ComposedModal>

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
  ComposedModal,
  FeatureFlags,
  Select,
  TextInput,
} from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';

const onClose = (...values: unknown[]) => console.log('onClose', ...values);

const state = trackedObject({ open: true });

const launch = () => {
  state.open = true;
};

const close = (event: Event) => {
  state.open = false;
  onClose?.(event);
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
          />
          <ModalBody>
            <p class="composed-modal-feature-flags-story__paragraph">
              Custom domains direct requests for your apps in this Cloud Foundry
              organization to a URL that you own. A custom domain can be a
              shared domain, a shared subdomain, or a shared domain and host.
            </p>
            <TextInput
              @labelText="Domain name"
              placeholder="e.g. github.com"
              class="composed-modal-feature-flags-story__field"
              data-modal-primary-focus
            />
            <Select
              @labelText="Region"
              @defaultValue="us-south"
              as |SelectItem|
            >
              <SelectItem @value="us-south" @text="US South" />
              <SelectItem @value="us-east" @text="US East" />
            </Select>
          </ModalBody>
          <ModalFooter @primaryButtonText="Add" @secondaryButtonText="Cancel" />
        </ComposedModal>

      </FeatureFlags>
    </div>
  </div>
</template>
```
