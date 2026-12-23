import { trackedObject } from '@ember/reactive/collections';
import { expect, fn, waitFor } from 'storybook/test';

import preview from '#storybook/preview.ts';
import Button from './button.gts';
import Dialog from './dialog.gts';
import Select from './select.gts';
import Stack from './stack.gts';
import TextInput from './text-input.gts';

import type { DialogSignature } from './dialog.gts';
import type { TOC } from '@ember/component/template-only';

// Carbon React parity gaps (Preview/preview__Dialog): none. React's stories
// close the dialog from `onRequestClose`; so do these, and `{{on "close"}}`
// keeps `open` in step when Escape closes it, which React's don't.

type StoryArgs = DialogSignature['Args'];

// Each story opens its dialog, as Carbon React's do, and has a button to
// toggle it.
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

const LOREM =
  'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus eu nibh odio. Nunc a consequat est, id porttitor sapien. Proin vitae leo vitae orci tincidunt auctor eget eget libero. Ut tincidunt ultricies fringilla. Aliquam erat volutpat. Aenean arcu odio, elementum vel vehicula vitae, porttitor ac lorem. Sed viverra elit ac risus tincidunt fermentum. Ut sollicitudin nibh id risus ornare ornare. Etiam gravida orci ut lectus dictum, quis ultricies felis mollis. Mauris nec commodo est, nec faucibus nibh. Nunc commodo ante quis pretium consectetur. Ut ac nisl vitae mi mattis vulputate a at elit. Nullam porttitor ex eget mi feugiat mattis. Nunc non sodales magna. Proin ornare tellus quis hendrerit egestas. Donec pharetra leo nec molestie sollicitudin.';

// The name and region fields Carbon React's stories put in the body.
const Fields: TOC<object> = <template>
  <TextInput @labelText="Name" placeholder="Enter your name" />
  <Select @labelText="Region" @defaultValue="us-south" as |SelectItem|>
    <SelectItem @value="us-south" @text="US South" />
    <SelectItem @value="us-east" @text="US East" />
  </Select>
</template>;

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Preview/preview__Dialog',
  component: Dialog,
  parameters: {
    docs: {
      // An open modal dialog covers the page and makes the rest of it inert,
      // so each story gets its own iframe.
      story: { inline: false, iframeHeight: '640px' },
      description: {
        component:
          "The `Dialog` is a primitive that wraps the native `<dialog>` and yields a composable API of related parts that match the spec for modals and non-modal dialogs: `Dialog` yields `Header`, `Controls`, `CloseButton`, `Title`, `Subtitle`, `Body` and `Footer` (`as |D|`, then `<D.Title>`), each already connected to it. This is Carbon React's `preview__Dialog`.\n\n`@open` shows it, with `showModal()` when it's `@modal`, else with `show()`; `@modal` can't change while it's open. It doesn't close itself: a click on a modal dialog's backdrop calls `@onRequestClose`, and Escape closes a modal one as the browser does, which `{{on \"cancel\"}}` and `{{on \"close\"}}` on it report, unless a component in it, such as an open menu, used the Escape. Keep `@open` in step with them, and return focus with `@focusAfterCloseRef`.\n\nThe `Title` names the dialog unless it has an `aria-label` or `aria-labelledby`, and a scrolling `Body` is a region named after the `Subtitle` or the `Title`. The `Footer` makes a secondary and a primary button from its arguments, or holds the buttons you put in it. Chrome's built-in focus wrap includes the browser bar in the tab order, as it does for `alert()`.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/dialog.gts)",
      },
    },
    controls: {
      exclude: ['focusAfterCloseRef', 'modal', 'onRequestClose', 'open'],
    },
  },
  args: {
    onRequestClose: fn(),
  },
});

export const Modal = meta.story({
  args: { modal: true, open: true },
  render: (args: StoryArgs) => {
    const { state, toggle, close, sync } = dialogState(args);

    return <template>
      <Button {{on "click" toggle}}>Toggle open</Button>
      <Dialog
        @open={{state.open}}
        @modal={{args.modal}}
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
    </template>;
  },
});

Modal.test(
  'opens as a modal dialog named after its title, and toggles',
  async ({ canvas, userEvent }) => {
    const dialog = await canvas.findByRole<HTMLDialogElement>('dialog', {
      name: 'Modal Dialog Example',
    });

    await expect(dialog).toHaveAttribute('open');
    await expect(dialog).toHaveClass('cds--dialog--modal');
    await expect(dialog.matches(':modal')).toBe(true);

    // Closed as Escape closes it, which the story keeps `open` in step with.
    const closed = new Promise((resolve) => {
      dialog.addEventListener('close', resolve, { once: true });
    });

    dialog.close();
    await closed;
    await expect(dialog).not.toHaveAttribute('open');
    await userEvent.click(canvas.getByRole('button', { name: 'Toggle open' }));
    await waitFor(() => expect(dialog).toHaveAttribute('open'));
  },
);

Modal.test(
  'a click on its backdrop asks to close, one inside it does not',
  async ({ canvas, userEvent, args }) => {
    const dialog = await canvas.findByRole('dialog');

    await userEvent.click(canvas.getByText('Modal Dialog Example'));
    await expect(args.onRequestClose).not.toHaveBeenCalled();

    // A click on the backdrop targets the dialog itself.
    dialog.click();
    await waitFor(() => expect(args.onRequestClose).toHaveBeenCalledTimes(1));
  },
);

export const NonModal = meta.story({
  args: { modal: false, open: true },
  render: (args: StoryArgs) => {
    const { state, toggle, close, sync } = dialogState(args);

    return <template>
      <Button {{on "click" toggle}}>Toggle open</Button>
      <Dialog
        @open={{state.open}}
        @modal={{args.modal}}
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
    </template>;
  },
});

NonModal.test(
  'opens as a non-modal dialog, which leaves the page usable',
  async ({ canvas }) => {
    const dialog = await canvas.findByRole('dialog', {
      name: 'Non-Modal Dialog',
    });

    await expect(dialog).toHaveAttribute('open');
    await expect(dialog).not.toHaveClass('cds--dialog--modal');
    await expect(dialog.matches(':modal')).toBe(false);
  },
);

export const WithScrollingContent = meta.story({
  args: { modal: true, open: true },
  render: (args: StoryArgs) => {
    const { state, toggle, close, sync } = dialogState(args);

    return <template>
      <Button {{on "click" toggle}}>Toggle open</Button>
      <Dialog
        @open={{state.open}}
        @modal={{args.modal}}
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
    </template>;
  },
});

WithScrollingContent.test(
  'its body is a region named after the subtitle',
  async ({ canvas }) => {
    const region = await canvas.findByRole('region', {
      name: 'Configure dialog settings',
    });

    await expect(region).toHaveClass('cds--dialog-scroll-content');
    await expect(region).toHaveAttribute('tabindex', '0');
  },
);

export const PassiveDialog = meta.story({
  args: { open: true },
  render: (args: StoryArgs) => {
    const { state, toggle, close, sync } = dialogState(args);

    return <template>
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
    </template>;
  },
});

PassiveDialog.test('has no footer', async ({ canvas }) => {
  const dialog = await canvas.findByRole('dialog', {
    name: 'Information Message',
  });

  await expect(dialog.querySelector('.cds--dialog-footer')).toBeNull();
});

export const DangerDialog = meta.story({
  args: { modal: true },
  render: (args: StoryArgs) => {
    const { state, toggle, close, sync } = dialogState(args, false);

    return <template>
      <Button {{on "click" toggle}}>Toggle open</Button>
      <Dialog
        @open={{state.open}}
        @modal={{args.modal}}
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
    </template>;
  },
});

DangerDialog.test(
  'focuses Cancel when it opens, and Delete is the danger button',
  async ({ canvas, userEvent }) => {
    await userEvent.click(canvas.getByRole('button', { name: 'Toggle open' }));
    const cancel = await canvas.findByRole('button', { name: 'Cancel' });

    await waitFor(() => expect(cancel).toHaveFocus());
    await expect(canvas.getByRole('button', { name: 'Delete' })).toHaveClass(
      'cds--btn--danger',
    );
  },
);
