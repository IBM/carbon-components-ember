import { trackedObject } from '@ember/reactive/collections';
import { expect, fn as spy, waitFor } from 'storybook/test';

import { withFeatureFlag } from '#storybook/decorators.gts';
import preview from '#storybook/preview.ts';
import Button from '../button.gts';
import Dropdown from '../dropdown.gts';
import Modal from '../modal.gts';
import ModalPresence from '../modal-presence.gts';
import MultiSelect from '../multi-select.gts';
import Select from '../select.gts';
import TextInput from '../text-input.gts';

import '#storybook/styles/modal/feature-flags.css';

import type { ModalSignature } from '../modal.gts';

type StoryArgs = ModalSignature['Args'];

const DROPDOWN_ITEMS = [
  { id: 'one', text: 'one' },
  { id: 'two', text: 'two' },
];
const MULTISELECT_ITEMS = [
  { id: 'downshift-1-item-0', text: 'Option 1' },
  { id: 'downshift-1-item-1', text: 'Option 2' },
];
const itemText = (item: { text: string }) => item.text;

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Components/Modal/Feature Flags',
  component: Modal,
  subcomponents: { ModalPresence },
  decorators: [withFeatureFlag],
  parameters: {
    docs: {
      // An open modal covers the page and makes the rest of it inert, so
      // each story gets its own iframe.
      story: { inline: false, iframeHeight: '640px' },
      description: {
        component:
          "Carbon React's Modal reads three flags. With `enable-dialog-element` it's a native `<dialog>`, and with `enable-focus-wrap-without-sentinels` focus stays in it without hidden elements around it; this one works both ways without them. With `enable-presence`, a closed modal isn't rendered: it renders as it opens, and goes once its exit animation ends. Carbon's styles play that animation with their own `enable-presence` Sass flag, which the compiled styles this Storybook loads leave off, or for a modal in a `ModalPresence`, which does the same without the flag:\n\n```hbs\n<ModalPresence @open={{this.open}}>\n  <Modal @modalHeading=\"Add a custom domain\" @onRequestClose={{this.close}}>…</Modal>\n</ModalPresence>\n```\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/modal.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/modal/usage) | [Accessibility](https://www.carbondesignsystem.com/components/modal/accessibility)",
      },
    },
    controls: {
      exclude: [
        'id',
        'open',
        'secondaryButtons',
        'secondaryButtonText',
        'selectorPrimaryFocus',
      ],
    },
  },
  args: {
    modalHeading: 'Add a custom domain',
    modalLabel: 'Account resources',
    primaryButtonText: 'Add',
    secondaryButtonText: 'Cancel',
    onRequestClose: spy(),
    onRequestSubmit: spy(),
  },
  render: (args: StoryArgs) => {
    const state = trackedObject({ open: false });

    const launch = () => {
      state.open = true;
    };

    const close = (event: Event) => {
      state.open = false;
      args.onRequestClose?.(event);
    };

    return <template>
      <Button {{on "click" launch}}>Launch modal</Button>
      <Modal
        @open={{state.open}}
        @onRequestClose={{close}}
        @onRequestSubmit={{args.onRequestSubmit}}
        @modalHeading={{args.modalHeading}}
        @modalLabel={{args.modalLabel}}
        @primaryButtonText={{args.primaryButtonText}}
        @secondaryButtonText={{args.secondaryButtonText}}
        @danger={{args.danger}}
        @size={{args.size}}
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
    </template>;
  },
});

export const EnableDialogElement = meta.story({
  name: 'enable-dialog-element',
  parameters: { featureFlag: 'enable-dialog-element' },
});

export const EnableFocusWrapWithoutSentinels = meta.story({
  name: 'enable-focus-wrap-without-sentinels',
  parameters: { featureFlag: 'enable-focus-wrap-without-sentinels' },
});

export const EnablePresence = meta.story({
  name: 'enable-presence',
  parameters: { featureFlag: 'enable-presence' },
});

EnablePresence.test(
  'renders the modal only while it is open',
  async ({ canvas, canvasElement, userEvent }) => {
    await expect(canvasElement.querySelector('dialog')).toBeNull();
    await userEvent.click(canvas.getByRole('button', { name: 'Launch modal' }));

    const dialog = await canvas.findByRole('dialog', {
      name: 'Account resources',
    });

    await userEvent.click(canvas.getByRole('button', { name: 'Cancel' }));
    await waitFor(() => expect(dialog).not.toBeInTheDocument());
  },
);
