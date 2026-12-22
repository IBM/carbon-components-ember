import { trackedObject } from '@ember/reactive/collections';
import { expect, fn as spy, waitFor } from 'storybook/test';

import { withFeatureFlag } from '#storybook/decorators.gts';
import preview from '#storybook/preview.ts';
import Button from '../button.gts';
import ComposedModal from '../composed-modal.gts';
import ComposedModalPresence from '../composed-modal-presence.gts';
import Select from '../select.gts';
import TextInput from '../text-input.gts';

import '#storybook/styles/composed-modal/feature-flags.css';

import type { ComposedModalSignature } from '../composed-modal.gts';
import type { ModalFooterSignature } from './modal-footer.gts';
import type { ModalHeaderSignature } from './modal-header.gts';

type StoryArgs = ComposedModalSignature['Args'] &
  Pick<ModalHeaderSignature['Args'], 'label' | 'title' | 'iconDescription'> &
  Pick<
    ModalFooterSignature['Args'],
    'primaryButtonText' | 'secondaryButtonText'
  >;

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Components/ComposedModal/Feature Flags',
  component: ComposedModal,
  subcomponents: { ComposedModalPresence },
  decorators: [withFeatureFlag],
  parameters: {
    docs: {
      // An open modal covers the page and makes the rest of it inert, so
      // each story gets its own iframe.
      story: { inline: false, iframeHeight: '640px' },
      description: {
        component:
          "Carbon React's ComposedModal reads three flags. With `enable-dialog-element` it's a native `<dialog>`, and with `enable-focus-wrap-without-sentinels` focus stays in it without hidden elements around it; this one works both ways without them. With `enable-presence`, a closed modal isn't rendered: it renders as it opens, and goes once its exit animation ends. Carbon's styles play that animation with their own `enable-presence` Sass flag, which the compiled styles this Storybook loads leave off, or for a modal in a `ComposedModalPresence`, which does the same without the flag:\n\n```hbs\n<ComposedModalPresence @open={{this.open}}>\n  <ComposedModal @onClose={{this.close}} as |ModalHeader ModalBody ModalFooter|>…</ComposedModal>\n</ComposedModalPresence>\n```\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/composed-modal.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/modal/usage) | [Accessibility](https://www.carbondesignsystem.com/components/modal/accessibility)",
      },
    },
    controls: {
      exclude: ['containerClassName', 'open', 'selectorPrimaryFocus'],
    },
  },
  argTypes: {
    size: { control: 'radio', options: ['xs', 'sm', 'md', 'lg'] },
  },
  args: {
    danger: false,
    isFullWidth: false,
    preventCloseOnClickOutside: false,
    label: 'Account resources',
    title: 'Add a custom domain',
    primaryButtonText: 'Add',
    secondaryButtonText: 'Cancel',
    onClose: spy(),
  },
  render: (args: StoryArgs) => {
    const state = trackedObject({ open: true });

    const launch = () => {
      state.open = true;
    };

    const close = (event: Event) => {
      state.open = false;
      args.onClose?.(event);
    };

    return <template>
      <Button {{on "click" launch}}>Launch composed modal</Button>
      <ComposedModal
        @open={{state.open}}
        @onClose={{close}}
        @danger={{args.danger}}
        @isFullWidth={{args.isFullWidth}}
        @size={{args.size}}
        @preventCloseOnClickOutside={{args.preventCloseOnClickOutside}}
        as |ModalHeader ModalBody ModalFooter|
      >
        <ModalHeader
          @label={{args.label}}
          @title={{args.title}}
          @iconDescription={{args.iconDescription}}
        />
        <ModalBody>
          <p class="composed-modal-feature-flags-story__paragraph">
            Custom domains direct requests for your apps in this Cloud Foundry
            organization to a URL that you own. A custom domain can be a shared
            domain, a shared subdomain, or a shared domain and host.
          </p>
          <TextInput
            @labelText="Domain name"
            placeholder="e.g. github.com"
            class="composed-modal-feature-flags-story__field"
            data-modal-primary-focus
          />
          <Select @labelText="Region" @defaultValue="us-south" as |SelectItem|>
            <SelectItem @value="us-south" @text="US South" />
            <SelectItem @value="us-east" @text="US East" />
          </Select>
        </ModalBody>
        <ModalFooter
          @primaryButtonText={{args.primaryButtonText}}
          @secondaryButtonText={{args.secondaryButtonText}}
        />
      </ComposedModal>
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
  'takes the modal out once it closes, and back as it opens',
  async ({ canvas, userEvent }) => {
    const dialog = await canvas.findByRole('dialog', {
      name: 'Account resources',
    });

    await userEvent.click(canvas.getByRole('button', { name: 'Cancel' }));
    await waitFor(() => expect(dialog).not.toBeInTheDocument());
    await userEvent.click(
      canvas.getByRole('button', { name: 'Launch composed modal' }),
    );
    await expect(
      await canvas.findByRole('dialog', { name: 'Account resources' }),
    ).toHaveAttribute('open');
  },
);
